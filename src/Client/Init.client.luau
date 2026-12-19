--!strict
-- Bootstrap cliente: monta HUD, VFX, Audio, Input, DojoDebugOverlay e ImpactJuice.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Guard local idempotente (ADR-001 / error conocido #14).
if playerGui:FindFirstChild("MageiaRealmsHUD") then
	return
end

local ScreenScaler = require(player.PlayerScripts.Client.UI.ScreenScaler)
local HUDView = require(player.PlayerScripts.Client.UI.HUDView)
local DojoDebugOverlay = require(player.PlayerScripts.Client.UI.DojoDebugOverlay)
local EconomyDockView = require(player.PlayerScripts.Client.UI.EconomyDockView)
local RuneForgeModal = require(player.PlayerScripts.Client.UI.RuneForgeModal)
local VFXController = require(player.PlayerScripts.Client.VFXController)
local ImpactJuiceController = require(player.PlayerScripts.Client.ImpactJuiceController)
local InputController = require(player.PlayerScripts.Client.InputController)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MageiaRealmsHUD"
screenGui.ResetOnSpawn = false
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = playerGui

ScreenScaler.attach(screenGui)
local hud = HUDView.mount(screenGui, "Fire")
DojoDebugOverlay.init(screenGui)
RuneForgeModal.mount(screenGui)
EconomyDockView.mount(screenGui, function()
	RuneForgeModal.setVisible(true)
end)
VFXController.init()
ImpactJuiceController.init()
InputController.init(hud)
