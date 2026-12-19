--!strict
-- Bootstrap cliente: monta HUD, VFXController e InputController sobre un ScreenGui limpio.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Guard local idempotente (ADR-001 / error conocido #14).
if playerGui:FindFirstChild("MageiaRealmsHUD") then
	return
end

local ScreenScaler = require(player.PlayerScripts.Client.UI.ScreenScaler)
local HUDView = require(player.PlayerScripts.Client.UI.HUDView)
local VFXController = require(player.PlayerScripts.Client.VFXController)
local InputController = require(player.PlayerScripts.Client.InputController)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MageiaRealmsHUD"
screenGui.ResetOnSpawn = false
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = playerGui

ScreenScaler.attach(screenGui)
local hud = HUDView.mount(screenGui, "Fire")
VFXController.init()
InputController.init(hud)
