--!strict
-- Punto de entrada del servidor: inicializa remotos, combate, profundidad M4, Surge Boons y economía M5.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Rojo genera dos copias del bootstrap (Init y contenedor); solo ejecuta una.
if ServerScriptService:GetAttribute("MageiaServerReady") then
	return
end
ServerScriptService:SetAttribute("MageiaServerReady", true)

local SpellRequestService = require(ServerScriptService.Server.SpellRequestService)
local CombatService = require(ServerScriptService.Server.CombatService)
local CombatDepthService = require(ServerScriptService.Server.CombatDepthService)
local TrainingDummyService = require(ServerScriptService.Server.TrainingDummyService)
local SurgeBoonService = require(ServerScriptService.Server.SurgeBoonService)
local PlayerDataService = require(ServerScriptService.Server.PlayerDataService)
local ArenaDropService = require(ServerScriptService.Server.ArenaDropService)
local RuneForgeService = require(ServerScriptService.Server.RuneForgeService)
local QuestService = require(ServerScriptService.Server.QuestService)
local MasteryService = require(ServerScriptService.Server.MasteryService)
local FusionService = require(ServerScriptService.Server.FusionService)

local function ensureRemote(container: Instance, className: string, name: string): ()
	if not container:FindFirstChild(name) then
		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = container
	end
end

local function initializeRemotes(): ()
	local container = ReplicatedStorage:WaitForChild("Remotes")
	local remoteNames = {
		"CastSpellRequest",
		"SelectElementRequest",
		"CombatStateSync",
		"SurgeBoonOffer",
		"SurgeBoonSelect",
		"BasicAttackRequest",
		"EvasiveRequest",
		"DummyTelemetrySync",
		"EconomyStateSync",
		"RuneForgeRequest",
		"RelicRollRequest",
		"DropPickupRequest",
		"QuestStateSync",
		"QuestClaimRequest",
		"MasteryUpgradeRequest",
		"MasteryStateSync",
		"FusionUnlockRequest",
		"FusionStateSync",
	}
	for _, name in remoteNames do
		ensureRemote(container, "RemoteEvent", name)
	end
	ensureRemote(container, "UnreliableRemoteEvent", "ReplicateSpellVFX")
end

initializeRemotes()
CombatService.init()
CombatDepthService.init()
TrainingDummyService.init()
SurgeBoonService.init()
PlayerDataService.init()
ArenaDropService.init()
RuneForgeService.init()
QuestService.init()
MasteryService.init()
FusionService.init()
SpellRequestService.connect(CombatService.handleCastRequest)
