--!strict
-- Matemática pura de profundidad de combate, balance TTK ±10%, keybinds y cooldowns anti-deriva (M4).
local CombatBalanceMath = {}

local M1_COMBO_WINDOW = 1.4
local M1_DAMAGE = { 8, 10, 16 }
local M1_KNOCKBACK = { 0, 4, 18 }
local MAX_TTK_SECONDS = 60.0

local RESERVED_KEYS: { [string]: boolean } = {
	W = true,
	A = true,
	S = true,
	D = true,
	Space = true,
	LeftShift = true,
	Escape = true,
	Slash = true,
}

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function CombatBalanceMath.computeM1Step(step: number, now: number, lastHitAt: number): (number, number, number)
	if not isFinite(step) or not isFinite(now) or not isFinite(lastHitAt) then
		return 1, M1_DAMAGE[1], M1_KNOCKBACK[1]
	end
	local expired = lastHitAt <= 0 or (now - lastHitAt) > M1_COMBO_WINDOW
	local nextStep = 1
	if not expired and step >= 1 and step < 3 then
		nextStep = math.floor(step) + 1
	end
	return nextStep, M1_DAMAGE[nextStep], M1_KNOCKBACK[nextStep]
end

function CombatBalanceMath.canTriggerEvasive(now: number, cooldownEnd: number, isStunned: boolean): boolean
	if typeof(isStunned) ~= "boolean" then
		return false
	end
	if not isFinite(now) or not isFinite(cooldownEnd) then
		return false
	end
	-- Evasive rompe Stun/Freeze intencionalmente para impedir combos infinitos.
	return now >= cooldownEnd
end

function CombatBalanceMath.canTriggerAirManaStep(
	airCharges: number,
	now: number,
	cooldownEnd: number,
	isStunned: boolean
): boolean
	if typeof(isStunned) ~= "boolean" or isStunned then
		return false
	end
	if not isFinite(airCharges) or not isFinite(now) or not isFinite(cooldownEnd) then
		return false
	end
	return airCharges >= 1 and now >= cooldownEnd
end

function CombatBalanceMath.computeSoftLockWeight(angleDeg: number, maxAssistDeg: number): number
	if not isFinite(angleDeg) or not isFinite(maxAssistDeg) or maxAssistDeg <= 0 or angleDeg < 0 then
		return 0
	end
	if angleDeg >= maxAssistDeg then
		return 0
	end
	return math.clamp(1.0 - (angleDeg / maxAssistDeg), 0, 1)
end

function CombatBalanceMath.validateKeybind(keyName: string, bindings: { [any]: string }?): boolean
	if typeof(keyName) ~= "string" or #keyName == 0 then
		return false
	end
	if RESERVED_KEYS[keyName] then
		return false
	end
	if typeof(bindings) == "table" then
		for _, assigned in bindings do
			if assigned == keyName then
				return false
			end
		end
	end
	return true
end

function CombatBalanceMath.computeElementTtk(burstDamage: number, sustainedDps: number, targetHp: number): number
	if not isFinite(burstDamage) or not isFinite(sustainedDps) or not isFinite(targetHp) then
		return 0
	end
	if burstDamage < 0 or sustainedDps <= 0 or targetHp <= 0 then
		return 0
	end
	return math.clamp(targetHp / sustainedDps, 0, MAX_TTK_SECONDS)
end

function CombatBalanceMath.isWithinBalanceEnvelope(valA: number, valB: number, maxRatio: number): boolean
	if not isFinite(valA) or not isFinite(valB) or not isFinite(maxRatio) then
		return false
	end
	if valA <= 0 or valB <= 0 or maxRatio < 0 then
		return false
	end
	local top = math.max(valA, valB)
	return (math.abs(valA - valB) / top) <= maxRatio
end

function CombatBalanceMath.computeRemainingCooldown(duration: number, elapsed: number): number
	if not isFinite(duration) or not isFinite(elapsed) or duration <= 0 then
		return 0
	end
	local safeElapsed = math.max(0, elapsed)
	return math.clamp(duration - safeElapsed, 0, duration)
end

return table.freeze(CombatBalanceMath)
