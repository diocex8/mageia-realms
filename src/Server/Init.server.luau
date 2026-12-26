--!strict
-- Punto de entrada del servidor: inicializa remotos, combate, Dojo, VFX prefabs y progresión M5/M7.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Rojo genera dos copias del bootstrap (Init y contenedor); solo ejecuta una.
if ServerScriptService:GetAttribute("MageiaServerReady") then
	return
end
ServerScriptService:SetAttribute("MageiaServerReady", true)

local SpellRequestService = require(ServerScriptService.Server.SpellRequestService)
local CombatStateService = require(ServerScriptService.Server.CombatStateService)
local CombatService = require(ServerScriptService.Server.CombatService)
local CombatDepthService = require(ServerScriptService.Server.CombatDepthService)
local TrainingDummyService = require(ServerScriptService.Server.TrainingDummyService)
local DojoGuardDummy = require(ServerScriptService.Server.DojoGuardDummy)
local SurgeBoonService = require(ServerScriptService.Server.SurgeBoonService)
local PlayerDataService = require(ServerScriptService.Server.PlayerDataService)
local ArenaDropService = require(ServerScriptService.Server.ArenaDropService)
local ArenaDropSpawner = require(ServerScriptService.Server.ArenaDropSpawner)
local RuneForgeService = require(ServerScriptService.Server.RuneForgeService)
local QuestService = require(ServerScriptService.Server.QuestService)
local MasteryService = require(ServerScriptService.Server.MasteryService)
local FusionService = require(ServerScriptService.Server.FusionService)
local CombatProgressionBridge = require(ServerScriptService.Server.CombatProgressionBridge)
local VFXPrefabLoader = require(ServerScriptService.Server.VFXPrefabLoader)
local OwnerAdminService = require(ServerScriptService.Server.OwnerAdminService)
local EthicalShopService = require(ServerScriptService.Server.EthicalShopService)

local function ensureRemote(container: Instance, className: string, name: string): ()
	if not container:FindFirstChild(name) then
		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = container
	end
end

local REMOTE_NAMES = {
	"CastSpellRequest",
	"SelectElementRequest",
	"CombatStateSync",
	"BlockStateRequest",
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
	"ShopPurchaseRequest",
	"ShopEquipCosmeticRequest",
	"ShopStateSync",
}

local function initializeRemotes(): ()
	local container = ReplicatedStorage:WaitForChild("Remotes")
	for _, name in REMOTE_NAMES do
		ensureRemote(container, "RemoteEvent", name)
	end
	ensureRemote(container, "UnreliableRemoteEvent", "ReplicateSpellVFX")
end

initializeRemotes()
VFXPrefabLoader.init()
PlayerDataService.init()
CombatStateService.init()
CombatService.init()
CombatDepthService.init()
TrainingDummyService.init()
DojoGuardDummy.init()
SurgeBoonService.init()
ArenaDropService.init()
ArenaDropSpawner.init()
RuneForgeService.init()
QuestService.init()
MasteryService.init()
FusionService.init()
CombatProgressionBridge.init()
OwnerAdminService.init()
EthicalShopService.init()
SpellRequestService.connect(CombatService.handleCastRequest)
