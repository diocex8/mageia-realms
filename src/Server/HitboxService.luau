--!strict
-- Resolución espacial 100% autoritativa: nunca acepta posición objetivo del cliente.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local HitboxService = {}

export type HitContext = {
	origin: Vector3,
	aimDirection: Vector3,
	range: number,
}

type QueryState = {
	caster: Player,
	character: Model?,
	found: { [Player]: boolean },
	out: { Player },
}

local function isFinite(value: number): boolean
	return value == value and math.abs(value) < 1e6
end

local function isValidContext(context: HitContext): boolean
	if not isFinite(context.origin.X) or not isFinite(context.origin.Y) or not isFinite(context.origin.Z) then
		return false
	end
	if not isFinite(context.range) or context.range <= 0 or context.range >= 1e6 then
		return false
	end
	return isFinite(context.aimDirection.Magnitude) and context.aimDirection.Magnitude >= 1e-4
end

local function collectTarget(part: Instance, query: QueryState): ()
	if query.character and part:IsDescendantOf(query.character) then
		return
	end
	local model = part:FindFirstAncestorOfClass("Model")
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	if not model or not humanoid or humanoid.Health <= 0 then
		return
	end
	local player = Players:GetPlayerFromCharacter(model)
	if player and player ~= query.caster and not query.found[player] then
		query.found[player] = true
		query.out[#query.out + 1] = player
	end
end

local function makeOverlapParams(character: Model?): OverlapParams
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if character then
		params.FilterDescendantsInstances = { character }
	end
	params.MaxParts = 64
	return params
end

local function makeRaycastParams(character: Model?): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if character then
		params.FilterDescendantsInstances = { character }
	end
	return params
end

local function queryArea(query: QueryState, center: Vector3, radius: number): ()
	local parts = workspace:GetPartBoundsInRadius(center, radius, makeOverlapParams(query.character))
	for _, part in parts do
		collectTarget(part, query)
	end
end

local function queryRay(query: QueryState, context: HitContext): ()
	local direction = context.aimDirection.Unit * context.range
	local result = workspace:Raycast(context.origin, direction, makeRaycastParams(query.character))
	if result and result.Instance then
		collectTarget(result.Instance, query)
	end
end

local function computeAreaCenter(delivery: string, context: HitContext): Vector3
	if delivery == "Shield" then
		return context.origin
	end
	local castDistance = math.min(context.range * 0.5, 24)
	return context.origin + context.aimDirection.Unit * castDistance
end

function HitboxService.queryTargets(caster: Player, spellId: string, context: HitContext): { Player }
	local def = SpellDefinitions[spellId]
	local out: { Player } = {}
	if not def or not caster or not isValidContext(context) then
		return out
	end
	local query: QueryState = {
		caster = caster,
		character = caster.Character,
		found = {},
		out = out,
	}
	if def.Delivery == "Projectile" or def.Delivery == "Dash" then
		queryRay(query, context)
	else
		queryArea(query, computeAreaCenter(def.Delivery, context), def.HitboxRadius)
	end
	return out
end

return table.freeze(HitboxService)
