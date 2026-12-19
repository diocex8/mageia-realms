--!strict
-- Matemática pura de economía, Rune Forge 5->1, Relic Roll (Pity/±10%) y Quests Fail-Forward.
local EconomyForgeMath = {}

EconomyForgeMath.RUNE_TIERS = table.freeze({ "Basic", "Intermediate", "Master", "Arcane" })
EconomyForgeMath.FORGE_COST = 5
EconomyForgeMath.PITY_GUARANTEE_THRESHOLD = 10
EconomyForgeMath.MAX_TRAIT_POWER_DELTA = 0.10
EconomyForgeMath.RELIC_ROLL_ODDS = table.freeze({
	Common = 0.55,
	Rare = 0.30,
	Epic = 0.12,
	Mythic = 0.03,
})

local STREAK_BASE_ESSENCES = 50
local STREAK_STEP_ESSENCES = 25
local STREAK_BASE_RUNES = 10
local STREAK_STEP_RUNES = 5

export type RelicRollResult = {
	Rarity: string,
	TraitId: string,
	AuraId: string,
	PowerDelta: number,
	NextPity: number,
}

local function isFiniteNumber(value: any): boolean
	if typeof(value) ~= "number" or value ~= value then
		return false
	end
	if value == math.huge or value == -math.huge then
		return false
	end
	return true
end

local RARITY_META: { [string]: { Trait: string, Aura: string, Power: number } } = {
	Mythic = { Trait = "CelestialApex", Aura = "SolarHalo", Power = 0.10 },
	Epic = { Trait = "AstralEcho", Aura = "RunicPulse", Power = 0.08 },
	Rare = { Trait = "ArcaneEdge", Aura = "GildedMist", Power = 0.05 },
	Common = { Trait = "SteadyFocus", Aura = "EmberSpark", Power = 0.02 },
}

local function buildResult(rarity: string, nextPity: number): RelicRollResult
	local maxDelta = EconomyForgeMath.MAX_TRAIT_POWER_DELTA
	local meta = RARITY_META[rarity] or RARITY_META.Common
	local pity = nextPity
	if rarity == "Mythic" then
		pity = 0
	end
	return {
		Rarity = rarity,
		TraitId = meta.Trait,
		AuraId = meta.Aura,
		PowerDelta = math.clamp(meta.Power, -maxDelta, maxDelta),
		NextPity = pity,
	}
end

function EconomyForgeMath.canAfford(balance: number, cost: number): boolean
	if not isFiniteNumber(balance) or not isFiniteNumber(cost) then
		return false
	end
	if balance < 0 or cost < 0 then
		return false
	end
	return balance >= cost
end

function EconomyForgeMath.computeForgeUpgrade(runeCount: number, craftAmount: number): (boolean, number, number)
	if not isFiniteNumber(runeCount) or not isFiniteNumber(craftAmount) then
		return false, 0, 0
	end
	if runeCount < 0 or craftAmount <= 0 then
		return false, math.max(0, math.floor(runeCount)), 0
	end
	if math.floor(craftAmount) ~= craftAmount then
		return false, math.floor(runeCount), 0
	end
	local available = math.floor(runeCount)
	local needed = craftAmount * EconomyForgeMath.FORGE_COST
	if available < needed then
		return false, available, 0
	end
	return true, available - needed, craftAmount
end

function EconomyForgeMath.rollRelicTrait(unitRoll: number, pityCount: number): RelicRollResult
	local safeRoll = 0
	if isFiniteNumber(unitRoll) then
		safeRoll = math.clamp(unitRoll, 0, 1)
	end
	local safePity = 0
	if isFiniteNumber(pityCount) and pityCount > 0 then
		safePity = math.floor(pityCount)
	end
	local nextPity = safePity + 1
	if nextPity >= EconomyForgeMath.PITY_GUARANTEE_THRESHOLD then
		return buildResult("Mythic", 0)
	end
	local odds = EconomyForgeMath.RELIC_ROLL_ODDS
	if safeRoll < odds.Common then
		return buildResult("Common", nextPity)
	elseif safeRoll < odds.Common + odds.Rare then
		return buildResult("Rare", nextPity)
	elseif safeRoll < odds.Common + odds.Rare + odds.Epic then
		return buildResult("Epic", nextPity)
	end
	return buildResult("Mythic", 0)
end

function EconomyForgeMath.computeQuestProgress(current: number, delta: number, target: number): (number, boolean)
	if not isFiniteNumber(target) or target <= 0 then
		return 0, false
	end
	local safeCurrent = 0
	if isFiniteNumber(current) and current > 0 then
		safeCurrent = current
	end
	local clampedCurrent = math.clamp(safeCurrent, 0, target)
	if not isFiniteNumber(delta) or delta <= 0 then
		return clampedCurrent, clampedCurrent >= target
	end
	local updated = math.clamp(clampedCurrent + delta, 0, target)
	return updated, updated >= target
end

function EconomyForgeMath.computeLoginStreakReward(streakDays: number): { Essences: number, BasicRunes: number }
	local safeDay = 1
	if isFiniteNumber(streakDays) then
		safeDay = math.clamp(math.floor(streakDays), 1, 7)
	end
	return {
		Essences = STREAK_BASE_ESSENCES + (safeDay - 1) * STREAK_STEP_ESSENCES,
		BasicRunes = STREAK_BASE_RUNES + (safeDay - 1) * STREAK_STEP_RUNES,
	}
end

function EconomyForgeMath.computeAfkRewardScale(recentActions: number, maxPerMinute: number): number
	if not isFiniteNumber(recentActions) or not isFiniteNumber(maxPerMinute) then
		return 0
	end
	if maxPerMinute <= 0 then
		return 0
	end
	local safeActions = math.max(0, recentActions)
	local ratio = math.clamp(safeActions / maxPerMinute, 0, 1)
	return math.clamp(1 - ratio, 0, 1)
end

return table.freeze(EconomyForgeMath)
