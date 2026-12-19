--!strict
-- Fusion Altar autoritativo: valida receta, descuenta Intermediate Runes + Essences y desbloquea (ADR-005).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataService = require(script.Parent.PlayerDataService)
local MasteryService = require(script.Parent.MasteryService)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)

local FusionService = {}

local requestCount: { [number]: number } = {}
local lastRequest: { [number]: number } = {}
local syncRemote: RemoteEvent? = nil
local unlockRemote: RemoteEvent? = nil
local connections: { RBXScriptConnection } = {}
local initialized = false

local RATE_WINDOW = 0.5
local MAX_REQUESTS_PER_SECOND = 4

local function isFiniteNumber(value: any): boolean
	if typeof(value) ~= "number" then
		return false
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return false
	end
	return true
end

local function isSafeCost(value: any): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local magnitude = value
	return magnitude >= 0 and magnitude <= 100000
end

local function consumeRequest(userId: number): boolean
	local now = os.clock()
	if now - (lastRequest[userId] or -math.huge) < RATE_WINDOW then
		return false
	end
	lastRequest[userId] = now
	requestCount[userId] = (requestCount[userId] or 0) + 1
	return requestCount[userId] <= MAX_REQUESTS_PER_SECOND
end

local function clearPlayer(player: Player): ()
	requestCount[player.UserId], lastRequest[player.UserId] = nil, nil
end

local function buildUnlockContext(profile: any, recipeId: string, userId: number)
	return {
		mastery = profile.Mastery,
		intermediateRunes = profile.Runes.Intermediate,
		essences = profile.Essences,
		dominantBranch = MasteryService.getDominantBranch(userId),
		recipeId = recipeId,
	}
end

local function syncState(player: Player, recipeId: string, runeCost: number, essenceCost: number): ()
	if not syncRemote then
		return
	end
	syncRemote:FireClient(player, {
		recipeId = recipeId,
		unlocked = true,
		runeCost = runeCost,
		essenceCost = essenceCost,
		ascensionTiers = MasteryFusionMath.ASCENSION_TIERS,
	})
end

local function handleFusionRequest(player: Player, payload: any): ()
	if typeof(payload.recipeId) ~= "string" or not consumeRequest(player.UserId) then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	local context = buildUnlockContext(profile, payload.recipeId, player.UserId)
	local allowed, runeCost, essenceCost = MasteryFusionMath.canUnlockFusion(payload.recipeId, context)
	if not allowed or not isSafeCost(runeCost) or not isSafeCost(essenceCost) then
		return
	end
	if not PlayerDataService.addRunes(player, "Intermediate", -runeCost) then
		return
	end
	if not PlayerDataService.addEssences(player, -essenceCost) then
		PlayerDataService.addRunes(player, "Intermediate", runeCost)
		return
	end
	profile.UnlockedElements[payload.recipeId] = true
	syncState(player, payload.recipeId, runeCost, essenceCost)
end

function FusionService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	unlockRemote = remotes:WaitForChild("FusionUnlockRequest") :: RemoteEvent
	syncRemote = remotes:WaitForChild("FusionStateSync") :: RemoteEvent
	connections[#connections + 1] = unlockRemote.OnServerEvent:Connect(function(player: Player, payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		handleFusionRequest(player, payload)
	end)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		clearPlayer(player)
	end)
	script.Destroying:Once(function()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		table.clear(requestCount)
		table.clear(lastRequest)
		initialized = false
	end)
end

return table.freeze(FusionService)
