--!strict
-- Libro Vivo doble página ancestral: ribbon 7 marcadores, página derecha (ramas + lore) y lomo.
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

local function branchAccent(key: string): Color3
	if key == "HealthFill" then
		return UITheme.HealthFill
	elseif key == "RunicCrystal" then
		return UITheme.RunicCrystal
	end
	return UITheme.DivineGold
end
local function makeRibbonTab(bar: Frame, index: number, elem: string): (TextButton, Frame, TextLabel)
	local pal, btn = UITheme.getElementPalette(elem), Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = string.upper(elem) .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale(0.09 + (index - 1) * 0.118, 0.08), UDim2.fromScale(0.112, 0.84)
	btn.BackgroundColor3, btn.BorderSizePixel, btn.ZIndex, btn.Parent = UITheme.LeatherCover, 0, 4, bar
	ModalKit.styleSurface(btn, pal.Primary)
	MagitecKit.createAtlasBadge(btn, SpriteAtlasCatalog.emblem(elem), UDim2.fromScale(0.16, 0.5), 0.54)
	local cap = ModalKit.makeLabel(btn, "Caption", 9)
	cap.Position, cap.Size = UDim2.fromScale(0.32, 0.12), UDim2.fromScale(0.65, 0.76)
	cap.FontFace, cap.Text, cap.TextColor3 = UITheme.FontDisplay, Themes.get(elem).PageNum, pal.Primary
	local ind = Instance.new("Frame")
	ind.Name, ind.BorderSizePixel, ind.ZIndex = "ActiveBar", 0, 5
	ind.Position, ind.Size, ind.BackgroundColor3, ind.Visible, ind.Parent =
		UDim2.fromScale(0, 0.90), UDim2.fromScale(1, 0.10), UITheme.FiligreeGold, index == 1, btn
	btn:SetAttribute("ElementId", elem)
	return btn, ind, cap
end
local function addArrowsAndFolio(surface: Frame, bar: Frame, onStep: (number) -> (), cleanups: { () -> () }): TextLabel
	for _, entry in { { "<", 0, -1 }, { ">", 0.925, 1 } } do
		local d = entry[3] :: number
		local spec = {
			text = entry[1],
			x = entry[2],
			y = 0.08,
			width = 0.075,
			height = 0.84,
			accent = UITheme.FiligreeGold,
			onClick = function()
				onStep(d)
			end,
		}
		ModalKit.addButton(bar, spec, cleanups)
	end
	local folio = ModalKit.makeLabel(surface, "FolioLabel", 10)
	folio.Position, folio.Size, folio.FontFace =
		UDim2.fromScale(0.32, 0.070), UDim2.fromScale(0.36, 0.036), UITheme.FontLabel
	folio.TextColor3, folio.TextXAlignment, folio.Text =
		UITheme.FiligreeGold, Enum.TextXAlignment.Center, "PAGE I / VII  ·  FIRE"
	return folio
end
function GrimoireBodyView.buildRibbonBar(
	surface: Frame,
	elements: { string },
	handlers: RibbonHandlers,
	cleanups: { () -> () }
)
	local bar = Instance.new("Frame")
	bar.Name, bar.BackgroundTransparency, bar.ZIndex = "ElementRail", 1, 4
	bar.Position, bar.Size, bar.Parent = UDim2.fromScale(0, 0.116), UDim2.fromScale(1, 0.070), surface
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
	MagitecKit.createAtlasBadge(card, SpriteAtlasCatalog.branch(branch.Id), UDim2.fromScale(0.5, 0.24), 0.34)
	local lbl = ModalKit.makeLabel(card, "BranchName", 10)
	lbl.Position, lbl.Size, lbl.FontFace = UDim2.fromScale(0.05, 0.44), UDim2.fromScale(0.90, 0.15), UITheme.FontDisplay
	lbl.TextXAlignment, lbl.Text = Enum.TextXAlignment.Center, branch.Label
	local stat = ModalKit.makeLabel(card, "BranchStat", 11)
	stat.Position, stat.Size, stat.FontFace =
		UDim2.fromScale(0.05, 0.62), UDim2.fromScale(0.90, 0.15), UITheme.FontLabel
	stat.TextColor3, stat.TextXAlignment, stat.Text = accent, Enum.TextXAlignment.Center, branch.Stat
	ModalKit.makeBar(card, UDim2.fromScale(0.12, 0.82), UDim2.fromScale(0.76, 0.08), accent).Size =
		UDim2.fromScale(branch.Fill, 1)
end
local function buildBranchCard(
	parent: Frame,
	idx: number,
	branch: BranchDef,
	onSelect: (string) -> ()
): (UIStroke?, () -> ())
	local accent, card = branchAccent(branch.Accent), Instance.new("TextButton")
	card.Name, card.AutoButtonColor, card.Text, card.ZIndex = branch.Id .. "Card", false, "", 3
	card.Position, card.Size = UDim2.fromScale(0.04 + (idx - 1) * 0.315, 0.245), UDim2.fromScale(0.295, 0.345)
	card.BackgroundColor3, card.BorderSizePixel, card.Parent = UITheme.BackgroundDeep, 0, parent
	ModalKit.styleSurface(card, accent)
	makeCardLabels(card, branch, accent)
	return card:FindFirstChildOfClass("UIStroke"),
		UIAnimator.bindInteractiveButton(card, UITheme.SheenLight, function()
			onSelect(branch.Id)
		end)
end
local function makeRightHeader(page: Frame): (TextLabel, TextLabel)
	local lore = ModalKit.makeLabel(page, "LoreQuote", 11)
	lore.Position, lore.Size, lore.FontFace = UDim2.fromScale(0.04, 0.03), UDim2.fromScale(0.74, 0.12), UITheme.FontBody
	lore.TextColor3, lore.TextWrapped, lore.ZIndex = UITheme.TextPrimary, true, 3
	local pill = ModalKit.makeLabel(page, "AffinityPill", 10)
	pill.Position, pill.Size, pill.FontFace =
		UDim2.fromScale(0.79, 0.04), UDim2.fromScale(0.17, 0.08), UITheme.FontDisplay
	pill.TextXAlignment, pill.ZIndex = Enum.TextXAlignment.Center, 3
	pill.BackgroundColor3, pill.BackgroundTransparency = UITheme.BackgroundDeep, 0.14
	MagitecKit.applyBevelStroke(pill, UITheme.FiligreeGold, 1.2, nil)
	local hdr = ModalKit.makeLabel(page, "PathHeader", 11)
	hdr.Position, hdr.Size, hdr.FontFace =
		UDim2.fromScale(0.04, 0.175), UDim2.fromScale(0.92, 0.065), UITheme.FontDisplay
	hdr.TextColor3, hdr.TextXAlignment, hdr.ZIndex = UITheme.DivineGold, Enum.TextXAlignment.Center, 3
	hdr.Text = "MASTERY PATHS · MAX ±10% TRADE-OFF"
	return lore, pill
end
function GrimoireBodyView.buildRightPage(spread: Frame, branches: { BranchDef }, actions: BranchActions)
	local page = Instance.new("Frame")
	page.Name, page.Position, page.Size = "BranchPanel", UDim2.fromScale(0.514, 0), UDim2.fromScale(0.486, 1)
	page.BackgroundColor3, page.BorderSizePixel, page.ClipsDescendants, page.Parent =
		UITheme.SheenLight, 0, true, spread
	GrimoireSpreadLeft.styleParchment(page)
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
		x = 0.06,
		y = 0.84,
		width = 0.88,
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
	spread.Name, spread.BackgroundTransparency, spread.ZIndex = "BookSpread", 1, 3
	spread.Position, spread.Size, spread.Parent = UDim2.fromScale(0, 0.195), UDim2.fromScale(1, 0.79), surface
	local leftPage, refs, chapter, school, wm = GrimoireSpreadLeft.build(spread)
	local spine = GrimoireRankStyle.buildBookSpine(surface)
	spine.Parent, spine.Position, spine.Size = spread, UDim2.fromScale(0.5, 0), UDim2.fromScale(0.022, 1)
	return spread, refs, leftPage, chapter, school, wm
end

return table.freeze(GrimoireBodyView)
