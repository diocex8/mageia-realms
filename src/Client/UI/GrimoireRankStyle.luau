--!strict
-- 5 escalones visuales de Maestría (Lv. 1->50: INITIATE..CELESTIAL), Sello Constelación y animación Libro Vivo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local GrimoireRankStyle = {}
local activeBookTween: Tween? = nil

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
			local uri = AssetManifest.iconFor(id)
			icon.Visible = uri ~= "rbxassetid://0"
			icon.Image = icon.Visible and uri or ""
		end
	end
end

export type RankStyle = {
	Name: string,
	Accent: Color3,
	StrokeThickness: number,
	SealRotation: number,
}

function GrimoireRankStyle.getRank(level: number): RankStyle
	local lv = math.clamp(math.floor(level), 1, 50)
	if lv >= 50 then
		return { Name = "CELESTIAL", Accent = UITheme.RunicCrystal, StrokeThickness = 2.8, SealRotation = 0 }
	elseif lv >= 40 then
		return { Name = "SOVEREIGN", Accent = UITheme.DivineGold, StrokeThickness = 2.4, SealRotation = 30 }
	elseif lv >= 25 then
		return {
			Name = "ARCHMAGE",
			Accent = UITheme.Elements.Lightning.Primary,
			StrokeThickness = 2.0,
			SealRotation = 45,
		}
	elseif lv >= 11 then
		return { Name = "ADEPT", Accent = UITheme.ManaFill, StrokeThickness = 1.8, SealRotation = 22 }
	end
	return { Name = "INITIATE", Accent = UITheme.StrokeNeutral, StrokeThickness = 1.4, SealRotation = 45 }
end

function GrimoireRankStyle.buildConstellationSeal(parent: Frame): Frame
	local seal = Instance.new("Frame")
	seal.Name, seal.AnchorPoint = "ConstellationSeal", Vector2.new(0.5, 0.5)
	seal.Position, seal.Size = UDim2.fromScale(0.5, 0.14), UDim2.fromScale(0.14, 0.14)
	seal.BackgroundColor3, seal.BorderSizePixel, seal.Rotation = UITheme.DivineGold, 0, 45
	seal.Parent = parent
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio, aspect.Parent = 1, seal
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.ApplyStrokeMode, stroke.Parent =
		UITheme.SheenLight, 1.4, Enum.ApplyStrokeMode.Border, seal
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
	seal.BackgroundColor3, seal.Rotation = UITheme.getElementPalette(element).Primary, style.SealRotation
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
	panel.Size = UDim2.fromScale(0.14, 0.58)
	activeBookTween = TweenService:Create(
		panel,
		TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(0.70, 0.58) }
	)
	activeBookTween:Play()
	GrimoireRankStyle.flashBorder(stroke, element)
end

script.Destroying:Once(function()
	if activeBookTween then
		activeBookTween:Cancel()
		activeBookTween = nil
	end
end)

return table.freeze(GrimoireRankStyle)
