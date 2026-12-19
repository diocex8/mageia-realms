--!strict
-- Suite ejecutable en Lune (`lune run tests/luau/m2_combat.spec.luau`).
-- Escrita por el Arquitecto (ADR-004) para verificar REQ-M2-01..04 con matemática Luau real.

local CombatRules = require("../../src/Shared/Logic/CombatRules")

local function assertApprox(actual: number, expected: number, tolerance: number, label: string): ()
	local diff = math.abs(actual - expected)
	assert(
		actual == actual and diff <= tolerance,
		string.format("%s: esperado %.4f (+/- %.4f), obtenido %s", label, expected, tolerance, tostring(actual))
	)
end

-- 1. canCast: permite cuando hay maná, cooldown vencido y no está aturdido
local okReady = CombatRules.canCast({
	mana = 50,
	manaCost = 20,
	now = 10,
	cooldownEnd = 9.5,
	isStunned = false,
})
assert(okReady == true, "canCast debe permitir casteo válido")

-- 2. canCast: rechaza si falta maná, está en cooldown, está aturdido o recibe NaN
assert(
	CombatRules.canCast({ mana = 10, manaCost = 20, now = 10, cooldownEnd = 0, isStunned = false }) == false,
	"canCast debe rechazar maná insuficiente"
)
assert(
	CombatRules.canCast({ mana = 50, manaCost = 20, now = 10, cooldownEnd = 12, isStunned = false }) == false,
	"canCast debe rechazar en cooldown"
)
assert(
	CombatRules.canCast({ mana = 50, manaCost = 20, now = 10, cooldownEnd = 0, isStunned = true }) == false,
	"canCast debe rechazar bajo Stun"
)
assert(
	CombatRules.canCast({ mana = 0 / 0, manaCost = 20, now = 10, cooldownEnd = 0, isStunned = false }) == false,
	"canCast debe rechazar NaN"
)

-- 3. computeManaRegen: regenera sin pasar maxMana y tolera dt inválido
assertApprox(CombatRules.computeManaRegen(80, 100, 12, 1), 92, 1e-4, "Regen normal")
assertApprox(CombatRules.computeManaRegen(95, 100, 12, 1), 100, 1e-4, "Regen clamp max")
assertApprox(CombatRules.computeManaRegen(50, 100, 12, -5), 50, 1e-4, "Regen dt negativo")
assertApprox(CombatRules.computeManaRegen(50, 100, 12, 0 / 0), 50, 1e-4, "Regen dt NaN")

-- 4. computeDiminishingReturn: 1.º=100%, 2.º=50% (<8s), 3.º=0 + inmune 4s, reinicio tras 8s
local dr1 = CombatRules.computeDiminishingReturn(0, 0, 10, 0)
assertApprox(dr1.factor, 1.0, 1e-4, "DR primer hit = 100%")
assert(dr1.nextStacks == 1, "DR primer hit -> 1 stack")

local dr2 = CombatRules.computeDiminishingReturn(dr1.nextStacks, 10, 14, dr1.immuneUntil)
assertApprox(dr2.factor, 0.5, 1e-4, "DR segundo hit en <8s = 50%")
assert(dr2.nextStacks == 2, "DR segundo hit -> 2 stacks")

local dr3 = CombatRules.computeDiminishingReturn(dr2.nextStacks, 14, 16, dr2.immuneUntil)
assertApprox(dr3.factor, 0, 1e-4, "DR tercer hit = inmune (0)")
assertApprox(dr3.immuneUntil, 20, 1e-4, "DR tercer hit otorga 4s de inmunidad (16 + 4)")

local drReset = CombatRules.computeDiminishingReturn(2, 10, 20, 0)
assertApprox(drReset.factor, 1.0, 1e-4, "DR se reinicia a 100% tras >= 8s")

-- 5. resolveParry: ventana perfecta <=0.28s refleja (daño 0); guardia sostenida mitiga 55% (0.45x)
local perfect = CombatRules.resolveParry(40, true, 0.18)
assert(perfect.deflected == true, "Parry en 0.18s debe reflejar")
assertApprox(perfect.damage, 0, 1e-4, "Parry perfecto anula daño")

local guarded = CombatRules.resolveParry(40, true, 0.65)
assert(guarded.deflected == false, "Guardia sostenida no hace parry perfecto")
assertApprox(guarded.damage, 18, 1e-4, "Guardia sostenida recibe 45% (40 * 0.45 = 18)")

local unguarded = CombatRules.resolveParry(40, false, 0)
assert(unguarded.deflected == false, "Sin guardia no refleja")
assertApprox(unguarded.damage, 40, 1e-4, "Sin guardia recibe 100%")

-- 6. resolveReaction: Firestorm, Superconduct y Shatter acotados <= 1.25x
local r1 = CombatRules.resolveReaction("Burn", "Wind")
assert(
	r1 ~= nil and r1.kind == "Firestorm" and r1.bonusMultiplier <= 1.25 and r1.bonusMultiplier > 1.0,
	"Burn+Wind -> Firestorm"
)

local r2 = CombatRules.resolveReaction("Freeze", "Lightning")
assert(
	r2 ~= nil and r2.kind == "Superconduct" and r2.bonusMultiplier <= 1.25 and r2.bonusMultiplier > 1.0,
	"Freeze+Lightning -> Superconduct"
)

local r3 = CombatRules.resolveReaction("Freeze", "Fire")
assert(
	r3 ~= nil and r3.kind == "Shatter" and r3.bonusMultiplier <= 1.25 and r3.bonusMultiplier > 1.0,
	"Freeze+Fire -> Shatter"
)

assert(CombatRules.resolveReaction("Burn", "Fire") == nil, "Mismo elemento no dispara reacción falsa")

print("[PASS] m2_combat.spec.luau: 10/10 aserciones REQ-M2-01..04 OK")
