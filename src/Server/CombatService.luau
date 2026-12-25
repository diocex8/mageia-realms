--!strict
-- Combate autoritativo: FSM, validación, impactos, recarga maná (5 Hz) y reset en respawn.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local MovesetConfig, CombatRules = require(RS.Shared.MovesetConfig), require(RS.Shared.Logic.CombatRules)
local SpellDefinitions = require(RS.Shared.SpellDefinitions)
local CombatCastHelper = require(script.Parent.CombatCastHelper)
local CombatProgressionBridge = require(script.Parent.CombatProgressionBridge)
local CombatStateService = require(script.Parent.CombatStateService)
local HitboxService, StatusEffectService =
	require(script.Parent.HitboxService), require(script.Parent.StatusEffectService)
local SpellDeliveryService = require(script.Parent.SpellDeliveryService)
local CombatService = {}

local MAX_MANA, MANA_REGEN, MANA_SYNC_INTERVAL, GUARD_DURATION = 100, 12, 0.20, 0.5
type PlayerState = {
	Mana: number,
	SyncedMana: number,
	HadStatuses: boolean,
	Cooldowns: { [string]: number },
	GuardStart: number,
	GuardUntil: number,
}
type CastExecution = { Player: Player, Def: any, Aim: Vector3, Now: number, CastId: string }

local stateSync: RemoteEvent?, vfxChannel: UnreliableRemoteEvent? = nil, nil
local states: { [number]: PlayerState }, respawnConns: { [number]: RBXScriptConnection } = {}, {}
local lastRejectSync: { [number]: number }, connections: { RBXScriptConnection } = {}, {}
local initialized, regenSyncAccum = false, 0
local function getState(player: Player): PlayerState
	local s = states[player.UserId]
	if not s then
		s = {
			Mana = MAX_MANA,
			SyncedMana = MAX_MANA,
			HadStatuses = false,
			Cooldowns = {},
			GuardStart = 0,
			GuardUntil = 0,
		}
		states[player.UserId] = s
	end
	return s
end
local isAlive = CombatCastHelper.isAlive
local function syncState(player: Player, state: PlayerState, resetCooldowns: boolean?): ()
	if not stateSync then
		return
	end
	local statuses = StatusEffectService.getActiveStatuses(player)
	state.SyncedMana, state.HadStatuses = state.Mana, next(statuses) ~= nil
	stateSync:FireClient(player, {
		mana = state.Mana,
		maxMana = MAX_MANA,
		manaRegen = MANA_REGEN,
		serverNow = os.clock(),
		cooldownEnds = state.Cooldowns,
		resetCooldowns = resetCooldowns == true,
		statuses = statuses,
	})
end
local function clearServices(player: Player): ()
	StatusEffectService.clearPlayer(player)
	SpellDeliveryService.clearPlayer(player)
	CombatStateService.clearPlayer(player)
end
local function resetPlayerState(player: Player): ()
	local state = getState(player)
	state.Mana, state.GuardStart, state.GuardUntil = MAX_MANA, 0, 0
	table.clear(state.Cooldowns)
	clearServices(player)
	syncState(player, state, true)
end
function CombatService.refillManaOnly(player: Player): ()
	local state = getState(player)
	if state.Mana < MAX_MANA then
		state.Mana = MAX_MANA
		syncState(player, state, false)
	end
end
function CombatService.isGuarding(player: Player): boolean
	return CombatStateService.isBlocking(player) or os.clock() <= getState(player).GuardUntil
end
function CombatService.syncPlayerState(player: Player): ()
	syncState(player, getState(player), false)
end
CombatService.refillPlayer = resetPlayerState
local function replicatePhase(exec: CastExecution, phase: string, origin: Vector3, meta: any?): ()
	if vfxChannel then
		vfxChannel:FireAllClients(CombatCastHelper.buildVfxPayload(exec, phase, { origin = origin, meta = meta }))
	end
end

local function regenMana(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	regenSyncAccum += dt
	local shouldSync = regenSyncAccum >= MANA_SYNC_INTERVAL
	if shouldSync then
		regenSyncAccum = 0
	end
	for userId, state in states do
		local player = Players:GetPlayerByUserId(userId)
		if not player or not isAlive(player) then
			continue
		end
		state.Mana = CombatRules.computeManaRegen(state.Mana, MAX_MANA, MANA_REGEN, dt)
		local hasStatuses = next(StatusEffectService.getActiveStatuses(player)) ~= nil
		if shouldSync and (hasStatuses ~= state.HadStatuses or math.abs(state.Mana - state.SyncedMana) >= 0.05) then
			syncState(player, state, false)
		end
	end
end

local function bindRespawn(player: Player): ()
	if respawnConns[player.UserId] then
		respawnConns[player.UserId]:Disconnect()
	end
	respawnConns[player.UserId] = player.CharacterAdded:Connect(function()
		resetPlayerState(player)
	end)
end
local function onPlayerRemoving(player: Player): ()
	if respawnConns[player.UserId] then
		respawnConns[player.UserId]:Disconnect()
		respawnConns[player.UserId] = nil
	end
	states[player.UserId], lastRejectSync[player.UserId] = nil, nil
	clearServices(player)
end
local function cleanupConnections(): ()
	for _, list in { connections, respawnConns } do
		for _, conn in list do
			conn:Disconnect()
		end
		table.clear(list)
	end
	table.clear(states)
	table.clear(lastRejectSync)
	initialized, regenSyncAccum = false, 0
end
function CombatService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = RS:WaitForChild("Remotes")
	local syncObj, vfxObj = remotes:WaitForChild("CombatStateSync"), remotes:WaitForChild("ReplicateSpellVFX")
	stateSync = syncObj:IsA("RemoteEvent") and syncObj or nil
	vfxChannel = vfxObj:IsA("UnreliableRemoteEvent") and vfxObj or nil
	for _, player in Players:GetPlayers() do
		bindRespawn(player)
	end
	connections = {
		Players.PlayerAdded:Connect(bindRespawn),
		RunService.Heartbeat:Connect(regenMana),
		Players.PlayerRemoving:Connect(onPlayerRemoving),
	}
	script.Destroying:Once(cleanupConnections)
end

local function commitCast(exec: CastExecution): ()
	local state, def, meta = getState(exec.Player), exec.Def, MovesetConfig.get(exec.Def.Id)
	local mults = CombatProgressionBridge.computeCombatMultipliers(exec.Player, def.Element)
	state.Mana -= def.ManaCost
	state.Cooldowns[def.Id] = exec.Now + (def.Cooldown * mults.cooldownScale)
	if def.Delivery == "Shield" then
		state.GuardStart, state.GuardUntil = exec.Now, exec.Now + GUARD_DURATION
	end
	local actState: any = def.Delivery == "Dash" and "Dashing" or "Casting"
	CombatStateService.enterAction(exec.Player, actState, def.Windup or 0.14, { endlag = meta.Endlag, tag = def.Id })
	local root = exec.Player.Character and exec.Player.Character:FindFirstChild("HumanoidRootPart")
	local origin = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
	replicatePhase(exec, "Release", origin, nil)
	CombatProgressionBridge.onSpellCast(exec.Player, def.Element)
	SpellDeliveryService.execute({
		player = exec.Player,
		def = def,
		origin = origin,
		aim = exec.Aim,
		castId = exec.CastId,
		getGuard = getState,
		emitVfx = function(phase: string, pos: Vector3, vfxMeta: any?)
			replicatePhase(exec, phase, pos, vfxMeta)
		end,
	}, HitboxService)
	syncState(exec.Player, state, false)
end

function CombatService.handleCastRequest(player: Player, payload: any): ()
	local def = CombatCastHelper.validateRequest(player, payload, SpellDefinitions)
	if not def or not CombatStateService.canAct(player, "Spell") then
		return
	end
	local state, now = getState(player), os.clock()
	local cd, stunned = state.Cooldowns[def.Id] or 0, StatusEffectService.isStunned(player)
	local ctx = { mana = state.Mana, manaCost = def.ManaCost, now = now, cooldownEnd = cd, isStunned = stunned }
	if CombatRules.canCast(ctx) then
		commitCast({ Player = player, Def = def, Aim = payload.aimDirection, Now = now, CastId = payload.castId })
	elseif now - (lastRejectSync[player.UserId] or 0) >= 0.25 then
		lastRejectSync[player.UserId] = now
		syncState(player, state, false)
	end
end

return table.freeze(CombatService)
