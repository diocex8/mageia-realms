--!strict
-- Resolución espacial 100% autoritativa: nunca acepta posición objetivo del cliente.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local HitboxService = {}

type HitContext = {
	origin: Vector3,
	aimDirection: Vector3,
	range: number,
}

local function isFinite(value: number): boolean
	return value == value and math.abs(value) < 1e6
end

local function targetFromPart(part: Instance, caster: Player?, found: { [Player]: boolean }, out: { Player }): ()
	if caster and part.Parent == caster.Character then
		return
	end
	local character = part.Parent
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local player = Players:GetPlayerFromCharacter(character)
	if player and player ~= caster and not found[player] then
		found[player] = true
		out[#out + 1] = player
	end
end

local function makeOverlapParams(character: Model?): OverlapParams
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = character and { character } or {}
	params.MaxParts = 64
	return params
end

local function queryArea(
	character: Model?,
	context: HitContext,
	radius: number,
	out: { Player },
	found: { [Player]: boolean },
	caster: Player?
): ()
	local parts = workspace:GetPartBoundsInRadius(context.origin, radius, makeOverlapParams(character))
	for _, part in parts do
		targetFromPart(part, caster, found, out)
	end
end

local function queryRay(
	character: Model?,
	context: HitContext,
	out: { Player },
	found: { [Player]: boolean },
	caster: Player?
): ()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = character and { character } or {}
	local direction = context.aimDirection.Unit * context.range
	local result = workspace:Raycast(context.origin, direction, params)
	if result and result.Instance then
		targetFromPart(result.Instance, caster, found, out)
	end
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

function HitboxService.queryTargets(caster: Player, spellId: string, context: HitContext): { Player }
	local def = SpellDefinitions[spellId]
	local out = {}
	if not def or not caster or not isValidContext(context) then
		return out
	end
	local found = {}
	local character = caster.Character
	if def.Delivery == "Projectile" or def.Delivery == "Dash" then
		queryRay(character, context, out, found, caster)
	else
		queryArea(character, context, def.HitboxRadius, out, found, caster)
	end
	return out
end

return table.freeze(HitboxService)
