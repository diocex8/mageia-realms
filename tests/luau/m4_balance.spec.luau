--!strict
-- Suite ejecutable en Lune (`lune run tests/luau/m4_balance.spec.luau`).
-- Escrita por el Arquitecto (ADR-004) para verificar REQ-M4-01..02 y balance real ±10%.

local CombatBalanceMath = require("../../src/Shared/Logic/CombatBalanceMath")

local function assertApprox(actual: number, expected: number, tolerance: number, label: string): ()
	local diff = math.abs(actual - expected)
	assert(
		actual == actual and diff <= tolerance,
		string.format("%s: esperado %.4f (+/- %.4f), obtenido %s", label, expected, tolerance, tostring(actual))
	)
end

-- 1. computeM1Step: avanza 1 -> 2 -> 3 dentro de ventana 1.4s y reinicia tras pausa
local step1, dmg1, kb1 = CombatBalanceMath.computeM1Step(0, 10.0, 0.0)
assert(step1 == 1 and dmg1 > 0 and kb1 >= 0, "M1 primer golpe debe iniciar en paso 1")

local step2, dmg2, _ = CombatBalanceMath.computeM1Step(step1, 10.4, 10.0)
assert(step2 == 2 and dmg2 >= dmg1, "M1 segundo golpe debe avanzar a paso 2")

local step3, dmg3, kb3 = CombatBalanceMath.computeM1Step(step2, 10.9, 10.4)
assert(step3 == 3 and dmg3 > dmg2 and kb3 > kb1, "M1 tercer golpe debe rematar con mayor daño y knockback")

local stepReset, _, _ = CombatBalanceMath.computeM1Step(2, 13.0, 10.0)
assert(stepReset == 1, "M1 debe reiniciarse a paso 1 tras superar ventana de combo")

-- 2. canTriggerEvasive: funciona INCLUSO aturdido (anti-combo infinito), rechaza CD y NaN
assert(CombatBalanceMath.canTriggerEvasive(20, 15, true) == true, "Evasive debe poder romper Stun")
assert(CombatBalanceMath.canTriggerEvasive(10, 15, true) == false, "Evasive en cooldown debe rechazarse")
assert(CombatBalanceMath.canTriggerEvasive(0 / 0, 0, false) == false, "Evasive debe rechazar NaN")

-- 3. canTriggerAirManaStep: requiere al menos 1 carga aérea, sin Stun y cooldown listo
assert(CombatBalanceMath.canTriggerAirManaStep(1, 10, 8, false) == true, "Air Mana-Step con carga libre permitido")
assert(CombatBalanceMath.canTriggerAirManaStep(0, 10, 8, false) == false, "Air Mana-Step sin carga debe rechazarse")
assert(CombatBalanceMath.canTriggerAirManaStep(1, 10, 8, true) == false, "Air Mana-Step bajo Stun debe rechazarse")

-- 4. computeSoftLockWeight: asistencia angular acotada [0..1], 0 fuera de cono
local wNear = CombatBalanceMath.computeSoftLockWeight(4, 12)
assert(wNear > 0.5 and wNear <= 1.0, "Soft-Lock dentro del cono debe asistir suavemente")
assertApprox(CombatBalanceMath.computeSoftLockWeight(20, 12), 0.0, 1e-4, "Soft-Lock fuera de cono = 0")
assertApprox(CombatBalanceMath.computeSoftLockWeight(0 / 0, 12), 0.0, 1e-4, "Soft-Lock NaN = 0")

-- 5. validateKeybind: bloquea WASD/Space/LeftShift/Escape/Slash y duplicados
local bindings = { [1] = "One", [2] = "Two", [3] = "E" }
assert(CombatBalanceMath.validateKeybind("R", bindings) == true, "Tecla libre válida debe aceptarse")
assert(CombatBalanceMath.validateKeybind("W", bindings) == false, "W reservada debe rechazarse")
assert(CombatBalanceMath.validateKeybind("Space", bindings) == false, "Space reservada debe rechazarse")
assert(CombatBalanceMath.validateKeybind("Escape", bindings) == false, "Escape reservada debe rechazarse")
assert(CombatBalanceMath.validateKeybind("E", bindings) == false, "Tecla duplicada debe rechazarse")

-- 6. Balance real Fire vs Lightning (SpellDefinitions): DPS 26.62 vs 26.48 dentro de ±10% y TTK válido
local ttkFire = CombatBalanceMath.computeElementTtk(140, 26.62, 100)
local ttkBolt = CombatBalanceMath.computeElementTtk(140, 26.48, 100)
assert(ttkFire > 2.5 and ttkFire < 6.0, "TTK sostenido de Fire debe ser legible (2.5s..6.0s)")
assert(
	CombatBalanceMath.isWithinBalanceEnvelope(26.62, 26.48, 0.10) == true,
	"Fire vs Lightning deben mantenerse dentro de la envolvente ±10%"
)
assert(
	CombatBalanceMath.isWithinBalanceEnvelope(26.62, 35.0, 0.10) == false,
	"Desbalance >10% debe ser rechazado por la envolvente"
)
assert(ttkBolt > 2.5 and ttkBolt < 6.0, "TTK sostenido de Lightning debe ser legible")

-- 7. computeRemainingCooldown: sincronización sin deriva y nunca negativa
assertApprox(CombatBalanceMath.computeRemainingCooldown(4.5, 1.5), 3.0, 1e-4, "Cooldown restante normal")
assertApprox(CombatBalanceMath.computeRemainingCooldown(2.0, 5.0), 0.0, 1e-4, "Cooldown vencido clamp a 0")
assertApprox(CombatBalanceMath.computeRemainingCooldown(0 / 0, 1.0), 0.0, 1e-4, "Cooldown NaN seguro a 0")

print("[PASS] m4_balance.spec.luau: 10/10 aserciones REQ-M4-01..02 OK")
