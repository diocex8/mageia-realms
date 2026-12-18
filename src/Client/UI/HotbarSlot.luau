--!strict
-- Ranura de hechizo 1:1, 3 capas visuales y feedback accesible por cooldown numérico.
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(game.ReplicatedStorage.Shared.UIAnimator)
local AssetManifest = require(game.ReplicatedStorage.Shared.AssetManifest)
local SpellDefinitions = require(game.ReplicatedStorage.Shared.SpellDefinitions)

local HotbarSlot = {}

local function createSurface(parent: GuiObject, palette: { Primary: Color3, SecondaryGlow: Color3 }): Frame
	local surface = Instance.new("Frame")
	surface.Name = "Surface"
	surface.Size = UDim2.fromScale(0.88, 0.88)
	surface.Position = UDim2.fromScale(0.06, 0.06)
	surface.BackgroundColor3 = UITheme.SurfacePanel
	surface.Parent = parent
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 45
	gradient.Color = ColorSequence.new(palette.Primary, palette.SecondaryGlow)
	gradient.Parent = surface
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = UITheme.StrokeThickness
	stroke.Color = palette.SecondaryGlow
	stroke.Parent = surface
	return surface
end

local function createButton(parent: GuiObject): TextButton
	local button = Instance.new("TextButton")
	button.Name = "Button"
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundTransparency = 1
	button.Text = ""
	button.ZIndex = 5
	button.Parent = parent
	return button
end

local function createBadge(parent: GuiObject, slotIndex: number): TextLabel
	local badge = Instance.new("TextLabel")
	badge.Name = "KeyBadge"
	badge.Size = UDim2.fromScale(0.3, 0.24)
	badge.Position = UDim2.fromScale(0.7, -0.1)
	badge.BackgroundColor3 = UITheme.SurfaceElevated
	badge.Text = "[" .. tostring(slotIndex) .. "]"
	badge.FontFace = UITheme.FontLabel
	badge.TextSize = UITheme.FontSizeLabel
	badge.TextColor3 = UITheme.TextPrimary
	badge.TextScaled = true
	badge.ZIndex = 6
	badge.Parent = parent
	return badge
end

local function createCooldown(parent: GuiObject): Frame
	local overlay = Instance.new("Frame")
	overlay.Name = "Cooldown"
	overlay.Size = UDim2.fromScale(1, 0)
	overlay.BackgroundColor3 = UITheme.BackgroundDeep
	overlay.BackgroundTransparency = 0.45
	overlay.ZIndex = 4
	overlay.Parent = parent
	local label = Instance.new("TextLabel")
	label.Name = "CooldownText"
	label.Size = UDim2.fromScale(1, 0.28)
	label.Position = UDim2.fromScale(0, 0.36)
	label.BackgroundTransparency = 1
	label.FontFace = UITheme.FontLabel
	label.TextSize = UITheme.FontSizeLabel
	label.TextColor3 = UITheme.TextPrimary
	label.TextScaled = true
	label.ZIndex = 5
	label.Parent = overlay
	return overlay
end

local function createIcon(surface: Frame, spellId: string): ()
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.fromScale(0.82, 0.82)
	icon.Position = UDim2.fromScale(0.09, 0.09)
	icon.BackgroundTransparency = 1
	icon.ZIndex = 3
	icon.Parent = surface
	local iconId = AssetManifest.iconFor(spellId)
	if iconId ~= "rbxassetid://0" then
		icon.Image = iconId
	end
end

function HotbarSlot.new(parent: GuiObject, slotIndex: number, spellId: string): CanvasGroup
	local def = SpellDefinitions[spellId]
	local palette = UITheme.getElementPalette(def.Element)
	local group = Instance.new("CanvasGroup")
	group.Name = "Slot" .. tostring(slotIndex)
	group.Size = UDim2.fromScale(0.18, 1)
	group.ClipsDescendants = false
	group.Parent = parent
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = group

	local surface = createSurface(group, palette)
	createIcon(surface, spellId)
	createBadge(group, slotIndex)
	createCooldown(group)
	local button = createButton(group)
	local cleanup = UIAnimator.bindInteractiveButton(button, palette.Primary, nil)
	group.Destroying:Once(cleanup)
	return group
end

function HotbarSlot.setCooldown(group: CanvasGroup, remaining: number): ()
	local overlay = group:FindFirstChild("Cooldown")
	if not overlay then
		return
	end
	UIAnimator.animateCooldownSweep(overlay :: GuiObject, remaining)
	local label = overlay:FindFirstChild("CooldownText")
	if label and label:IsA("TextLabel") then
		label.Text = string.format("%.1fs", remaining)
	end
end

function HotbarSlot.ready(group: CanvasGroup): ()
	UIAnimator.pulseReady(group :: GuiObject)
end

function HotbarSlot.reject(group: CanvasGroup): ()
	UIAnimator.shakeRejected(group :: GuiObject)
end

return table.freeze(HotbarSlot)
