--!strict
-- Suite Lune FSM (8 estados), InputBuffer (0.15s) y Block/Perfect Parry/Guard-Break (`m7_state_machine.spec.luau`).
local CombatStateMachine = require("../../src/Shared/Logic/CombatStateMachine")
local InputBuffer = require("../../src/Shared/Logic/InputBuffer")
local CombatRules = require("../../src/Shared/Logic/CombatRules")

-- 1. CombatStateMachine: M1 -> Endlag -> Idle automático
local fsm = CombatStateMachine.new()
assert(fsm.state == "Idle", "Estado inicial debe ser Idle")
assert(
	CombatStateMachine.transition(fsm, "M1ing", { now = 1.0, duration = 0.2, endlag = 0.1 }) == true,
	"Idle->M1ing válido"
)
assert(CombatStateMachine.step(fsm, 1.1) == "M1ing", "Sigue en M1ing antes de duration")
assert(CombatStateMachine.step(fsm, 1.25) == "Endlag", "Pasa a Endlag tras expirar M1ing")
assert(CombatStateMachine.isActionLocked(fsm, 1.25) == true, "Endlag bloquea acciones hasta terminar")
assert(CombatStateMachine.step(fsm, 1.38) == "Idle", "Pasa a Idle tras expirar Endlag")

-- 2. Stunned y Ragdolled bloquean todo salvo Evasive (isEvasive = true)
assert(CombatStateMachine.transition(fsm, "Stunned", { now = 2.0, duration = 1.0 }) == true, "Idle->Stunned válido")
assert(CombatStateMachine.canAct(fsm, "M1", 2.2) == false, "Stunned bloquea M1")
assert(CombatStateMachine.canAct(fsm, "Spell", 2.2) == false, "Stunned bloquea Spell")
assert(CombatStateMachine.canAct(fsm, "Block", 2.2) == false, "Stunned bloquea Block")
assert(CombatStateMachine.canAct(fsm, "Dash", 2.2) == false, "Stunned bloquea Dash normal")
assert(CombatStateMachine.canAct(fsm, "Evasive", 2.2) == true, "Stunned permite Evasive")
assert(
	CombatStateMachine.transition(fsm, "Dashing", { now = 2.2, duration = 0.26 }) == false,
	"Dash no-evasivo falla en Stunned"
)
assert(
	CombatStateMachine.transition(fsm, "Dashing", { now = 2.2, duration = 0.26, isEvasive = true }) == true,
	"Evasive rompe Stunned"
)

-- 3. Ragdolled también exige isEvasive = true
CombatStateMachine.step(fsm, 3.0)
assert(
	CombatStateMachine.transition(fsm, "Ragdolled", { now = 3.0, duration = 1.2 }) == true,
	"Idle->Ragdolled válido"
)
assert(
	CombatStateMachine.transition(fsm, "Dashing", { now = 3.1, duration = 0.2, isEvasive = false }) == false,
	"Dash normal falla en Ragdolled"
)
assert(
	CombatStateMachine.transition(fsm, "Dashing", { now = 3.1, duration = 0.2, isEvasive = true }) == true,
	"Evasive rompe Ragdolled"
)

-- 4. InputBuffer (0.15s): reemplaza pendiente, consume una vez, expira y rechaza NaN
local buf = InputBuffer.new()
assert(InputBuffer.push(buf, "M1", nil, 5.0) == true, "Push M1 válido")
assert(InputBuffer.push(buf, "Spell", 4, 5.05) == true, "Push Spell reemplaza pendiente")
local got = InputBuffer.consume(buf, 5.18)
assert(got ~= nil and got.action == "Spell" and got.payload == 4, "Consume devuelve la última acción dentro de 0.15s")
assert(InputBuffer.consume(buf, 5.19) == nil, "Buffer vacío tras consumir")
assert(InputBuffer.push(buf, "Block", nil, 6.0) == true, "Push Block válido")
assert(InputBuffer.peek(buf, 6.20) == nil, "Entrada expira tras > 0.15s")
assert(InputBuffer.push(buf, "M1", nil, 0 / 0) == false, "Push rechaza NaN")

-- 5. CombatRules.resolveDefense: PerfectParry, Block frontal, Back hit, GuardBreak por skill o postura
local parry = CombatRules.resolveDefense({
	damage = 40,
	isBlocking = true,
	blockElapsed = 0.10,
	isFrontal = true,
	breaksGuard = false,
	posture = 80,
	postureDamage = 20,
})
assert(
	parry.outcome == "PerfectParry" and parry.damage == 0 and parry.deflected == true and parry.attackerStun > 0,
	"Perfect Parry <= 0.16s"
)

local blocked = CombatRules.resolveDefense({
	damage = 40,
	isBlocking = true,
	blockElapsed = 0.45,
	isFrontal = true,
	breaksGuard = false,
	posture = 80,
	postureDamage = 25,
})
assert(
	blocked.outcome == "Blocked" and math.abs(blocked.damage - 12) < 1e-4 and blocked.nextPosture == 55,
	"Block frontal reduce 70% daño y gasta postura"
)

local backHit = CombatRules.resolveDefense({
	damage = 40,
	isBlocking = true,
	blockElapsed = 0.05,
	isFrontal = false,
	breaksGuard = false,
	posture = 80,
	postureDamage = 20,
})
assert(backHit.outcome == "Hit" and backHit.damage == 40, "Golpe por la espalda ignora Block/Parry")

local gBreakSkill = CombatRules.resolveDefense({
	damage = 30,
	isBlocking = true,
	blockElapsed = 0.50,
	isFrontal = true,
	breaksGuard = true,
	posture = 100,
	postureDamage = 100,
})
assert(
	gBreakSkill.outcome == "GuardBreak" and gBreakSkill.guardBroken == true and gBreakSkill.stunDuration >= 1.1,
	"Skill GuardBreak rompe guardia"
)

local gBreakPosture = CombatRules.resolveDefense({
	damage = 25,
	isBlocking = true,
	blockElapsed = 0.50,
	isFrontal = true,
	breaksGuard = false,
	posture = 15,
	postureDamage = 25,
})
assert(
	gBreakPosture.outcome == "GuardBreak" and gBreakPosture.guardBroken == true,
	"Postura agotada dispara GuardBreak"
)

print("[PASS] m7_state_machine.spec.luau: FSM 8 estados + InputBuffer 0.15s + Block/Parry/GuardBreak OK")
