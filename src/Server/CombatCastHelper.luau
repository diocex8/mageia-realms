--!strict
-- Helpers de validación de payload y replicación de fases VFX para CombatService.
local CombatProgressionBridge = require(script.Parent.CombatProgressionBridge)

local CombatCastHelper = {}
local MAX_CAST_ID_LEN = 64

function CombatCastHelper.isAlive(player: Player): boolean
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0 and humanoid:GetState() ~= Enum.HumanoidStateType.Dead
end

function CombatCastHelper.validateRequest(player: Player, payload: any, definitions: any): any?
	if not CombatCastHelper.isAlive(player) or typeof(payload) ~= "table" then
		return nil
	end
	local def, castId, aim = definitions[payload.spellId], payload.castId, payload.aimDirection
	if not def or typeof(castId) ~= "string" or #castId == 0 or #castId > MAX_CAST_ID_LEN then
		return nil
	end
	if typeof(aim) ~= "Vector3" or aim.Magnitude ~= aim.Magnitude or aim.Magnitude < 1e-4 or aim.Magnitude >= 1e6 then
		return nil
	end
	return CombatProgressionBridge.isElementUnlocked(player, def.Element) and def or nil
end

function CombatCastHelper.buildVfxPayload(exec: any, phase: string, info: any): { [string]: any }
	local meta = typeof(info) == "table" and info.meta or nil
	local origin = typeof(info) == "table" and info.origin or info
	local data: { [string]: any } =
		{ castId = exec.CastId, spellId = exec.Def.Id, phase = phase, origin = origin, aimDirection = exec.Aim }
	if typeof(meta) == "table" then
		data.damage, data.damageType, data.reaction = meta.damage, meta.damageType, meta.reaction
		data.speed, data.maxRange, data.windup = meta.speed, meta.maxRange, meta.windup
	end
	return data
end

return table.freeze(CombatCastHelper)
