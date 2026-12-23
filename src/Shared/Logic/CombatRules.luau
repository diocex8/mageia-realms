--!strict
-- Reglas puras de combate: sin servicios, deterministas y testeables en Lune.
local CombatRules = {}

local DR_WINDOW = 8
local DR_SECOND_FACTOR = 0.5
local DR_IMMUNITY = 4
local PARRY_WINDOW = 0.28
local GUARD_MULTIPLIER = 0.45
local MAX_REACTION_BONUS = 1.25

local PERFECT_PARRY_WINDOW = 0.16
local BLOCK_MITIGATION = 0.30
local GUARD_BREAK_STUN = 1.15
local PARRY_ATTACKER_STUN = 0.45
local FRONTAL_BLOCK_DOT = 0.20

CombatRules.PERFECT_PARRY_WINDOW = PERFECT_PARRY_WINDOW
CombatRules.BLOCK_MITIGATION = BLOCK_MITIGATION
CombatRules.GUARD_BREAK_STUN = GUARD_BREAK_STUN
CombatRules.PARRY_ATTACKER_STUN = PARRY_ATTACKER_STUN
CombatRules.FRONTAL_BLOCK_DOT = FRONTAL_BLOCK_DOT

type CastContext = {
	mana: number,
	manaCost: number,
	now: number,
	cooldownEnd: number,
	isStunned: boolean,
}

export type DiminishingResult = { factor: number, nextStacks: number, immuneUntil: number }
export type ParryResult = { damage: number, deflected: boolean }
export type ReactionResult = { kind: string, bonusMultiplier: number }

export type DefenseContext = {
	damage: number,
	isBlocking: boolean,
	blockElapsed: number,
	isFrontal: boolean,
	breaksGuard: boolean,
	posture: number,
	postureDamage: number,
}

export type DefenseOutcome = "Hit" | "Blocked" | "PerfectParry" | "GuardBreak"

export type DefenseResult = {
	outcome: DefenseOutcome,
	damage: number,
	deflected: boolean,
	guardBroken: boolean,
	nextPosture: number,
	stunDuration: number,
	attackerStun: number,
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
	if context.isStunned or context.mana < 0 or context.manaCost < 0 or context.mana < context.manaCost then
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
	return isFinite(regenerated) and math.clamp(regenerated, 0, maxMana) or safeCurrent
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

local function defenseResult(
	outcome: DefenseOutcome,
	damage: number,
	posture: number,
	flags: { number | boolean }
): DefenseResult
	return {
		outcome = outcome,
		damage = damage,
		deflected = flags[1] :: boolean,
		guardBroken = flags[2] :: boolean,
		nextPosture = posture,
		stunDuration = flags[3] :: number,
		attackerStun = flags[4] :: number,
	}
end

function CombatRules.resolveDefense(ctx: DefenseContext): DefenseResult
	local dmg = (typeof(ctx) == "table" and isFinite(ctx.damage) and ctx.damage > 0) and ctx.damage or 0
	local posture = (typeof(ctx) == "table" and isFinite(ctx.posture)) and math.clamp(ctx.posture, 0, 100) or 100
	if dmg <= 0 or not ctx.isBlocking or not ctx.isFrontal then
		return defenseResult("Hit", dmg, posture, { false, false, 0, 0 })
	end
	local elapsed = isFinite(ctx.blockElapsed) and ctx.blockElapsed or 99
	if elapsed >= 0 and elapsed <= PERFECT_PARRY_WINDOW then
		return defenseResult("PerfectParry", 0, math.min(100, posture + 15), { true, false, 0, PARRY_ATTACKER_STUN })
	end
	local postDmg = isFinite(ctx.postureDamage) and math.max(0, ctx.postureDamage) or 20
	if ctx.breaksGuard or (posture - postDmg) <= 0 then
		return defenseResult("GuardBreak", dmg, 100, { false, true, GUARD_BREAK_STUN, 0 })
	end
	return defenseResult("Blocked", dmg * BLOCK_MITIGATION, math.max(0, posture - postDmg), { false, false, 0, 0 })
end

function CombatRules.resolveReaction(status: string, incomingElement: string): ReactionResult?
	if typeof(status) ~= "string" or typeof(incomingElement) ~= "string" then
		return nil
	end
	if status == "Burn" and incomingElement == "Wind" then
		return { kind = "Firestorm", bonusMultiplier = math.min(1.2, MAX_REACTION_BONUS) }
	elseif status == "Burn" and incomingElement == "Mist" then
		return { kind = "VaporBurst", bonusMultiplier = math.min(1.15, MAX_REACTION_BONUS) }
	elseif status == "Wet" and (incomingElement == "Lightning" or incomingElement == "Storm") then
		return { kind = "Superconduct", bonusMultiplier = math.min(1.18, MAX_REACTION_BONUS) }
	elseif status == "Wet" and incomingElement == "Fire" then
		return { kind = "VaporBurst", bonusMultiplier = math.min(1.2, MAX_REACTION_BONUS) }
	elseif status == "Freeze" and incomingElement == "Lightning" then
		return { kind = "Superconduct", bonusMultiplier = math.min(1.18, MAX_REACTION_BONUS) }
	elseif status == "Freeze" and (incomingElement == "Fire" or incomingElement == "Storm") then
		return { kind = "Shatter", bonusMultiplier = math.min(1.22, MAX_REACTION_BONUS) }
	end
	return nil
end

return table.freeze(CombatRules)
