--!strict
-- Bootstrap cliente: LoadingScreen -> LobbyMenuView -> HUD Arena + ContextBar, Modales, Keybinds, VFX e Input.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui", 5)
if not playerGui then
	warn("[Mageia] PlayerGui timeout")
	return
end

local function safeInit(label: string, fn: () -> ()): ()
	local ok, err = pcall(fn)
	if not ok then
		warn("[Mageia Init] " .. label .. ": " .. tostring(err))
	end
end

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

-- Guard local idempotente (ADR-001 / error conocido #14).
if playerGui:FindFirstChild("MageiaRealmsHUD") then
	return
end

local ClientFolder = player.PlayerScripts.Client
local UIFolder = ClientFolder.UI
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local ScreenScaler, LoadingScreen = require(UIFolder.ScreenScaler), require(UIFolder.LoadingScreen)
local LobbyMenuView, ArenaContextBar = require(UIFolder.LobbyMenuView), require(UIFolder.ArenaContextBar)
local HUDView, DojoDebugOverlay = require(UIFolder.HUDView), require(UIFolder.DojoDebugOverlay)
local EconomyDockView, RuneForgeModal = require(UIFolder.EconomyDockView), require(UIFolder.RuneForgeModal)
local EthicalShopModal = require(UIFolder.EthicalShopModal)
local GrimoireModal, FusionAltarModal = require(UIFolder.GrimoireModal), require(UIFolder.FusionAltarModal)
local QuestPopoverView, KeybindModal = require(UIFolder.QuestPopoverView), require(UIFolder.KeybindModal)
local SurgeBoonBar, OwnerAdminModal = require(UIFolder.SurgeBoonBar), require(UIFolder.OwnerAdminModal)
local VFXController, ImpactJuiceController =
	require(ClientFolder.VFXController), require(ClientFolder.ImpactJuiceController)
local StatusVisualController, ArenaDropController =
	require(ClientFolder.StatusVisualController), require(ClientFolder.ArenaDropController)
local CharacterAnimationController = require(ClientFolder.CharacterAnimationController)
local CombatCameraController, ClientCombatState =
	require(ClientFolder.CombatCameraController), require(ClientFolder.ClientCombatState)
local CombatDepthController, MobilityController =
	require(ClientFolder.CombatDepthController), require(ClientFolder.MobilityController)
local InputController = require(ClientFolder.InputController)

local loadingHandle = LoadingScreen.mount(playerGui)
LoadingScreen.setProgress(loadingHandle, 0.25)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MageiaRealmsHUD"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = playerGui

ScreenScaler.attach(screenGui)
local hud = HUDView.mount(screenGui, "Fire")
ModalKit.attachBackdrop(screenGui, function(activeModalId: string?)
	EconomyDockView.setActiveTab(activeModalId)
	LobbyMenuView.setRailHidden(activeModalId ~= nil)
end)

local function enterArena(): ()
	ModalKit.closeAll()
	LobbyMenuView.setOpen(false)
	HUDView.setVisible(hud, true)
	ArenaContextBar.setVisible(true)
	EconomyDockView.setVisible(true)
	OwnerAdminModal.setLauncherVisible(true)
end

local function returnToLobby(): ()
	ModalKit.closeAll()
	HUDView.setVisible(hud, false)
	ArenaContextBar.setVisible(false)
	EconomyDockView.setVisible(false)
	OwnerAdminModal.setLauncherVisible(false)
	LobbyMenuView.setOpen(true)
end

RuneForgeModal.mount(screenGui)
EthicalShopModal.mount(screenGui)
GrimoireModal.mount(screenGui, function(elementId: string)
	HUDView.setElement(hud, elementId)
	ClientCombatState.setElement(elementId)
end, function(spells: { string })
	HUDView.setLoadout(hud, spells)
end)
FusionAltarModal.mount(screenGui)
QuestPopoverView.mount(screenGui)
KeybindModal.mount(screenGui)
SurgeBoonBar.mount(screenGui, LobbyMenuView.isOpen)
safeInit("OwnerAdminModal", function()
	OwnerAdminModal.mount(screenGui)
end)

ModalKit.registerModal("GRIMOIRE", GrimoireModal.setVisible)
ModalKit.registerModal("ALTAR", FusionAltarModal.setVisible)
ModalKit.registerModal("FORGE", RuneForgeModal.setVisible)
ModalKit.registerModal("SHOP", EthicalShopModal.setVisible)
ModalKit.registerModal("QUESTS", QuestPopoverView.setVisible)
ModalKit.registerModal("KEYS", KeybindModal.setVisible)
ModalKit.registerModal("ADMIN", OwnerAdminModal.setVisible)

local function toggler(modalId: string): () -> ()
	return function()
		ModalKit.toggleModal(modalId)
	end
end

EconomyDockView.mount(screenGui, {
	OnGrimoire = toggler("GRIMOIRE"),
	OnAltar = toggler("ALTAR"),
	OnForge = toggler("FORGE"),
	OnShop = toggler("SHOP"),
	OnQuests = toggler("QUESTS"),
	OnKeys = toggler("KEYS"),
})

ArenaContextBar.mount(screenGui, {
	OnReturnMenu = returnToLobby,
	OnOpenQuests = toggler("QUESTS"),
	OnCombatStateChanged = EconomyDockView.setCombatMode,
})

LobbyMenuView.mount(screenGui, {
	OnPlayArena = enterArena,
	OnOpenGrimoire = toggler("GRIMOIRE"),
	OnOpenAltar = toggler("ALTAR"),
	OnOpenForge = toggler("FORGE"),
	OnOpenShop = toggler("SHOP"),
	OnOpenKeys = toggler("KEYS"),
})

returnToLobby()
LoadingScreen.setProgress(loadingHandle, 0.55)

safeInit("CharacterAnimationController", CharacterAnimationController.init)
safeInit("CombatCameraController", CombatCameraController.init)
safeInit("MobilityController", function()
	MobilityController.init(CombatDepthController.isStunned, CombatDepthController.triggerEvasive)
end)

local mountedAt = os.clock()
local initReady, preloadReady = false, false
local function tryDismissLoading(): ()
	if not (initReady and preloadReady) or loadingHandle.Dismissed then
		return
	end
	local remaining = math.max(0.18, 0.9 - (os.clock() - mountedAt))
	task.delay(remaining, function()
		if not loadingHandle.Dismissed then
			LoadingScreen.dismiss(loadingHandle)
		end
	end)
end
LoadingScreen.preloadCoreAssets(loadingHandle, function()
	preloadReady = true
	tryDismissLoading()
end)

task.spawn(function()
	safeInit("DojoDebugOverlay", function()
		DojoDebugOverlay.init(screenGui)
	end)
	safeInit("VFXController", VFXController.init)
	safeInit("ImpactJuiceController", ImpactJuiceController.init)
	safeInit("StatusVisualController", function()
		StatusVisualController.init(screenGui)
	end)
	safeInit("ArenaDropController", function()
		ArenaDropController.init(screenGui)
	end)
	safeInit("CombatDepthController", CombatDepthController.init)
	safeInit("InputController", function()
		InputController.init(hud)
	end)
	initReady = true
	tryDismissLoading()
end)

local ClientHealthBinder = require(ClientFolder.ClientHealthBinder)
ClientHealthBinder.bind(player, screenGui, function(ratio: number, maxHp: number?)
	HUDView.updateHealth(hud, ratio, maxHp)
end)
