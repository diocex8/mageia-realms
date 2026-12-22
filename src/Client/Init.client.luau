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
local GrimoireModal, FusionAltarModal = require(UIFolder.GrimoireModal), require(UIFolder.FusionAltarModal)
local QuestPopoverView, KeybindModal = require(UIFolder.QuestPopoverView), require(UIFolder.KeybindModal)
local SurgeBoonBar, OwnerAdminModal = require(UIFolder.SurgeBoonBar), require(UIFolder.OwnerAdminModal)
local VFXController, ImpactJuiceController =
	require(ClientFolder.VFXController), require(ClientFolder.ImpactJuiceController)
local StatusVisualController, ArenaDropController =
	require(ClientFolder.StatusVisualController), require(ClientFolder.ArenaDropController)
local CharacterAnimationController = require(ClientFolder.CharacterAnimationController)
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
GrimoireModal.mount(screenGui, function(elementId: string)
	HUDView.setElement(hud, elementId)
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
ModalKit.registerModal("SHOP", RuneForgeModal.setVisible)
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
	OnOpenShop = toggler("SHOP"),
	OnOpenKeys = toggler("KEYS"),
})

returnToLobby()
LoadingScreen.setProgress(loadingHandle, 0.55)

safeInit("CharacterAnimationController", CharacterAnimationController.init)
safeInit("MobilityController", function()
	MobilityController.init(CombatDepthController.isStunned)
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
	LoadingScreen.setProgress(loadingHandle, 0.80)
	safeInit("CombatDepthController", CombatDepthController.init)
	safeInit("InputController", function()
		InputController.init(hud)
	end)
	LoadingScreen.setProgress(loadingHandle, 1.00)
	task.wait(0.18)
	LoadingScreen.dismiss(loadingHandle)
end)

local healthConns: { RBXScriptConnection } = {}
local function clearHealthConns(): ()
	for _, conn in healthConns do
		conn:Disconnect()
	end
	table.clear(healthConns)
end

local function attachHumanoidHealth(character: Model, humanoid: Humanoid): ()
	local isDead = false
	local function markDead()
		if not isDead then
			isDead = true
			HUDView.updateHealth(hud, 0, math.max(1, humanoid.MaxHealth))
		end
	end
	local function syncHealth()
		if isDead then
			return
		end
		local maxHp = math.max(1, humanoid.MaxHealth)
		if humanoid.Health <= 0 or humanoid:GetState() == Enum.HumanoidStateType.Dead then
			markDead()
			return
		end
		HUDView.updateHealth(hud, humanoid.Health / maxHp, maxHp)
	end
	syncHealth()
	healthConns[#healthConns + 1] = humanoid.HealthChanged:Connect(syncHealth)
	healthConns[#healthConns + 1] = humanoid.Died:Connect(markDead)
	healthConns[#healthConns + 1] = character.Destroying:Connect(markDead)
	healthConns[#healthConns + 1] = humanoid.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Dead then
			markDead()
		end
	end)
end

local function bindCharacterHealth(character: Model): ()
	clearHealthConns()
	local humanoid = character:WaitForChild("Humanoid", 5)
	if humanoid and humanoid:IsA("Humanoid") then
		attachHumanoidHealth(character, humanoid)
	end
end

if player.Character then
	task.spawn(bindCharacterHealth, player.Character)
end
local respawnConn = player.CharacterAdded:Connect(bindCharacterHealth)
local removeConn = player.CharacterRemoving:Connect(function()
	clearHealthConns()
	HUDView.updateHealth(hud, 0)
end)
screenGui.Destroying:Once(function()
	respawnConn:Disconnect()
	removeConn:Disconnect()
	clearHealthConns()
end)
