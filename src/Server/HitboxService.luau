--!strict
-- Resolución espacial autoritativa (GetPartBoundsInBox / InRadius / Spherecast / Raycast, 0 .Touched).
local Players, ReplicatedStorage, Workspace =
	game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local HitboxService = {}

export type HitContext = { origin: Vector3, aimDirection: Vector3, range: number }
export type HitTarget = { player: Player?, model: Model, dummyId: string?, position: Vector3 }

type ModelQueryState = {
	caster: Player,
	character: Model?,
	foundModels: { [Model]: boolean },
	out: { HitTarget },
}

local function isFinite(value: number): boolean
	return value == value and math.abs(value) < 1e6
end

local function isValidPoint(point: Vector3): boolean
	return isFinite(point.X) and isFinite(point.Y) and isFinite(point.Z)
end

local function isValidContext(context: HitContext): boolean
	if
		not isValidPoint(context.origin)
		or not isFinite(context.range)
		or context.range <= 0
		or context.range >= 1e6
	then
		return false
	end
	return isFinite(context.aimDirection.Magnitude) and context.aimDirection.Magnitude >= 1e-4
end

local function buildFilterList(character: Model?): { Instance }
	local list: { Instance } = {}
	if character then
		list[#list + 1] = character
	end
	for _, folderName in { "MageiaVFXPool", "MageiaCraterPool", "ArenaDrops", "Drops" } do
		local found = Workspace:FindFirstChild(folderName)
		if found then
			list[#list + 1] = found
		end
	end
	return list
end

local function makeOverlapParams(character: Model?): OverlapParams
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = buildFilterList(character)
	params.MaxParts = 64
	return params
end

local function makeRaycastParams(character: Model?): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = buildFilterList(character)
	return params
end

local function getTargetPosition(model: Model, fallback: Instance): Vector3
	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return fallback:IsA("BasePart") and fallback.Position or Vector3.zero
end

local function pushTarget(query: ModelQueryState, model: Model, part: Instance, player: Player?): ()
	local pos = getTargetPosition(model, part)
	if player then
		query.foundModels[model] = true
		query.out[#query.out + 1] = { player = player, model = model, dummyId = nil, position = pos }
		return
	end
	local rawId = model:GetAttribute("MageiaDummyId")
	if typeof(rawId) == "string" and #rawId > 0 then
		query.foundModels[model] = true
		query.out[#query.out + 1] = { player = nil, model = model, dummyId = rawId, position = pos }
	end
end

local function tryCollectModel(part: Instance, query: ModelQueryState): ()
	if query.character and part:IsDescendantOf(query.character) then
		return
	end
	local model = part:FindFirstAncestorOfClass("Model")
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	if not model or not humanoid or humanoid.Health <= 0 or query.foundModels[model] then
		return
	end
	if humanoid:GetState() == Enum.HumanoidStateType.Dead then
		return
	end
	local player = Players:GetPlayerFromCharacter(model)
	if player == query.caster then
		return
	end
	pushTarget(query, model, part, player)
end

local function queryAreaModels(query: ModelQueryState, center: Vector3, radius: number): ()
	local parts = workspace:GetPartBoundsInRadius(center, radius, makeOverlapParams(query.character))
	for _, part in parts do
		tryCollectModel(part, query)
	end
end

local function queryRayModels(query: ModelQueryState, origin: Vector3, direction: Vector3): ()
	local result = workspace:Raycast(origin, direction, makeRaycastParams(query.character))
	if result and result.Instance then
		tryCollectModel(result.Instance, query)
	end
end

function HitboxService.queryBox(caster: Player, boxCFrame: CFrame, boxSize: Vector3): { HitTarget }
	local out: { HitTarget } = {}
	if not caster or not isValidPoint(boxCFrame.Position) or not isValidPoint(boxSize) then
		return out
	end
	local query: ModelQueryState = { caster = caster, character = caster.Character, foundModels = {}, out = out }
	local parts = workspace:GetPartBoundsInBox(boxCFrame, boxSize, makeOverlapParams(query.character))
	for _, part in parts do
		tryCollectModel(part, query)
	end
	return out
end

function HitboxService.querySpherecast(
	caster: Player,
	origin: Vector3,
	direction: Vector3,
	radius: number
): { HitTarget }
	local out: { HitTarget } = {}
	if not caster or not isValidPoint(origin) or not isValidPoint(direction) or direction.Magnitude <= 1e-4 then
		return out
	end
	local safeRadius = math.clamp(isFinite(radius) and radius or 1.4, 0.4, 12)
	local query: ModelQueryState = { caster = caster, character = caster.Character, foundModels = {}, out = out }
	local result = workspace:Spherecast(origin, safeRadius, direction, makeRaycastParams(query.character))
	if result and result.Instance then
		tryCollectModel(result.Instance, query)
	end
	return out
end

local function computeAreaCenter(delivery: string, context: HitContext): Vector3
	if delivery == "Shield" then
		return context.origin
	elseif delivery == "GuardBreak" then
		local dist = math.min(context.range * 0.45, 10)
		return context.origin + context.aimDirection.Unit * dist
	end
	local castDistance = math.min(context.range * 0.5, 24)
	return context.origin + context.aimDirection.Unit * castDistance
end

function HitboxService.queryModels(caster: Player, spellId: string, context: HitContext): { HitTarget }
	local def = SpellDefinitions[spellId]
	local out: { HitTarget } = {}
	if not def or not caster or not isValidContext(context) then
		return out
	end
	local query: ModelQueryState = { caster = caster, character = caster.Character, foundModels = {}, out = out }
	if def.Delivery == "Projectile" or def.Delivery == "Dash" then
		queryRayModels(query, context.origin, context.aimDirection.Unit * context.range)
	else
		queryAreaModels(query, computeAreaCenter(def.Delivery, context), def.HitboxRadius)
	end
	return out
end

function HitboxService.querySegment(caster: Player, fromPos: Vector3, toPos: Vector3, radius: number): { HitTarget }
	local out: { HitTarget } = {}
	if not caster or not isValidPoint(fromPos) or not isValidPoint(toPos) then
		return out
	end
	local safeRadius = math.clamp(isFinite(radius) and radius or 1.5, 0.5, 16)
	local query: ModelQueryState = { caster = caster, character = caster.Character, foundModels = {}, out = out }
	local delta = toPos - fromPos
	if delta.Magnitude > 1e-3 then
		queryRayModels(query, fromPos, delta)
	end
	queryAreaModels(query, fromPos:Lerp(toPos, 0.5), safeRadius)
	queryAreaModels(query, toPos, safeRadius)
	return out
end

function HitboxService.queryTargets(caster: Player, spellId: string, context: HitContext): { Player }
	local playersOut: { Player } = {}
	for _, target in HitboxService.queryModels(caster, spellId, context) do
		if target.player then
			playersOut[#playersOut + 1] = target.player
		end
	end
	return playersOut
end

return table.freeze(HitboxService)
