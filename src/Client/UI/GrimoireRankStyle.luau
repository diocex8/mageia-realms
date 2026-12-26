--!strict
-- 5 escalones Maestría (Lv.1->50), temática ancestral por página (I..VII), lomo y volteo Libro Vivo.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local GrimoireRankStyle = {}
local activeBookTween: Tween?, activeSpineTween: Tween?, activeFlipTween: Tween? = nil, nil, nil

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

function GrimoireRankStyle.formatLockedReason(elem: string): string
	local recipe = MasteryFusionMath.FUSION_RECIPES[elem]
	if recipe then
		local reqLv = MasteryFusionMath.FUSION_MASTERY_REQUIREMENT
		return string.format(
			"LOCKED · %s+%s Lv.%d · %d Int · %d E",
			recipe.parents[1],
			recipe.parents[2],
			reqLv,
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
			icon.Visible = MagitecKit.applySpriteAtlas(icon, SpriteAtlasCatalog.spell(id))
			icon.ImageColor3 = UITheme.SheenLight
		end
	end
end

function GrimoireRankStyle.getRank(level: number): RankStyle
	local lv = math.clamp(math.floor(level), 1, 50)
	if lv >= 50 then
		return { Name = "CELESTIAL", Accent = UITheme.RunicCrystal, StrokeThickness = 2.8, SealScale = 0.24 }
	elseif lv >= 40 then
		return { Name = "SOVEREIGN", Accent = UITheme.DivineGold, StrokeThickness = 2.4, SealScale = 0.22 }
	elseif lv >= 25 then
		return {
			Name = "ARCHMAGE",
			Accent = UITheme.Elements.Lightning.Primary,
			StrokeThickness = 2.0,
			SealScale = 0.20,
		}
	elseif lv >= 11 then
		return { Name = "ADEPT", Accent = UITheme.ManaFill, StrokeThickness = 1.8, SealScale = 0.18 }
	end
	return { Name = "INITIATE", Accent = UITheme.TextPrimary, StrokeThickness = 1.4, SealScale = 0.16 }
end

function GrimoireRankStyle.buildBookSpine(surface: Frame): Frame
	local spine = Instance.new("Frame")
	spine.Name, spine.BorderSizePixel, spine.ZIndex = "BookSpine", 0, 5
	spine.AnchorPoint, spine.Position, spine.Size =
		Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.195), UDim2.fromScale(0.018, 0.78)
	spine.BackgroundColor3, spine.Parent = UITheme.LeatherCover, surface
	MagitecKit.applyBevelStroke(spine, UITheme.FiligreeGold, 1.4, UITheme.DivineGoldDark)
	local glow = Instance.new("Frame")
	glow.Name, glow.BorderSizePixel = "SpineGlow", 0
	glow.Size, glow.BackgroundColor3 = UDim2.fromScale(1, 1), UITheme.DivineGold
	glow.BackgroundTransparency, glow.Parent = 0.62, spine
	return spine
end

function GrimoireRankStyle.buildConstellationSeal(parent: Frame): Frame
	local seal =
		MagitecKit.createAtlasBadge(parent, SpriteAtlasCatalog.emblem("Fire"), UDim2.fromScale(0.5, 0.16), 0.20)
	seal.Name = "ConstellationSeal"
	return seal
end

function GrimoireRankStyle.applyToChamber(
	rankLabel: TextLabel,
	seal: Frame,
	chamberStroke: UIStroke?,
	level: number,
	element: string
): ()
	local style = GrimoireRankStyle.getRank(level)
	rankLabel.Text, rankLabel.TextColor3 = style.Name, style.Accent
	seal.Size = UDim2.fromScale(style.SealScale, style.SealScale)
	local sprite = seal:FindFirstChild("CrestSprite")
	if sprite and sprite:IsA("ImageLabel") then
		MagitecKit.applySpriteAtlas(sprite, SpriteAtlasCatalog.emblem(element))
		sprite.ImageColor3 = UITheme.SheenLight
	end
	local sealStroke = seal:FindFirstChildOfClass("UIStroke")
	if sealStroke then
		sealStroke.Color = style.Accent
	end
	if chamberStroke then
		chamberStroke.Color, chamberStroke.Thickness = style.Accent, style.StrokeThickness
	end
end

local function tintPage(page: Frame, primary: Color3, dark: Color3): ()
	local stroke = page:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = primary
	end
	local grad = page:FindFirstChild("SurfaceGradient")
	if grad and grad:IsA("UIGradient") then
		local K = ColorSequenceKeypoint.new
		grad.Color = ColorSequence.new({ K(0, dark), K(0.5, UITheme.ParchmentDark), K(1, UITheme.LeatherCover) })
	end
end

function GrimoireRankStyle.applyElementPageTheme(refs: PageThemeRefs, element: string): ()
	local theme, pal = Themes.get(element), UITheme.getElementPalette(element)
	refs.ChapterLabel.Text = theme.PageNum .. " · " .. theme.CodexTitle
	refs.ChapterLabel.TextColor3 = pal.SecondaryGlow
	refs.SchoolLabel.Text, refs.SchoolLabel.TextColor3 = theme.SchoolTag, pal.Primary
	refs.LoreLabel.Text = "“" .. theme.LoreQuote .. "”"
	refs.AffinityPill.Text, refs.AffinityPill.TextColor3 = theme.AffinityTag, pal.SecondaryGlow
	refs.FolioLabel.Text = string.format("PAGE %s / VII  ·  %s", theme.PageNum, string.upper(element))
	MagitecKit.applySpriteAtlas(refs.Watermark, SpriteAtlasCatalog.emblem(theme.WatermarkKey))
	refs.Watermark.ImageColor3 = pal.Primary
	tintPage(refs.LeftPage, pal.Primary, pal.DarkShade)
	tintPage(refs.RightPage, pal.Primary, pal.DarkShade)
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

function GrimoireRankStyle.playPageFlipVisual(spread: Frame?, element: string, dir: number): ()
	if not spread then
		return
	end
	if activeFlipTween then
		activeFlipTween:Cancel()
	end
	local orig = spread.Position
	local shift = dir >= 0 and 0.018 or -0.018
	spread.Position = UDim2.fromScale(orig.X.Scale + shift, orig.Y.Scale)
	activeFlipTween = TweenService:Create(
		spread,
		TweenInfo.new(0.22, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Position = UDim2.fromScale(0, 0.195) }
	)
	activeFlipTween:Play()
	local spineGlow = spread:FindFirstChild("SpineGlow", true)
	if spineGlow and spineGlow:IsA("Frame") then
		spineGlow.BackgroundColor3, spineGlow.BackgroundTransparency = UITheme.getElementPalette(element).Primary, 0.05
		TweenService:Create(
			spineGlow,
			TweenInfo.new(0.36, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.62 }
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
	activeBookTween, activeSpineTween, activeFlipTween = nil, nil, nil
end)

return table.freeze(GrimoireRankStyle)
