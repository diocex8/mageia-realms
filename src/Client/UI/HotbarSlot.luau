--!strict
-- Ranura 1:1: Obsidiana + Oro Celestial, cooldown sin texto encimado, ReadyFlash+pop y atenuado sin maná.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local AssetManifest, SpellDefinitions =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.SpellDefinitions)
local RelicSkinDecorator = require(script.Parent.RelicSkinDecorator)

local HotbarSlot = {}
local cooldownTokens = setmetatable({}, { __mode = "k" })
local POP_UP = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local POP_BACK = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
type ElementPalette = { Primary: Color3, SecondaryGlow: Color3, DarkShade: Color3 }

local function styleNode(node: GuiObject, radius: number?, strokeColor: Color3?): ()
	if radius then
		MagitecKit.applyCorner(node, UDim.new(radius, 0))
	end
	if strokeColor then
		MagitecKit.applyBevelStroke(node, strokeColor, UITheme.StrokeThickness, nil)
	end
end
local function makeBox(parent: GuiObject, name: string, size: UDim2, pos: UDim2): Frame
	local frame = Instance.new("Frame")
	frame.Name, frame.BorderSizePixel, frame.Size, frame.Position, frame.Parent = name, 0, size, pos, parent
	return frame
end
local function makeLabel(parent: GuiObject, name: string, size: UDim2, pos: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BorderSizePixel, label.Size, label.Position = name, 0, size, pos
	label.BackgroundTransparency, label.TextScaled, label.Parent = 1, true, parent
	return label
end
local function createSurface(parent: GuiObject, palette: ElementPalette): Frame
	local shadow = makeBox(parent, "DropShadow", UDim2.fromScale(0.86, 0.8), UDim2.fromScale(0.07, 0.19))
	shadow.BackgroundColor3, shadow.BackgroundTransparency, shadow.ZIndex = UITheme.ShadowTint, 0.45, 0
	styleNode(shadow, UITheme.SlotCornerRadius, nil)
	local surface = makeBox(parent, "Surface", UDim2.fromScale(0.86, 0.8), UDim2.fromScale(0.5, 0.54))
	surface.AnchorPoint, surface.BackgroundColor3, surface.ZIndex = Vector2.new(0.5, 0.5), UITheme.SheenLight, 1
	MagitecKit.applyRunicPanel(surface, palette.SecondaryGlow, UDim.new(UITheme.SlotCornerRadius, 0), palette.DarkShade)
	MagitecKit.applyBevelStroke(surface, palette.SecondaryGlow, UITheme.StrokeThickness, palette.Primary)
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
	icon.Name, icon.Size, icon.Position, icon.BackgroundTransparency, icon.ZIndex, icon.Parent =
		"Icon", UDim2.fromScale(0.78, 0.78), UDim2.fromScale(0.11, 0.08), 1, 3, surface
	icon.ScaleType, icon.ImageColor3 = Enum.ScaleType.Fit, UITheme.SheenLight
	local nameLabel = makeLabel(surface, "SpellName", UDim2.fromScale(0.84, 0.54), UDim2.fromScale(0.08, 0.2))
	nameLabel.TextWrapped, nameLabel.FontFace, nameLabel.ZIndex = true, UITheme.FontLabel, 3
	nameLabel.TextColor3, nameLabel.TextStrokeColor3, nameLabel.TextStrokeTransparency =
		UITheme.TextPrimary, UITheme.BackgroundDeep, 0.5
	local textCap = Instance.new("UITextSizeConstraint")
	textCap.MaxTextSize, textCap.Parent = UITheme.FontSizeLabel, nameLabel
end
local function createBadgeAndButton(group: CanvasGroup, slotIndex: number): TextButton
	local badge = makeLabel(group, "KeyBadge", UDim2.fromScale(0.28, 0.24), UDim2.fromScale(0.65, 0.04))
	badge.BackgroundTransparency, badge.BackgroundColor3, badge.Text, badge.FontFace, badge.TextColor3, badge.ZIndex =
		0, UITheme.BackgroundDeep, tostring(slotIndex), UITheme.FontDisplay, UITheme.DivineGold, 6
	styleNode(badge, UITheme.BadgeCornerRadius, UITheme.DivineGold)
	local button = Instance.new("TextButton")
	button.Name, button.Size, button.BackgroundTransparency, button.Text, button.ZIndex, button.Parent =
		"Button", UDim2.fromScale(1, 1), 1, "", 5, group
	return button
end
local function createCooldown(surface: Frame): ()
	local overlay = makeBox(surface, "Cooldown", UDim2.fromScale(1, 0), UDim2.fromScale(0, 1))
	overlay.AnchorPoint, overlay.BackgroundColor3, overlay.BackgroundTransparency, overlay.ZIndex =
		Vector2.new(0, 1), UITheme.BackgroundDeep, 0.32, 4
	styleNode(overlay, UITheme.SlotCornerRadius, nil)
	local cdText = makeLabel(surface, "CooldownText", UDim2.fromScale(0.9, 0.36), UDim2.fromScale(0.05, 0.32))
	cdText.Text, cdText.FontFace, cdText.ZIndex = "", UITheme.FontDisplay, 5
	cdText.TextColor3, cdText.TextStrokeColor3, cdText.TextStrokeTransparency =
		UITheme.TextPrimary, UITheme.BackgroundDeep, 0.30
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
	local def, surface = SpellDefinitions[spellId], group:FindFirstChild("Surface")
	if not def or not surface then
		return
	end
	local icon, hasIcon = surface:FindFirstChild("Icon"), false
	if icon and icon:IsA("ImageLabel") then
		hasIcon = MagitecKit.applySpriteAtlas(icon, SpriteAtlasCatalog.spell(spellId) or AssetManifest.iconFor(spellId))
		icon.ImageColor3 = UITheme.SheenLight
	end
	group:SetAttribute("HasIcon", hasIcon)
	local nameLabel = surface:FindFirstChild("SpellName")
	if nameLabel and nameLabel:IsA("TextLabel") then
		nameLabel.Text, nameLabel.Visible = def.Name, not hasIcon
	end
	local palette = UITheme.getElementPalette(def.Element)
	applyPalette(surface, palette)
	local badge = group:FindFirstChild("KeyBadge")
	if badge and badge:IsA("TextLabel") then
		badge.TextColor3 = palette.SecondaryGlow
		local bStroke = badge:FindFirstChildOfClass("UIStroke")
		if bStroke then
			bStroke.Color = palette.Primary
		end
	end
end
function HotbarSlot.new(parent: GuiObject, slotIndex: number, spellId: string): CanvasGroup
	local palette = UITheme.getElementPalette(SpellDefinitions[spellId].Element)
	local group = Instance.new("CanvasGroup")
	group.Name = "Slot" .. tostring(slotIndex)
	group.BackgroundTransparency = 1
	group.Size, group.ClipsDescendants, group.Parent = UDim2.fromScale(0.184, 0.96), false, parent
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, group
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize, bounds.MaxSize, bounds.Parent = Vector2.new(64, 64), Vector2.new(94, 94), group
	local surface = createSurface(group, palette)
	createContent(surface, palette)
	createCooldown(surface)
	HotbarSlot.setSpell(group, spellId)
	RelicSkinDecorator.applySlotSkin(group)
	local btn = createBadgeAndButton(group, slotIndex)
	group.Destroying:Once(UIAnimator.bindInteractiveButton(btn, UITheme.SheenLight, nil, surface))
	return group
end
local function setCooldownVisual(group: CanvasGroup, label: Instance?, text: string, onCooldown: boolean): ()
	local nameLabel = group:FindFirstChild("SpellName", true)
	if nameLabel and nameLabel:IsA("TextLabel") then
		nameLabel.Visible, nameLabel.TextTransparency = (not onCooldown) and (group:GetAttribute("HasIcon") ~= true), 0
	end
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end
local function playReadyPop(group: CanvasGroup): ()
	local surface = group:FindFirstChild("Surface")
	if not (surface and surface:IsA("GuiObject")) then
		return
	end
	UIAnimator.pulseReady(surface)
	local sc = surface:FindFirstChildOfClass("UIScale")
	if sc then
		local up = TweenService:Create(sc, POP_UP, { Scale = 1.07 })
		up.Completed:Once(function()
			TweenService:Create(sc, POP_BACK, { Scale = 1.0 }):Play()
		end)
		up:Play()
	end
end
local function runCountdown(group: CanvasGroup, label: Instance?, token: number, endAt: number): ()
	task.spawn(function()
		while cooldownTokens[group] == token do
			local left = endAt - os.clock()
			if left <= 0.02 then
				break
			end
			setCooldownVisual(group, label, string.format("%.1fs", left), true)
			task.wait(0.05)
		end
		if cooldownTokens[group] == token then
			setCooldownVisual(group, label, "", false)
			playReadyPop(group)
		end
	end)
end
function HotbarSlot.setCooldown(group: CanvasGroup, remaining: number, totalDuration: number?): ()
	local overlay, label = group:FindFirstChild("Cooldown", true), group:FindFirstChild("CooldownText", true)
	if not overlay or not overlay:IsA("GuiObject") then
		return
	end
	local token = (cooldownTokens[group] or 0) + 1
	cooldownTokens[group] = token
	if remaining <= 0 or remaining ~= remaining then
		UIAnimator.animateCooldownSweep(overlay, 0)
		setCooldownVisual(group, label, "", false)
		return
	end
	local ratio = (totalDuration and totalDuration > 0) and math.clamp(remaining / totalDuration, 0, 1) or 1
	UIAnimator.animateCooldownSweep(overlay, remaining, ratio)
	runCountdown(group, label, token, os.clock() + remaining)
end
function HotbarSlot.setAffordable(group: CanvasGroup, affordable: boolean): ()
	group.GroupTransparency = affordable and 0 or 0.42
end
function HotbarSlot.setKeyLabel(group: CanvasGroup, label: string): ()
	local badge = group:FindFirstChild("KeyBadge")
	if badge and badge:IsA("TextLabel") then
		badge.Text = label
	end
end
function HotbarSlot.ready(group: CanvasGroup): ()
	playReadyPop(group)
end
function HotbarSlot.reject(group: CanvasGroup): ()
	local surface = group:FindFirstChild("Surface")
	if surface and surface:IsA("GuiObject") then
		UIAnimator.shakeRejected(surface)
	end
end
return table.freeze(HotbarSlot)
