--!strict
-- 5 escalones visuales de Maestría (Lv.1->50), Sello Constelación, lomo dorado doble página y apertura Libro Vivo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local GrimoireRankStyle = {}
local activeBookTween: Tween? = nil
local activeSpineTween: Tween? = nil

export type RankStyle = {
	Name: string,
	Accent: Color3,
	StrokeThickness: number,
	SealScale: number,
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
	spine.Name, spine.BorderSizePixel = "BookSpine", 0
	spine.Position, spine.Size = UDim2.fromScale(0.582, 0.13), UDim2.fromScale(0.012, 0.86)
	spine.BackgroundColor3, spine.Parent = UITheme.DivineGoldDark, surface
	MagitecKit.applyBevelStroke(spine, UITheme.DivineGold, 1.2, UITheme.DivineGoldDark)
	local glow = Instance.new("Frame")
	glow.Name, glow.BorderSizePixel = "SpineGlow", 0
	glow.Size, glow.BackgroundColor3 = UDim2.fromScale(1, 1), UITheme.DivineGold
	glow.BackgroundTransparency, glow.Parent = 0.65, spine
	return spine
end

function GrimoireRankStyle.buildConstellationSeal(parent: Frame): Frame
	local seal =
		MagitecKit.createAtlasBadge(parent, SpriteAtlasCatalog.emblem("Fire"), UDim2.fromScale(0.5, 0.15), 0.20)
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

function GrimoireRankStyle.flashBorder(stroke: UIStroke?, element: string): ()
	if not stroke then
		return
	end
	stroke.Color = UITheme.getElementPalette(element).Primary
	task.delay(0.26, function()
		if stroke.Parent then
			stroke.Color = UITheme.DivineGold
		end
	end)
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
	uiScale.Name, uiScale.Scale, uiScale.Parent = "BookOpenScale", 0.88, panel
	activeBookTween = TweenService:Create(
		uiScale,
		TweenInfo.new(0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Scale = 1.0 }
	)
	activeBookTween:Play()
	local spineGlow = panel:FindFirstChild("SpineGlow", true)
	if spineGlow and spineGlow:IsA("Frame") then
		spineGlow.BackgroundColor3, spineGlow.BackgroundTransparency = UITheme.getElementPalette(element).Primary, 0.05
		activeSpineTween = TweenService:Create(
			spineGlow,
			TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.68 }
		)
		activeSpineTween:Play()
	end
	GrimoireRankStyle.flashBorder(stroke, element)
end

script.Destroying:Once(function()
	if activeBookTween then
		activeBookTween:Cancel()
		activeBookTween = nil
	end
	if activeSpineTween then
		activeSpineTween:Cancel()
		activeSpineTween = nil
	end
end)

return table.freeze(GrimoireRankStyle)
