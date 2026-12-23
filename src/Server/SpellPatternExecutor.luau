--!strict
-- Ejecutor de patrones únicos de los 7 movesets (Volley3, DoubleCrescent, BeamRay, Dash sin CFrame teleport, Zone/GuardBreak).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MovesetConfig = require(ReplicatedStorage.Shared.MovesetConfig)
local StatusEffectService = require(script.Parent.StatusEffectService)
local ServerDashPhysics = require(script.Parent.ServerDashPhysics)

local SpellPatternExecutor = {}

local WALL_PADDING = 2.4
local DASH_MAX_RANGE = 28

local function cloneDef(baseDef: any, dmgMult: number, radiusOverride: number?): any
	local copy = table.clone(baseDef)
	copy.Damage = baseDef.Damage * dmgMult
	if radiusOverride then
		copy.HitboxRadius = radiusOverride
	end
	return copy
end

local function makeRayParams(char: Model?): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = char and { char } or {}
	return params
end

local function isWall(hit: RaycastResult): boolean
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	return not (model and model:FindFirstChildOfClass("Humanoid"))
end

local function rotateYaw(dir: Vector3, degrees: number): Vector3
	local cf = CFrame.Angles(0, math.rad(degrees), 0)
	return (cf * dir).Unit
end

local function runBeamRay(req: any, hitbox: any): ()
	local range, dir = math.min(req.def.Range or 120, 140), req.aim.Unit
	local wall = workspace:Raycast(req.origin, dir * range, makeRayParams(req.player.Character))
	local endPos = (wall and isWall(wall)) and wall.Position or (req.origin + dir * range)
	req.emitVfx("Travel", req.origin, { speed = 260, maxRange = (endPos - req.origin).Magnitude })
	local hits = hitbox.querySpherecast(req.player, req.origin, endPos - req.origin, req.def.HitboxRadius or 1.4)
	for _, target in hits do
		req.applyTarget(target, req)
	end
	req.emitVfx("Impact", endPos, { damage = #hits > 0 and req.def.Damage or 0 })
end
local function spawnDoubleCrescent(req: any, spawnOne: (any) -> ()): ()
	local first = table.clone(req)
	first.def = cloneDef(req.def, 0.5)
	spawnOne(first)
	task.delay(0.09, function()
		if req.player.Parent then
			spawnOne(first)
		end
	end)
end
local function runProjectilePattern(req: any, hitbox: any, spawnOne: (any) -> ()): ()
	local pattern = MovesetConfig.get(req.def.Id).Pattern
	if pattern == "Volley3" then
		for _, angle in { -7, 0, 7 } do
			local sub = table.clone(req)
			sub.def, sub.aim = cloneDef(req.def, 1 / 3), rotateYaw(req.aim.Unit, angle)
			spawnOne(sub)
		end
	elseif pattern == "DoubleCrescent" then
		spawnDoubleCrescent(req, spawnOne)
	elseif pattern == "BeamRay" then
		runBeamRay(req, hitbox)
	elseif pattern == "CrescentWide" then
		local wide = table.clone(req)
		wide.def = cloneDef(req.def, 1.0, 2.6)
		spawnOne(wide)
	else
		local sub = pattern == "AccelBolt" and table.clone(req) or req
		if pattern == "AccelBolt" then
			sub.accel = 95
		end
		spawnOne(sub)
	end
end

local function spawnDashHitTicks(req: any, hitbox: any, root: BasePart, dir: Vector3): ()
	local hitMap: { [Model]: boolean } = {}
	for step = 1, 3 do
		task.delay(step * 0.075, function()
			if not req.player.Parent or not root.Parent then
				return
			end
			local boxCf = CFrame.lookAt(root.Position + dir * 2.5, root.Position + dir * 4.5)
			for _, target in hitbox.queryBox(req.player, boxCf, Vector3.new(6, 6, 7)) do
				if not hitMap[target.model] then
					hitMap[target.model] = true
					req.applyTarget(target, req)
				end
			end
		end)
	end
end

local function runDashPattern(req: any, hitbox: any): ()
	local char = req.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local flat = Vector3.new(req.aim.X, 0, req.aim.Z)
	local dir = (flat.Magnitude > 1e-3) and flat.Unit or root.CFrame.LookVector
	local desired = math.min(req.def.Range or DASH_MAX_RANGE, DASH_MAX_RANGE)
	local wall = workspace:Raycast(root.Position, dir * desired, makeRayParams(char))
	local distance = (wall and isWall(wall)) and math.max(0, wall.Distance - WALL_PADDING) or desired
	if MovesetConfig.get(req.def.Id).Pattern == "CloneDash" then
		req.emitVfx("Windup", root.Position, { windup = 0.25 })
	end
	local dashSpeed = math.clamp(distance / 0.24, 48, 115)
	ServerDashPhysics.apply(root, dir, distance, 0.24)
	req.emitVfx("Travel", root.Position, { speed = dashSpeed, maxRange = distance })
	spawnDashHitTicks(req, hitbox, root, dir)
end

local function applyZoneForce(center: Vector3, targets: { any }, pattern: string): ()
	for _, target in targets do
		if not target.player then
			continue
		end
		if pattern == "VortexPull" or pattern == "VacuumSlash" then
			local pull = center - target.position
			if pull.Magnitude > 1 then
				StatusEffectService.applyStatus(target.player, "Knockback", 0.18, { power = 20, direction = pull.Unit })
			end
		elseif pattern == "CycloneLift" or pattern == "GeyserLift" then
			StatusEffectService.applyStatus(target.player, "Knockback", 0.22, { power = 28, direction = Vector3.yAxis })
		end
	end
end
local function runMultiPulseZone(req: any, hitbox: any, center: Vector3, pattern: string): ()
	local pulses = (pattern == "StormCloud" or pattern == "MistDome" or pattern == "ShockNodes") and 3 or 2
	local subReq = table.clone(req)
	subReq.def = cloneDef(req.def, 1 / pulses)
	for pulse = 0, pulses - 1 do
		task.delay(pulse * 0.22, function()
			if not req.player.Parent then
				return
			end
			local hits = hitbox.queryModels(
				req.player,
				req.def.Id,
				{ origin = center, aimDirection = req.aim, range = req.def.Range }
			)
			for _, target in hits do
				req.applyTarget(target, subReq)
			end
			applyZoneForce(center, hits, pattern)
			req.emitVfx("Impact", center, { damage = #hits > 0 and subReq.def.Damage or 0 })
		end)
	end
end

function SpellPatternExecutor.executeProjectile(req: any, hitbox: any, spawnOne: (any) -> ()): ()
	runProjectilePattern(req, hitbox, spawnOne)
end

function SpellPatternExecutor.executeDash(req: any, hitbox: any): ()
	runDashPattern(req, hitbox)
end

local function applyHits(req: any, hits: { any }): ()
	for _, target in hits do
		req.applyTarget(target, req)
	end
end
local function runGuardBreak(req: any, hitbox: any, curOrigin: Vector3, pattern: string): ()
	if pattern == "VacuumSlash" then
		applyZoneForce(
			curOrigin + req.aim.Unit * 6,
			hitbox.queryModels(
				req.player,
				req.def.Id,
				{ origin = curOrigin, aimDirection = req.aim, range = req.def.Range }
			),
			pattern
		)
	end
	local hits = hitbox.queryBox(
		req.player,
		CFrame.lookAt(curOrigin + req.aim.Unit * 5.5, curOrigin + req.aim.Unit * 7.5),
		Vector3.new(9, 7, 11)
	)
	applyHits(req, hits)
	applyZoneForce(curOrigin, hits, pattern)
	if #hits == 0 then
		req.emitVfx("Impact", curOrigin + req.aim.Unit * 6, { damage = 0 })
	end
end
function SpellPatternExecutor.executeAreaOrGuardBreak(req: any, hitbox: any, curOrigin: Vector3): ()
	local pattern, center =
		MovesetConfig.get(req.def.Id).Pattern, curOrigin + req.aim.Unit * math.min(req.def.Range * 0.4, 12)
	if req.def.Delivery == "GuardBreak" then
		runGuardBreak(req, hitbox, curOrigin, pattern)
		return
	elseif pattern == "StormCloud" or pattern == "MistDome" or pattern == "ShockNodes" or pattern == "VortexPull" then
		runMultiPulseZone(req, hitbox, center, pattern)
		return
	end
	local hits = hitbox.queryModels(
		req.player,
		req.def.Id,
		{ origin = curOrigin, aimDirection = req.aim, range = req.def.Range }
	)
	applyHits(req, hits)
	applyZoneForce(center, hits, pattern)
	if #hits == 0 then
		req.emitVfx("Impact", center, { damage = 0 })
	end
end

return table.freeze(SpellPatternExecutor)
