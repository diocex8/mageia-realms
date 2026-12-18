--!strict
-- Bootstrap cliente: monta el HUD estructural de M1 sobre un ScreenGui limpio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- Rojo genera dos copias del bootstrap (Init y contenedor); solo monta una.
if ReplicatedStorage:GetAttribute("MageiaHudMounted") then
	return
end
ReplicatedStorage:SetAttribute("MageiaHudMounted", true)

local ScreenScaler = require(player.PlayerScripts.Client.UI.ScreenScaler)
local HUDView = require(player.PlayerScripts.Client.UI.HUDView)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MageiaRealmsHUD"
screenGui.ResetOnSpawn = false
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = player:WaitForChild("PlayerGui")

ScreenScaler.attach(screenGui)
HUDView.mount(screenGui, "Fire")
