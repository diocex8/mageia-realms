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
local MAX_MANA = 100
local MANA_REGEN = 12
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateSync = remotes:WaitForChild("CombatStateSync")
local vfxChannel = remotes:WaitForChild("ReplicateSpellVFX")
local states: { [number]: any } = {}
local connections = {}

local function getState(player: Player): any
	local state = states[player.UserId]
	if not state then
		state = { Mana = MAX_MANA, Cooldowns = {}, GuardStart = 0, GuardUntil = 0 }
		states[player.UserId] = state
	end
	return state
end

local function isAlive(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function syncState(player: Player, state: any): ()
	stateSync:FireClient(player, {
		mana = state.Mana,
		maxMana = MAX_MANA,
		cooldownEnds = state.Cooldowns,
		statuses = StatusEffectService.getActiveStatuses(player),
	})
end

local function replicate(event: any): ()
	vfxChannel:FireAllClients(event)
end

local function resolveDamage(target: Player, def: any): number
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
	return CombatRules.resolveParry(damage, guarding, guarding and now - state.GuardStart or 1).damage
end

local function applyImpact(context: any): ()
	local target = context.Target
	local def = context.Def
	local damage = math.clamp(resolveDamage(target, def), 0, 250)
	local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid:TakeDamage(damage)
	end
	if def.StatusEffect then
		StatusEffectService.applyStatus(target, def.StatusEffect.Kind, def.StatusEffect.Duration, {
			power = def.StatusEffect.Power,
			direction = context.Aim,
		})
	end
	replicate({
		castId = context.CastId,
		spellId = def.Id,
		phase = "Impact",
		origin = context.Origin,
		aimDirection = context.Aim,
	})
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
	table.clear(states)
end

local function connectLifecycle(): ()
	connections[#connections + 1] = RunService.Heartbeat:Connect(regenMana)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		states[player.UserId] = nil
		StatusEffectService.clearPlayer(player)
	end)
	script.Destroying:Once(cleanupConnections)
end

function CombatService.init(): ()
	connectLifecycle()
end

local function isValidAim(aim: any): boolean
	return typeof(aim) == "Vector3" and aim.Magnitude == aim.Magnitude and aim.Magnitude >= 1e-4 and aim.Magnitude < 1e6
end

local function validateRequest(player: Player, payload: any): any?
	if not isAlive(player) or typeof(payload) ~= "table" then
		return nil
	end
	local def = SpellDefinitions[payload.spellId]
	if not def or typeof(payload.castId) ~= "string" or not isValidAim(payload.aimDirection) then
		return nil
	end
	return def
end

local function commitCast(context: any): ()
	local player = context.Player
	local state = getState(player)
	local def = context.Def
	state.Mana -= def.ManaCost
	state.Cooldowns[def.Id] = context.Now + def.Cooldown
	if def.Delivery == "Shield" then
		state.GuardStart = context.Now
		state.GuardUntil = context.Now + 0.5
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local origin = root and root.Position or Vector3.zero
	replicate({
		castId = context.CastId,
		spellId = def.Id,
		phase = "Release",
		origin = origin,
		aimDirection = context.Aim,
	})
	for _, target in HitboxService.queryTargets(player, def.Id, {
		origin = origin,
		aimDirection = context.Aim,
		range = def.Range,
	}) do
		applyImpact({
			Target = target,
			Def = def,
			CastId = context.CastId,
			Origin = origin,
			Aim = context.Aim,
		})
	end
	syncState(player, state)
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

return CombatService
