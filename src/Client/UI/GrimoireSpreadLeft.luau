--!strict
-- Página izquierda ancestral del Libro Vivo Grimorio: cabecera códice, cámara rangos y kit 5 hechizos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local GrimoireRankStyle = require(script.Parent.GrimoireRankStyle)

local GrimoireSpreadLeft = {}
export type CenterRefs = {
	RankLabel: TextLabel,
	LevelLabel: TextLabel,
	TierLabel: TextLabel,
	LockedTooltip: TextLabel,
	SealFrame: Frame,
	CrestStroke: UIStroke?,
	XpFill: Frame,
	KitRows: { TextLabel },
	KitIcons: { ImageLabel },
}

function GrimoireSpreadLeft.styleParchment(page: Frame): ()
	ModalKit.styleSurface(page, UITheme.FiligreeGold)
	local bg = Instance.new("ImageLabel")
	bg.Name, bg.BackgroundTransparency, bg.Size = "ParchmentTex", 1, UDim2.fromScale(1, 1)
	bg.Image, bg.ImageTransparency, bg.ScaleType, bg.ZIndex, bg.Parent =
		Themes.ParchmentTexture, 0.34, Enum.ScaleType.Stretch, 1, page
end
local function makeCenteredLabel(parent: Frame, name: string, y: number, h: number): TextLabel
	local lbl = ModalKit.makeLabel(parent, name, 10)
	lbl.Position, lbl.Size, lbl.TextXAlignment =
		UDim2.fromScale(0.06, y), UDim2.fromScale(0.88, h), Enum.TextXAlignment.Center
	return lbl
end
local function buildCrestChamber(page: Frame): (Frame, TextLabel, TextLabel, TextLabel, TextLabel, Frame, Frame)
	local crest = Instance.new("Frame")
	crest.Name, crest.BackgroundColor3, crest.BorderSizePixel, crest.ZIndex =
		"CircleChamber", UITheme.BackgroundDeep, 0, 3
	crest.Position, crest.Size, crest.Parent = UDim2.fromScale(0.04, 0.155), UDim2.fromScale(0.92, 0.33), page
	ModalKit.styleSurface(crest, UITheme.FiligreeGold)
	local seal = GrimoireRankStyle.buildConstellationSeal(crest)
	local rankLbl = makeCenteredLabel(crest, "RankLabel", 0.25, 0.13)
	rankLbl.FontFace = UITheme.FontDisplay
	local lvlLbl = makeCenteredLabel(crest, "MasteryLevel", 0.38, 0.19)
	lvlLbl.FontFace, lvlLbl.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	lvlLbl.Text = "LV. 1 / " .. tostring(MasteryFusionMath.MAX_MASTERY_LEVEL)
	local tierLbl = makeCenteredLabel(crest, "CircleTier", 0.57, 0.12)
	tierLbl.FontFace, tierLbl.TextColor3, tierLbl.Text =
		UITheme.FontLabel, UITheme.RunicCrystal, "CIRCLE TIER 1 · AURA LOCKED"
	local tip = makeCenteredLabel(crest, "LockedTooltip", 0.69, 0.14)
	tip.FontFace, tip.TextColor3, tip.TextWrapped, tip.Visible = UITheme.FontLabel, UITheme.HealthGlow, true, false
	local xpFill = ModalKit.makeBar(crest, UDim2.fromScale(0.10, 0.85), UDim2.fromScale(0.80, 0.08), UITheme.DivineGold)
	return crest, rankLbl, lvlLbl, tierLbl, tip, seal, xpFill
end
local function buildKitBox(page: Frame): ({ TextLabel }, { ImageLabel })
	local box = Instance.new("Frame")
	box.Name, box.BackgroundColor3, box.BorderSizePixel, box.ZIndex = "SpellKitBox", UITheme.BackgroundDeep, 0, 3
	box.Position, box.Size, box.Parent = UDim2.fromScale(0.04, 0.51), UDim2.fromScale(0.92, 0.455), page
	ModalKit.styleSurface(box, UITheme.StrokeNeutral)
	local title = ModalKit.makeLabel(box, "KitTitle", 10)
	title.Position, title.Size = UDim2.fromScale(0.04, 0.04), UDim2.fromScale(0.92, 0.12)
	title.FontFace, title.TextColor3, title.Text = UITheme.FontDisplay, UITheme.DivineGold, "SPELL KIT PREVIEW"
	local rows: { TextLabel }, icons: { ImageLabel } = {}, {}
	for slot = 1, 5 do
		local y = 0.19 + (slot - 1) * 0.155
		local icon = Instance.new("ImageLabel")
		icon.Name, icon.BackgroundTransparency, icon.ScaleType = "SpellIcon" .. tostring(slot), 1, Enum.ScaleType.Fit
		icon.ImageColor3, icon.ZIndex, icon.Visible, icon.Parent = UITheme.SheenLight, 3, false, box
		icon.Position, icon.Size = UDim2.fromScale(0.03, y - 0.006), UDim2.fromScale(0.095, 0.135)
		local row = ModalKit.makeLabel(box, "SpellRow" .. tostring(slot), 11)
		row.Position, row.Size, row.ZIndex = UDim2.fromScale(0.145, y), UDim2.fromScale(0.82, 0.125), 3
		rows[slot], icons[slot] = row, icon
	end
	return rows, icons
end
local function makePageHeader(page: Frame): (TextLabel, TextLabel, ImageLabel)
	local wm = Instance.new("ImageLabel")
	wm.Name, wm.BackgroundTransparency, wm.ScaleType, wm.ZIndex = "WatermarkSigil", 1, Enum.ScaleType.Fit, 2
	wm.AnchorPoint, wm.Position, wm.Size, wm.ImageTransparency, wm.Parent =
		Vector2.new(0.5, 0.5), UDim2.fromScale(0.82, 0.18), UDim2.fromScale(0.32, 0.32), 0.78, page
	local ch = ModalKit.makeLabel(page, "ChapterLabel", 15)
	ch.Position, ch.Size, ch.FontFace, ch.ZIndex =
		UDim2.fromScale(0.04, 0.028), UDim2.fromScale(0.76, 0.075), UITheme.FontDisplay, 3
	local sc = ModalKit.makeLabel(page, "SchoolLabel", 9)
	sc.Position, sc.Size, sc.FontFace, sc.ZIndex =
		UDim2.fromScale(0.04, 0.098), UDim2.fromScale(0.76, 0.042), UITheme.FontLabel, 3
	return ch, sc, wm
end
function GrimoireSpreadLeft.build(spread: Frame): (Frame, CenterRefs, TextLabel, TextLabel, ImageLabel)
	local page = Instance.new("Frame")
	page.Name, page.Position, page.Size = "LeftPage", UDim2.fromScale(0, 0), UDim2.fromScale(0.486, 1)
	page.BackgroundColor3, page.BorderSizePixel, page.ClipsDescendants, page.Parent =
		UITheme.SheenLight, 0, true, spread
	GrimoireSpreadLeft.styleParchment(page)
	local chapter, school, wm = makePageHeader(page)
	local crest, rankLbl, lvlLbl, tierLbl, tip, seal, xpFill = buildCrestChamber(page)
	local rows, icons = buildKitBox(page)
	local refs: CenterRefs = {
		RankLabel = rankLbl,
		LevelLabel = lvlLbl,
		TierLabel = tierLbl,
		LockedTooltip = tip,
		SealFrame = seal,
		CrestStroke = crest:FindFirstChildOfClass("UIStroke"),
		XpFill = xpFill,
		KitRows = rows,
		KitIcons = icons,
	}
	return page, refs, chapter, school, wm
end
function GrimoireSpreadLeft.refreshCenter(refs: CenterRefs, elem: string, masteryLevel: number, isUnlocked: boolean): ()
	local maxLv = MasteryFusionMath.MAX_MASTERY_LEVEL
	local lv = math.clamp(math.floor(masteryLevel), 1, maxLv)
	refs.LevelLabel.Text = "LV. " .. tostring(lv) .. " / " .. tostring(maxLv)
	GrimoireRankStyle.applyToChamber(refs.RankLabel, refs.SealFrame, refs.CrestStroke, lv, elem)
	refs.XpFill.Size = UDim2.fromScale(math.clamp(lv / maxLv, 0, 1), 1)
	refs.LockedTooltip.Visible = not isUnlocked
	if not isUnlocked then
		refs.LockedTooltip.Text = GrimoireRankStyle.formatLockedReason(elem)
	end
	GrimoireRankStyle.refreshSpellKit(elem, refs.KitRows, refs.KitIcons)
end
function GrimoireSpreadLeft.buildThemeRefs(
	folio: TextLabel,
	spread: Frame,
	pages: { any }
): GrimoireRankStyle.PageThemeRefs
	local sg = spread:FindFirstChild("SpineGlow", true)
	return {
		LeftPage = pages[1],
		RightPage = pages[2],
		ChapterLabel = pages[3],
		SchoolLabel = pages[4],
		LoreLabel = pages[5],
		AffinityPill = pages[6],
		FolioLabel = folio,
		Watermark = pages[7],
		SpineGlow = (sg and sg:IsA("Frame")) and sg or nil,
	}
end

return table.freeze(GrimoireSpreadLeft)
