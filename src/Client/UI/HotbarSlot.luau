--!strict
-- Ranura de hechizo 1:1, obsidiana limpia + acento elemental en el borde.
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(game.ReplicatedStorage.Shared.UIAnimator)
local AssetManifest = require(game.ReplicatedStorage.Shared.AssetManifest)
local SpellDefinitions = require(game.ReplicatedStorage.Shared.SpellDefinitions)

local HotbarSlot = {}

local function createSurface(parent: GuiObject, palette: { Primary: Color3, SecondaryGlow: Color3 }): Frame
	local surface = Instance.new("Frame")
	surface.Name = "Surface"
	surface.Size = UDim2.fromScale(0.86, 0.82)
	surface.Position = UDim2.fromScale(0.07, 0.14)
	surface.BackgroundColor3 = UITheme.SurfacePanel
	surface.Parent = parent
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(UITheme.SurfacePanel, UITheme.BackgroundDeep)
	gradient.Parent = surface
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = UITheme.StrokeThickness
	stroke.Color = UITheme.DivineGold
	stroke.Parent = surface
	local light = Instance.new("UIGradient")
	light.Rotation = 90
	light.Color = ColorSequence.new(palette.SecondaryGlow, palette.Primary)
	light.Parent = stroke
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
	badge.Size = UDim2.fromScale(0.3, 0.22)
	badge.Position = UDim2.fromScale(0.68, 0.02)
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
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(0.19, 0.95)
	group.ClipsDescendants = false
	group.Parent = parent
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = group
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize = Vector2.new(48, 48)
	bounds.MaxSize = Vector2.new(76, 76)
	bounds.Parent = group

	local surface = createSurface(group, palette)
	createIcon(surface, spellId)
	createBadge(group, slotIndex)
	createCooldown(group)
	local button = createButton(group)
	local cleanup = UIAnimator.bindInteractiveButton(button, palette.Primary, nil, surface)
	group.Destroying:Once(cleanup)
	return group
end

function HotbarSlot.setSpell(group: CanvasGroup, spellId: string): ()
	local def = SpellDefinitions[spellId]
	if not def then
		return
	end
	local palette = UITheme.getElementPalette(def.Element)
	local surface = group:FindFirstChild("Surface")
	local icon = surface and surface:FindFirstChild("Icon")
	if icon and icon:IsA("ImageLabel") then
		local iconId = AssetManifest.iconFor(spellId)
		icon.Image = (iconId ~= "rbxassetid://0") and iconId or ""
	end
	if surface then
		local stroke = surface:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = palette.Primary
		end
	end
end

function HotbarSlot.setCooldown(group: CanvasGroup, remaining: number): ()
	local overlay = group:FindFirstChild("Cooldown")
	if not overlay then
		return
	end
	UIAnimator.animateCooldownSweep(overlay :: GuiObject, remaining)
	local label = overlay:FindFirstChild("CooldownText")
	local left = remaining
	task.spawn(function()
		while left > 0 do
			if label and label:IsA("TextLabel") then
				label.Text = string.format("%.1fs", left)
			end
			task.wait(0.1)
			left -= 0.1
		end
		if label and label:IsA("TextLabel") then
			label.Text = ""
		end
	end)
end

function HotbarSlot.ready(group: CanvasGroup): ()
	local surface = group:FindFirstChild("Surface")
	if surface then
		UIAnimator.pulseReady(surface)
	end
end

function HotbarSlot.reject(group: CanvasGroup): ()
	local surface = group:FindFirstChild("Surface")
	if surface then
		UIAnimator.shakeRejected(surface)
	end
end

return table.freeze(HotbarSlot)
