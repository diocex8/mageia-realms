--!strict
-- Suite ejecutable en Lune (`lune run tests/luau/m5_economy.spec.luau`).
-- Escrita por el Arquitecto (ADR-004) para verificar REQ-M5-01..02 (ProfileSchema + EconomyForgeMath).

local ProfileSchema = require("../../src/Shared/Logic/ProfileSchema")
local EconomyForgeMath = require("../../src/Shared/Logic/EconomyForgeMath")

local function assertApprox(actual: number, expected: number, tolerance: number, label: string): ()
	local diff = math.abs(actual - expected)
	assert(
		actual == actual and diff <= tolerance,
		string.format("%s: esperado %.4f (+/- %.4f), obtenido %s", label, expected, tolerance, tostring(actual))
	)
end

-- 1. ProfileSchema.createDefault: pack inicial GDD §3.1 + 4 Tiered Runes + Presets + Pity
local defaultProfile = ProfileSchema.createDefault()
assert(defaultProfile.SchemaVersion == ProfileSchema.SCHEMA_VERSION, "SchemaVersion debe coincidir")
assert(defaultProfile.Essences == 100, "Pack inicial debe otorgar 100 Essences")
assert(
	defaultProfile.Runes.Basic == 100 and defaultProfile.Runes.Arcane == 0,
	"Pack inicial debe incluir 100 Basic Runes"
)
assert(defaultProfile.PityCounter == 0, "PityCounter inicial debe ser 0")

-- 2. ProfileSchema.migrate: normaliza datos nil/corruptos sin crashear ni permitir negativos/NaN
local migratedNil = ProfileSchema.migrate(nil)
assert(migratedNil.Essences == 100 and migratedNil.Runes.Basic == 100, "migrate(nil) debe devolver defaults válidos")
local migratedCorrupt = ProfileSchema.migrate({ Essences = -50, PityCounter = 0 / 0, Runes = { Basic = -10 } })
assert(migratedCorrupt.Essences >= 0 and migratedCorrupt.PityCounter == 0, "migrate debe sanear negativos y NaN")
assert(migratedCorrupt.Runes.Basic >= 0, "migrate debe sanear runas negativas")

-- 3. ProfileSchema.validateCurrencyDelta: protege contra saldo negativo, NaN e infinito
local okAdd, balAdd = ProfileSchema.validateCurrencyDelta(100, 50)
assert(okAdd == true and balAdd == 150, "Delta positivo válido debe sumarse")
local okOver, balOver = ProfileSchema.validateCurrencyDelta(40, -50)
assert(okOver == false and balOver == 40, "Delta que deja saldo negativo debe rechazarse")
local okNan, _ = ProfileSchema.validateCurrencyDelta(100, 0 / 0)
assert(okNan == false, "Delta NaN debe rechazarse")

-- 4. EconomyForgeMath.RELIC_ROLL_ODDS: suma exacta 1.0 (transparencia Roblox Paid Random Items)
local odds = EconomyForgeMath.RELIC_ROLL_ODDS
local sumOdds = odds.Common + odds.Rare + odds.Epic + odds.Mythic
assertApprox(sumOdds, 1.0, 1e-4, "Suma de probabilidades RELIC_ROLL_ODDS debe ser 1.0")

-- 5. EconomyForgeMath.canAfford: anti-NaN y costes negativos
assert(EconomyForgeMath.canAfford(100, 100) == true, "Saldo exacto debe permitirse")
assert(EconomyForgeMath.canAfford(99, 100) == false, "Saldo insuficiente debe rechazarse")
assert(EconomyForgeMath.canAfford(100, -5) == false, "Coste negativo debe rechazarse")
assert(EconomyForgeMath.canAfford(0 / 0, 10) == false, "Saldo NaN debe rechazarse")

-- 6. EconomyForgeMath.computeForgeUpgrade: forja determinista 5 -> 1
local okForge, rem, crafted = EconomyForgeMath.computeForgeUpgrade(12, 2)
assert(okForge == true and rem == 2 and crafted == 2, "12 runas forjando 2 deben dejar 2 restantes y 2 creadas")
local okBadForge, _, _ = EconomyForgeMath.computeForgeUpgrade(4, 1)
assert(okBadForge == false, "Menos de 5 runas no pueden forjar 1")
local okZeroForge, _, _ = EconomyForgeMath.computeForgeUpgrade(10, 0)
assert(okZeroForge == false, "Cantidad <= 0 debe rechazarse")

-- 7. EconomyForgeMath.rollRelicTrait: tirada normal incrementa pity y respeta techo <= ±10%
local normalRoll = EconomyForgeMath.rollRelicTrait(0.10, 2)
assert(normalRoll.Rarity == "Common", "Roll 0.10 debe ser Common")
assert(normalRoll.NextPity == 3, "Roll no-Mythic debe incrementar PityCounter a 3")
assert(
	math.abs(normalRoll.PowerDelta) <= EconomyForgeMath.MAX_TRAIT_POWER_DELTA + 1e-6,
	"PowerDelta jamás puede exceder ±10%"
)

-- 8. EconomyForgeMath.rollRelicTrait: Pity Counter garantiza Mythic y reinicia a 0
local pityRoll = EconomyForgeMath.rollRelicTrait(0.05, EconomyForgeMath.PITY_GUARANTEE_THRESHOLD - 1)
assert(pityRoll.Rarity == "Mythic", "Al llegar al umbral Pity debe garantizar Mythic")
assert(pityRoll.NextPity == 0, "Tras Mythic garantizado PityCounter debe reiniciarse a 0")
assert(
	math.abs(pityRoll.PowerDelta) <= EconomyForgeMath.MAX_TRAIT_POWER_DELTA + 1e-6,
	"Incluso Mythic debe respetar techo ±10%"
)

-- 9. EconomyForgeMath.computeQuestProgress: Fail-Forward monotónico (nunca retrocede)
local prog1, done1 = EconomyForgeMath.computeQuestProgress(30, 25, 100)
assert(prog1 == 55 and done1 == false, "Progreso parcial Fail-Forward debe avanzar a 55")
local prog2, done2 = EconomyForgeMath.computeQuestProgress(55, -20, 100)
assert(prog2 == 55 and done2 == false, "Delta negativo jamás puede reducir progreso Fail-Forward")
local prog3, done3 = EconomyForgeMath.computeQuestProgress(80, 50, 100)
assert(prog3 == 100 and done3 == true, "Progreso debe acotarse al target y marcar completado")

-- 10. Login Streaks acotados y escala anti-AFK / anti-farm
local day1 = EconomyForgeMath.computeLoginStreakReward(1)
local day7 = EconomyForgeMath.computeLoginStreakReward(7)
local day99 = EconomyForgeMath.computeLoginStreakReward(99)
assert(day1.Essences > 0 and day7.Essences >= day1.Essences, "Streak diario debe escalar del día 1 al 7")
assert(
	day99.Essences == day7.Essences and day99.BasicRunes == day7.BasicRunes,
	"Streak debe acotarse al máximo semanal"
)
assertApprox(EconomyForgeMath.computeAfkRewardScale(0, 20), 1.0, 1e-4, "Sin spam debe dar escala 1.0")
assertApprox(
	EconomyForgeMath.computeAfkRewardScale(25, 20),
	0.0,
	1e-4,
	"Superar límite/min debe cortar recompensa a 0"
)

print("[PASS] m5_economy.spec.luau: 10/10 aserciones REQ-M5-01..02 OK")
