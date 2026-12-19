--!strict
-- Reglas puras de combate: sin servicios, deterministas y testeables en Lune.
local CombatRules = {}

local DR_WINDOW = 8
local DR_SECOND_FACTOR = 0.5
local DR_IMMUNITY = 4
local PARRY_WINDOW = 0.28
local GUARD_MULTIPLIER = 0.45
local MAX_REACTION_BONUS = 1.25

type CastContext = {
	mana: number,
	manaCost: number,
	now: number,
	cooldownEnd: number,
	isStunned: boolean,
}

export type DiminishingResult = {
	factor: number,
	nextStacks: number,
	immuneUntil: number,
}

export type ParryResult = {
	damage: number,
	deflected: boolean,
}

export type ReactionResult = {
	kind: string,
	bonusMultiplier: number,
}

local function isFinite(value: number): boolean
	return value == value and math.abs(value) < 1e6
end

function CombatRules.canCast(context: CastContext): boolean
	if typeof(context) ~= "table" or typeof(context.isStunned) ~= "boolean" then
		return false
	end
	if not isFinite(context.mana) or not isFinite(context.manaCost) then
		return false
	end
	if not isFinite(context.now) or not isFinite(context.cooldownEnd) then
		return false
	end
	if context.isStunned or context.mana < 0 or context.manaCost < 0 then
		return false
	end
	if context.mana < context.manaCost then
		return false
	end
	return context.now >= context.cooldownEnd
end

function CombatRules.computeManaRegen(current: number, maxMana: number, rate: number, dt: number): number
	if not isFinite(current) or not isFinite(maxMana) or maxMana <= 0 then
		return 0
	end
	local safeCurrent = math.clamp(current, 0, maxMana)
	if not isFinite(rate) or not isFinite(dt) or dt <= 0 or rate < 0 then
		return safeCurrent
	end
	local regenerated = safeCurrent + rate * dt
	if not isFinite(regenerated) then
		return safeCurrent
	end
	return math.clamp(regenerated, 0, maxMana)
end

function CombatRules.computeDiminishingReturn(
	stacks: number,
	lastHitTime: number,
	now: number,
	immuneUntil: number
): DiminishingResult
	if not isFinite(stacks) or not isFinite(lastHitTime) or not isFinite(now) or not isFinite(immuneUntil) then
		return { factor = 1, nextStacks = 0, immuneUntil = 0 }
	end
	if immuneUntil > 0 and now < immuneUntil then
		return { factor = 0, nextStacks = stacks, immuneUntil = immuneUntil }
	end
	if stacks <= 0 or now - lastHitTime >= DR_WINDOW then
		return { factor = 1, nextStacks = 1, immuneUntil = 0 }
	end
	if stacks == 1 then
		return { factor = DR_SECOND_FACTOR, nextStacks = 2, immuneUntil = 0 }
	end
	return { factor = 0, nextStacks = stacks + 1, immuneUntil = now + DR_IMMUNITY }
end

function CombatRules.resolveParry(damage: number, isGuarding: boolean, guardElapsed: number): ParryResult
	if not isFinite(damage) or damage <= 0 then
		return { damage = 0, deflected = false }
	end
	if not isGuarding then
		return { damage = damage, deflected = false }
	end
	if not isFinite(guardElapsed) then
		return { damage = damage * GUARD_MULTIPLIER, deflected = false }
	end
	if guardElapsed >= 0 and guardElapsed <= PARRY_WINDOW then
		return { damage = 0, deflected = true }
	end
	return { damage = damage * GUARD_MULTIPLIER, deflected = false }
end

function CombatRules.resolveReaction(status: string, incomingElement: string): ReactionResult?
	if typeof(status) ~= "string" or typeof(incomingElement) ~= "string" then
		return nil
	end
	if status == "Burn" and incomingElement == "Wind" then
		return { kind = "Firestorm", bonusMultiplier = math.min(1.2, MAX_REACTION_BONUS) }
	end
	if status == "Burn" and incomingElement == "Mist" then
		return { kind = "VaporBurst", bonusMultiplier = math.min(1.15, MAX_REACTION_BONUS) }
	end
	if status == "Wet" and (incomingElement == "Lightning" or incomingElement == "Storm") then
		return { kind = "Superconduct", bonusMultiplier = math.min(1.18, MAX_REACTION_BONUS) }
	end
	if status == "Wet" and incomingElement == "Fire" then
		return { kind = "VaporBurst", bonusMultiplier = math.min(1.2, MAX_REACTION_BONUS) }
	end
	if status == "Freeze" and incomingElement == "Lightning" then
		return { kind = "Superconduct", bonusMultiplier = math.min(1.18, MAX_REACTION_BONUS) }
	end
	if status == "Freeze" and (incomingElement == "Fire" or incomingElement == "Storm") then
		return { kind = "Shatter", bonusMultiplier = math.min(1.22, MAX_REACTION_BONUS) }
	end
	return nil
end

return table.freeze(CombatRules)
