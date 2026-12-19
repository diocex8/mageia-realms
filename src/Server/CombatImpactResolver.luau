--!strict
-- Resolución autoritativa de impacto: multiplicadores, reacciones, parry, dummies y progresión.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local CombatProgressionBridge = require(script.Parent.CombatProgressionBridge)
local StatusEffectService = require(script.Parent.StatusEffectService)
local TrainingDummyService = require(script.Parent.TrainingDummyService)

local CombatImpactResolver = {}

export type GuardWindow = {
	GuardStart: number,
	GuardUntil: number,
}
export type ImpactOutcome = {
	damage: number,
	damageType: string,
	reaction: string?,
}

local function getStunDuration(def: any): number
	local effect = def and def.StatusEffect
	if effect and (effect.Kind == "Stun" or effect.Kind == "Freeze") then
		return effect.Duration or 0
	end
	return 0
end

local function resolveStatusDamage(target: Player, element: string, baseDamage: number): (number, string?)
	for kind in StatusEffectService.getActiveStatuses(target) do
		local reaction = CombatRules.resolveReaction(kind, element)
		if reaction then
			return baseDamage * reaction.bonusMultiplier, string.upper(reaction.kind) .. "!"
		end
	end
	return baseDamage, nil
end

local function resolveIncomingHit(
	attacker: Player?,
	target: Player,
	def: any,
	guard: GuardWindow
): (CombatRules.ParryResult, string?)
	local damage = def.Damage
	if attacker then
		damage *= CombatProgressionBridge.computeCombatMultipliers(attacker, def.Element).damageScale
	end
	local finalDmg, reactionLabel = resolveStatusDamage(target, def.Element, damage)
	local now = os.clock()
	local guarding, elapsed = now <= guard.GuardUntil, 1
	if guarding then
		elapsed = now - guard.GuardStart
	end
	return CombatRules.resolveParry(finalDmg, guarding, elapsed), reactionLabel
end

function CombatImpactResolver.applyImpact(
	target: Player,
	def: any,
	aim: Vector3,
	guard: GuardWindow,
	attacker: Player?
): ImpactOutcome
	local hit, reactionLabel = resolveIncomingHit(attacker, target, def, guard)
	if hit.deflected then
		return { damage = 0, damageType = "Normal", reaction = nil }
	end
	local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid:TakeDamage(math.clamp(hit.damage, 0, 250))
	end
	if def.StatusEffect then
		local ef = def.StatusEffect
		StatusEffectService.applyStatus(target, ef.Kind, ef.Duration, { power = ef.Power, direction = aim })
	end
	if def.KnockbackForce and def.KnockbackForce > 0 then
		StatusEffectService.applyStatus(target, "Knockback", 0.25, { power = def.KnockbackForce, direction = aim })
	end
	if attacker then
		CombatProgressionBridge.onDamageDealt(attacker, def.Element, hit.damage, reactionLabel)
	end
	return { damage = hit.damage, damageType = reactionLabel and "Reaction" or "Normal", reaction = reactionLabel }
end

function CombatImpactResolver.applyDummyImpact(attacker: Player, dummyId: string, def: any): ImpactOutcome
	local mults = CombatProgressionBridge.computeCombatMultipliers(attacker, def.Element)
	local reactionLabel, reactionMult = CombatProgressionBridge.resolveDummyReaction(dummyId, def.Element)
	local scaled = math.clamp(def.Damage * mults.damageScale * reactionMult, 0, 500)
	TrainingDummyService.recordHit(dummyId, scaled, getStunDuration(def))
	CombatProgressionBridge.onDamageDealt(attacker, def.Element, scaled, reactionLabel)
	local dmgType = "Normal"
	if reactionLabel then
		dmgType = "Reaction"
	elseif scaled >= 40 then
		dmgType = "Crit"
	end
	return { damage = scaled, damageType = dmgType, reaction = reactionLabel }
end

return table.freeze(CombatImpactResolver)
