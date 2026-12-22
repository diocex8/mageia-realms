--!strict
-- Física server-authoritative de Delivery: Projectile stepped, Dash anti-clipping y Windup real (Error #39).
local Players, RunService, ReplicatedStorage =
	game:GetService("Players"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local SpellCombatProfile = require(ReplicatedStorage.Shared.SpellCombatProfile)
local CombatImpactResolver, StatusEffectService =
	require(script.Parent.CombatImpactResolver), require(script.Parent.StatusEffectService)
local SpellDeliveryService = {}
local DEFAULT_PROJ_SPEED, MAX_PROJ_LIFE, MAX_DASH_DISTANCE, WALL_PADDING, MAX_ULT_ANCHOR, DEFAULT_WALK_SPEED =
	110, 1.5, 28, 2.5, 0.45, 16

export type DeliveryRequest = { [string]: any }
type ActiveProjectile = { [string]: any }
type AnchorState = { token: number, baseSpeed: number, humanoid: Humanoid? }
local projectiles: { ActiveProjectile }, anchors: { [number]: AnchorState }, windupTokens: { [number]: number } =
	{}, {}, {}
local heartbeatConn: RBXScriptConnection?, removeConn: RBXScriptConnection?, cleanupBound = nil, nil, false

local function applyHitTarget(target: any, req: DeliveryRequest): ()
	if target.player then
		local guard = req.getGuard(target.player)
		req.emitVfx(
			"Impact",
			target.position,
			CombatImpactResolver.applyImpact(target.player, req.def, req.aim, guard, req.player)
		)
	elseif target.dummyId then
		req.emitVfx(
			"Impact",
			target.position,
			CombatImpactResolver.applyDummyImpact(req.player, target.dummyId, req.def)
		)
	end
end
local function makeWorldRayParams(character: Model?): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = character and { character } or {}
	return params
end
local function isWorldObstacle(hit: RaycastResult): boolean
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	return not (model and model:FindFirstChildOfClass("Humanoid"))
end
local function stepProjectile(proj: ActiveProjectile, dt: number, now: number): boolean
	if now >= proj.expiresAt or proj.traveled >= proj.req.def.Range then
		return false
	end
	local stepDist = math.min(proj.speed * dt, proj.req.def.Range - proj.traveled)
	local nextPos = proj.pos + proj.dir * stepDist
	local targets = proj.hitbox.querySegment(proj.req.player, proj.pos, nextPos, proj.req.def.HitboxRadius or 1.5)
	if #targets > 0 then
		for _, target in targets do
			applyHitTarget(target, proj.req)
		end
		return false
	end
	local wallHit = workspace:Raycast(proj.pos, proj.dir * stepDist, makeWorldRayParams(proj.req.player.Character))
	if wallHit and isWorldObstacle(wallHit) then
		proj.req.emitVfx("Impact", wallHit.Position, nil)
		return false
	end
	proj.pos, proj.traveled = nextPos, proj.traveled + stepDist
	return true
end
local function onHeartbeat(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	local now, index = os.clock(), #projectiles
	while index >= 1 do
		if not stepProjectile(projectiles[index], dt, now) then
			table.remove(projectiles, index)
		end
		index -= 1
	end
end
local function clearAnchor(userId: number): ()
	local state = anchors[userId]
	if state and state.humanoid and state.humanoid.Parent and state.humanoid.Health > 0 then
		state.humanoid.WalkSpeed = state.baseSpeed
	end
	anchors[userId] = nil
end
function SpellDeliveryService.clearPlayer(player: Player): ()
	windupTokens[player.UserId] = (windupTokens[player.UserId] or 0) + 1
	if anchors[player.UserId] then
		anchors[player.UserId].token += 1
		clearAnchor(player.UserId)
	end
end
local function cleanupAll(): ()
	if heartbeatConn then
		heartbeatConn:Disconnect()
	end
	if removeConn then
		removeConn:Disconnect()
	end
	heartbeatConn, removeConn = nil, nil
	for userId in anchors do
		clearAnchor(userId)
	end
	table.clear(projectiles)
	table.clear(windupTokens)
	cleanupBound = false
end
local function ensureLoop(): ()
	if cleanupBound then
		return
	end
	cleanupBound = true
	heartbeatConn = RunService.Heartbeat:Connect(onHeartbeat)
	removeConn = Players.PlayerRemoving:Connect(SpellDeliveryService.clearPlayer)
	script.Destroying:Once(cleanupAll)
end
local function spawnProjectile(req: DeliveryRequest, hitbox: any): ()
	local raw = req.def.ProjectileSpeed
	local speed = (typeof(raw) == "number" and raw > 0) and math.clamp(raw, 60, 180) or DEFAULT_PROJ_SPEED
	req.emitVfx("Travel", req.origin, { speed = speed, maxRange = req.def.Range or 120 })
	projectiles[#projectiles + 1] = {
		req = req,
		hitbox = hitbox,
		pos = req.origin,
		dir = req.aim.Unit,
		speed = speed,
		traveled = 0,
		expiresAt = os.clock() + MAX_PROJ_LIFE,
	}
end
local function executeDash(req: DeliveryRequest, hitbox: any): ()
	local char = req.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local flat = Vector3.new(req.aim.X, 0, req.aim.Z)
	local dir = (flat.Magnitude > 1e-3) and flat.Unit or req.aim.Unit
	local desired = math.min(req.def.Range or MAX_DASH_DISTANCE, MAX_DASH_DISTANCE)
	local rayHit = workspace:Raycast(root.Position, dir * desired, makeWorldRayParams(char))
	local distance = (rayHit and isWorldObstacle(rayHit)) and math.max(0, rayHit.Distance - WALL_PADDING) or desired
	local endPos = root.Position + dir * distance
	req.emitVfx("Travel", root.Position, { speed = 140, maxRange = distance })
	for _, target in hitbox.querySegment(req.player, root.Position, endPos, req.def.HitboxRadius or 3) do
		applyHitTarget(target, req)
	end
	root.CFrame = CFrame.lookAt(endPos, endPos + dir)
end
local function applyUltimateAnchor(player: Player, windup: number): ()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return
	end
	local userId, existing = player.UserId, anchors[player.UserId]
	local rawBase = (existing and existing.baseSpeed > 0) and existing.baseSpeed or hum.WalkSpeed
	local token = (existing and existing.token or 0) + 1
	anchors[userId] = { token = token, baseSpeed = (rawBase > 0) and rawBase or DEFAULT_WALK_SPEED, humanoid = hum }
	hum.WalkSpeed = 0
	task.delay(math.clamp(windup, 0.12, MAX_ULT_ANCHOR), function()
		if anchors[userId] and anchors[userId].token == token then
			clearAnchor(userId)
		end
	end)
end
local function resolveWindupHit(req: DeliveryRequest, hitbox: any, interruptible: boolean): ()
	local char = req.player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local curOrigin = (root and root:IsA("BasePart")) and root.Position or req.origin
	local alive = hum ~= nil and hum.Health > 0 and hum:GetState() ~= Enum.HumanoidStateType.Dead
	if not alive or (interruptible and StatusEffectService.isStunned(req.player)) then
		req.emitVfx("Interrupted", curOrigin, nil)
		return
	end
	req.emitVfx("Release", curOrigin, nil)
	local hits = hitbox.queryModels(
		req.player,
		req.def.Id,
		{ origin = curOrigin, aimDirection = req.aim, range = req.def.Range }
	)
	for _, target in hits do
		applyHitTarget(target, req)
	end
	if #hits == 0 and (req.def.Delivery == "AoE" or req.def.Delivery == "Ultimate") then
		req.emitVfx("Impact", curOrigin + req.aim.Unit * math.min(req.def.Range or 16, 16), { damage = 0 })
	end
end
local function scheduleImpact(req: DeliveryRequest, hitbox: any, windup: number, interruptible: boolean): ()
	local userId, token = req.player.UserId, (windupTokens[req.player.UserId] or 0) + 1
	windupTokens[userId] = token
	task.delay(math.clamp(windup, 0.06, 0.9), function()
		if windupTokens[userId] == token and req.player.Parent then
			resolveWindupHit(req, hitbox, interruptible)
		end
	end)
end
function SpellDeliveryService.execute(req: DeliveryRequest, hitbox: any): ()
	ensureLoop()
	local delivery = req.def.Delivery
	if delivery == "Projectile" then
		spawnProjectile(req, hitbox)
	elseif delivery == "Dash" then
		executeDash(req, hitbox)
	else
		local profile = SpellCombatProfile.get(req.def.Id)
		local windup = req.def.Windup or profile.Anticipation or 0.16
		req.emitVfx("Windup", req.origin, { windup = windup })
		if delivery == "Ultimate" then
			applyUltimateAnchor(req.player, windup)
		end
		scheduleImpact(req, hitbox, windup, (req.def.Interruptible == true) or (profile.Counterplay == "Interruptible"))
	end
end
return table.freeze(SpellDeliveryService)
