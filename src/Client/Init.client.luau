--!strict
-- Bootstrap cliente: LoadingScreen -> LobbyMenuView -> HUD Arena + ContextBar, Modales, Keybinds, VFX e Input.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

-- Guard local idempotente (ADR-001 / error conocido #14).
if playerGui:FindFirstChild("MageiaRealmsHUD") then
	return
end

local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local UIFolder = player.PlayerScripts.Client.UI
local ScreenScaler = require(UIFolder.ScreenScaler)
local LoadingScreen = require(UIFolder.LoadingScreen)
local LobbyMenuView = require(UIFolder.LobbyMenuView)
local ArenaContextBar = require(UIFolder.ArenaContextBar)
local HUDView = require(UIFolder.HUDView)
local DojoDebugOverlay = require(UIFolder.DojoDebugOverlay)
local EconomyDockView = require(UIFolder.EconomyDockView)
local RuneForgeModal = require(UIFolder.RuneForgeModal)
local GrimoireModal = require(UIFolder.GrimoireModal)
local FusionAltarModal = require(UIFolder.FusionAltarModal)
local QuestPopoverView = require(UIFolder.QuestPopoverView)
local KeybindModal = require(UIFolder.KeybindModal)
local SurgeBoonBar = require(UIFolder.SurgeBoonBar)
local VFXController = require(player.PlayerScripts.Client.VFXController)
local ImpactJuiceController = require(player.PlayerScripts.Client.ImpactJuiceController)
local StatusVisualController = require(player.PlayerScripts.Client.StatusVisualController)
local ArenaDropController = require(player.PlayerScripts.Client.ArenaDropController)
local CharacterAnimationController = require(player.PlayerScripts.Client.CharacterAnimationController)
local CombatDepthController = require(player.PlayerScripts.Client.CombatDepthController)
local MobilityController = require(player.PlayerScripts.Client.MobilityController)
local InputController = require(player.PlayerScripts.Client.InputController)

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
DojoDebugOverlay.init(screenGui)
ModalKit.attachBackdrop(screenGui, EconomyDockView.setActiveTab)

local function enterArena(): ()
	ModalKit.closeAll()
	LobbyMenuView.setOpen(false)
	HUDView.setVisible(hud, true)
	ArenaContextBar.setVisible(true)
	EconomyDockView.setVisible(true)
end

local function returnToLobby(): ()
	ModalKit.closeAll()
	HUDView.setVisible(hud, false)
	ArenaContextBar.setVisible(false)
	EconomyDockView.setVisible(false)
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

ModalKit.registerModal("GRIMOIRE", GrimoireModal.setVisible)
ModalKit.registerModal("ALTAR", FusionAltarModal.setVisible)
ModalKit.registerModal("SHOP", RuneForgeModal.setVisible)
ModalKit.registerModal("QUESTS", QuestPopoverView.setVisible)
ModalKit.registerModal("KEYS", KeybindModal.setVisible)

EconomyDockView.mount(screenGui, {
	OnGrimoire = function()
		ModalKit.toggleModal("GRIMOIRE")
	end,
	OnAltar = function()
		ModalKit.toggleModal("ALTAR")
	end,
	OnShop = function()
		ModalKit.toggleModal("SHOP")
	end,
	OnQuests = function()
		ModalKit.toggleModal("QUESTS")
	end,
	OnKeys = function()
		ModalKit.toggleModal("KEYS")
	end,
})

ArenaContextBar.mount(screenGui, {
	OnReturnMenu = returnToLobby,
	OnOpenQuests = function()
		ModalKit.toggleModal("QUESTS")
	end,
	OnCombatStateChanged = EconomyDockView.setCombatMode,
})

LobbyMenuView.mount(screenGui, {
	OnPlayArena = enterArena,
	OnOpenGrimoire = function()
		ModalKit.toggleModal("GRIMOIRE")
	end,
	OnOpenAltar = function()
		ModalKit.toggleModal("ALTAR")
	end,
	OnOpenShop = function()
		ModalKit.toggleModal("SHOP")
	end,
	OnOpenKeys = function()
		ModalKit.toggleModal("KEYS")
	end,
})

returnToLobby()

VFXController.init()
ImpactJuiceController.init()
StatusVisualController.init(screenGui)
ArenaDropController.init(screenGui)
CharacterAnimationController.init()
CombatDepthController.init()
MobilityController.init(CombatDepthController.isStunned)
InputController.init(hud)

task.spawn(function()
	task.wait(0.28)
	LoadingScreen.setProgress(loadingHandle, 0.50)
	task.wait(0.28)
	LoadingScreen.setProgress(loadingHandle, 0.75)
	task.wait(0.28)
	LoadingScreen.setProgress(loadingHandle, 1.00)
	task.wait(0.14)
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
			HUDView.updateHealth(hud, 0)
		end
	end
	local function syncHealth()
		if isDead then
			return
		end
		if humanoid.Health <= 0 or humanoid:GetState() == Enum.HumanoidStateType.Dead then
			markDead()
			return
		end
		HUDView.updateHealth(hud, humanoid.Health / math.max(1, humanoid.MaxHealth))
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
