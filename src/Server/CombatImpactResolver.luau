--!strict
-- Resolución autoritativa de impacto: reacciones elementales, parry/guardia, daño, estados y knockback.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local StatusEffectService = require(script.Parent.StatusEffectService)

local CombatImpactResolver = {}

export type GuardWindow = {
	GuardStart: number,
	GuardUntil: number,
}

local function resolveIncomingHit(target: Player, def: any, guard: GuardWindow): CombatRules.ParryResult
	local damage = def.Damage
	for kind in StatusEffectService.getActiveStatuses(target) do
		local reaction = CombatRules.resolveReaction(kind, def.Element)
		if reaction then
			damage *= reaction.bonusMultiplier
			break
		end
	end
	local now = os.clock()
	local guarding, elapsed = now <= guard.GuardUntil, 1
	if guarding then
		elapsed = now - guard.GuardStart
	end
	return CombatRules.resolveParry(damage, guarding, elapsed)
end

function CombatImpactResolver.applyImpact(target: Player, def: any, aim: Vector3, guard: GuardWindow): ()
	local hit = resolveIncomingHit(target, def, guard)
	if hit.deflected then
		return
	end
	local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid:TakeDamage(math.clamp(hit.damage, 0, 250))
	end
	if def.StatusEffect then
		local ef = def.StatusEffect
		local ctx = { power = ef.Power, direction = aim }
		StatusEffectService.applyStatus(target, ef.Kind, ef.Duration, ctx)
	end
	if def.KnockbackForce and def.KnockbackForce > 0 then
		local kb = { power = def.KnockbackForce, direction = aim }
		StatusEffectService.applyStatus(target, "Knockback", 0.25, kb)
	end
end

return table.freeze(CombatImpactResolver)
