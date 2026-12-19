--!strict
-- Física server-authoritative de Delivery (Projectile stepped, Dash anti-clipping, AoE/Shield/Ultimate).
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local CombatImpactResolver = require(script.Parent.CombatImpactResolver)
local TrainingDummyService = require(script.Parent.TrainingDummyService)
local SpellDeliveryService = {}
local DEFAULT_PROJ_SPEED, MAX_PROJ_LIFE = 110, 1.5
local MAX_DASH_DISTANCE, WALL_PADDING, MAX_ULT_ANCHOR, DEFAULT_WALK_SPEED = 28, 2.5, 0.45, 16

export type DeliveryRequest = {
	player: Player,
	def: any,
	origin: Vector3,
	aim: Vector3,
	castId: string,
	getGuard: (Player) -> CombatImpactResolver.GuardWindow,
	emitVfx: (string, Vector3) -> (),
}
type ActiveProjectile = {
	req: DeliveryRequest,
	hitbox: any,
	pos: Vector3,
	dir: Vector3,
	speed: number,
	traveled: number,
	expiresAt: number,
}
type AnchorState = { token: number, baseSpeed: number, humanoid: Humanoid? }
local projectiles: { ActiveProjectile }, anchors: { [number]: AnchorState } = {}, {}
local heartbeatConn: RBXScriptConnection?, removeConn: RBXScriptConnection? = nil, nil
local cleanupBound = false

local function getStunDuration(def: any): number
	local effect = def and def.StatusEffect
	if effect and (effect.Kind == "Stun" or effect.Kind == "Freeze") then
		return effect.Duration or 0
	end
	return 0
end

local function applyHitTarget(target: any, req: DeliveryRequest): ()
	if target.player then
		CombatImpactResolver.applyImpact(target.player, req.def, req.aim, req.getGuard(target.player))
		req.emitVfx("Impact", target.position)
	elseif target.dummyId then
		TrainingDummyService.recordHit(target.dummyId, req.def.Damage, getStunDuration(req.def))
		req.emitVfx("Impact", target.position)
	end
end

local function makeWorldRayParams(character: Model?): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if character then
		params.FilterDescendantsInstances = { character }
	end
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
		proj.req.emitVfx("Impact", wallHit.Position)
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

function SpellDeliveryService.clearPlayer(player: Player): ()
	local state = anchors[player.UserId]
	if not state then
		return
	end
	state.token += 1
	if state.humanoid and state.humanoid.Parent and state.humanoid.Health > 0 then
		state.humanoid.WalkSpeed = state.baseSpeed
	end
	anchors[player.UserId] = nil
end

local function cleanupAll(): ()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	if removeConn then
		removeConn:Disconnect()
		removeConn = nil
	end
	for userId, state in anchors do
		if state.humanoid and state.humanoid.Parent and state.humanoid.Health > 0 then
			state.humanoid.WalkSpeed = state.baseSpeed
		end
		anchors[userId] = nil
	end
	table.clear(projectiles)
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
	local rawSpeed = req.def.ProjectileSpeed
	local speed = DEFAULT_PROJ_SPEED
	if typeof(rawSpeed) == "number" and rawSpeed > 0 then
		speed = math.clamp(rawSpeed, 60, 180)
	end
	req.emitVfx("Travel", req.origin)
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
	local character = req.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local flat = Vector3.new(req.aim.X, 0, req.aim.Z)
	local dir = (flat.Magnitude > 1e-3) and flat.Unit or req.aim.Unit
	local desired = math.min(req.def.Range or MAX_DASH_DISTANCE, MAX_DASH_DISTANCE)
	local rayHit = workspace:Raycast(root.Position, dir * desired, makeWorldRayParams(character))
	local distance = (rayHit and isWorldObstacle(rayHit)) and math.max(0, rayHit.Distance - WALL_PADDING) or desired
	local endPos = root.Position + dir * distance
	req.emitVfx("Travel", root.Position)
	for _, target in hitbox.querySegment(req.player, root.Position, endPos, req.def.HitboxRadius or 3) do
		applyHitTarget(target, req)
	end
	root.CFrame = CFrame.lookAt(endPos, endPos + dir)
end

local function applyUltimateAnchor(player: Player, windup: number): ()
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local userId, existing = player.UserId, anchors[player.UserId]
	local baseSpeed = (existing and existing.baseSpeed > 0) and existing.baseSpeed or humanoid.WalkSpeed
	if baseSpeed <= 0 then
		baseSpeed = DEFAULT_WALK_SPEED
	end
	local token = (existing and existing.token or 0) + 1
	anchors[userId] = { token = token, baseSpeed = baseSpeed, humanoid = humanoid }
	humanoid.WalkSpeed = 0
	task.delay(math.clamp(windup, 0.12, MAX_ULT_ANCHOR), function()
		if anchors[userId] and anchors[userId].token == token then
			SpellDeliveryService.clearPlayer(player)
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
		if delivery == "Ultimate" then
			applyUltimateAnchor(req.player, req.def.Windup or MAX_ULT_ANCHOR)
		end
		local query = { origin = req.origin, aimDirection = req.aim, range = req.def.Range }
		for _, target in hitbox.queryModels(req.player, req.def.Id, query) do
			applyHitTarget(target, req)
		end
	end
end

return table.freeze(SpellDeliveryService)
