--!strict
-- Resolución autoritativa de impacto: reacciones, Block/Perfect Parry/Guard-Break, dummies y progresión.
local ReplicatedStorage, Workspace = game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local MovesetConfig = require(ReplicatedStorage.Shared.MovesetConfig)
local CombatProgressionBridge = require(script.Parent.CombatProgressionBridge)
local CombatStateService = require(script.Parent.CombatStateService)
local StatusEffectService = require(script.Parent.StatusEffectService)
local TrainingDummyService = require(script.Parent.TrainingDummyService)

local CombatImpactResolver = {}

export type GuardWindow = { GuardStart: number, GuardUntil: number }
export type ImpactOutcome = { damage: number, damageType: string, reaction: string? }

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

local function resolvePlayerDefense(
	attacker: Player?,
	target: Player,
	def: any,
	aim: Vector3
): (CombatRules.DefenseResult, string?)
	local baseDmg = def.Damage
	if attacker then
		baseDmg *= CombatProgressionBridge.computeCombatMultipliers(attacker, def.Element).damageScale
	end
	local finalDmg, reactionLabel = resolveStatusDamage(target, def.Element, baseDmg)
	local snap = CombatStateService.getDefenseSnapshot(target)
	local flatAim = Vector3.new(aim.X, 0, aim.Z)
	local unitAim = flatAim.Magnitude > 1e-3 and flatAim.Unit or Vector3.new(0, 0, -1)
	local isFrontal = snap.lookVector:Dot(-unitAim) >= CombatRules.FRONTAL_BLOCK_DOT
	local skillMeta = MovesetConfig.get(def.Id)
	local res = CombatRules.resolveDefense({
		damage = finalDmg,
		isBlocking = snap.isBlocking,
		blockElapsed = snap.blockElapsed,
		isFrontal = isFrontal,
		breaksGuard = skillMeta.BreaksGuard,
		posture = snap.posture,
		postureDamage = skillMeta.PostureDamage,
	})
	return res, reactionLabel
end

function CombatImpactResolver.applyImpact(
	target: Player,
	def: any,
	aim: Vector3,
	_guard: GuardWindow,
	attacker: Player?
): ImpactOutcome
	local defense, reactionLabel = resolvePlayerDefense(attacker, target, def, aim)
	CombatStateService.commitDefenseOutcome(target, attacker, defense, def.Element)
	if defense.deflected then
		return { damage = 0, damageType = "Normal", reaction = "PARRY!" }
	end
	local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid:TakeDamage(math.clamp(defense.damage, 0, 250))
	end
	if not defense.guardBroken and def.StatusEffect and defense.outcome ~= "Blocked" then
		local ef = def.StatusEffect
		StatusEffectService.applyStatus(target, ef.Kind, ef.Duration, { power = ef.Power, direction = aim })
	end
	if def.KnockbackForce and def.KnockbackForce > 0 and defense.outcome ~= "Blocked" then
		StatusEffectService.applyStatus(target, "Knockback", 0.25, { power = def.KnockbackForce, direction = aim })
	end
	if attacker then
		CombatProgressionBridge.onDamageDealt(attacker, def.Element, defense.damage, reactionLabel)
	end
	local outReaction = defense.guardBroken and "GUARD BREAK!" or reactionLabel
	local dmgType = outReaction and "Reaction" or (defense.outcome == "Blocked" and "Dot" or "Normal")
	return { damage = defense.damage, damageType = dmgType, reaction = outReaction }
end

local function findDummyModel(dummyId: string): Model?
	local folder = Workspace:FindFirstChild("DojoDummies")
	for _, child in folder and folder:GetChildren() or {} do
		if child:IsA("Model") and child:GetAttribute("MageiaDummyId") == dummyId then
			return child
		end
	end
	return nil
end

local function emitDummyDefenseVfx(spellId: string, pos: Vector3): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local channel = remotes and remotes:FindFirstChild("ReplicateSpellVFX")
	if channel and channel:IsA("UnreliableRemoteEvent") then
		channel:FireAllClients({
			castId = "ddef_" .. tostring(math.floor(os.clock() * 1000)),
			spellId = spellId,
			phase = "Impact",
			origin = pos,
			aimDirection = Vector3.new(0, 0, 1),
		})
	end
end

function CombatImpactResolver.applyDummyImpact(attacker: Player, dummyId: string, def: any): ImpactOutcome
	local mults = CombatProgressionBridge.computeCombatMultipliers(attacker, def.Element)
	local reactionLabel, reactionMult = CombatProgressionBridge.resolveDummyReaction(dummyId, def.Element)
	local dummy = findDummyModel(dummyId)
	local guardActive = dummy ~= nil and dummy:GetAttribute("MageiaGuardActive") == true
	local scaled = math.clamp(def.Damage * mults.damageScale * reactionMult, 0, 500)
	local dmgType, stunDur = "Normal", getStunDuration(def)
	if guardActive and dummy then
		local root = dummy:FindFirstChild("HumanoidRootPart")
		local pos = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
		if MovesetConfig.breaksGuard(def.Id) then
			dummy:SetAttribute("MageiaGuardActive", false)
			reactionLabel, dmgType, stunDur = "GUARD BREAK!", "Crit", CombatRules.GUARD_BREAK_STUN
			emitDummyDefenseVfx("GuardBreak_" .. def.Element, pos)
		else
			scaled, reactionLabel, dmgType = scaled * CombatRules.BLOCK_MITIGATION, "BLOCKED", "Dot"
			emitDummyDefenseVfx("Block_Lightning", pos)
		end
	elseif reactionLabel then
		dmgType = "Reaction"
	elseif scaled >= 40 then
		dmgType = "Crit"
	end
	TrainingDummyService.recordHit(dummyId, scaled, stunDur)
	CombatProgressionBridge.onDamageDealt(attacker, def.Element, scaled, reactionLabel)
	return { damage = scaled, damageType = dmgType, reaction = reactionLabel }
end

return table.freeze(CombatImpactResolver)
