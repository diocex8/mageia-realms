--!strict
-- Panel Admin del Dueño 100% server-authoritative: solo Studio o Owner/Creator validado en servidor.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local OwnerAdminRules = require(ReplicatedStorage.Shared.Logic.OwnerAdminRules)
local ArenaDropService, CombatProgressionBridge =
	require(script.Parent.ArenaDropService), require(script.Parent.CombatProgressionBridge)
local CombatService, MasteryService = require(script.Parent.CombatService), require(script.Parent.MasteryService)
local PlayerDataService, QuestService = require(script.Parent.PlayerDataService), require(script.Parent.QuestService)
local StatusEffectService, SurgeBoonService =
	require(script.Parent.StatusEffectService), require(script.Parent.SurgeBoonService)

local OwnerAdminService = {}
local RATE_LIMIT, WINDOW_SECONDS, GOD_TICK = 12, 1.0, 0.25
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local godModeUsers: { [number]: boolean } = {}
local connections: { RBXScriptConnection } = {}
local godAccum, initialized = 0, false

local function isAuthorized(player: Player): boolean
	return OwnerAdminRules.isAuthorized(player.UserId, game.CreatorId, RunService:IsStudio())
end
local function isRateLimited(userId: number): boolean
	local now, entry = os.clock(), requestCounts[userId]
	if not entry or now >= entry.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	entry.count += 1
	return entry.count > RATE_LIMIT
end
local function ensureAdminRemote(): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("AdminRemotes")
	if not folder or not folder:IsA("Folder") then
		local created = Instance.new("Folder")
		created.Name, created.Parent = "AdminRemotes", ReplicatedStorage
		folder = created
	end
	local existing = folder:FindFirstChild("AdminCommandRequest")
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name, remote.Parent = "AdminCommandRequest", folder
	return remote
end

local function refillPlayerVitals(player: Player, keepCooldowns: boolean?): ()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum.Health = hum.MaxHealth
	end
	if keepCooldowns then
		CombatService.refillManaOnly(player)
	else
		CombatService.refillPlayer(player)
	end
end

local function unlockAllAndSync(player: Player, profile: any, equipped: string): ()
	for _, elem in OwnerAdminRules.ELEMENTS do
		profile.UnlockedElements[elem] = true
	end
	MasteryService.syncFullSnapshot(player, equipped, nil)
	PlayerDataService.syncClient(player)
end

local function runProgressionAction(player: Player, action: string, arg: any): boolean
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return false
	end
	local equipped = CombatProgressionBridge.getEquippedElement(player)
	if action == "UnlockAllElements" then
		unlockAllAndSync(player, profile, equipped)
		return true
	elseif action == "EquipElement" and typeof(arg) == "string" then
		profile.UnlockedElements[arg] = true
		CombatProgressionBridge.forceEquipElement(player, arg)
		return true
	elseif action == "GrantResources" then
		PlayerDataService.addEssences(player, 10000)
		for _, tier in { "Basic", "Intermediate", "Master", "Arcane" } do
			PlayerDataService.addRunes(player, tier, 50)
		end
		PlayerDataService.syncClient(player)
		return true
	elseif action == "SetPityNearGuarantee" then
		profile.PityCounter = 9
		PlayerDataService.syncClient(player)
		return true
	end
	return false
end

local function runMasteryAndQuestAction(player: Player, action: string): boolean
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return false
	end
	local equipped = CombatProgressionBridge.getEquippedElement(player)
	if action == "MaxMasteryCurrent" then
		profile.Mastery[equipped] = 4900
		MasteryService.syncFullSnapshot(player, equipped, nil)
		return true
	elseif action == "StepMasteryRank" then
		local curLevel = MasteryFusionMath.computeMasteryLevel(profile.Mastery[equipped] or 1)
		profile.Mastery[equipped] = OwnerAdminRules.nextMasteryRankXp(curLevel)
		MasteryService.syncFullSnapshot(player, equipped, nil)
		return true
	elseif action == "CompleteQuests" then
		QuestService.recordAction(player, "Cast", 15)
		QuestService.recordAction(player, "Damage", 500)
		QuestService.recordAction(player, "Reaction", 20)
		return true
	end
	return false
end

local function spawnTestDropsNearPlayer(player: Player): ()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local basePos = (root and root:IsA("BasePart")) and root.Position or Vector3.new(0, 3, 0)
	ArenaDropService.spawnDrop("Essences", 50, basePos + Vector3.new(-4, 0, -6))
	ArenaDropService.spawnDrop("BasicRune", 10, basePos + Vector3.new(0, 0, -6))
	ArenaDropService.spawnDrop("ManaCrystal", 30, basePos + Vector3.new(4, 0, -6))
end

local function runCombatAction(player: Player, action: string): ()
	if action == "RefillVitals" then
		refillPlayerVitals(player)
	elseif action == "ToggleGodMode" then
		local nextState = godModeUsers[player.UserId] ~= true
		godModeUsers[player.UserId] = nextState and true or nil
		player:SetAttribute("MageiaAdminGodMode", nextState)
		if nextState then
			refillPlayerVitals(player, true)
		end
	elseif action == "TriggerSurgeBoon" then
		SurgeBoonService.offerBoons(player, "FreeArena")
	elseif action == "ApplyTestStun" then
		StatusEffectService.applyStatus(player, "Stun", 1.5, 1)
		CombatService.syncPlayerState(player)
	elseif action == "SpawnAllDrops" then
		spawnTestDropsNearPlayer(player)
	end
end

local function handleAdminCommand(player: Player, payload: any): ()
	if not isAuthorized(player) or isRateLimited(player.UserId) or typeof(payload) ~= "table" then
		return
	end
	local action = payload.action
	local magnitude = typeof(action) == "string" and #action or 0
	if magnitude == 0 or magnitude > 32 or magnitude ~= magnitude then
		return
	end
	local ok = OwnerAdminRules.validateCommand(action, payload.arg)
	if not ok or runProgressionAction(player, action, payload.arg) or runMasteryAndQuestAction(player, action) then
		return
	end
	runCombatAction(player, action)
end

local function tagAdminPlayer(player: Player): ()
	if isAuthorized(player) then
		player:SetAttribute("MageiaIsAdmin", true)
	end
end
local function stepGodMode(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	godAccum += dt
	if godAccum < GOD_TICK then
		return
	end
	godAccum = 0
	for userId in godModeUsers do
		local player = Players:GetPlayerByUserId(userId)
		if player then
			refillPlayerVitals(player, true)
		else
			godModeUsers[userId] = nil
		end
	end
end
local function cleanup(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(requestCounts)
	table.clear(godModeUsers)
	initialized = false
end
function OwnerAdminService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remote = ensureAdminRemote()
	connections[#connections + 1] = remote.OnServerEvent:Connect(function(player: Player, payload: any)
		if typeof(payload) == "table" then
			handleAdminCommand(player, payload)
		end
	end)
	connections[#connections + 1] = Players.PlayerAdded:Connect(tagAdminPlayer)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		requestCounts[player.UserId], godModeUsers[player.UserId] = nil, nil
	end)
	connections[#connections + 1] = RunService.Heartbeat:Connect(stepGodMode)
	for _, player in Players:GetPlayers() do
		tagAdminPlayer(player)
	end
	script.Destroying:Once(cleanup)
end

return table.freeze(OwnerAdminService)
