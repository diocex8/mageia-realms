--!strict
-- Reglas puras deterministas de la Matriz de Interacciones Cruzadas M6.5 (ejecutables en Lune y usadas en Client).

local CombatRules = require("./CombatRules")

local InteractionMatrixRules = {}

export type ActionGateContext = {
	isAlive: boolean,
	isLobbyOpen: boolean,
	isModalOpen: boolean,
	isStunned: boolean,
	actionKind: string,
}

export type PhaseWindow = {
	Anticipation: number,
	Active: number,
	Recovery: number,
	Counterplay: string,
}

export type RailVisibility = {
	GRIMOIRE: boolean,
	ALTAR: boolean,
	SHOP: boolean,
	QUESTS: boolean,
	KEYS: boolean,
	HotbarSlotsVisible: number,
}

local RAIL_KEYS = { "GRIMOIRE", "ALTAR", "SHOP", "QUESTS", "KEYS" }

function InteractionMatrixRules.canProcessCombatAction(ctx: ActionGateContext): boolean
	if not ctx.isAlive or ctx.isLobbyOpen or ctx.isModalOpen then
		return false
	end
	if ctx.isStunned then
		return ctx.actionKind == "Evasive"
	end
	return true
end

function InteractionMatrixRules.resolveExclusiveModal(currentOpen: string?, requested: string): string?
	if currentOpen == requested then
		return nil
	end
	return requested
end

function InteractionMatrixRules.formatResourceReadout(currentValue: number, maxValue: number, isDead: boolean): string
	local safeMax = 1
	if maxValue == maxValue and maxValue > 1 then
		safeMax = math.floor(maxValue + 0.5)
	end
	if isDead or currentValue ~= currentValue or currentValue <= 0 then
		return string.format("0 / %d", safeMax)
	end
	local clamped = math.clamp(math.floor(currentValue + 0.5), 0, safeMax)
	return string.format("%d / %d", clamped, safeMax)
end

function InteractionMatrixRules.stepManaWhileAlive(
	isAlive: boolean,
	currentMana: number,
	maxMana: number,
	regenRate: number,
	dt: number
): number
	if not isAlive then
		return math.max(0, currentMana)
	end
	return CombatRules.computeManaRegen(currentMana, maxMana, regenRate, dt)
end

function InteractionMatrixRules.shouldResetSlotCooldown(
	previousSpellId: string?,
	nextSpellId: string,
	isMasteryProgressOnly: boolean
): boolean
	if isMasteryProgressOnly then
		return false
	end
	if previousSpellId == nil then
		return false
	end
	return previousSpellId ~= nextSpellId
end

function InteractionMatrixRules.canReturnToLobby(
	inCombat: boolean,
	distanceToSpawn: number,
	safeRadius: number
): boolean
	if inCombat then
		return false
	end
	if distanceToSpawn ~= distanceToSpawn or safeRadius <= 0 then
		return false
	end
	return distanceToSpawn <= safeRadius
end

function InteractionMatrixRules.isStatusActiveAt(expiryTimestamp: number?, now: number): boolean
	if typeof(expiryTimestamp) ~= "number" or expiryTimestamp ~= expiryTimestamp then
		return false
	end
	return expiryTimestamp > now
end

function InteractionMatrixRules.evaluateAttackPhase(elapsed: number, profile: PhaseWindow): (string, number)
	if elapsed ~= elapsed or elapsed < 0 then
		return "Anticipation", 0
	end
	local a = math.max(0.01, profile.Anticipation)
	local act = math.max(0.01, profile.Active)
	local rec = math.max(0.01, profile.Recovery)
	if elapsed < a then
		return "Anticipation", math.clamp(elapsed / a, 0, 1)
	elseif elapsed < (a + act) then
		return "Active", math.clamp((elapsed - a) / act, 0, 1)
	elseif elapsed < (a + act + rec) then
		return "Recovery", math.clamp((elapsed - a - act) / rec, 0, 1)
	end
	return "Idle", 1
end

function InteractionMatrixRules.canInterruptCast(phase: string, counterplay: string): boolean
	if phase == "Idle" then
		return false
	end
	if counterplay == "Interruptible" then
		return phase == "Anticipation" or phase == "Active"
	end
	return false
end

-- Fix Error #37: en Arena activa, pulsar F (Guard) o entrar en combate JAMÁS oculta botones del rail ni slots.
function InteractionMatrixRules.computeHudRailVisibility(
	isArenaActive: boolean,
	_inCombat: boolean,
	_isGuardPressed: boolean
): RailVisibility
	local vis = isArenaActive == true
	local state: any = { HotbarSlotsVisible = 0 }
	if vis then
		state.HotbarSlotsVisible = 5
	end
	for _, key in RAIL_KEYS do
		state[key] = vis
	end
	return state :: RailVisibility
end

return table.freeze(InteractionMatrixRules)
