--!strict
-- Prototipo server-authoritative de Arcane Surge Boons (exclusivo FreeArena; bloqueado en Ranked).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)

local SurgeBoonService = {}

local MAX_MULTIPLIER = 1.25
local OFFER_COUNT = 3
local RATE_LIMIT = 6
local WINDOW_SECONDS = 1

local BOON_CATALOG: { { Id: number, Name: string, Bonus: number } } = {
	{ Id = 1, Name = "Solar Focus", Bonus = 0.08 },
	{ Id = 2, Name = "Arcane Tempo", Bonus = 0.06 },
	{ Id = 3, Name = "Ember Resonance", Bonus = 0.10 },
	{ Id = 4, Name = "Gale Stride", Bonus = 0.05 },
	{ Id = 5, Name = "Storm Precision", Bonus = 0.09 },
	{ Id = 6, Name = "Crystalline Surge", Bonus = 0.12 },
}

type PlayerBoonState = {
	multiplier: number,
	pendingOffer: { number },
	mode: string,
}

local states: { [number]: PlayerBoonState } = {}
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local connections: { RBXScriptConnection } = {}
local offerRemote: RemoteEvent? = nil
local initialized = false

local function getState(player: Player): PlayerBoonState
	local state = states[player.UserId]
	if not state then
		state = { multiplier = 1.0, pendingOffer = {}, mode = "FreeArena" }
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

local function isValidSelection(player: Player, boonId: any): boolean
	if typeof(boonId) ~= "number" or boonId ~= boonId then
		return false
	end
	local magnitude = math.abs(boonId)
	if magnitude < 1 or magnitude > #BOON_CATALOG or math.floor(boonId) ~= boonId then
		return false
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	return true
end

local function resetPlayerBoons(player: Player): ()
	local state = states[player.UserId]
	if state then
		state.multiplier = 1.0
		table.clear(state.pendingOffer)
	end
end

local function bindCharacterReset(player: Player): ()
	connections[#connections + 1] = player.CharacterAdded:Connect(function(character)
		resetPlayerBoons(player)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			connections[#connections + 1] = humanoid.Died:Once(function()
				resetPlayerBoons(player)
			end)
		end
	end)
end

local function handleSelect(player: Player, boonId: any): ()
	if isRateLimited(player.UserId) then
		return
	end
	if not isValidSelection(player, boonId) then
		return
	end
	local state = getState(player)
	if state.mode == "Ranked" then
		return
	end
	if not table.find(state.pendingOffer, boonId) then
		return
	end
	local boon = BOON_CATALOG[boonId]
	if boon then
		state.multiplier = math.clamp(state.multiplier + boon.Bonus, 1.0, MAX_MULTIPLIER)
	end
	table.clear(state.pendingOffer)
end

function SurgeBoonService.offerBoons(player: Player, mode: string): { number }
	if typeof(mode) ~= "string" or mode == "Ranked" or mode ~= "FreeArena" then
		return {}
	end
	local seed = math.floor(os.clock() * 1000) + player.UserId
	local picked = ArcaneFlowMath.pickSurgeBoons(seed, #BOON_CATALOG, OFFER_COUNT)
	local state = getState(player)
	state.mode = mode
	state.pendingOffer = picked
	if offerRemote and #picked > 0 then
		offerRemote:FireClient(player, picked)
	end
	return picked
end

function SurgeBoonService.getActiveMultiplier(player: Player): number
	local state = states[player.UserId]
	if not state or state.mode == "Ranked" then
		return 1.0
	end
	return math.clamp(state.multiplier, 1.0, MAX_MULTIPLIER)
end

local function cleanupConnections(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(states)
	table.clear(requestCounts)
	initialized = false
end

function SurgeBoonService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local offerObj = remotes:WaitForChild("SurgeBoonOffer")
	local selectObj = remotes:WaitForChild("SurgeBoonSelect")
	if offerObj:IsA("RemoteEvent") then
		offerRemote = offerObj
	end
	if selectObj:IsA("RemoteEvent") then
		connections[#connections + 1] = selectObj.OnServerEvent:Connect(function(player, boonId)
			if not isValidSelection(player, boonId) then
				return
			end
			handleSelect(player, boonId)
		end)
	end
	connections[#connections + 1] = Players.PlayerAdded:Connect(bindCharacterReset)
	for _, player in Players:GetPlayers() do
		bindCharacterReset(player)
	end
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		states[player.UserId] = nil
		requestCounts[player.UserId] = nil
	end)
	script.Destroying:Once(cleanupConnections)
end

return table.freeze(SurgeBoonService)
