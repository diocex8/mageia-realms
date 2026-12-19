--!strict
-- Servicio autoritativo de Rune Forge 5->1 y Relic Trait Roll con Pity Counter y techo ±10%.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local PlayerDataService = require(script.Parent.PlayerDataService)

local RuneForgeService = {}

local RELIC_ROLL_COST = 50
local RATE_LIMIT = 6
local WINDOW_SECONDS = 1

local NEXT_TIER: { [string]: string } = {
	Basic = "Intermediate",
	Intermediate = "Master",
	Master = "Arcane",
}

local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local connections: { RBXScriptConnection } = {}
local initialized = false

local function isRateLimited(userId: number): boolean
	local now = os.clock()
	local entry = requestCounts[userId]
	if not entry or now >= entry.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	entry.count += 1
	return entry.count > RATE_LIMIT
end

local function isValidPositiveInt(value: any): boolean
	if typeof(value) ~= "number" or value ~= value then
		return false
	end
	local magnitude = math.abs(value)
	if magnitude < 1 or magnitude > 100 or math.floor(value) ~= value then
		return false
	end
	return true
end

local function handleForgeRequest(player: Player, sourceTier: any, craftAmount: any): ()
	if isRateLimited(player.UserId) then
		return
	end
	if typeof(sourceTier) ~= "string" or not isValidPositiveInt(craftAmount) then
		return
	end
	local targetTier = NEXT_TIER[sourceTier]
	if not targetTier or not PlayerDataService.isLoaded(player) then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	local sourceCount = (profile.Runes :: any)[sourceTier]
	local ok, _, crafted = EconomyForgeMath.computeForgeUpgrade(sourceCount, craftAmount)
	if not ok then
		return
	end
	local cost = crafted * EconomyForgeMath.FORGE_COST
	if not PlayerDataService.addRunes(player, sourceTier, -cost) then
		return
	end
	PlayerDataService.addRunes(player, targetTier, crafted)
	PlayerDataService.syncClient(player)
end

local function handleRollRequest(player: Player, rollCount: any): ()
	if isRateLimited(player.UserId) then
		return
	end
	if not isValidPositiveInt(rollCount) or not PlayerDataService.isLoaded(player) then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	if not EconomyForgeMath.canAfford(profile.Essences, RELIC_ROLL_COST) then
		return
	end
	if not PlayerDataService.addEssences(player, -RELIC_ROLL_COST) then
		return
	end
	local roll = math.random()
	local result = EconomyForgeMath.rollRelicTrait(roll, profile.PityCounter)
	profile.PityCounter = result.NextPity
	profile.Traits[result.TraitId] = true
	profile.EquippedTrait = result.TraitId
	profile.Auras[result.AuraId] = true
	profile.EquippedAura = result.AuraId
	PlayerDataService.syncClient(player)
end

local function cleanup(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(requestCounts)
	initialized = false
end

function RuneForgeService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local forgeObj = remotes:WaitForChild("RuneForgeRequest")
	local rollObj = remotes:WaitForChild("RelicRollRequest")
	if forgeObj:IsA("RemoteEvent") then
		connections[#connections + 1] = forgeObj.OnServerEvent:Connect(function(player, tier, amount)
			if typeof(tier) ~= "string" or not isValidPositiveInt(amount) then
				return
			end
			handleForgeRequest(player, tier, amount)
		end)
	end
	if rollObj:IsA("RemoteEvent") then
		connections[#connections + 1] = rollObj.OnServerEvent:Connect(function(player, count)
			if not isValidPositiveInt(count) then
				return
			end
			handleRollRequest(player, count)
		end)
	end
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		requestCounts[player.UserId] = nil
	end)
	script.Destroying:Once(cleanup)
end

return table.freeze(RuneForgeService)
