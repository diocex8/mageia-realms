--!strict
-- Combate autoritativo: valida intención, resuelve impactos y replica solo datos.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local HitboxService = require(script.Parent.HitboxService)
local StatusEffectService = require(script.Parent.StatusEffectService)

local CombatService = {}
local MAX_MANA, MANA_REGEN, GUARD_DURATION, MAX_CAST_ID_LEN = 100, 12, 0.5, 64

type PlayerState = { Mana: number, Cooldowns: { [string]: number }, GuardStart: number, GuardUntil: number }
type CastExecution = { Player: Player, Def: any, Aim: Vector3, Now: number, CastId: string }

local stateSync: RemoteEvent? = nil
local vfxChannel: UnreliableRemoteEvent? = nil
local states: { [number]: PlayerState } = {}
local connections: { RBXScriptConnection } = {}
local initialized = false

local function getState(player: Player): PlayerState
	local state = states[player.UserId]
	if not state then
		state = { Mana = MAX_MANA, Cooldowns = {}, GuardStart = 0, GuardUntil = 0 }
		states[player.UserId] = state
	end
	return state
end

local function isAlive(player: Player): boolean
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function syncState(player: Player, state: PlayerState): ()
	if not stateSync then
		return
	end
	stateSync:FireClient(player, {
		mana = state.Mana,
		maxMana = MAX_MANA,
		cooldownEnds = state.Cooldowns,
		statuses = StatusEffectService.getActiveStatuses(player),
	})
end

local function replicatePhase(execution: CastExecution, phase: string, origin: Vector3): ()
	if vfxChannel then
		vfxChannel:FireAllClients({
			castId = execution.CastId,
			spellId = execution.Def.Id,
			phase = phase,
			origin = origin,
			aimDirection = execution.Aim,
		})
	end
end

local function resolveIncomingHit(target: Player, def: any): CombatRules.ParryResult
	local damage = def.Damage
	for kind in StatusEffectService.getActiveStatuses(target) do
		local reaction = CombatRules.resolveReaction(kind, def.Element)
		if reaction then
			damage *= reaction.bonusMultiplier
			break
		end
	end
	local state = getState(target)
	local now = os.clock()
	local guarding = now <= state.GuardUntil
	local elapsed = 1
	if guarding then
		elapsed = now - state.GuardStart
	end
	return CombatRules.resolveParry(damage, guarding, elapsed)
end

local function applyStatusAndKnockback(target: Player, def: any, aim: Vector3): ()
	if def.StatusEffect then
		local effect = def.StatusEffect
		StatusEffectService.applyStatus(target, effect.Kind, effect.Duration, { power = effect.Power, direction = aim })
	end
	if def.KnockbackForce and def.KnockbackForce > 0 then
		StatusEffectService.applyStatus(target, "Knockback", 0.25, { power = def.KnockbackForce, direction = aim })
	end
end

local function applyImpact(target: Player, execution: CastExecution, origin: Vector3): ()
	local hitResult = resolveIncomingHit(target, execution.Def)
	if not hitResult.deflected then
		local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid:TakeDamage(math.clamp(hitResult.damage, 0, 250))
		end
		applyStatusAndKnockback(target, execution.Def, execution.Aim)
	end
	replicatePhase(execution, "Impact", origin)
end

local function regenMana(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	for _, state in states do
		state.Mana = CombatRules.computeManaRegen(state.Mana, MAX_MANA, MANA_REGEN, dt)
	end
end

local function cleanupConnections(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(states)
	initialized = false
end

function CombatService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local syncObj = remotes:WaitForChild("CombatStateSync")
	local vfxObj = remotes:WaitForChild("ReplicateSpellVFX")
	if syncObj:IsA("RemoteEvent") then
		stateSync = syncObj
	end
	if vfxObj:IsA("UnreliableRemoteEvent") then
		vfxChannel = vfxObj
	end
	connections[#connections + 1] = RunService.Heartbeat:Connect(regenMana)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		states[player.UserId] = nil
		StatusEffectService.clearPlayer(player)
	end)
	script.Destroying:Once(cleanupConnections)
end

local function validateRequest(player: Player, payload: any): any?
	if not isAlive(player) or typeof(payload) ~= "table" then
		return nil
	end
	local def = SpellDefinitions[payload.spellId]
	local castId = payload.castId
	local aim = payload.aimDirection
	if not def or typeof(castId) ~= "string" or #castId == 0 or #castId > MAX_CAST_ID_LEN then
		return nil
	end
	if typeof(aim) ~= "Vector3" or aim.Magnitude ~= aim.Magnitude or aim.Magnitude < 1e-4 or aim.Magnitude >= 1e6 then
		return nil
	end
	return def
end

local function getOrigin(player: Player): Vector3
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return Vector3.zero
end

local function commitCast(execution: CastExecution): ()
	local state = getState(execution.Player)
	local def = execution.Def
	state.Mana -= def.ManaCost
	state.Cooldowns[def.Id] = execution.Now + def.Cooldown
	if def.Delivery == "Shield" then
		state.GuardStart = execution.Now
		state.GuardUntil = execution.Now + GUARD_DURATION
	end
	local origin = getOrigin(execution.Player)
	replicatePhase(execution, "Release", origin)
	local targets = HitboxService.queryTargets(
		execution.Player,
		def.Id,
		{ origin = origin, aimDirection = execution.Aim, range = def.Range }
	)
	for _, target in targets do
		applyImpact(target, execution, origin)
	end
	syncState(execution.Player, state)
end

function CombatService.handleCastRequest(player: Player, payload: any): ()
	local def = validateRequest(player, payload)
	if not def then
		return
	end
	local state = getState(player)
	local now = os.clock()
	local allowed = CombatRules.canCast({
		mana = state.Mana,
		manaCost = def.ManaCost,
		now = now,
		cooldownEnd = state.Cooldowns[def.Id] or 0,
		isStunned = StatusEffectService.isStunned(player),
	})
	if not allowed then
		return
	end
	commitCast({ Player = player, Def = def, Aim = payload.aimDirection, Now = now, CastId = payload.castId })
end

return table.freeze(CombatService)
