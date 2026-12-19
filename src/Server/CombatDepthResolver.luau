--!strict
-- Resolvedor autoritativo de M1 (jugadores + DojoDummies) y feedback VFX/sync de Evasive.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StatusEffectService = require(script.Parent.StatusEffectService)
local TrainingDummyService = require(script.Parent.TrainingDummyService)

local CombatDepthResolver = {}

local M1_RANGE = 11.0
local M1_MIN_DOT = 0.45
local DUMMY_FOLDER_NAME = "DojoDummies"

export type M1HitData = {
	damage: number,
	knockback: number,
}

type M1Context = {
	caster: Player,
	origin: Vector3,
	unitAim: Vector3,
	hitData: M1HitData,
	isInvulnerable: (Player) -> boolean,
}

local function emitVfx(spellId: string, phase: string, origin: Vector3, aim: Vector3): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local channel = remotes and remotes:FindFirstChild("ReplicateSpellVFX")
	if channel and channel:IsA("UnreliableRemoteEvent") then
		channel:FireAllClients({
			castId = "depth_" .. tostring(math.floor(os.clock() * 1000)),
			spellId = spellId,
			phase = phase,
			origin = origin,
			aimDirection = aim,
		})
	end
end

local function isInCone(origin: Vector3, unitAim: Vector3, targetPos: Vector3): boolean
	local offset = targetPos - origin
	if offset.Magnitude > M1_RANGE or offset.Magnitude <= 1e-3 then
		return false
	end
	return offset.Unit:Dot(unitAim) >= M1_MIN_DOT
end

local function isModelAlive(model: Model): (boolean, Humanoid?, BasePart?)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("BasePart") then
		return false, nil, nil
	end
	if humanoid.Health <= 0 or humanoid:GetState() == Enum.HumanoidStateType.Dead then
		return false, nil, nil
	end
	return true, humanoid, root
end

local function tryHitPlayer(target: Player, ctx: M1Context): ()
	if target == ctx.caster or not target.Character or ctx.isInvulnerable(target) then
		return
	end
	local alive, humanoid, root = isModelAlive(target.Character)
	if not alive or not humanoid or not root or not isInCone(ctx.origin, ctx.unitAim, root.Position) then
		return
	end
	humanoid:TakeDamage(math.clamp(ctx.hitData.damage, 0, 40))
	if ctx.hitData.knockback > 0 then
		StatusEffectService.applyStatus(target, "Knockback", 0.2, {
			power = ctx.hitData.knockback,
			direction = ctx.unitAim,
		})
	end
	emitVfx("M1_Hit", "Impact", root.Position, ctx.unitAim)
end

local function tryHitDummies(ctx: M1Context): ()
	local folder = Workspace:FindFirstChild(DUMMY_FOLDER_NAME)
	if not folder then
		return
	end
	for _, child in folder:GetChildren() do
		if not child:IsA("Model") then
			continue
		end
		local dummyId = child:GetAttribute("MageiaDummyId")
		if typeof(dummyId) ~= "string" or #dummyId == 0 then
			continue
		end
		local alive, _, root = isModelAlive(child)
		if alive and root and isInCone(ctx.origin, ctx.unitAim, root.Position) then
			TrainingDummyService.recordHit(dummyId, math.clamp(ctx.hitData.damage, 0, 40), 0)
			emitVfx("M1_Hit", "Impact", root.Position, ctx.unitAim)
		end
	end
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
	local unitAim = aimDirection.Unit
	emitVfx("M1_Hit", "Release", root.Position + unitAim * 2.5, unitAim)
	local ctx: M1Context = {
		caster = caster,
		origin = root.Position,
		unitAim = unitAim,
		hitData = hitData,
		isInvulnerable = isInvulnerable,
	}
	for _, target in Players:GetPlayers() do
		tryHitPlayer(target, ctx)
	end
	tryHitDummies(ctx)
end

function CombatDepthResolver.notifyEvasive(player: Player, evasiveReadyAt: number): ()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		emitVfx("Evasive_Break", "Release", root.Position, root.CFrame.LookVector)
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
