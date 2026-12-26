--!strict
-- Hoja izquierda dibujada a mano del Libro Vivo: tinta sepia sobre pergamino crema + iconos 1:1.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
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

local function addInkRule(parent: Frame, y: number, thicknessPx: number?): Frame
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel, rule.ZIndex = "InkRule", 0, 4
	rule.Position, rule.Size = UDim2.fromScale(0.02, y), UDim2.new(0.96, 0, 0, thicknessPx or 1)
	rule.BackgroundColor3, rule.BackgroundTransparency, rule.Parent = UITheme.InkRule, 0.25, parent
	return rule
end
local function makeInkLabel(parent: Frame, name: string, rect: { number }, maxPx: number): TextLabel
	local lbl = ModalKit.makeLabel(parent, name, maxPx)
	lbl.Position, lbl.Size, lbl.ZIndex = UDim2.fromScale(rect[1], rect[2]), UDim2.fromScale(rect[3], rect[4]), 5
	lbl.TextColor3, lbl.TextXAlignment = UITheme.InkDark, Enum.TextXAlignment.Center
	return lbl
end
function GrimoireSpreadLeft.styleParchment(page: Frame): ()
	page.BackgroundTransparency, page.BorderSizePixel = 1, 0
end
local function makeXpTrack(parent: Frame): Frame
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel, track.ZIndex = "XpTrack", 0, 4
	track.Position, track.Size = UDim2.fromScale(0.08, 0.87), UDim2.fromScale(0.84, 0.08)
	track.BackgroundColor3, track.BackgroundTransparency, track.Parent = UITheme.ParchmentShade, 0.15, parent
	MagitecKit.applyBevelStroke(track, UITheme.InkRule, 1, nil)
	local fill = Instance.new("Frame")
	fill.Name, fill.BorderSizePixel, fill.ZIndex = "Fill", 0, 5
	fill.Size, fill.BackgroundColor3, fill.Parent = UDim2.fromScale(0.15, 1), UITheme.InkGold, track
	return fill
end
local function buildCrestChamber(page: Frame): (Frame, TextLabel, TextLabel, TextLabel, TextLabel, Frame, Frame)
	local crest = Instance.new("Frame")
	crest.Name, crest.BackgroundTransparency, crest.BorderSizePixel, crest.ZIndex = "CircleChamber", 1, 0, 4
	crest.Position, crest.Size, crest.Parent = UDim2.fromScale(0.02, 0.155), UDim2.fromScale(0.96, 0.345), page
	addInkRule(crest, 0, 1)
	local seal = GrimoireRankStyle.buildConstellationSeal(crest)
	seal.Position, seal.Size, seal.ZIndex = UDim2.fromScale(0.5, 0.19), UDim2.fromScale(0.24, 0.24), 5
	local rankLbl = makeInkLabel(crest, "RankLabel", { 0.04, 0.36, 0.92, 0.14 }, 11)
	rankLbl.FontFace = UITheme.FontDisplay
	local lvlLbl = makeInkLabel(crest, "MasteryLevel", { 0.04, 0.49, 0.92, 0.17 }, 15)
	lvlLbl.FontFace, lvlLbl.TextColor3 = UITheme.FontDisplay, UITheme.InkGold
	lvlLbl.Text = "LV. 1 / " .. tostring(MasteryFusionMath.MAX_MASTERY_LEVEL)
	local tierLbl = makeInkLabel(crest, "CircleTier", { 0.04, 0.65, 0.92, 0.11 }, 9)
	tierLbl.FontFace, tierLbl.TextColor3, tierLbl.Text =
		UITheme.FontLabel, UITheme.InkMuted, "CIRCLE TIER 1 · AURA LOCKED"
	local tip = makeInkLabel(crest, "LockedTooltip", { 0.02, 0.74, 0.96, 0.12 }, 9)
	tip.FontFace, tip.TextColor3, tip.TextWrapped, tip.Visible = UITheme.FontLabel, UITheme.WaxSealCrimson, true, false
	local xpFill = makeXpTrack(crest)
	return crest, rankLbl, lvlLbl, tierLbl, tip, seal, xpFill
end
local function makeSpellSlotRow(box: Frame, slot: number): (TextLabel, ImageLabel)
	local cy = 0.22 + (slot - 1) * 0.165
	local frame = Instance.new("Frame")
	frame.Name, frame.AnchorPoint = "IconFrame" .. tostring(slot), Vector2.new(0, 0.5)
	frame.Position, frame.Size = UDim2.fromScale(0.02, cy), UDim2.fromScale(0.115, 0.145)
	frame.BackgroundColor3, frame.BackgroundTransparency, frame.BorderSizePixel, frame.ZIndex, frame.Parent =
		UITheme.InkDark, 0.12, 0, 5, box
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, frame
	MagitecKit.applyCorner(frame, UDim.new(0.20, 0))
	MagitecKit.applyBevelStroke(frame, UITheme.InkGold, 1.1, nil)
	local icon = Instance.new("ImageLabel")
	icon.Name, icon.AnchorPoint, icon.Position, icon.Size =
		"SpellIcon" .. tostring(slot), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.88, 0.88)
	icon.BackgroundTransparency, icon.ScaleType, icon.ImageColor3, icon.ZIndex, icon.Visible, icon.Parent =
		1, Enum.ScaleType.Fit, UITheme.SheenLight, 6, false, frame
	local row = ModalKit.makeLabel(box, "SpellRow" .. tostring(slot), 11)
	row.AnchorPoint, row.Position, row.Size, row.ZIndex =
		Vector2.new(0, 0.5), UDim2.fromScale(0.145, cy), UDim2.fromScale(0.835, 0.135), 5
	row.FontFace, row.TextColor3, row.TextXAlignment = UITheme.FontLabel, UITheme.InkDark, Enum.TextXAlignment.Left
	return row, icon
end
local function buildKitBox(page: Frame): ({ TextLabel }, { ImageLabel })
	local box = Instance.new("Frame")
	box.Name, box.BackgroundTransparency, box.BorderSizePixel, box.ZIndex = "SpellKitBox", 1, 0, 4
	box.Position, box.Size, box.Parent = UDim2.fromScale(0.02, 0.515), UDim2.fromScale(0.96, 0.47), page
	addInkRule(box, 0, 1)
	local title = ModalKit.makeLabel(box, "KitTitle", 10)
	title.Position, title.Size, title.ZIndex = UDim2.fromScale(0.02, 0.03), UDim2.fromScale(0.96, 0.11), 5
	title.FontFace, title.TextColor3, title.TextXAlignment =
		UITheme.FontDisplay, UITheme.InkGold, Enum.TextXAlignment.Left
	title.Text = "SPELL KIT · HANDWRITTEN CODEX"
	local rows: { TextLabel }, icons: { ImageLabel } = {}, {}
	for slot = 1, 5 do
		rows[slot], icons[slot] = makeSpellSlotRow(box, slot)
	end
	return rows, icons
end
local function makePageHeader(page: Frame): (TextLabel, TextLabel, ImageLabel)
	local wm = Instance.new("ImageLabel")
	wm.Name, wm.BackgroundTransparency, wm.ScaleType, wm.ZIndex = "WatermarkSigil", 1, Enum.ScaleType.Fit, 3
	wm.AnchorPoint, wm.Position, wm.Size, wm.ImageTransparency, wm.Parent =
		Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.48), UDim2.fromScale(0.68, 0.68), 0.87, page
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, wm
	local ch = ModalKit.makeLabel(page, "ChapterLabel", 15)
	ch.Position, ch.Size, ch.FontFace, ch.TextColor3, ch.ZIndex =
		UDim2.fromScale(0.02, 0.01), UDim2.fromScale(0.96, 0.08), UITheme.FontDisplay, UITheme.InkDark, 5
	local sc = ModalKit.makeLabel(page, "SchoolLabel", 9)
	sc.Position, sc.Size, sc.FontFace, sc.TextColor3, sc.ZIndex =
		UDim2.fromScale(0.02, 0.092), UDim2.fromScale(0.96, 0.048), UITheme.FontLabel, UITheme.InkGold, 5
	return ch, sc, wm
end
function GrimoireSpreadLeft.build(spread: Frame): (Frame, CenterRefs, TextLabel, TextLabel, ImageLabel)
	local page = Instance.new("Frame")
	page.Name, page.Position, page.Size = "LeftPage", UDim2.fromScale(0.112, 0.088), UDim2.fromScale(0.354, 0.720)
	page.BackgroundTransparency, page.BorderSizePixel, page.ClipsDescendants, page.ZIndex, page.Parent =
		1, 0, true, 4, spread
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
	GrimoireRankStyle.applyToChamber(refs.RankLabel, refs.SealFrame, refs.CrestStroke, lv)
	GrimoireRankStyle.applySealElement(refs.SealFrame, elem)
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
function GrimoireSpreadLeft.mountBookArtwork(surface: Frame): ()
	local book = Instance.new("ImageLabel")
	book.Name, book.BackgroundTransparency, book.ScaleType = "BookIllustration", 1, Enum.ScaleType.Stretch
	book.Position, book.Size, book.ZIndex = UDim2.fromScale(0, 0.125), UDim2.fromScale(1, 0.875), 2
	book.Image, book.Parent = Themes.OpenBookTexture, surface
	local leaf = Instance.new("ImageLabel")
	leaf.Name, leaf.BackgroundTransparency, leaf.ScaleType = "TurningLeafOverlay", 1, Enum.ScaleType.Stretch
	leaf.Position, leaf.Size, leaf.ZIndex, leaf.Visible =
		UDim2.fromScale(0.5, 0.165), UDim2.fromScale(0.415, 0.71), 8, false
	leaf.Image, leaf.Parent = Themes.TurningLeafTexture, surface
	GrimoireRankStyle.bindTurningLeaf(leaf)
end
function GrimoireSpreadLeft.stripShellBackdrop(root: CanvasGroup, surfaceName: string?): ()
	local surf = root:FindFirstChild(surfaceName or "Surface")
	if not (surf and surf:IsA("GuiObject")) then
		return
	end
	surf.BackgroundTransparency = 1
	local grad, st = surf:FindFirstChild("SurfaceGradient"), surf:FindFirstChildOfClass("UIStroke")
	if grad then
		grad:Destroy()
	end
	if st then
		st:Destroy()
	end
	local pad = surf:FindFirstChild("Content") and surf.Content:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom =
			UDim.new(0, 0), UDim.new(0, 0), UDim.new(0, 0), UDim.new(0, 0)
	end
end

return table.freeze(GrimoireSpreadLeft)
