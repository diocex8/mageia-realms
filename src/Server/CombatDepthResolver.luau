--!strict
-- Resolvedor autoritativo de M1 elemental (SpatialQuery GetPartBoundsInBox, Block/Parry y dummies).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local ElementRegistry = require(ReplicatedStorage.Shared.ElementRegistry)
local CombatStateService = require(script.Parent.CombatStateService)
local HitboxService = require(script.Parent.HitboxService)
local StatusEffectService = require(script.Parent.StatusEffectService)
local TrainingDummyService = require(script.Parent.TrainingDummyService)

local CombatDepthResolver = {}

export type M1HitData = {
	element: string,
	stepDef: ElementRegistry.M1StepDef,
	isDashAttack: boolean?,
}

type VfxEvent = { spellId: string, phase: string, origin: Vector3, aim: Vector3, meta: any? }
local function emitVfx(ev: VfxEvent): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local channel = remotes and remotes:FindFirstChild("ReplicateSpellVFX")
	if channel and channel:IsA("UnreliableRemoteEvent") then
		local payload: { [string]: any } = {
			castId = "m1_" .. tostring(math.floor(os.clock() * 1000)),
			spellId = ev.spellId,
			phase = ev.phase,
			origin = ev.origin,
			aimDirection = ev.aim,
		}
		if typeof(ev.meta) == "table" then
			payload.damage, payload.damageType, payload.reaction = ev.meta.damage, ev.meta.damageType, ev.meta.reaction
		end
		channel:FireAllClients(payload)
	end
end

local function applyM1Effects(target: Player, aim: Vector3, stepDef: ElementRegistry.M1StepDef): ()
	if stepDef.knockback > 0 then
		local kbDir = stepDef.verticalLift > 0 and (aim + Vector3.new(0, stepDef.verticalLift / 28, 0)).Unit or aim
		StatusEffectService.applyStatus(target, "Knockback", 0.2, { power = stepDef.knockback, direction = kbDir })
	end
	if stepDef.statusKind and stepDef.statusDuration then
		StatusEffectService.applyStatus(target, stepDef.statusKind, stepDef.statusDuration, { power = 3 })
	end
end

local function emitM1Impact(hitData: M1HitData, pos: Vector3, aim: Vector3, damage: number): ()
	local dmgType = hitData.stepDef.isFinisher and "Crit" or "Normal"
	emitVfx({
		spellId = string.format("M1_%s_%d", hitData.element, hitData.stepDef.step),
		phase = "Impact",
		origin = pos,
		aim = aim,
		meta = { damage = damage, damageType = dmgType },
	})
end

local function computeM1Defense(target: Player, aim: Vector3, hitData: M1HitData): CombatRules.DefenseResult
	local snap = CombatStateService.getDefenseSnapshot(target)
	return CombatRules.resolveDefense({
		damage = hitData.stepDef.damage + (hitData.isDashAttack and 2 or 0),
		isBlocking = snap.isBlocking,
		blockElapsed = snap.blockElapsed,
		isFrontal = snap.lookVector:Dot(-aim) >= CombatRules.FRONTAL_BLOCK_DOT,
		breaksGuard = false,
		posture = snap.posture,
		postureDamage = hitData.stepDef.isFinisher and 22 or 12,
	})
end

local function applyPlayerM1(caster: Player, target: Player, aim: Vector3, hitData: M1HitData): ()
	local defRes = computeM1Defense(target, aim, hitData)
	CombatStateService.commitDefenseOutcome(target, caster, defRes, hitData.element)
	local hum = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	local root = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if defRes.deflected or not hum or hum.Health <= 0 then
		return
	end
	hum:TakeDamage(math.clamp(defRes.damage, 0, 40))
	if defRes.outcome ~= "Blocked" then
		applyM1Effects(target, aim, hitData.stepDef)
	end
	emitM1Impact(hitData, (root and root:IsA("BasePart")) and root.Position or Vector3.zero, aim, defRes.damage)
end

local function applyDummyM1(dummy: Model, dummyId: string, aim: Vector3, hitData: M1HitData): ()
	local stepDef = hitData.stepDef
	local damage = stepDef.damage + (hitData.isDashAttack and 2 or 0)
	local stun = (stepDef.statusKind == "Stun" or stepDef.statusKind == "Freeze") and (stepDef.statusDuration or 0) or 0
	local dmgType = stepDef.isFinisher and "Crit" or "Normal"
	local reaction: string? = nil
	if dummy:GetAttribute("MageiaGuardActive") == true then
		damage, dmgType, reaction, stun = damage * CombatRules.BLOCK_MITIGATION, "Dot", "BLOCKED", 0
	end
	TrainingDummyService.recordHit(dummyId, math.clamp(damage, 0, 45), stun)
	local root = dummy:FindFirstChild("HumanoidRootPart")
	local pos = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
	emitVfx({
		spellId = string.format("M1_%s_%d", hitData.element, stepDef.step),
		phase = "Impact",
		origin = pos,
		aim = aim,
		meta = { damage = damage, damageType = dmgType, reaction = reaction },
	})
end

function CombatDepthResolver.resolveM1(
	caster: Player,
	aimDirection: Vector3,
	hitData: M1HitData,
	isInvulnerable: (Player) -> boolean
): ()
	local root = caster.Character and caster.Character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local unitAim, stepDef = aimDirection.Unit, hitData.stepDef
	local spellKey = string.format("M1_%s_%d", hitData.element, stepDef.step)
	emitVfx({ spellId = spellKey, phase = "Release", origin = root.Position + unitAim * 2.4, aim = unitAim })
	local range = stepDef.range + (hitData.isDashAttack and 2.5 or 0)
	local boxCenter = root.Position + unitAim * (range * 0.5)
	local boxCf = CFrame.lookAt(boxCenter, boxCenter + unitAim)
	local targets = HitboxService.queryBox(caster, boxCf, Vector3.new(stepDef.width, 6, range))
	for _, target in targets do
		if target.player and not isInvulnerable(target.player) then
			applyPlayerM1(caster, target.player, unitAim, hitData)
		elseif target.dummyId then
			applyDummyM1(target.model, target.dummyId, unitAim, hitData)
		end
	end
end

function CombatDepthResolver.notifyEvasive(player: Player, evasiveReadyAt: number): ()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		emitVfx({ spellId = "Evasive_Break", phase = "Release", origin = root.Position, aim = root.CFrame.LookVector })
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("CombatStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		syncObj:FireClient(player, {
			statuses = StatusEffectService.getActiveStatuses(player),
			evasiveReadyAt = evasiveReadyAt,
			serverNow = os.clock(),
		})
	end
end

return table.freeze(CombatDepthResolver)
