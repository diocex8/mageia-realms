--!strict
-- Bootstrap cliente: monta HUD, gestor único de modales, VFX, Audio, Input y DojoDebugOverlay.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Guard local idempotente (ADR-001 / error conocido #14).
if playerGui:FindFirstChild("MageiaRealmsHUD") then
	return
end

local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local ScreenScaler = require(player.PlayerScripts.Client.UI.ScreenScaler)
local HUDView = require(player.PlayerScripts.Client.UI.HUDView)
local DojoDebugOverlay = require(player.PlayerScripts.Client.UI.DojoDebugOverlay)
local EconomyDockView = require(player.PlayerScripts.Client.UI.EconomyDockView)
local RuneForgeModal = require(player.PlayerScripts.Client.UI.RuneForgeModal)
local GrimoireModal = require(player.PlayerScripts.Client.UI.GrimoireModal)
local FusionAltarModal = require(player.PlayerScripts.Client.UI.FusionAltarModal)
local VFXController = require(player.PlayerScripts.Client.VFXController)
local ImpactJuiceController = require(player.PlayerScripts.Client.ImpactJuiceController)
local InputController = require(player.PlayerScripts.Client.InputController)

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

RuneForgeModal.mount(screenGui)
GrimoireModal.mount(screenGui, function(elementId: string)
	HUDView.setElement(hud, elementId)
end)
FusionAltarModal.mount(screenGui)

ModalKit.registerModal("GRIMOIRE", GrimoireModal.setVisible)
ModalKit.registerModal("ALTAR", FusionAltarModal.setVisible)
ModalKit.registerModal("SHOP", RuneForgeModal.setVisible)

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
})

VFXController.init()
ImpactJuiceController.init()
InputController.init(hud)
