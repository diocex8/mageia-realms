--!strict
-- Suite ejecutable en Lune (`lune run tests/luau/m6_catalog_mastery.spec.luau`).
-- Escrita por el Arquitecto (ADR-004) para verificar REQ-M6-01..04
-- (ElementCatalogV1, balance ±10% vs Fire, Reacciones V1, Mastery 3 ramas y Fusiones Bifurcadas).

local ElementCatalogV1 = require("../../src/Shared/ElementCatalogV1")
local MasteryFusionMath = require("../../src/Shared/Logic/MasteryFusionMath")
local CombatRules = require("../../src/Shared/Logic/CombatRules")
local CombatBalanceMath = require("../../src/Shared/Logic/CombatBalanceMath")

local FIRE_BASELINE_DPS = 26.615 -- Suma Damage/Cooldown de Fire_1..5 en SpellDefinitions.luau

local function assertApprox(actual: number, expected: number, tolerance: number, label: string): ()
	local diff = math.abs(actual - expected)
	assert(
		actual == actual and diff <= tolerance,
		string.format("%s: esperado %.4f (+/- %.4f), obtenido %s", label, expected, tolerance, tostring(actual))
	)
end

-- 1. ElementCatalogV1 contiene exactamente los 25 nuevos hechizos V1 (5 kits × 5 slots válidos)
local newElements = { "Water", "Wind", "Ice", "Mist", "Storm" }
local totalNew = 0
for _, elem in newElements do
	for slot = 1, 5 do
		local id = string.format("%s_%d", elem, slot)
		local spell = ElementCatalogV1[id]
		assert(spell ~= nil, "Falta hechizo obligatorio en ElementCatalogV1: " .. id)
		assert(spell.Element == elem and spell.Slot == slot, "Metadata inválida en " .. id)
		assert(spell.ManaCost > 0 and spell.Cooldown > 0 and spell.Damage >= 0, "Stats inválidos en " .. id)
		totalNew += 1
	end
end
assert(totalNew == 25, "ElementCatalogV1 debe exponer 25 hechizos nuevos (total 35 con Fire+Lightning)")

-- 2. Balance ±10% real: cada uno de los 5 nuevos kits (Base + Fusión) respeta envolvente ±10% frente a Fire
for _, elem in newElements do
	local kitSpells = {}
	for slot = 1, 5 do
		table.insert(kitSpells, ElementCatalogV1[string.format("%s_%d", elem, slot)])
	end
	local kitDps = MasteryFusionMath.computeKitSustainedDps(kitSpells)
	assert(kitDps > 0, "DPS sostenido inválido para kit " .. elem)
	assert(
		CombatBalanceMath.isWithinBalanceEnvelope(kitDps, FIRE_BASELINE_DPS, 0.10),
		string.format("Kit %s (DPS %.2f) rompe el techo ±10%% frente a Fire (%.2f)", elem, kitDps, FIRE_BASELINE_DPS)
	)
end

-- 3. Reacciones Elementales V1: Firestorm, Superconduct (Wet/Freeze), Shatter (Fire/Storm), VaporBurst (Wet+Fire)
local rFirestorm = CombatRules.resolveReaction("Burn", "Wind")
assert(
	rFirestorm ~= nil and rFirestorm.kind == "Firestorm" and rFirestorm.bonusMultiplier <= 1.25,
	"Burn+Wind -> Firestorm"
)

local rSuperWet = CombatRules.resolveReaction("Wet", "Lightning")
assert(
	rSuperWet ~= nil and rSuperWet.kind == "Superconduct" and rSuperWet.bonusMultiplier <= 1.25,
	"Wet+Lightning -> Superconduct"
)

local rVapor = CombatRules.resolveReaction("Wet", "Fire")
assert(rVapor ~= nil and rVapor.kind == "VaporBurst" and rVapor.bonusMultiplier <= 1.25, "Wet+Fire -> VaporBurst")

local rShatterStorm = CombatRules.resolveReaction("Freeze", "Storm")
assert(
	rShatterStorm ~= nil and rShatterStorm.kind == "Shatter" and rShatterStorm.bonusMultiplier <= 1.25,
	"Freeze+Storm -> Shatter"
)

-- 4. MasteryFusionMath.computeMasteryLevel: acotado a 1..50 y anti-NaN/negativos
assert(MasteryFusionMath.MAX_MASTERY_LEVEL == 50, "MAX_MASTERY_LEVEL debe ser 50")
assert(MasteryFusionMath.computeMasteryLevel(0) == 1, "0 XP debe ser Lv. 1")
assert(MasteryFusionMath.computeMasteryLevel(-100) == 1, "XP negativo debe sanearse a Lv. 1")
assert(MasteryFusionMath.computeMasteryLevel(0 / 0) == 1, "XP NaN debe sanearse a Lv. 1")
assert(MasteryFusionMath.computeMasteryLevel(1e9) == 50, "XP gigante debe acotarse a Lv. 50")

-- 5. MasteryFusionMath.computeBranchModifiers: 3 ramas con trade-off real <= ±10%
local offMod = MasteryFusionMath.computeBranchModifiers("Offensive", 50)
local tacMod = MasteryFusionMath.computeBranchModifiers("Tactical", 50)
local kinMod = MasteryFusionMath.computeBranchModifiers("Kinetic", 50)
assert(offMod.damageMultiplier > 1.0 and offMod.damageMultiplier <= 1.10, "Offensive sube daño <= +10%")
assert(tacMod.cooldownScale < 1.0 and tacMod.cooldownScale >= 0.90, "Tactical reduce cooldown <= -10%")
assert(kinMod.mobilityScale > 1.0 and kinMod.mobilityScale <= 1.10, "Kinetic sube movilidad <= +10%")

-- 6. Trade-off honesto: ninguna rama puede superar +10% en poder neto
assert(
	math.abs(offMod.damageMultiplier - 1.0) <= 0.10 + 1e-6
		and math.abs(tacMod.cooldownScale - 1.0) <= 0.10 + 1e-6
		and math.abs(kinMod.mobilityScale - 1.0) <= 0.10 + 1e-6,
	"Todas las ramas deben respetar la envolvente ±10%"
)

-- 7. Evolución visual del Círculo Mágico + Aura de Maestría (IDEA-126)
local tier1 = MasteryFusionMath.computeCircleVisualTier(1)
local tier25 = MasteryFusionMath.computeCircleVisualTier(25)
local tier50 = MasteryFusionMath.computeCircleVisualTier(50)
assert(tier1.tier == 1 and tier1.auraUnlocked == false, "Lv. 1 debe iniciar en Tier 1 sin aura")
assert(tier25.tier >= 2, "Lv. 25 debe evolucionar el círculo")
assert(tier50.tier == 4 and tier50.auraUnlocked == true, "Lv. 50 debe alcanzar Tier 4 y desbloquear Aura")

-- 8. Techo duro de fusiones = 3 Tiers (0 explosión combinatoria) y 3 recetas bifurcadas V1
assert(MasteryFusionMath.HARD_TIER_CEILING == 3, "HARD_TIER_CEILING debe ser 3")
assert(MasteryFusionMath.FUSION_MASTERY_REQUIREMENT == 25, "FUSION_MASTERY_REQUIREMENT debe ser 25")
assert(
	MasteryFusionMath.FUSION_RECIPES.Ice ~= nil
		and MasteryFusionMath.FUSION_RECIPES.Mist ~= nil
		and MasteryFusionMath.FUSION_RECIPES.Storm ~= nil,
	"FUSION_RECIPES debe declarar Ice, Mist y Storm"
)

-- 9. canUnlockFusion: rechaza si falta Mastery Lv. 25 en cualquiera de los 2 padres
local okLowMastery, _, _ = MasteryFusionMath.canUnlockFusion("Ice", {
	mastery = { Water = 25, Wind = 12 },
	intermediateRunes = 20,
	essences = 5000,
	dominantBranch = "Tactical",
})
assert(okLowMastery == false, "Sin Lv. 25 en ambos padres no se puede fusionar Ice")

-- 10. canUnlockFusion: aplica descuento de afinidad (-25%) cuando coincide la rama dominante
local okBase, baseRunes, baseEssences = MasteryFusionMath.canUnlockFusion("Ice", {
	mastery = { Water = 25, Wind = 25 },
	intermediateRunes = 20,
	essences = 5000,
	dominantBranch = "Offensive",
})
local okAff, affRunes, affEssences = MasteryFusionMath.canUnlockFusion("Ice", {
	mastery = { Water = 25, Wind = 25 },
	intermediateRunes = 20,
	essences = 5000,
	dominantBranch = "Tactical",
})
assert(okBase == true and okAff == true, "Ambas ramas deben permitir desbloquear Ice sin bloquear camino alterno")
assert(affEssences < baseEssences and affRunes <= baseRunes, "Afinidad Tactical debe descontar coste de Ice")
assertApprox(
	affEssences / baseEssences,
	1.0 - MasteryFusionMath.AFFINITY_DISCOUNT_RATE,
	0.05,
	"Descuento de afinidad ~25%"
)

-- 11. Bifurcación real Water + Wind -> Mist (Path B, afinidad Kinetic) y Water + Lightning -> Storm (Offensive)
local okMist, _, _ = MasteryFusionMath.canUnlockFusion("Mist", {
	mastery = { Water = 30, Wind = 28 },
	intermediateRunes = 20,
	essences = 5000,
	dominantBranch = "Kinetic",
})
local okStorm, _, _ = MasteryFusionMath.canUnlockFusion("Storm", {
	mastery = { Water = 25, Lightning = 25 },
	intermediateRunes = 20,
	essences = 5000,
	dominantBranch = "Offensive",
})
assert(okMist == true and okStorm == true, "Mist y Storm deben poder desbloquearse con padres Lv. 25+")

-- 12. Protección anti-exploit en canUnlockFusion (saldo insuficiente, receta inexistente y NaN)
local okNoFunds, _, _ = MasteryFusionMath.canUnlockFusion("Storm", {
	mastery = { Water = 50, Lightning = 50 },
	intermediateRunes = 0,
	essences = 0,
	dominantBranch = "Offensive",
})
local okInvalid, _, _ = MasteryFusionMath.canUnlockFusion("UnknownElement", {
	mastery = { Water = 50, Wind = 50 },
	intermediateRunes = 99,
	essences = 99999,
	dominantBranch = "Tactical",
})
assert(okNoFunds == false and okInvalid == false, "Sin fondos o receta inválida debe rechazarse siempre")

print("[PASS] m6_catalog_mastery.spec.luau: 12/12 aserciones REQ-M6-01..04 OK")
