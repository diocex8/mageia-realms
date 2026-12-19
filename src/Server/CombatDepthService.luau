--!strict
-- Profundidad de combate server-authoritative: M1 3 tiempos, Evasive (Arcane Break) y respawn rápido.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)
local StatusEffectService = require(script.Parent.StatusEffectService)
local CombatDepthResolver = require(script.Parent.CombatDepthResolver)

local CombatDepthService = {}

local RESPAWN_SECONDS = 2.0
local EVASIVE_COOLDOWN = 12.0
local EVASIVE_IFRAMES = 0.45
local RATE_LIMIT = 10
local WINDOW_SECONDS = 1.0

type DepthState = {
	comboStep: number,
	lastHitAt: number,
	evasiveReadyAt: number,
	invulnerableUntil: number,
}

local states: { [number]: DepthState } = {}
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local playerConnections: { [number]: { RBXScriptConnection } } = {}
local connections: { RBXScriptConnection } = {}
local initialized = false

local function getState(player: Player): DepthState
	local state = states[player.UserId]
	if not state then
		state = { comboStep = 0, lastHitAt = 0, evasiveReadyAt = 0, invulnerableUntil = 0 }
		states[player.UserId] = state
	end
	return state
end

local function isRateLimited(userId: number): boolean
	local entry = requestCounts[userId]
	local now = os.clock()
	if not entry or now >= entry.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	entry.count += 1
	return entry.count > RATE_LIMIT
end

local function isValidVector(value: any): boolean
	if typeof(value) ~= "Vector3" then
		return false
	end
	local magnitude = value.Magnitude
	if magnitude ~= magnitude then
		return false
	end
	return magnitude >= 1e-4 and magnitude < 1e6
end

local function isValidAttackPayload(payload: any): boolean
	if typeof(payload) ~= "table" or not isValidVector(payload.aimDirection) then
		return false
	end
	local stamp = payload.clientTimestamp
	return typeof(stamp) == "number" and stamp == stamp and math.abs(stamp) < 1e9
end

local function isAlive(player: Player): boolean
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0 and humanoid:GetState() ~= Enum.HumanoidStateType.Dead
end

function CombatDepthService.isInvulnerable(target: Player): boolean
	return os.clock() <= getState(target).invulnerableUntil
end

local function isInvulnerable(target: Player): boolean
	return CombatDepthService.isInvulnerable(target)
end

local function handleBasicAttack(player: Player, payload: any): ()
	if isRateLimited(player.UserId) or not isAlive(player) or not isValidAttackPayload(payload) then
		return
	end
	if StatusEffectService.isStunned(player) then
		return
	end
	local state, now = getState(player), os.clock()
	local nextStep, damage, knockback = CombatBalanceMath.computeM1Step(state.comboStep, now, state.lastHitAt)
	state.comboStep = nextStep
	state.lastHitAt = now
	CombatDepthResolver.resolveM1(
		player,
		payload.aimDirection,
		{ damage = damage, knockback = knockback },
		isInvulnerable
	)
end

local function handleEvasive(player: Player, payload: any): ()
	if isRateLimited(player.UserId) or not isAlive(player) or typeof(payload) ~= "table" then
		return
	end
	local now, state = os.clock(), getState(player)
	local isStunned = StatusEffectService.isStunned(player)
	if not CombatBalanceMath.canTriggerEvasive(now, state.evasiveReadyAt, isStunned) then
		return
	end
	state.evasiveReadyAt = now + EVASIVE_COOLDOWN
	state.invulnerableUntil = now + EVASIVE_IFRAMES
	StatusEffectService.clearPlayer(player)
	CombatDepthResolver.notifyEvasive(player, state.evasiveReadyAt)
end

local function cleanupPlayer(userId: number): ()
	local list = playerConnections[userId]
	if list then
		for _, conn in list do
			conn:Disconnect()
		end
		playerConnections[userId] = nil
	end
	states[userId] = nil
	requestCounts[userId] = nil
end

local function trackPlayer(player: Player): ()
	cleanupPlayer(player.UserId)
	local list: { RBXScriptConnection } = {}
	list[#list + 1] = player.CharacterAdded:Connect(function()
		states[player.UserId] = { comboStep = 0, lastHitAt = 0, evasiveReadyAt = 0, invulnerableUntil = 0 }
	end)
	playerConnections[player.UserId] = list
end

local function cleanupAll(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	for userId in playerConnections do
		cleanupPlayer(userId)
	end
	table.clear(states)
	table.clear(requestCounts)
	initialized = false
end

local function bindRemotes(remotes: Instance): ()
	local attackRemote = remotes:WaitForChild("BasicAttackRequest")
	local evasiveRemote = remotes:WaitForChild("EvasiveRequest")
	if attackRemote:IsA("RemoteEvent") then
		connections[#connections + 1] = attackRemote.OnServerEvent:Connect(function(player, payload)
			if not isValidAttackPayload(payload) then
				return
			end
			handleBasicAttack(player, payload)
		end)
	end
	if evasiveRemote:IsA("RemoteEvent") then
		connections[#connections + 1] = evasiveRemote.OnServerEvent:Connect(function(player, payload)
			if typeof(payload) ~= "table" then
				return
			end
			handleEvasive(player, payload)
		end)
	end
end

function CombatDepthService.init(): ()
	if initialized then
		return
	end
	initialized = true
	Players.RespawnTime = RESPAWN_SECONDS
	bindRemotes(ReplicatedStorage:WaitForChild("Remotes"))
	for _, player in Players:GetPlayers() do
		trackPlayer(player)
	end
	connections[#connections + 1] = Players.PlayerAdded:Connect(trackPlayer)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		cleanupPlayer(player.UserId)
	end)
	script.Destroying:Once(cleanupAll)
end

return table.freeze(CombatDepthService)
