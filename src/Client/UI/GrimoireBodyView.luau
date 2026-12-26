--!strict
-- Libro Vivo doble hoja dibujada a mano: marcadores I..VII, hoja derecha (ramas + lore) y lomo sutil.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local GrimoireRankStyle = require(script.Parent.GrimoireRankStyle)
local GrimoireSpreadLeft = require(script.Parent.GrimoireSpreadLeft)
local GrimoireBodyView = {}

export type CenterRefs = GrimoireSpreadLeft.CenterRefs
export type BranchDef = { Label: string, Id: string, Stat: string, Fill: number, Accent: string }
export type BranchActions = { OnSelect: (string) -> (), OnEquip: () -> (), Cleanups: { () -> () } }
export type RibbonHandlers = { OnPick: (string) -> (), OnStep: (number) -> () }

local function branchInk(key: string): Color3
	if key == "HealthFill" then
		return UITheme.WaxSealCrimson
	elseif key == "RunicCrystal" then
		return UITheme.ManaFill
	end
	return UITheme.InkGold
end
local function makeRibbonTab(bar: Frame, index: number, elem: string): (TextButton, Frame, TextLabel)
	local pal, btn = UITheme.getElementPalette(elem), Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = string.upper(elem) .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale(0.115 + (index - 1) * 0.111, 0.08), UDim2.fromScale(0.105, 0.84)
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel, btn.ZIndex, btn.Parent =
		UITheme.LeatherCover, 0.05, 0, 5, bar
	MagitecKit.applyCorner(btn, UDim.new(0.18, 0))
	MagitecKit.applyBevelStroke(btn, pal.Primary, 1.4, nil)
	local badge = MagitecKit.createAtlasBadge(btn, SpriteAtlasCatalog.emblem(elem), UDim2.fromScale(0.24, 0.5), 0.62)
	badge.ZIndex = 6
	local cap = ModalKit.makeLabel(btn, "Caption", 10)
	cap.Position, cap.Size, cap.ZIndex = UDim2.fromScale(0.46, 0.10), UDim2.fromScale(0.50, 0.80), 6
	cap.FontFace, cap.Text, cap.TextColor3, cap.TextXAlignment =
		UITheme.FontDisplay, Themes.get(elem).PageNum, UITheme.SheenLight, Enum.TextXAlignment.Center
	local ind = Instance.new("Frame")
	ind.Name, ind.BorderSizePixel, ind.ZIndex = "ActiveBar", 0, 7
	ind.Position, ind.Size, ind.BackgroundColor3, ind.Visible, ind.Parent =
		UDim2.fromScale(0.08, 0.88), UDim2.fromScale(0.84, 0.12), UITheme.FiligreeGold, index == 1, btn
	btn:SetAttribute("ElementId", elem)
	return btn, ind, cap
end
local function addArrowsAndFolio(surface: Frame, bar: Frame, onStep: (number) -> (), cleanups: { () -> () }): TextLabel
	for _, entry in { { "<", 0.04, -1 }, { ">", 0.895, 1 } } do
		local d = entry[3] :: number
		local spec = {
			text = entry[1],
			x = entry[2],
			y = 0.08,
			width = 0.065,
			height = 0.84,
			accent = UITheme.FiligreeGold,
			onClick = function()
				onStep(d)
			end,
		}
		ModalKit.addButton(bar, spec, cleanups)
	end
	local folio = ModalKit.makeLabel(surface, "FolioLabel", 10)
	folio.Position, folio.Size, folio.FontFace, folio.ZIndex =
		UDim2.fromScale(0.32, 0.962), UDim2.fromScale(0.36, 0.036), UITheme.FontDisplay, 9
	folio.TextColor3, folio.TextXAlignment = UITheme.FiligreeGold, Enum.TextXAlignment.Center
	folio.BackgroundColor3, folio.BackgroundTransparency = UITheme.BackgroundDeep, 0.18
	MagitecKit.applyCorner(folio, UDim.new(0.25, 0))
	MagitecKit.applyBevelStroke(folio, UITheme.DivineGoldDark, 1.1, nil)
	folio.Text = "PAGE I / VII  ·  FIRE"
	return folio
end
function GrimoireBodyView.buildRibbonBar(
	surface: Frame,
	elements: { string },
	handlers: RibbonHandlers,
	cleanups: { () -> () }
)
	local bar = Instance.new("Frame")
	bar.Name, bar.BackgroundTransparency, bar.ZIndex = "ElementRail", 1, 5
	bar.Position, bar.Size, bar.Parent = UDim2.fromScale(0, 0.098), UDim2.fromScale(1, 0.058), surface
	local folio = addArrowsAndFolio(surface, bar, handlers.OnStep, cleanups)
	local tabBars: { [string]: Frame }, tabCaptions: { [string]: TextLabel } = {}, {}
	for idx, elem in elements do
		local btn, ind, cap = makeRibbonTab(bar, idx, elem)
		cleanups[#cleanups + 1] = UIAnimator.bindInteractiveButton(btn, UITheme.SheenLight, function()
			handlers.OnPick(elem)
		end)
		tabBars[elem], tabCaptions[elem] = ind, cap
	end
	return tabBars, tabCaptions, folio
end
local function makeCardLabels(card: TextButton, branch: BranchDef, accent: Color3): ()
	local badge =
		MagitecKit.createAtlasBadge(card, SpriteAtlasCatalog.branch(branch.Id), UDim2.fromScale(0.5, 0.27), 0.38)
	badge.ZIndex = 6
	local lbl = ModalKit.makeLabel(card, "BranchName", 10)
	lbl.Position, lbl.Size, lbl.FontFace, lbl.ZIndex =
		UDim2.fromScale(0.05, 0.49), UDim2.fromScale(0.90, 0.15), UITheme.FontDisplay, 6
	lbl.TextColor3, lbl.TextXAlignment, lbl.Text = UITheme.InkDark, Enum.TextXAlignment.Center, branch.Label
	local stat = ModalKit.makeLabel(card, "BranchStat", 11)
	stat.Position, stat.Size, stat.FontFace, stat.ZIndex =
		UDim2.fromScale(0.05, 0.65), UDim2.fromScale(0.90, 0.15), UITheme.FontLabel, 6
	stat.TextColor3, stat.TextXAlignment, stat.Text = accent, Enum.TextXAlignment.Center, branch.Stat
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel, track.ZIndex = "Track", 0, 5
	track.Position, track.Size = UDim2.fromScale(0.10, 0.84), UDim2.fromScale(0.80, 0.08)
	track.BackgroundColor3, track.Parent = UITheme.ParchmentShade, card
	local fill = Instance.new("Frame")
	fill.BorderSizePixel, fill.Size, fill.BackgroundColor3, fill.ZIndex, fill.Parent =
		0, UDim2.fromScale(branch.Fill, 1), accent, 6, track
end
local function buildBranchCard(
	parent: Frame,
	idx: number,
	branch: BranchDef,
	onSelect: (string) -> ()
): (UIStroke?, () -> ())
	local accent, card = branchInk(branch.Accent), Instance.new("TextButton")
	card.Name, card.AutoButtonColor, card.Text, card.ZIndex = branch.Id .. "Card", false, "", 5
	card.Position, card.Size = UDim2.fromScale(0.01 + (idx - 1) * 0.333, 0.24), UDim2.fromScale(0.312, 0.35)
	card.BackgroundColor3, card.BackgroundTransparency, card.BorderSizePixel, card.Parent =
		UITheme.ParchmentWarm, 0.22, 0, parent
	MagitecKit.applyCorner(card, UDim.new(0, 4))
	local stroke = MagitecKit.applyBevelStroke(card, UITheme.InkRule, 1.4, nil)
	makeCardLabels(card, branch, accent)
	return stroke, UIAnimator.bindInteractiveButton(card, UITheme.InkGold, function()
		onSelect(branch.Id)
	end)
end
local function makeRightHeader(page: Frame): (TextLabel, TextLabel)
	local lore = ModalKit.makeLabel(page, "LoreQuote", 11)
	lore.Position, lore.Size, lore.FontFace, lore.ZIndex =
		UDim2.fromScale(0.02, 0.01), UDim2.fromScale(0.71, 0.13), UITheme.FontBody, 5
	lore.TextColor3, lore.TextWrapped = UITheme.InkMuted, true
	local pill = ModalKit.makeLabel(page, "AffinityPill", 10)
	pill.Position, pill.Size, pill.FontFace, pill.ZIndex =
		UDim2.fromScale(0.75, 0.02), UDim2.fromScale(0.23, 0.085), UITheme.FontDisplay, 5
	pill.TextColor3, pill.TextXAlignment = UITheme.InkDark, Enum.TextXAlignment.Center
	pill.BackgroundColor3, pill.BackgroundTransparency = UITheme.ParchmentShade, 0.10
	MagitecKit.applyCorner(pill, UDim.new(0.22, 0))
	MagitecKit.applyBevelStroke(pill, UITheme.InkGold, 1.3, nil)
	local hdr = ModalKit.makeLabel(page, "PathHeader", 10)
	hdr.Position, hdr.Size, hdr.FontFace, hdr.ZIndex =
		UDim2.fromScale(0.02, 0.165), UDim2.fromScale(0.96, 0.06), UITheme.FontDisplay, 5
	hdr.TextColor3, hdr.TextXAlignment, hdr.Text =
		UITheme.InkGold, Enum.TextXAlignment.Center, "MASTERY PATHS · MAX ±10%"
	return lore, pill
end
function GrimoireBodyView.buildRightPage(spread: Frame, branches: { BranchDef }, actions: BranchActions)
	local page = Instance.new("Frame")
	page.Name, page.Position, page.Size = "BranchPanel", UDim2.fromScale(0.536, 0.088), UDim2.fromScale(0.362, 0.742)
	page.BackgroundTransparency, page.BorderSizePixel, page.ClipsDescendants, page.ZIndex, page.Parent =
		1, 0, true, 4, spread
	local lore, pill = makeRightHeader(page)
	local strokes: { [string]: UIStroke } = {}
	for idx, branch in branches do
		local st, cl = buildBranchCard(page, idx, branch, actions.OnSelect)
		if st then
			strokes[branch.Id] = st
		end
		actions.Cleanups[#actions.Cleanups + 1] = cl
	end
	local eqSpec = {
		text = "EQUIP FIRE",
		x = 0.04,
		y = 0.845,
		width = 0.92,
		height = 0.125,
		accent = UITheme.WaxSealCrimson,
		onClick = actions.OnEquip,
	}
	local cap = ModalKit.addButton(page, eqSpec, actions.Cleanups):FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		cap.TextColor3 = UITheme.SheenLight
	end
	return page, strokes, (cap and cap:IsA("TextLabel")) and cap or nil, lore, pill
end
function GrimoireBodyView.buildSpread(surface: Frame)
	local spread = Instance.new("Frame")
	spread.Name, spread.BackgroundTransparency, spread.ZIndex = "BookSpread", 1, 4
	spread.Position, spread.Size, spread.Parent = UDim2.fromScale(0, 0.125), UDim2.fromScale(1, 0.875), surface
	local leftPage, refs, chapter, school, wm = GrimoireSpreadLeft.build(spread)
	local spine = GrimoireRankStyle.buildBookSpine(spread)
	spine.Parent, spine.Position, spine.Size = spread, UDim2.fromScale(0.5, 0.07), UDim2.fromScale(0.014, 0.78)
	return spread, refs, leftPage, chapter, school, wm
end

return table.freeze(GrimoireBodyView)
