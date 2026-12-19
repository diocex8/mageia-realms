--!strict
-- Matemática pura de Arcane Flow, CameraShake, audio anti-fatiga y selección determinista de boons.
local ArcaneFlowMath = {}

local DEFAULT_PITCH = 1.0
local MIN_PITCH_FLOOR = 0.5
local MAX_PITCH_CEIL = 2.0
local SHAKE_DISTANCE_DIVISOR = 25
local MAX_SHAKE_INTENSITY = 2.0
local LCG_MULTIPLIER = 1664525
local LCG_INCREMENT = 1013904223
local LCG_MODULUS = 4294967296

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function ArcaneFlowMath.computePitch(minPitch: number, maxPitch: number, roll01: number): number
	if not isFinite(minPitch) or not isFinite(maxPitch) or not isFinite(roll01) then
		return DEFAULT_PITCH
	end
	if maxPitch < minPitch then
		return DEFAULT_PITCH
	end
	local safeMin = math.clamp(minPitch, MIN_PITCH_FLOOR, MAX_PITCH_CEIL)
	local safeMax = math.clamp(maxPitch, safeMin, MAX_PITCH_CEIL)
	local safeRoll = math.clamp(roll01, 0, 1)
	return math.clamp(safeMin + (safeMax - safeMin) * safeRoll, safeMin, safeMax)
end

function ArcaneFlowMath.computeShakeIntensity(baseShake: number, distance: number): number
	if not isFinite(baseShake) or not isFinite(distance) then
		return 0
	end
	if baseShake <= 0 or distance < 0 then
		return 0
	end
	local divisor = math.max(1, distance / SHAKE_DISTANCE_DIVISOR)
	return math.clamp(baseShake / divisor, 0, MAX_SHAKE_INTENSITY)
end

function ArcaneFlowMath.canTriggerManaStep(now: number, cooldownEnd: number, isStunned: boolean): boolean
	if typeof(isStunned) ~= "boolean" or isStunned then
		return false
	end
	if not isFinite(now) or not isFinite(cooldownEnd) then
		return false
	end
	return now >= cooldownEnd
end

local function nextRandomInt(state: number, upperBound: number): (number, number)
	local nextState = (state * LCG_MULTIPLIER + LCG_INCREMENT) % LCG_MODULUS
	local index = (nextState % upperBound) + 1
	return nextState, index
end

function ArcaneFlowMath.pickSurgeBoons(seed: number, poolSize: number, count: number): { number }
	if not isFinite(seed) or not isFinite(poolSize) or not isFinite(count) then
		return {}
	end
	local safePool = math.floor(poolSize)
	local safeCount = math.floor(count)
	if safePool <= 0 or safeCount <= 0 then
		return {}
	end
	local total = math.min(safeCount, safePool)
	local candidates: { number } = {}
	for index = 1, safePool do
		candidates[index] = index
	end
	local state = math.abs(math.floor(seed)) % LCG_MODULUS
	for index = safePool, 2, -1 do
		local swapIndex = 1
		state, swapIndex = nextRandomInt(state, index)
		local current = candidates[index]
		candidates[index] = candidates[swapIndex]
		candidates[swapIndex] = current
	end
	local picked: { number } = {}
	for index = 1, total do
		picked[index] = candidates[index]
	end
	return picked
end

return table.freeze(ArcaneFlowMath)
