--!strict
-- Persistencia híbrida ProfileStore/Session-Lock (ADR-005) con modo fail-closed y fallback local en Studio.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProfileSchema = require(ReplicatedStorage.Shared.Logic.ProfileSchema)

local PlayerDataService = {}
local STORE_NAME, MAX_RETRIES, RETRY_BASE, LOCK_TIMEOUT = "MageiaRealms_Profiles_v1", 3, 0.5, 1800
type PlayerProfile = ProfileSchema.PlayerProfile

local profiles: { [number]: PlayerProfile } = {}
local loadedFlags: { [number]: boolean } = {}
local connections: { RBXScriptConnection } = {}
local economySyncRemote: RemoteEvent? = nil
local profileStore: any = nil
local memoryMode, initialized = false, false

local function getStore(): any
	if memoryMode or profileStore then
		return profileStore
	end
	local ok, storeOrErr = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if not ok then
		memoryMode = true
		return nil
	end
	profileStore = storeOrErr
	return profileStore
end
local function isLockHeldByOther(existing: any): boolean
	if typeof(existing) ~= "table" then
		return false
	end
	local lockJob, updatedAt = existing.SessionJobId, existing.UpdatedAt
	if typeof(lockJob) ~= "string" or lockJob == "" or lockJob == game.JobId or typeof(updatedAt) ~= "number" then
		return false
	end
	return (os.time() - updatedAt) < LOCK_TIMEOUT
end
local function isStudioApiError(err: any): boolean
	local text = string.lower(tostring(err))
	return string.find(text, "studio") ~= nil or string.find(text, "api") ~= nil or string.find(text, "403") ~= nil
end
local function tryLoadAttempt(store: any, key: string): (boolean, boolean, PlayerProfile?, any)
	local loaded: PlayerProfile? = nil
	local locked = false
	local ok, err = pcall(function()
		store:UpdateAsync(key, function(existing: any)
			if isLockHeldByOther(existing) then
				locked = true
				return nil
			end
			local rawData = existing
			if typeof(existing) == "table" and existing.Data ~= nil then
				rawData = existing.Data
			end
			loaded = ProfileSchema.migrate(rawData)
			return { Data = loaded, SessionJobId = game.JobId, UpdatedAt = os.time() }
		end)
	end)
	return ok, locked, loaded, err
end
local function loadFromStore(userId: number): (boolean, PlayerProfile?)
	local store = getStore()
	if not store then
		return true, ProfileSchema.createDefault()
	end
	local key = "player_" .. tostring(userId)
	for attempt = 1, MAX_RETRIES do
		local ok, locked, loaded, err = tryLoadAttempt(store, key)
		if ok and not locked and loaded then
			return true, loaded
		end
		if not ok and isStudioApiError(err) then
			memoryMode = true
			return true, ProfileSchema.createDefault()
		end
		if attempt < MAX_RETRIES then
			task.wait(RETRY_BASE * attempt)
		end
	end
	return false, nil
end
local function saveToStore(userId: number, profile: PlayerProfile, releaseLock: boolean): boolean
	local store = getStore()
	if not store then
		return true
	end
	local jobId = game.JobId
	if releaseLock then
		jobId = ""
	end
	local key = "player_" .. tostring(userId)
	local ok = pcall(function()
		store:UpdateAsync(key, function()
			return { Data = profile, SessionJobId = jobId, UpdatedAt = os.time() }
		end)
	end)
	return ok
end
local function handlePlayerAdded(player: Player): ()
	local ok, loadedProfile = loadFromStore(player.UserId)
	if not player.Parent then
		if ok and loadedProfile then
			saveToStore(player.UserId, loadedProfile, true)
		end
		return
	end
	if ok and loadedProfile then
		profiles[player.UserId], loadedFlags[player.UserId] = loadedProfile, true
		PlayerDataService.syncClient(player)
	else
		loadedFlags[player.UserId] = false
	end
end
local function handlePlayerRemoving(player: Player): ()
	local userId, profile = player.UserId, profiles[player.UserId]
	if profile and loadedFlags[userId] then
		saveToStore(userId, profile, true)
	end
	profiles[userId], loadedFlags[userId] = nil, nil
end
local function saveAllProfiles(): ()
	for userId, profile in profiles do
		if loadedFlags[userId] then
			saveToStore(userId, profile, true)
		end
	end
end

function PlayerDataService.isLoaded(player: Player): boolean
	return loadedFlags[player.UserId] == true and profiles[player.UserId] ~= nil
end

function PlayerDataService.getProfile(player: Player): PlayerProfile?
	if not PlayerDataService.isLoaded(player) then
		return nil
	end
	return profiles[player.UserId]
end

function PlayerDataService.addEssences(player: Player, delta: number): boolean
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return false
	end
	local ok, updated = ProfileSchema.validateCurrencyDelta(profile.Essences, delta)
	if ok then
		profile.Essences = math.floor(updated)
	end
	return ok
end

function PlayerDataService.addRunes(player: Player, tier: string, delta: number): boolean
	local profile = PlayerDataService.getProfile(player)
	local current = profile and (profile.Runes :: any)[tier]
	if not profile or typeof(current) ~= "number" then
		return false
	end
	local ok, updated = ProfileSchema.validateCurrencyDelta(current, delta)
	if ok then
		(profile.Runes :: any)[tier] = math.floor(updated)
	end
	return ok
end

function PlayerDataService.saveBuildPreset(player: Player, slotIndex: number, spells: { string }): boolean
	local profile = PlayerDataService.getProfile(player)
	local badSlot = slotIndex ~= slotIndex or slotIndex < 1 or slotIndex > 3 or math.floor(slotIndex) ~= slotIndex
	if not profile or typeof(slotIndex) ~= "number" or badSlot or typeof(spells) ~= "table" then
		return false
	end
	local cleanSpells: { string } = {}
	for _, spellId in spells do
		if typeof(spellId) == "string" then
			cleanSpells[#cleanSpells + 1] = spellId
		end
	end
	profile.BuildPresets.Slots[slotIndex] = { Name = "Preset " .. tostring(slotIndex), Spells = cleanSpells }
	profile.BuildPresets.ActiveSlot = slotIndex
	return true
end
function PlayerDataService.syncClient(player: Player): ()
	local profile = PlayerDataService.getProfile(player)
	if not economySyncRemote or not profile then
		return
	end
	local payload = { Essences = profile.Essences, Runes = profile.Runes, PityCounter = profile.PityCounter }
	payload.EquippedTrait, payload.EquippedAura = profile.EquippedTrait, profile.EquippedAura
	economySyncRemote:FireClient(player, payload)
end
function PlayerDataService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local syncObj = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("EconomyStateSync")
	if syncObj:IsA("RemoteEvent") then
		economySyncRemote = syncObj
	end
	connections[#connections + 1] = Players.PlayerAdded:Connect(handlePlayerAdded)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(handlePlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(handlePlayerAdded, player)
	end
	game:BindToClose(saveAllProfiles)
	script.Destroying:Once(function()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		initialized = false
	end)
end

return table.freeze(PlayerDataService)
