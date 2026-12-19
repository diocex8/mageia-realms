--!strict
-- Profundidad de combate server-authoritative: M1 3 tiempos, Evasive (Arcane Break) y respawn rápido.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)
local StatusEffectService = require(script.Parent.StatusEffectService)

local CombatDepthService = {}

local RESPAWN_SECONDS = 2.0
local EVASIVE_COOLDOWN = 12.0
local EVASIVE_IFRAMES = 0.45
local M1_RANGE = 11.0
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
	if typeof(payload) ~= "table" then
		return false
	end
	if not isValidVector(payload.aimDirection) then
		return false
	end
	local stamp = payload.clientTimestamp
	return typeof(stamp) == "number" and stamp == stamp and math.abs(stamp) < 1e9
end

local function isAlive(player: Player): boolean
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function tryHitTarget(
	target: Player,
	origin: Vector3,
	unitAim: Vector3,
	hitData: { damage: number, knockback: number }
): ()
	local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	if not targetRoot or not targetRoot:IsA("BasePart") or not humanoid then
		return
	end
	local offset = targetRoot.Position - origin
	if offset.Magnitude > M1_RANGE or offset.Magnitude <= 1e-3 or offset.Unit:Dot(unitAim) < 0.45 then
		return
	end
	if os.clock() <= getState(target).invulnerableUntil then
		return
	end
	humanoid:TakeDamage(math.clamp(hitData.damage, 0, 40))
	if hitData.knockback > 0 then
		StatusEffectService.applyStatus(target, "Knockback", 0.2, { power = hitData.knockback, direction = unitAim })
	end
end

local function applyM1Hit(caster: Player, aimDirection: Vector3, damage: number, knockback: number): ()
	local casterRoot = caster.Character and caster.Character:FindFirstChild("HumanoidRootPart")
	if not casterRoot or not casterRoot:IsA("BasePart") then
		return
	end
	local unitAim = aimDirection.Unit
	local hitData = { damage = damage, knockback = knockback }
	for _, target in Players:GetPlayers() do
		if target ~= caster and isAlive(target) then
			tryHitTarget(target, casterRoot.Position, unitAim, hitData)
		end
	end
end

local function handleBasicAttack(player: Player, payload: any): ()
	if isRateLimited(player.UserId) or not isAlive(player) or not isValidAttackPayload(payload) then
		return
	end
	local state = getState(player)
	local now = os.clock()
	local nextStep, damage, knockback = CombatBalanceMath.computeM1Step(state.comboStep, now, state.lastHitAt)
	state.comboStep = nextStep
	state.lastHitAt = now
	applyM1Hit(player, payload.aimDirection, damage, knockback)
end

local function handleEvasive(player: Player, payload: any): ()
	if isRateLimited(player.UserId) or not isAlive(player) or typeof(payload) ~= "table" then
		return
	end
	local now = os.clock()
	local state = getState(player)
	local isStunned = StatusEffectService.isStunned(player)
	if not CombatBalanceMath.canTriggerEvasive(now, state.evasiveReadyAt, isStunned) then
		return
	end
	state.evasiveReadyAt = now + EVASIVE_COOLDOWN
	state.invulnerableUntil = now + EVASIVE_IFRAMES
	StatusEffectService.clearPlayer(player)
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
	connections[#connections + 1] = Players.PlayerAdded:Connect(trackPlayer)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		cleanupPlayer(player.UserId)
	end)
	script.Destroying:Once(cleanupAll)
end

return table.freeze(CombatDepthService)
