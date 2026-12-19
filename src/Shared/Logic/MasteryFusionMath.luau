--!strict
-- Matemática pura de Maestría y Fusiones V1 (Lune): 3 ramas, círculo evolutivo y afinidad.
local MasteryFusionMath = {}

MasteryFusionMath.MAX_MASTERY_LEVEL = 50
MasteryFusionMath.FUSION_MASTERY_REQUIREMENT = 25
MasteryFusionMath.HARD_TIER_CEILING = 3
MasteryFusionMath.AFFINITY_DISCOUNT_RATE = 0.25
MasteryFusionMath.MASTERY_BRANCHES = table.freeze({ "Offensive", "Tactical", "Kinetic" })
MasteryFusionMath.FUSION_RECIPES = table.freeze({
	Ice = { parents = { "Water", "Wind" }, affinityBranch = "Tactical", runeCost = 12, essenceCost = 900 },
	Mist = { parents = { "Water", "Wind" }, affinityBranch = "Kinetic", runeCost = 12, essenceCost = 900 },
	Storm = { parents = { "Water", "Lightning" }, affinityBranch = "Offensive", runeCost = 14, essenceCost = 1100 },
})
MasteryFusionMath.ASCENSION_TIERS = table.freeze({
	Tier3 = { rune = "Master", requiredMastery = 40, bonusCap = 0.10 },
	Tier4 = { rune = "Arcane", requiredMastery = 50, bonusCap = 0.10 },
})

local function isFinite(value: any): boolean
	if typeof(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

function MasteryFusionMath.computeMasteryLevel(xp: number): number
	if not isFinite(xp) or xp <= 0 then
		return 1
	end
	return math.clamp(math.floor(xp / 100) + 1, 1, MasteryFusionMath.MAX_MASTERY_LEVEL)
end

function MasteryFusionMath.computeBranchModifiers(branch: string, level: number)
	local safeLevel = level
	if not isFinite(safeLevel) then
		safeLevel = 1
	end
	local ratio = math.clamp(safeLevel / MasteryFusionMath.MAX_MASTERY_LEVEL, 0, 1)
	local damageMultiplier, cooldownScale, mobilityScale = 1, 1, 1
	if branch == "Offensive" then
		damageMultiplier = 1 + 0.10 * ratio
		mobilityScale = 1 - 0.04 * ratio
	elseif branch == "Tactical" then
		cooldownScale = 1 - 0.10 * ratio
		damageMultiplier = 1 - 0.04 * ratio
	elseif branch == "Kinetic" then
		mobilityScale = 1 + 0.10 * ratio
		damageMultiplier = 1 - 0.04 * ratio
	end
	return {
		damageMultiplier = damageMultiplier,
		cooldownScale = cooldownScale,
		mobilityScale = mobilityScale,
	}
end

function MasteryFusionMath.computeCircleVisualTier(masteryLevel: number)
	local rawLevel = masteryLevel
	if not isFinite(rawLevel) then
		rawLevel = 1
	end
	local safeLevel = math.clamp(math.floor(rawLevel), 1, 50)
	local tier = 1
	if safeLevel >= 50 then
		tier = 4
	elseif safeLevel >= 35 then
		tier = 3
	elseif safeLevel >= 15 then
		tier = 2
	end
	return { tier = tier, auraUnlocked = tier == 4, grimoireTier = tier }
end

function MasteryFusionMath.canUnlockFusion(recipeId: string, context: any): (boolean, number, number)
	local recipe = MasteryFusionMath.FUSION_RECIPES[recipeId]
	if typeof(recipeId) ~= "string" or not recipe or typeof(context) ~= "table" then
		return false, 0, 0
	end
	local mastery, runes, essences = context.mastery, context.intermediateRunes, context.essences
	if typeof(mastery) ~= "table" or not isFinite(runes) or not isFinite(essences) then
		return false, 0, 0
	end
	for _, parent in recipe.parents do
		if not isFinite(mastery[parent]) or mastery[parent] < MasteryFusionMath.FUSION_MASTERY_REQUIREMENT then
			return false, 0, 0
		end
	end
	local rate = 1
	if context.dominantBranch == recipe.affinityBranch then
		rate = 1 - MasteryFusionMath.AFFINITY_DISCOUNT_RATE
	end
	local finalRunes = math.ceil(recipe.runeCost * rate)
	local finalEssences = math.ceil(recipe.essenceCost * rate)
	if runes < finalRunes or essences < finalEssences then
		return false, finalRunes, finalEssences
	end
	return true, finalRunes, finalEssences
end

function MasteryFusionMath.computeKitSustainedDps(kitSpells: { any }): number
	if typeof(kitSpells) ~= "table" then
		return 0
	end
	local total = 0
	for _, spell in kitSpells do
		if typeof(spell) == "table" and isFinite(spell.Damage) and isFinite(spell.Cooldown) and spell.Cooldown > 0 then
			total += spell.Damage / spell.Cooldown
		end
	end
	if not isFinite(total) then
		return 0
	end
	return total
end

return table.freeze(MasteryFusionMath)
