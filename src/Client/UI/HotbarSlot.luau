--!strict
-- Ranura 1:1: Obsidiana + Oro Celestial, sombra, acento elemental y cooldown regresivo seguro.
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(game.ReplicatedStorage.Shared.UIAnimator)
local AssetManifest = require(game.ReplicatedStorage.Shared.AssetManifest)
local SpellDefinitions = require(game.ReplicatedStorage.Shared.SpellDefinitions)
local RelicSkinDecorator = require(script.Parent.RelicSkinDecorator)

local HotbarSlot = {}
local cooldownTokens = setmetatable({}, { __mode = "k" })

type ElementPalette = { Primary: Color3, SecondaryGlow: Color3, DarkShade: Color3 }

local function styleNode(node: GuiObject, radius: number?, strokeColor: Color3?): UIStroke?
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(radius, 0)
		corner.Parent = node
	end
	if strokeColor then
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = UITheme.StrokeThickness
		stroke.Color = strokeColor
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = node
		return stroke
	end
	return nil
end

local function addGradient(parent: Instance, name: string, rotation: number, colors: ColorSequence): ()
	local grad = Instance.new("UIGradient")
	grad.Name = name
	grad.Rotation = rotation
	grad.Color = colors
	grad.Parent = parent
end

local function makeBox(parent: GuiObject, name: string, size: UDim2, pos: UDim2): Frame
	local frame = Instance.new("Frame")
	frame.Name, frame.BorderSizePixel, frame.Size, frame.Position = name, 0, size, pos
	frame.Parent = parent
	return frame
end

local function makeLabel(parent: GuiObject, name: string, size: UDim2, pos: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BorderSizePixel, label.Size, label.Position = name, 0, size, pos
	label.BackgroundTransparency, label.TextScaled = 1, true
	label.Parent = parent
	return label
end

local function createSurface(parent: GuiObject, palette: ElementPalette): Frame
	local shadow = makeBox(parent, "DropShadow", UDim2.fromScale(0.86, 0.8), UDim2.fromScale(0.07, 0.19))
	shadow.BackgroundColor3, shadow.BackgroundTransparency, shadow.ZIndex = UITheme.ShadowTint, 0.45, 0
	styleNode(shadow, UITheme.SlotCornerRadius, nil)
	local surface = makeBox(parent, "Surface", UDim2.fromScale(0.86, 0.8), UDim2.fromScale(0.5, 0.54))
	surface.AnchorPoint = Vector2.new(0.5, 0.5)
	surface.BackgroundColor3, surface.ZIndex = UITheme.SheenLight, 1
	local stroke = styleNode(surface, UITheme.SlotCornerRadius, UITheme.TextMuted)
	addGradient(surface, "SurfaceGradient", 135, ColorSequence.new(UITheme.SurfaceElevated, palette.DarkShade))
	if stroke then
		addGradient(stroke, "StrokeGradient", 90, ColorSequence.new(palette.SecondaryGlow, palette.Primary))
	end
	return surface
end

local function createContent(surface: Frame, palette: ElementPalette): ()
	local topGlow = makeBox(surface, "TopGlow", UDim2.fromScale(0.68, 0.03), UDim2.fromScale(0.16, 0.05))
	topGlow.BackgroundColor3, topGlow.BackgroundTransparency, topGlow.ZIndex = UITheme.SheenLight, 0.8, 3
	styleNode(topGlow, 0.5, nil)
	local accent = makeBox(surface, "AccentBar", UDim2.fromScale(0.56, 0.06), UDim2.fromScale(0.22, 0.89))
	accent.BackgroundColor3, accent.ZIndex = palette.Primary, 3
	styleNode(accent, 0.5, nil)
	local icon = Instance.new("ImageLabel")
	icon.Name, icon.Size, icon.Position = "Icon", UDim2.fromScale(0.74, 0.74), UDim2.fromScale(0.13, 0.1)
	icon.BackgroundTransparency, icon.ZIndex = 1, 3
	icon.Parent = surface
	local nameLabel = makeLabel(surface, "SpellName", UDim2.fromScale(0.84, 0.54), UDim2.fromScale(0.08, 0.2))
	nameLabel.TextWrapped, nameLabel.FontFace, nameLabel.ZIndex = true, UITheme.FontLabel, 3
	nameLabel.TextColor3, nameLabel.TextStrokeColor3 = UITheme.TextPrimary, UITheme.BackgroundDeep
	nameLabel.TextStrokeTransparency = 0.5
	local textCap = Instance.new("UITextSizeConstraint")
	textCap.MaxTextSize = UITheme.FontSizeLabel
	textCap.Parent = nameLabel
end

local function createBadgeAndButton(group: CanvasGroup, slotIndex: number): TextButton
	local badge = makeLabel(group, "KeyBadge", UDim2.fromScale(0.28, 0.24), UDim2.fromScale(0.65, 0.04))
	badge.BackgroundTransparency, badge.BackgroundColor3 = 0, UITheme.BackgroundDeep
	badge.Text, badge.FontFace = tostring(slotIndex), UITheme.FontDisplay
	badge.TextColor3, badge.ZIndex = UITheme.DivineGold, 6
	styleNode(badge, UITheme.BadgeCornerRadius, UITheme.DivineGold)
	local button = Instance.new("TextButton")
	button.Name, button.Size = "Button", UDim2.fromScale(1, 1)
	button.BackgroundTransparency, button.Text, button.ZIndex = 1, "", 5
	button.Parent = group
	return button
end

local function createCooldown(surface: Frame): ()
	local overlay = makeBox(surface, "Cooldown", UDim2.fromScale(1, 0), UDim2.fromScale(0, 1))
	overlay.AnchorPoint, overlay.BackgroundColor3 = Vector2.new(0, 1), UITheme.BackgroundDeep
	overlay.BackgroundTransparency, overlay.ZIndex = 0.35, 4
	styleNode(overlay, UITheme.SlotCornerRadius, nil)
	local cdText = makeLabel(surface, "CooldownText", UDim2.fromScale(0.9, 0.34), UDim2.fromScale(0.05, 0.33))
	cdText.Text, cdText.FontFace, cdText.ZIndex = "", UITheme.FontDisplay, 5
	cdText.TextColor3, cdText.TextStrokeColor3 = UITheme.TextPrimary, UITheme.BackgroundDeep
	cdText.TextStrokeTransparency = 0.45
end

local function applyPalette(surface: Instance, palette: ElementPalette): ()
	local surfGrad = surface:FindFirstChild("SurfaceGradient")
	if surfGrad and surfGrad:IsA("UIGradient") then
		surfGrad.Color = ColorSequence.new(UITheme.SurfaceElevated, palette.DarkShade)
	end
	local stroke = surface:FindFirstChildOfClass("UIStroke")
	local strokeGrad = stroke and stroke:FindFirstChild("StrokeGradient")
	if strokeGrad and strokeGrad:IsA("UIGradient") then
		strokeGrad.Color = ColorSequence.new(palette.SecondaryGlow, palette.Primary)
	end
	local accent = surface:FindFirstChild("AccentBar")
	if accent and accent:IsA("Frame") then
		accent.BackgroundColor3 = palette.Primary
	end
end

function HotbarSlot.setSpell(group: CanvasGroup, spellId: string): ()
	local def = SpellDefinitions[spellId]
	local surface = group:FindFirstChild("Surface")
	if not def or not surface then
		return
	end
	local iconId = AssetManifest.iconFor(spellId)
	local hasIcon = iconId ~= "rbxassetid://0"
	local icon = surface:FindFirstChild("Icon")
	if icon and icon:IsA("ImageLabel") then
		icon.Image = ""
		if hasIcon then
			icon.Image = iconId
		end
	end
	local nameLabel = surface:FindFirstChild("SpellName")
	if nameLabel and nameLabel:IsA("TextLabel") then
		nameLabel.Text = def.Name
		nameLabel.Visible = not hasIcon
	end
	applyPalette(surface, UITheme.getElementPalette(def.Element))
end

function HotbarSlot.new(parent: GuiObject, slotIndex: number, spellId: string): CanvasGroup
	local palette = UITheme.getElementPalette(SpellDefinitions[spellId].Element)
	local group = Instance.new("CanvasGroup")
	group.Name = "Slot" .. tostring(slotIndex)
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(0.184, 0.96)
	group.ClipsDescendants = false
	group.Parent = parent
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = group
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize, bounds.MaxSize = Vector2.new(64, 64), Vector2.new(94, 94)
	bounds.Parent = group
	local surface = createSurface(group, palette)
	createContent(surface, palette)
	createCooldown(surface)
	HotbarSlot.setSpell(group, spellId)
	RelicSkinDecorator.applySlotSkin(group)
	local btn = createBadgeAndButton(group, slotIndex)
	group.Destroying:Once(UIAnimator.bindInteractiveButton(btn, UITheme.SheenLight, nil, surface))
	return group
end

function HotbarSlot.setCooldown(group: CanvasGroup, remaining: number): ()
	local overlay = group:FindFirstChild("Cooldown", true)
	if not overlay or not overlay:IsA("GuiObject") then
		return
	end
	UIAnimator.animateCooldownSweep(overlay, remaining)
	local label = group:FindFirstChild("CooldownText", true)
	local token = (cooldownTokens[group] or 0) + 1
	cooldownTokens[group] = token
	local left = remaining
	task.spawn(function()
		while left > 0 and cooldownTokens[group] == token do
			if label and label:IsA("TextLabel") then
				label.Text = string.format("%.1fs", left)
			end
			task.wait(0.1)
			left -= 0.1
		end
		if cooldownTokens[group] == token and label and label:IsA("TextLabel") then
			label.Text = ""
		end
	end)
end

local function animateSurface(group: CanvasGroup, runner: (GuiObject) -> ()): ()
	local surface = group:FindFirstChild("Surface")
	if surface and surface:IsA("GuiObject") then
		runner(surface)
	end
end

function HotbarSlot.ready(group: CanvasGroup): ()
	animateSurface(group, UIAnimator.pulseReady)
end

function HotbarSlot.reject(group: CanvasGroup): ()
	animateSurface(group, UIAnimator.shakeRejected)
end

return table.freeze(HotbarSlot)
