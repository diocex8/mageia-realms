--!strict
-- Helper puro de validación y VFX defensivos para CombatStateService (mantener <= 220 lín.).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local StatusEffectService = require(script.Parent.StatusEffectService)

local CombatDefenseHelper = {}

function CombatDefenseHelper.isValidBlockPayload(payload: any): boolean
	if typeof(payload) ~= "table" or typeof(payload.blocking) ~= "boolean" then
		return false
	end
	local stamp = payload.clientTimestamp
	if typeof(stamp) ~= "number" or stamp ~= stamp or math.abs(stamp) >= 1e9 then
		return false
	end
	if payload.facing ~= nil then
		if typeof(payload.facing) ~= "Vector3" then
			return false
		end
		local mag = payload.facing.Magnitude
		if mag ~= mag or mag < 1e-4 or mag >= 1e6 then
			return false
		end
	end
	return true
end

function CombatDefenseHelper.emitVfx(
	channel: UnreliableRemoteEvent?,
	spellId: string,
	phase: string,
	originOrInfo: any
): ()
	if not channel then
		return
	end
	local isTbl = typeof(originOrInfo) == "table"
	local origin = isTbl and originOrInfo.origin or originOrInfo
	local payload: { [string]: any } = {
		castId = "def_" .. tostring(math.floor(os.clock() * 1000)),
		spellId = spellId,
		phase = phase,
		origin = origin,
		aimDirection = Vector3.new(0, 0, -1),
	}
	if isTbl and typeof(originOrInfo.casterUserId) == "number" then
		payload.casterUserId = originOrInfo.casterUserId
	end
	channel:FireAllClients(payload)
end

function CombatDefenseHelper.applyPostOutcome(
	outcome: CombatRules.DefenseResult,
	defender: Player,
	attacker: Player?,
	enterAction: (Player, any, number, any?) -> boolean
): ()
	if outcome.outcome == "PerfectParry" and attacker then
		enterAction(attacker, "Stunned", outcome.attackerStun, { tag = "Parried" })
		StatusEffectService.applyStatus(attacker, "Stun", outcome.attackerStun)
	elseif outcome.outcome == "GuardBreak" then
		enterAction(defender, "Stunned", outcome.stunDuration, { tag = "GuardBreak" })
		StatusEffectService.applyStatus(defender, "Stun", outcome.stunDuration)
	end
end

return table.freeze(CombatDefenseHelper)
