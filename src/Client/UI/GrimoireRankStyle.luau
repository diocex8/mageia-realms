--!strict
-- 5 escalones Maestría (Lv.1->50), tinta/marca de agua por página (I..VII) y volteo de hoja real.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local GrimoireRankStyle = {}
local activeBookTween: Tween?, activeSpineTween: Tween?, activeFlipTween: Tween? = nil, nil, nil
local turningLeaf: ImageLabel? = nil
local LEAF_IN = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local LEAF_OUT = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

export type RankStyle = { Name: string, Accent: Color3, StrokeThickness: number, SealScale: number }
export type PageThemeRefs = {
	LeftPage: Frame,
	RightPage: Frame,
	ChapterLabel: TextLabel,
	SchoolLabel: TextLabel,
	LoreLabel: TextLabel,
	AffinityPill: TextLabel,
	FolioLabel: TextLabel,
	Watermark: ImageLabel,
	SpineGlow: Frame?,
}

function GrimoireRankStyle.bindTurningLeaf(leaf: ImageLabel?): ()
	turningLeaf = leaf
end
function GrimoireRankStyle.formatLockedReason(elem: string): string
	local recipe = MasteryFusionMath.FUSION_RECIPES[elem]
	if recipe then
		local req = MasteryFusionMath.FUSION_MASTERY_REQUIREMENT
		return string.format(
			"LOCKED · %s+%s Lv.%d · %d Int · %d E",
			recipe.parents[1],
			recipe.parents[2],
			req,
			recipe.runeCost,
			recipe.essenceCost
		)
	end
	return "LOCKED · Unlock this element first"
end
function GrimoireRankStyle.refreshSpellKit(element: string, rows: { TextLabel }, icons: { ImageLabel }): ()
	for slot = 1, 5 do
		local id = element .. "_" .. tostring(slot)
		local row, icon, def = rows[slot], icons[slot], SpellDefinitions[id]
		if row and def then
			row.Text = string.format("%d. %s  (%d DMG · %.1fs)", slot, def.Name, def.Damage, def.Cooldown)
		end
		if icon then
			icon.Visible, icon.ImageColor3 =
				MagitecKit.applySpriteAtlas(icon, SpriteAtlasCatalog.spell(id)), UITheme.SheenLight
		end
	end
end
function GrimoireRankStyle.getRank(level: number): RankStyle
	local lv = math.clamp(math.floor(level), 1, 50)
	if lv >= 50 then
		return { Name = "CELESTIAL", Accent = UITheme.WaxSealCrimson, StrokeThickness = 2.4, SealScale = 0.27 }
	elseif lv >= 40 then
		return { Name = "SOVEREIGN", Accent = UITheme.InkGold, StrokeThickness = 2.2, SealScale = 0.26 }
	elseif lv >= 25 then
		return {
			Name = "ARCHMAGE",
			Accent = UITheme.Elements.Lightning.Primary,
			StrokeThickness = 2.0,
			SealScale = 0.25,
		}
	elseif lv >= 11 then
		return { Name = "ADEPT", Accent = UITheme.ManaFill, StrokeThickness = 1.8, SealScale = 0.24 }
	end
	return { Name = "INITIATE", Accent = UITheme.InkDark, StrokeThickness = 1.4, SealScale = 0.23 }
end
function GrimoireRankStyle.buildBookSpine(surface: Frame): Frame
	local spine = Instance.new("Frame")
	spine.Name, spine.BorderSizePixel, spine.ZIndex = "BookSpine", 0, 5
	spine.AnchorPoint, spine.Position, spine.Size =
		Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.12), UDim2.fromScale(0.014, 0.78)
	spine.BackgroundTransparency, spine.Parent = 1, surface
	local glow = Instance.new("Frame")
	glow.Name, glow.BorderSizePixel, glow.ZIndex = "SpineGlow", 0, 5
	glow.Size, glow.BackgroundColor3, glow.BackgroundTransparency, glow.Parent =
		UDim2.fromScale(1, 1), UITheme.InkGold, 0.82, spine
	return spine
end
function GrimoireRankStyle.buildConstellationSeal(parent: Frame): Frame
	local seal =
		MagitecKit.createAtlasBadge(parent, SpriteAtlasCatalog.emblem("Fire"), UDim2.fromScale(0.5, 0.19), 0.24)
	seal.Name = "ConstellationSeal"
	return seal
end
function GrimoireRankStyle.applyToChamber(rankLabel: TextLabel, seal: Frame, stroke: UIStroke?, level: number): ()
	local style = GrimoireRankStyle.getRank(level)
	rankLabel.Text, rankLabel.TextColor3, seal.Size =
		style.Name, style.Accent, UDim2.fromScale(style.SealScale, style.SealScale)
	local sealStroke = seal:FindFirstChildOfClass("UIStroke")
	if sealStroke then
		sealStroke.Color = style.Accent
	end
	if stroke then
		stroke.Color, stroke.Thickness = style.Accent, style.StrokeThickness
	end
end
function GrimoireRankStyle.applySealElement(seal: Frame, element: string): ()
	local sprite = seal:FindFirstChild("CrestSprite")
	if sprite and sprite:IsA("ImageLabel") then
		MagitecKit.applySpriteAtlas(sprite, SpriteAtlasCatalog.emblem(element))
		sprite.ImageColor3 = UITheme.SheenLight
	end
end
function GrimoireRankStyle.applyElementPageTheme(refs: PageThemeRefs, element: string): ()
	local theme, pal = Themes.get(element), UITheme.getElementPalette(element)
	refs.ChapterLabel.Text, refs.ChapterLabel.TextColor3 = theme.PageNum .. " · " .. theme.CodexTitle, UITheme.InkDark
	refs.SchoolLabel.Text, refs.SchoolLabel.TextColor3 = theme.SchoolTag, UITheme.InkGold
	refs.LoreLabel.Text, refs.LoreLabel.TextColor3 = "“" .. theme.LoreQuote .. "”", UITheme.InkMuted
	refs.AffinityPill.Text, refs.AffinityPill.TextColor3 = theme.AffinityTag, UITheme.InkDark
	local pillStroke = refs.AffinityPill:FindFirstChildOfClass("UIStroke")
	if pillStroke then
		pillStroke.Color = pal.Primary
	end
	refs.FolioLabel.Text = string.format("PAGE %s / VII  ·  %s", theme.PageNum, string.upper(element))
	MagitecKit.applySpriteAtlas(refs.Watermark, SpriteAtlasCatalog.emblem(theme.WatermarkKey))
	refs.Watermark.ImageColor3, refs.Watermark.ImageTransparency = pal.DarkShade, 0.87
	if refs.SpineGlow then
		refs.SpineGlow.BackgroundColor3 = pal.Primary
	end
end
function GrimoireRankStyle.flashBorder(stroke: UIStroke?, element: string): ()
	if not stroke then
		return
	end
	stroke.Color = UITheme.getElementPalette(element).Primary
	task.delay(0.28, function()
		if stroke.Parent then
			stroke.Color = UITheme.FiligreeGold
		end
	end)
end
local function finishLeafTurn(leaf: ImageLabel, dir: number): ()
	if not leaf.Parent then
		return
	end
	leaf.AnchorPoint = Vector2.new(dir >= 0 and 1 or 0, 0)
	TweenService:Create(leaf, LEAF_OUT, { Size = UDim2.fromScale(0.415, 0.81), ImageTransparency = 1 }):Play()
	task.delay(0.19, function()
		if leaf.Parent then
			leaf.Visible = false
		end
	end)
end
local function animateTurningLeaf(dir: number): ()
	local leaf = turningLeaf
	if not leaf then
		return
	end
	if activeFlipTween then
		activeFlipTween:Cancel()
	end
	leaf.AnchorPoint, leaf.Position, leaf.Size =
		Vector2.new(dir >= 0 and 0 or 1, 0), UDim2.fromScale(0.5, 0.045), UDim2.fromScale(0.415, 0.81)
	leaf.ImageTransparency, leaf.Visible = 0.04, true
	activeFlipTween =
		TweenService:Create(leaf, LEAF_IN, { Size = UDim2.fromScale(0.015, 0.81), ImageTransparency = 0.12 })
	activeFlipTween:Play()
	task.delay(0.16, finishLeafTurn, leaf, dir)
end
function GrimoireRankStyle.playPageFlipVisual(spread: Frame?, element: string, dir: number): ()
	animateTurningLeaf(dir)
	local spineGlow = spread and spread:FindFirstChild("SpineGlow", true)
	if spineGlow and spineGlow:IsA("Frame") then
		spineGlow.BackgroundColor3, spineGlow.BackgroundTransparency = UITheme.getElementPalette(element).Primary, 0.25
		TweenService:Create(
			spineGlow,
			TweenInfo.new(0.36, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.82 }
		):Play()
	end
end
function GrimoireRankStyle.playBookOpen(panel: CanvasGroup, stroke: UIStroke?, element: string): ()
	if activeBookTween then
		activeBookTween:Cancel()
	end
	if activeSpineTween then
		activeSpineTween:Cancel()
	end
	local scale = panel:FindFirstChild("BookOpenScale")
	local uiScale = (scale and scale:IsA("UIScale")) and scale or Instance.new("UIScale")
	uiScale.Name, uiScale.Scale, uiScale.Parent = "BookOpenScale", 0.86, panel
	activeBookTween = TweenService:Create(
		uiScale,
		TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = 1.0 }
	)
	activeBookTween:Play()
	GrimoireRankStyle.flashBorder(stroke, element)
end

script.Destroying:Once(function()
	for _, tw in { activeBookTween, activeSpineTween, activeFlipTween } do
		if tw then
			tw:Cancel()
		end
	end
	activeBookTween, activeSpineTween, activeFlipTween, turningLeaf = nil, nil, nil, nil
end)
return table.freeze(GrimoireRankStyle)
