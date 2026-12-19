--!strict
-- Misiones Fail-Forward (Daily/Weekly) y Login Streaks diarios server-authoritative.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local PlayerDataService = require(script.Parent.PlayerDataService)

local QuestService = {}

local RATE_LIMIT = 6
local WINDOW_SECONDS = 1
local MAX_ACTIONS_PER_MINUTE = 60
local SECONDS_PER_DAY = 86400

type QuestDef = {
	Id: string,
	Category: string,
	ActionType: string,
	Target: number,
	EssenceReward: number,
	RuneReward: number,
}

local QUEST_CATALOG: { [string]: QuestDef } = {
	DailyDamage = {
		Id = "DailyDamage",
		Category = "Daily",
		ActionType = "Damage",
		Target = 500,
		EssenceReward = 60,
		RuneReward = 15,
	},
	DailyCasts = {
		Id = "DailyCasts",
		Category = "Daily",
		ActionType = "Cast",
		Target = 15,
		EssenceReward = 45,
		RuneReward = 10,
	},
	WeeklyReactions = {
		Id = "WeeklyReactions",
		Category = "Weekly",
		ActionType = "Reaction",
		Target = 20,
		EssenceReward = 180,
		RuneReward = 40,
	},
}

local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local minuteActions: { [number]: { count: number, resetAt: number } } = {}
local claimedFlags: { [number]: { [string]: boolean } } = {}
local connections: { RBXScriptConnection } = {}
local questSyncRemote: RemoteEvent? = nil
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

local function consumeActionScale(userId: number): number
	local now = os.clock()
	local entry = minuteActions[userId]
	if not entry or now >= entry.resetAt then
		entry = { count = 0, resetAt = now + 60 }
		minuteActions[userId] = entry
	end
	local scale = EconomyForgeMath.computeAfkRewardScale(entry.count, MAX_ACTIONS_PER_MINUTE)
	entry.count += 1
	return scale
end

local function syncQuestState(player: Player): ()
	local profile = PlayerDataService.getProfile(player)
	if not questSyncRemote or not profile then
		return
	end
	questSyncRemote:FireClient(player, {
		Daily = profile.Quests.Daily,
		Weekly = profile.Quests.Weekly,
		LoginStreak = profile.LoginStreak,
		Claimed = claimedFlags[player.UserId] or {},
	})
end

local function claimLoginStreak(player: Player): ()
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	local currentDay = math.floor(os.time() / SECONDS_PER_DAY)
	if profile.LoginStreak.LastClaimDay >= currentDay then
		return
	end
	local nextDays = 1
	if profile.LoginStreak.LastClaimDay == currentDay - 1 then
		nextDays = math.clamp(profile.LoginStreak.Days + 1, 1, 7)
	end
	profile.LoginStreak.Days = nextDays
	profile.LoginStreak.LastClaimDay = currentDay
	local reward = EconomyForgeMath.computeLoginStreakReward(nextDays)
	PlayerDataService.addEssences(player, reward.Essences)
	PlayerDataService.addRunes(player, "Basic", reward.BasicRunes)
	PlayerDataService.syncClient(player)
	syncQuestState(player)
end

local function claimQuest(player: Player, questId: string): ()
	local quest = QUEST_CATALOG[questId]
	local profile = PlayerDataService.getProfile(player)
	if not quest or not profile then
		return
	end
	local claimed = claimedFlags[player.UserId]
	if not claimed then
		claimed = {}
		claimedFlags[player.UserId] = claimed
	end
	if claimed[questId] then
		return
	end
	local bucket = (profile.Quests :: any)[quest.Category]
	local progress = bucket[questId] or 0
	if progress < quest.Target then
		return
	end
	claimed[questId] = true
	PlayerDataService.addEssences(player, quest.EssenceReward)
	PlayerDataService.addRunes(player, "Basic", quest.RuneReward)
	PlayerDataService.syncClient(player)
	syncQuestState(player)
end

local function handleClaimRequest(player: Player, claimId: any): ()
	if isRateLimited(player.UserId) then
		return
	end
	if typeof(claimId) ~= "string" or not PlayerDataService.isLoaded(player) then
		return
	end
	local magnitude = #claimId
	if magnitude ~= magnitude or magnitude == 0 or magnitude > 32 then
		return
	end
	if claimId == "LoginStreak" then
		claimLoginStreak(player)
	else
		claimQuest(player, claimId)
	end
end

function QuestService.recordAction(player: Player, actionType: string, amount: number): ()
	local profile = PlayerDataService.getProfile(player)
	if not profile or typeof(actionType) ~= "string" or typeof(amount) ~= "number" or amount ~= amount then
		return
	end
	local scale = consumeActionScale(player.UserId)
	local scaledDelta = amount * scale
	if scaledDelta <= 0 then
		return
	end
	for questId, quest in QUEST_CATALOG do
		if quest.ActionType == actionType then
			local bucket = (profile.Quests :: any)[quest.Category]
			local current = bucket[questId] or 0
			local updated = EconomyForgeMath.computeQuestProgress(current, scaledDelta, quest.Target)
			bucket[questId] = updated
		end
	end
	syncQuestState(player)
end

local function cleanup(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(requestCounts)
	table.clear(minuteActions)
	table.clear(claimedFlags)
	initialized = false
end

function QuestService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local syncObj = remotes:WaitForChild("QuestStateSync")
	local claimObj = remotes:WaitForChild("QuestClaimRequest")
	if syncObj:IsA("RemoteEvent") then
		questSyncRemote = syncObj
	end
	if claimObj:IsA("RemoteEvent") then
		connections[#connections + 1] = claimObj.OnServerEvent:Connect(function(player, claimId)
			if typeof(claimId) ~= "string" then
				return
			end
			handleClaimRequest(player, claimId)
		end)
	end
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		requestCounts[player.UserId] = nil
		minuteActions[player.UserId] = nil
		claimedFlags[player.UserId] = nil
	end)
	script.Destroying:Once(cleanup)
end

return table.freeze(QuestService)
