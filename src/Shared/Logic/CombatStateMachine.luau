--!strict
-- Máquina de estados excluyentes de combate (8 estados, pura para Lune).
local CombatStateMachine = {}

export type CombatState = "Idle" | "M1ing" | "Casting" | "Dashing" | "Blocking" | "Stunned" | "Ragdolled" | "Endlag"

export type Machine = {
	state: CombatState,
	enteredAt: number,
	endsAt: number,
	pendingEndlag: number,
	lockedBy: string?,
}

export type TransitionOpts = {
	now: number,
	duration: number?,
	endlag: number?,
	isEvasive: boolean?,
	tag: string?,
}

CombatStateMachine.STATES = table.freeze({
	Idle = "Idle",
	M1ing = "M1ing",
	Casting = "Casting",
	Dashing = "Dashing",
	Blocking = "Blocking",
	Stunned = "Stunned",
	Ragdolled = "Ragdolled",
	Endlag = "Endlag",
})

local VALID_TRANSITIONS: { [string]: { [string]: boolean } } = {
	Idle = { M1ing = true, Casting = true, Dashing = true, Blocking = true, Stunned = true, Ragdolled = true },
	M1ing = {
		Endlag = true,
		M1ing = true,
		Dashing = true,
		Casting = true,
		Stunned = true,
		Ragdolled = true,
		Idle = true,
	},
	Casting = { Endlag = true, Stunned = true, Ragdolled = true, Idle = true },
	Dashing = { Endlag = true, M1ing = true, Stunned = true, Ragdolled = true, Idle = true },
	Blocking = { Idle = true, Dashing = true, Stunned = true, Ragdolled = true },
	Stunned = { Idle = true, Dashing = true },
	Ragdolled = { Idle = true, Dashing = true },
	Endlag = {
		Idle = true,
		M1ing = true,
		Casting = true,
		Dashing = true,
		Blocking = true,
		Stunned = true,
		Ragdolled = true,
	},
}
for _, allowed in VALID_TRANSITIONS do
	table.freeze(allowed)
end
CombatStateMachine.VALID_TRANSITIONS = table.freeze(VALID_TRANSITIONS)

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and math.abs(value) < 1e9
end

function CombatStateMachine.new(): Machine
	return { state = "Idle", enteredAt = 0, endsAt = 0, pendingEndlag = 0, lockedBy = nil }
end

function CombatStateMachine.canTransition(fromState: CombatState, toState: CombatState, isEvasive: boolean?): boolean
	local allowed = VALID_TRANSITIONS[fromState]
	if not allowed or not allowed[toState] then
		return false
	end
	if (fromState == "Stunned" or fromState == "Ragdolled") and toState == "Dashing" then
		return isEvasive == true
	end
	return true
end

function CombatStateMachine.step(machine: Machine, now: number): CombatState
	if not isFinite(now) then
		return machine.state
	end
	local current = machine.state
	if current == "Idle" or current == "Blocking" or machine.endsAt <= 0 or now < machine.endsAt then
		return current
	end
	if (current == "M1ing" or current == "Casting" or current == "Dashing") and machine.pendingEndlag > 0 then
		machine.state = "Endlag"
		machine.enteredAt = now
		machine.endsAt = now + machine.pendingEndlag
		machine.pendingEndlag = 0
		return machine.state
	end
	machine.state = "Idle"
	machine.enteredAt = now
	machine.endsAt = 0
	machine.pendingEndlag = 0
	machine.lockedBy = nil
	return machine.state
end

function CombatStateMachine.transition(machine: Machine, toState: CombatState, opts: TransitionOpts): boolean
	if typeof(opts) ~= "table" or not isFinite(opts.now) then
		return false
	end
	local now = opts.now
	CombatStateMachine.step(machine, now)
	if not CombatStateMachine.canTransition(machine.state, toState, opts.isEvasive) then
		return false
	end
	local rawDuration = opts.duration or 0
	local rawEndlag = opts.endlag or 0
	local safeDuration = isFinite(rawDuration) and math.max(0, rawDuration) or 0
	local safeEndlag = isFinite(rawEndlag) and math.max(0, rawEndlag) or 0
	machine.state = toState
	machine.enteredAt = now
	machine.endsAt = safeDuration > 0 and (now + safeDuration) or 0
	machine.pendingEndlag = safeEndlag
	machine.lockedBy = opts.tag
	return true
end

function CombatStateMachine.isActionLocked(machine: Machine, now: number): boolean
	local current = CombatStateMachine.step(machine, now)
	return current == "Stunned" or current == "Ragdolled" or current == "Casting" or current == "Endlag"
end

function CombatStateMachine.canAct(machine: Machine, actionKind: string, now: number): boolean
	if not isFinite(now) then
		return false
	end
	local current = CombatStateMachine.step(machine, now)
	if actionKind == "Evasive" then
		return current == "Idle"
			or current == "Stunned"
			or current == "Ragdolled"
			or current == "Blocking"
			or current == "Endlag"
	end
	if current == "Stunned" or current == "Ragdolled" then
		return false
	end
	if actionKind == "M1" then
		return current == "Idle"
			or current == "Dashing"
			or (current == "M1ing" and machine.endsAt > 0 and (machine.endsAt - now) <= 0.08)
	elseif actionKind == "Spell" then
		return current == "Idle" or current == "M1ing"
	elseif actionKind == "Dash" then
		return current == "Idle" or current == "M1ing" or current == "Blocking"
	elseif actionKind == "Block" then
		return current == "Idle" or current == "Blocking"
	end
	return false
end

return table.freeze(CombatStateMachine)
