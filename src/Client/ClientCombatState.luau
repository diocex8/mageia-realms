--!strict
-- Estado compartido cliente: CombatStateMachine, InputBuffer (0.15s), elemento equipado y guardia.
local RS_Shared = game:GetService("ReplicatedStorage").Shared
local CombatStateMachine = require(RS_Shared.Logic.CombatStateMachine)
local InputBuffer = require(RS_Shared.Logic.InputBuffer)

local ClientCombatState = {}

export type BufferHandlers = {
	onM1: (() -> ())?,
	onSpell: ((slotIndex: number) -> ())?,
	onBlock: (() -> ())?,
	onDash: (() -> ())?,
}

local machine = CombatStateMachine.new()
local buffer = InputBuffer.new()
local equippedElement = "Fire"
local blocking = false

function ClientCombatState.getMachine(): CombatStateMachine.Machine
	return machine
end

function ClientCombatState.getBuffer(): InputBuffer.Buffer
	return buffer
end

function ClientCombatState.getElement(): string
	return equippedElement
end

function ClientCombatState.setElement(elementId: string): ()
	if typeof(elementId) == "string" and #elementId > 0 then
		equippedElement = elementId
	end
end

function ClientCombatState.isBlocking(): boolean
	return blocking
end

function ClientCombatState.setBlocking(enabled: boolean): ()
	blocking = enabled
	local now = os.clock()
	if enabled then
		CombatStateMachine.transition(machine, "Blocking", { now = now, tag = "Block" })
	elseif machine.state == "Blocking" then
		CombatStateMachine.transition(machine, "Idle", { now = now })
	end
end

function ClientCombatState.canAct(actionKind: string): boolean
	return CombatStateMachine.canAct(machine, actionKind, os.clock())
end

function ClientCombatState.enterAction(
	targetState: CombatStateMachine.CombatState,
	duration: number,
	opts: { endlag: number?, isEvasive: boolean?, tag: string? }?
): boolean
	blocking = targetState == "Blocking"
	return CombatStateMachine.transition(machine, targetState, {
		now = os.clock(),
		duration = duration,
		endlag = opts and opts.endlag or 0,
		isEvasive = opts and opts.isEvasive or false,
		tag = opts and opts.tag or nil,
	})
end

function ClientCombatState.bufferAction(action: string, payload: any?): ()
	InputBuffer.push(buffer, action, payload, os.clock())
end

function ClientCombatState.stepAndConsume(handlers: BufferHandlers): ()
	local now = os.clock()
	CombatStateMachine.step(machine, now)
	local pending = InputBuffer.peek(buffer, now)
	if not pending then
		return
	end
	if pending.action == "M1" and CombatStateMachine.canAct(machine, "M1", now) then
		InputBuffer.consume(buffer, now)
		if handlers.onM1 then
			handlers.onM1()
		end
	elseif pending.action == "Spell" and CombatStateMachine.canAct(machine, "Spell", now) then
		InputBuffer.consume(buffer, now)
		if handlers.onSpell and typeof(pending.payload) == "number" then
			handlers.onSpell(pending.payload)
		end
	elseif pending.action == "Block" and CombatStateMachine.canAct(machine, "Block", now) then
		InputBuffer.consume(buffer, now)
		if handlers.onBlock then
			handlers.onBlock()
		end
	elseif pending.action == "Dash" and CombatStateMachine.canAct(machine, "Dash", now) then
		InputBuffer.consume(buffer, now)
		if handlers.onDash then
			handlers.onDash()
		end
	end
end

function ClientCombatState.reset(): ()
	machine = CombatStateMachine.new()
	InputBuffer.clear(buffer)
	blocking = false
end

return table.freeze(ClientCombatState)
