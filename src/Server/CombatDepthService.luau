--!strict
-- Profundidad de combate server-authoritative: M1 4 tiempos por elemento, Evasive y respawn rápido.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)
local ElementRegistry = require(ReplicatedStorage.Shared.ElementRegistry)
local CombatProgressionBridge = require(script.Parent.CombatProgressionBridge)
local CombatStateService = require(script.Parent.CombatStateService)
local StatusEffectService = require(script.Parent.StatusEffectService)
local CombatDepthResolver = require(script.Parent.CombatDepthResolver)

local CombatDepthService = {}

local RESPAWN_SECONDS, EVASIVE_COOLDOWN, EVASIVE_IFRAMES = 2.0, 12.0, 0.45
local RATE_LIMIT, WINDOW_SECONDS = 12, 1.0

type DepthState = { comboStep: number, lastHitAt: number, evasiveReadyAt: number, invulnerableUntil: number }

local states: { [number]: DepthState } = {}
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local playerConnections: { [number]: { RBXScriptConnection } } = {}
local connections: { RBXScriptConnection }, initialized = {}, false

local function getState(player: Player): DepthState
	local state = states[player.UserId]
	if not state then
		state = { comboStep = 0, lastHitAt = 0, evasiveReadyAt = 0, invulnerableUntil = 0 }
		states[player.UserId] = state
	end
	return state
end

local function isRateLimited(userId: number): boolean
	local entry, now = requestCounts[userId], os.clock()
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
	local dashFlagOk = payload.isDashAttack == nil or typeof(payload.isDashAttack) == "boolean"
	return dashFlagOk and typeof(stamp) == "number" and stamp == stamp and math.abs(stamp) < 1e9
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
	if not CombatStateService.canAct(player, "M1") then
		return
	end
	local state, now = getState(player), os.clock()
	local element = CombatProgressionBridge.getEquippedElement(player)
	local nextStep, stepDef = ElementRegistry.resolveM1Step(element, state.comboStep, now, state.lastHitAt)
	if state.lastHitAt > 0 and (now - state.lastHitAt) < (stepDef.cooldown * 0.72) then
		return
	end
	state.comboStep, state.lastHitAt = nextStep, now
	CombatStateService.enterAction(
		player,
		"M1ing",
		stepDef.windup + 0.08,
		{ endlag = stepDef.isFinisher and 0.16 or 0.06, tag = element }
	)
	local isDashAtk = payload.isDashAttack == true
	CombatDepthResolver.resolveM1(player, payload.aimDirection, {
		element = element,
		stepDef = stepDef,
		isDashAttack = isDashAtk,
	}, isInvulnerable)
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
	state.evasiveReadyAt, state.invulnerableUntil = now + EVASIVE_COOLDOWN, now + EVASIVE_IFRAMES
	StatusEffectService.clearPlayer(player)
	CombatStateService.enterAction(player, "Dashing", 0.26, { endlag = 0.10, isEvasive = true, tag = "Evasive" })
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
	states[userId], requestCounts[userId] = nil, nil
end

local function trackPlayer(player: Player): ()
	cleanupPlayer(player.UserId)
	playerConnections[player.UserId] = {
		player.CharacterAdded:Connect(function()
			states[player.UserId] = { comboStep = 0, lastHitAt = 0, evasiveReadyAt = 0, invulnerableUntil = 0 }
		end),
	}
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
			if isValidAttackPayload(payload) then
				handleBasicAttack(player, payload)
			end
		end)
	end
	if evasiveRemote:IsA("RemoteEvent") then
		connections[#connections + 1] = evasiveRemote.OnServerEvent:Connect(function(player, payload)
			if typeof(payload) == "table" then
				handleEvasive(player, payload)
			end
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
