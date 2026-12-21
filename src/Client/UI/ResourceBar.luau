--!strict
-- Barra Compuesto 3 Partes (Bloque 3B): cabecera externa HEALTH/MANA, End-Caps ScaleType.Fit, ticks 25/50/75% y lectura "562 / 720".
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local InteractionMatrixRules = require(ReplicatedStorage.Shared.Logic.InteractionMatrixRules)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local RelicSkinDecorator = require(script.Parent.RelicSkinDecorator)

local ResourceBar = {}
local lastRatios = setmetatable({}, { __mode = "k" })
local maxPools = setmetatable({}, { __mode = "k" })

local function addTextCap(label: TextLabel, maxSize: number): ()
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = maxSize, 5, label
end

local function createExternalHeader(group: GuiObject, labelText: string, isHealth: boolean): ()
	local header = Instance.new("TextLabel")
	header.Name, header.BorderSizePixel, header.BackgroundTransparency = "Label", 0, 1
	header.Position, header.Size = UDim2.fromScale(0.068, 0), UDim2.fromScale(0.45, 0.34)
	header.Text, header.FontFace = string.upper(labelText), UITheme.FontLabel
	header.TextColor3 = isHealth and UITheme.DivineGold or UITheme.RunicCrystal
	header.TextStrokeColor3, header.TextStrokeTransparency = UITheme.ShadowTint, 0.45
	header.TextXAlignment, header.TextScaled, header.ZIndex, header.Parent = Enum.TextXAlignment.Left, true, 5, group
	addTextCap(header, 12)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.Parent = UDim.new(0.01, 0), header
end

local function createSurface(shell: Frame): Frame
	local surface = Instance.new("Frame")
	surface.Name, surface.BorderSizePixel, surface.ZIndex = "Surface", 0, 2
	surface.Position, surface.Size = UDim2.fromScale(0.062, 0.04), UDim2.fromScale(0.876, 0.92)
	surface.BackgroundColor3, surface.Parent = UITheme.SurfacePanel, shell
	MagitecKit.applyRunicPanel(surface, UITheme.DivineGold, UDim.new(0, 3), UITheme.BackgroundDeep)
	return surface
end

local function createTrack(surface: Frame): Frame
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel, track.ClipsDescendants = "Track", 0, true
	track.Position, track.Size = UDim2.fromScale(0.014, 0.12), UDim2.fromScale(0.972, 0.76)
	track.BackgroundColor3, track.ZIndex, track.Parent = UITheme.ShadowTint, 3, surface
	MagitecKit.applyCorner(track, UDim.new(0, 2))
	MagitecKit.createDividerTicks(track)
	return track
end

local function decorateLiquidFill(fill: Frame, color: Color3, order: number): ()
	local isHealth = color == UITheme.HealthFill
	local topGlow = isHealth and UITheme.HealthGlow or UITheme.ManaGlow
	local grad = MagitecKit.applyGlossyFill(fill, topGlow, color, UITheme.BackgroundDeep)
	if grad:IsA("UIGradient") then
		grad.Rotation = 90
	end
	local sheen = Instance.new("Frame")
	sheen.Name, sheen.BorderSizePixel, sheen.ZIndex = "Sheen", 0, order + 1
	sheen.Position, sheen.Size = UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.28)
	sheen.BackgroundColor3, sheen.BackgroundTransparency, sheen.Parent = UITheme.SheenLight, 0.74, fill
	local edge = Instance.new("Frame")
	edge.Name, edge.BorderSizePixel, edge.ZIndex = "RegenEdge", 0, order + 2
	edge.AnchorPoint, edge.Position = Vector2.new(1, 0.5), UDim2.fromScale(1, 0.5)
	edge.Size, edge.BackgroundColor3 = UDim2.fromScale(0.035, 1), UITheme.ManaGlow
	edge.BackgroundTransparency, edge.Parent = 1, fill
end

local function createFill(track: Frame, name: string, color: Color3, order: number): Frame
	local fill = Instance.new("Frame")
	fill.Name, fill.BorderSizePixel, fill.ClipsDescendants = name, 0, true
	fill.Size, fill.BackgroundColor3, fill.ZIndex, fill.Parent = UDim2.fromScale(1, 1), color, order, track
	if name == "Fill" then
		decorateLiquidFill(fill, color, order)
	end
	return fill
end

local function createValueLabel(surface: Frame, initialMax: number): ()
	local value = Instance.new("TextLabel")
	value.Name, value.BorderSizePixel, value.BackgroundTransparency = "ValueText", 0, 1
	value.Position, value.Size = UDim2.fromScale(0.16, 0.04), UDim2.fromScale(0.68, 0.92)
	value.Text = InteractionMatrixRules.formatResourceReadout(initialMax, initialMax, false)
	value.FontFace, value.TextSize = UITheme.FontDisplay, UITheme.FontSizeLabel
	value.TextColor3, value.TextStrokeColor3 = UITheme.TextPrimary, UITheme.ShadowTint
	value.TextStrokeTransparency, value.TextXAlignment = 0.15, Enum.TextXAlignment.Center
	value.TextScaled, value.ZIndex, value.Parent = true, 6, surface
	addTextCap(value, 13)
end

function ResourceBar.new(parent: GuiObject, labelText: string, fillColor: Color3): CanvasGroup
	local isHealth = labelText == "Health"
	local initialMax = isHealth and 100 or 100
	local group = Instance.new("CanvasGroup")
	group.Name = labelText .. "Bar"
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(isHealth and 1.0 or 0.80, 0.48)
	group.Parent = parent
	createExternalHeader(group, labelText, isHealth)
	local shell = Instance.new("Frame")
	shell.Name, shell.BackgroundTransparency, shell.ClipsDescendants = "BarShell", 1, false
	shell.Position, shell.Size, shell.Parent = UDim2.fromScale(0, 0.34), UDim2.fromScale(1, 0.64), group
	MagitecKit.createOrnateBarEndCap(shell, false, AssetManifest.UI.EndCapLeft)
	local surface = createSurface(shell)
	local track = createTrack(surface)
	createFill(track, "GhostFill", UITheme.GhostFill, 3)
	createFill(track, "Fill", fillColor, 4)
	createValueLabel(surface, initialMax)
	MagitecKit.createOrnateBarEndCap(shell, true, AssetManifest.UI.EndCapRight)
	RelicSkinDecorator.applyBarSkin(group, isHealth)
	lastRatios[group], maxPools[group] = 1, initialMax
	group.Destroying:Once(function()
		group:ClearAllChildren()
	end)
	return group
end

local function updateRegenFeedback(group: CanvasGroup, fill: GuiObject, rising: boolean, hitFull: boolean): ()
	local edge, sheen = fill:FindFirstChild("RegenEdge"), fill:FindFirstChild("Sheen")
	local edgeGui = (edge and edge:IsA("GuiObject")) and edge or nil
	local sheenGui = (sheen and sheen:IsA("GuiObject")) and sheen or nil
	UIAnimator.setBarRegenGlow(edgeGui, sheenGui, rising and not hitFull)
	if hitFull then
		local surface = group:FindFirstChild("Surface", true)
		if surface and surface:IsA("GuiObject") then
			UIAnimator.pulseReady(surface)
		end
	end
end

function ResourceBar.update(group: CanvasGroup, ratio: number, color: Color3, maxAmount: number?): ()
	local safeRatio = math.clamp(ratio, 0, 1)
	if typeof(maxAmount) == "number" and maxAmount == maxAmount and maxAmount > 0 then
		maxPools[group] = math.floor(maxAmount + 0.5)
	end
	local pool = maxPools[group] or 100
	local fill, ghost = group:FindFirstChild("Fill", true), group:FindFirstChild("GhostFill", true)
	local value = group:FindFirstChild("ValueText", true)
	local previous = lastRatios[group] or 1
	local rising, hitFull = safeRatio > previous + 1e-4, safeRatio >= 0.999 and previous < 0.999
	lastRatios[group] = safeRatio
	if value and value:IsA("TextLabel") then
		value.Text = InteractionMatrixRules.formatResourceReadout(safeRatio * pool, pool, safeRatio <= 1e-4)
	end
	if fill and fill:IsA("GuiObject") then
		local activeColor = (rising and not hitFull and color == UITheme.ManaFill) and UITheme.ManaGlow or color
		UIAnimator.tweenBarFill(fill, safeRatio, rising and 0.12 or 0.18, activeColor)
		updateRegenFeedback(group, fill, rising, hitFull)
	end
	if ghost and ghost:IsA("GuiObject") then
		local function tweenGhost()
			UIAnimator.tweenBarFill(ghost, safeRatio, rising and 0.14 or 0.35, UITheme.GhostFill)
		end
		if safeRatio < previous then
			task.delay(0.1, tweenGhost)
		else
			tweenGhost()
		end
	end
end

return table.freeze(ResourceBar)
