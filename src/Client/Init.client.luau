--!strict
-- Punto de entrada del cliente: monta la UI desde código, nunca desde plantillas estáticas.

local Players = game:GetService("Players")
local jugador = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "RobloxcitoHUD"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.IgnoreGuiInset = true
gui.Parent = jugador:WaitForChild("PlayerGui")

local escala = Instance.new("UIScale")
escala.Scale = 1
escala.Parent = gui

local tema = require(game.ReplicatedStorage.Shared.UITheme)
local animador = require(game.ReplicatedStorage.Shared.UIAnimator)

local panel = Instance.new("Frame")
panel.Name = "HUDPanel"
panel.Size = UDim2.fromScale(0.32, 0.12)
panel.Position = UDim2.fromScale(0.5, 0.94)
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.BackgroundColor3 = tema.SurfacePanel
panel.Parent = gui

animador.bindInteractiveButton(panel :: GuiButton, tema.getElementPalette("Fire").Primary)
