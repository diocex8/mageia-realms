--!strict
-- Maestría autoritativa: XP, rama dominante y círculo evolutivo. Persiste solo vía PlayerDataService (ADR-005).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataService = require(script.Parent.PlayerDataService)
local LoadoutPresetService = require(script.Parent.LoadoutPresetService)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)

local MasteryService = {}

local requestCount: { [number]: number } = {}
local requestWindow: { [number]: number } = {}
local lastRequest: { [number]: number } = {}
local dominantBranch: { [number]: string } = {}
local syncRemote: RemoteEvent? = nil
local upgradeRemote: RemoteEvent? = nil
local connections: { RBXScriptConnection } = {}
local initialized = false

local RATE_WINDOW = 0.2
local MAX_REQUESTS_PER_SECOND = 8
local ALLOWED_BRANCHES = { Offensive = true, Tactical = true, Kinetic = true }

local function isFiniteNumber(value: any): boolean
	if typeof(value) ~= "number" then
		return false
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return false
	end
	return true
end

local function isSafeXpDelta(delta: any): boolean
	if not isFiniteNumber(delta) then
		return false
	end
	local magnitude = math.abs(delta)
	return magnitude > 0 and magnitude <= 500
end

local function consumeRequest(userId: number): boolean
	local now = os.clock()
	if now - (lastRequest[userId] or -math.huge) < RATE_WINDOW then
		return false
	end
	lastRequest[userId] = now
	local windowStart = requestWindow[userId] or now
	if now - windowStart >= 1 then
		windowStart = now
		requestWindow[userId] = now
		requestCount[userId] = 0
	end
	requestCount[userId] = (requestCount[userId] or 0) + 1
	return requestCount[userId] <= MAX_REQUESTS_PER_SECOND
end

local function clearPlayer(player: Player): ()
	local userId = player.UserId
	requestCount[userId], requestWindow[userId] = nil, nil
	lastRequest[userId], dominantBranch[userId] = nil, nil
end

local function buildMasteryLevels(masteryXp: { [string]: number }): { [string]: number }
	local levels: { [string]: number } = {}
	for elem, xp in masteryXp do
		levels[elem] = MasteryFusionMath.computeMasteryLevel(xp)
	end
	return levels
end

local function syncMasteryProgress(player: Player, element: string): ()
	if not syncRemote then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	local level = MasteryFusionMath.computeMasteryLevel(profile.Mastery[element] or 1)
	local visual = MasteryFusionMath.computeCircleVisualTier(level)
	syncRemote:FireClient(player, {
		element = element,
		level = level,
		branch = MasteryService.getDominantBranch(player.UserId),
		circleTier = visual.tier,
		auraUnlocked = visual.auraUnlocked,
		mastery = buildMasteryLevels(profile.Mastery),
	})
end

local function syncState(player: Player, element: string, rejected: string?): ()
	if not syncRemote then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	local xp = profile.Mastery[element] or 1
	local level = MasteryFusionMath.computeMasteryLevel(xp)
	local visual = MasteryFusionMath.computeCircleVisualTier(level)
	syncRemote:FireClient(player, {
		element = element,
		equipped = element,
		level = level,
		branch = MasteryService.getDominantBranch(player.UserId),
		circleTier = visual.tier,
		auraUnlocked = visual.auraUnlocked,
		mastery = buildMasteryLevels(profile.Mastery),
		unlocked = profile.UnlockedElements,
		loadout = LoadoutPresetService.getActiveLoadout(player),
		activePreset = LoadoutPresetService.getActivePresetIndex(player),
		rejectedElement = rejected,
	})
end

function MasteryService.syncFullSnapshot(player: Player, element: string, rejected: string?): ()
	syncState(player, element, rejected)
end

local function handleUpgradeRequest(player: Player, payload: any): ()
	if typeof(payload.branch) ~= "string" or not ALLOWED_BRANCHES[payload.branch] then
		return
	end
	if not consumeRequest(player.UserId) then
		return
	end
	if not PlayerDataService.getProfile(player) then
		return
	end
	dominantBranch[player.UserId] = payload.branch
	local element = "Fire"
	if typeof(payload.element) == "string" then
		element = payload.element
	end
	syncMasteryProgress(player, element)
end

function MasteryService.getDominantBranch(userId: number): string
	return dominantBranch[userId] or "Offensive"
end

function MasteryService.awardMasteryXp(player: Player, element: string, amount: number): ()
	if typeof(element) ~= "string" or not isSafeXpDelta(amount) then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	local current = profile.Mastery[element]
	if not isFiniteNumber(current) then
		current = 1
	end
	profile.Mastery[element] = math.clamp(current + amount, 1, 100000)
	syncMasteryProgress(player, element)
end

function MasteryService.getVisualTier(player: Player, element: string)
	local profile = PlayerDataService.getProfile(player)
	local xp = profile and profile.Mastery[element] or 0
	local level = MasteryFusionMath.computeMasteryLevel(xp)
	return MasteryFusionMath.computeCircleVisualTier(level)
end

function MasteryService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	upgradeRemote = remotes:WaitForChild("MasteryUpgradeRequest") :: RemoteEvent
	syncRemote = remotes:WaitForChild("MasteryStateSync") :: RemoteEvent
	connections[#connections + 1] = upgradeRemote.OnServerEvent:Connect(function(player: Player, payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		handleUpgradeRequest(player, payload)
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
		table.clear(requestWindow)
		table.clear(lastRequest)
		table.clear(dominantBranch)
		initialized = false
	end)
end

return table.freeze(MasteryService)
