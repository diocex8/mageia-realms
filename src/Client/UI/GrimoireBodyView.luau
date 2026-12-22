--!strict
-- Sub-vistas del Arcane Grimoire: Sidebar espaciado, Cámara Rangos Lv.1->50, SpellIcons y 3 Ramas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local GrimoireRankStyle = require(script.Parent.GrimoireRankStyle)
local GrimoireBodyView = {}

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
export type BranchDef = { Label: string, Id: string, Stat: string, Fill: number, Accent: string }
export type BranchActions = { OnSelect: (string) -> (), OnEquip: () -> (), Cleanups: { () -> () } }

local function branchAccent(key: string): Color3
	if key == "HealthFill" then
		return UITheme.HealthFill
	elseif key == "RunicCrystal" then
		return UITheme.RunicCrystal
	end
	return UITheme.DivineGold
end
local function decorateTab(btn: TextButton, element: string, isFirst: boolean): (Frame, TextLabel?)
	local cap = btn:FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		cap.Position, cap.Size = UDim2.fromScale(0.26, 0.12), UDim2.fromScale(0.70, 0.76)
		cap.TextXAlignment = Enum.TextXAlignment.Left
	end
	MagitecKit.createAtlasBadge(btn, SpriteAtlasCatalog.emblem(element), UDim2.fromScale(0.13, 0.5), 0.48)
	local indicator = Instance.new("Frame")
	indicator.Name, indicator.BorderSizePixel = "ActiveBar", 0
	indicator.Size, indicator.BackgroundColor3 = UDim2.fromScale(0.035, 1), UITheme.DivineGold
	indicator.Visible, indicator.Parent = isFirst, btn
	return indicator, (cap and cap:IsA("TextLabel")) and cap or nil
end
local function makeTabButton(rail: Frame, index: number, element: string): TextButton
	local palette = UITheme.getElementPalette(element)
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = string.upper(element) .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale(0, (index - 1) * 0.144), UDim2.fromScale(1, 0.124)
	btn.BackgroundColor3, btn.BorderSizePixel, btn.Parent = UITheme.SheenLight, 0, rail
	ModalKit.styleSurface(btn, palette.Primary)
	local cap = ModalKit.makeLabel(btn, "Caption", 12)
	cap.Position, cap.Size = UDim2.fromScale(0.24, 0.12), UDim2.fromScale(0.72, 0.76)
	cap.FontFace, cap.Text, cap.TextColor3 = UITheme.FontDisplay, string.upper(element), palette.Primary
	btn:SetAttribute("ElementId", element)
	return btn
end

function GrimoireBodyView.buildSidebar(
	surface: Frame,
	elements: { string },
	onPick: (string) -> (),
	cleanups: { () -> () }
): ({ [string]: Frame }, { [string]: TextLabel })
	local tabBars: { [string]: Frame }, tabCaptions: { [string]: TextLabel } = {}, {}
	local rail = Instance.new("Frame")
	rail.Name, rail.BackgroundTransparency = "ElementRail", 1
	rail.Position, rail.Size, rail.Parent = UDim2.fromScale(0, 0.14), UDim2.fromScale(0.24, 0.86), surface
	local pad = Instance.new("UIPadding")
	pad.PaddingRight, pad.Parent = UDim.new(0.02, 0), rail
	for index, element in elements do
		local btn = makeTabButton(rail, index, element)
		cleanups[#cleanups + 1] = UIAnimator.bindInteractiveButton(btn, UITheme.SheenLight, function()
			onPick(element)
		end)
		local bar, cap = decorateTab(btn, element, index == 1)
		tabBars[element] = bar
		if cap then
			tabCaptions[element] = cap
		end
	end
	return tabBars, tabCaptions
end

local function buildCrestBox(col: Frame): (Frame, TextLabel, TextLabel, TextLabel, TextLabel, Frame, UIStroke?, Frame)
	local crest = Instance.new("Frame")
	crest.Name, crest.BackgroundColor3, crest.BorderSizePixel = "CircleChamber", UITheme.SheenLight, 0
	crest.Size, crest.Parent = UDim2.fromScale(1, 0.42), col
	ModalKit.styleSurface(crest, UITheme.DivineGold)
	local seal = GrimoireRankStyle.buildConstellationSeal(crest)
	local rankLabel = ModalKit.makeLabel(crest, "RankLabel", 11)
	rankLabel.Position, rankLabel.Size = UDim2.fromScale(0.06, 0.22), UDim2.fromScale(0.88, 0.13)
	rankLabel.FontFace, rankLabel.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
	rankLabel.TextColor3, rankLabel.Text = UITheme.StrokeNeutral, "INITIATE"
	local levelLabel = ModalKit.makeLabel(crest, "MasteryLevel", 16)
	levelLabel.Position, levelLabel.Size = UDim2.fromScale(0.06, 0.35), UDim2.fromScale(0.88, 0.19)
	levelLabel.FontFace, levelLabel.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
	levelLabel.TextColor3 = UITheme.DivineGold
	levelLabel.Text = "LV. 1 / " .. tostring(MasteryFusionMath.MAX_MASTERY_LEVEL)
	local tierLabel = ModalKit.makeLabel(crest, "CircleTier", 10)
	tierLabel.Position, tierLabel.Size = UDim2.fromScale(0.06, 0.54), UDim2.fromScale(0.88, 0.12)
	tierLabel.FontFace, tierLabel.TextXAlignment = UITheme.FontLabel, Enum.TextXAlignment.Center
	tierLabel.TextColor3, tierLabel.Text = UITheme.RunicCrystal, "CIRCLE TIER 1 · AURA LOCKED"
	local lockedTip = ModalKit.makeLabel(crest, "LockedTooltip", 10)
	lockedTip.Position, lockedTip.Size = UDim2.fromScale(0.05, 0.66), UDim2.fromScale(0.90, 0.14)
	lockedTip.FontFace, lockedTip.TextXAlignment = UITheme.FontLabel, Enum.TextXAlignment.Center
	lockedTip.TextColor3, lockedTip.TextWrapped, lockedTip.Visible = UITheme.HealthGlow, true, false
	local xpFill = ModalKit.makeBar(crest, UDim2.fromScale(0.1, 0.83), UDim2.fromScale(0.8, 0.08), UITheme.DivineGold)
	return crest, rankLabel, levelLabel, tierLabel, lockedTip, seal, crest:FindFirstChildOfClass("UIStroke"), xpFill
end

local function buildSpellKitRows(kitBox: Frame): ({ TextLabel }, { ImageLabel })
	local kitRows: { TextLabel }, kitIcons: { ImageLabel } = {}, {}
	for slot = 1, 5 do
		local yPos = 0.19 + (slot - 1) * 0.152
		local icon = Instance.new("ImageLabel")
		icon.Name, icon.BackgroundTransparency, icon.ScaleType = "SpellIcon" .. tostring(slot), 1, Enum.ScaleType.Fit
		icon.ImageColor3 = UITheme.SheenLight
		icon.Position, icon.Size, icon.Visible, icon.Parent =
			UDim2.fromScale(0.03, yPos - 0.005), UDim2.fromScale(0.11, 0.135), false, kitBox
		local row = ModalKit.makeLabel(kitBox, "SpellRow" .. tostring(slot), 11)
		row.Position, row.Size = UDim2.fromScale(0.16, yPos), UDim2.fromScale(0.80, 0.125)
		kitRows[slot], kitIcons[slot] = row, icon
	end
	return kitRows, kitIcons
end

function GrimoireBodyView.buildCenterChamber(surface: Frame): CenterRefs
	GrimoireRankStyle.buildBookSpine(surface)
	local col = Instance.new("Frame")
	col.Name, col.BackgroundTransparency = "CenterChamber", 1
	col.Position, col.Size, col.Parent = UDim2.fromScale(0.255, 0.14), UDim2.fromScale(0.315, 0.86), surface
	local _, rankLbl, levelLbl, tierLbl, lockedTip, seal, stroke, xpFill = buildCrestBox(col)
	local kitBox = Instance.new("Frame")
	kitBox.Name, kitBox.BackgroundColor3, kitBox.BorderSizePixel = "SpellKitBox", UITheme.SheenLight, 0
	kitBox.Position, kitBox.Size, kitBox.Parent = UDim2.fromScale(0, 0.45), UDim2.fromScale(1, 0.55), col
	ModalKit.styleSurface(kitBox, UITheme.StrokeNeutral)
	local kitTitle = ModalKit.makeLabel(kitBox, "KitTitle", 11)
	kitTitle.Position, kitTitle.Size = UDim2.fromScale(0.05, 0.04), UDim2.fromScale(0.90, 0.12)
	kitTitle.FontFace, kitTitle.TextColor3, kitTitle.Text = UITheme.FontDisplay, UITheme.DivineGold, "SPELL KIT PREVIEW"
	local kitRows, kitIcons = buildSpellKitRows(kitBox)
	return {
		RankLabel = rankLbl,
		LevelLabel = levelLbl,
		TierLabel = tierLbl,
		LockedTooltip = lockedTip,
		SealFrame = seal,
		CrestStroke = stroke,
		XpFill = xpFill,
		KitRows = kitRows,
		KitIcons = kitIcons,
	}
end
local function buildBranchCard(
	parent: Frame,
	index: number,
	branch: BranchDef,
	onSelect: (string) -> ()
): (UIStroke?, () -> ())
	local accent = branchAccent(branch.Accent)
	local card = Instance.new("TextButton")
	card.Name, card.AutoButtonColor, card.Text = branch.Id .. "Card", false, ""
	card.Position, card.Size = UDim2.fromScale((index - 1) * 0.34, 0.10), UDim2.fromScale(0.32, 0.50)
	card.BackgroundColor3, card.BorderSizePixel, card.Parent = UITheme.SheenLight, 0, parent
	ModalKit.styleSurface(card, accent)
	MagitecKit.createAtlasBadge(card, SpriteAtlasCatalog.branch(branch.Id), UDim2.fromScale(0.5, 0.24), 0.36)
	local lbl = ModalKit.makeLabel(card, "BranchName", 11)
	lbl.Position, lbl.Size = UDim2.fromScale(0.06, 0.44), UDim2.fromScale(0.88, 0.14)
	lbl.FontFace, lbl.TextXAlignment, lbl.Text = UITheme.FontDisplay, Enum.TextXAlignment.Center, branch.Label
	local stat = ModalKit.makeLabel(card, "BranchStat", 12)
	stat.Position, stat.Size = UDim2.fromScale(0.06, 0.62), UDim2.fromScale(0.88, 0.14)
	stat.FontFace, stat.TextColor3 = UITheme.FontLabel, accent
	stat.TextXAlignment, stat.Text = Enum.TextXAlignment.Center, branch.Stat
	local fill = ModalKit.makeBar(card, UDim2.fromScale(0.12, 0.82), UDim2.fromScale(0.76, 0.07), accent)
	fill.Size = UDim2.fromScale(branch.Fill, 1)
	local cleanup = UIAnimator.bindInteractiveButton(card, UITheme.SheenLight, function()
		onSelect(branch.Id)
	end)
	return card:FindFirstChildOfClass("UIStroke"), cleanup
end
local function buildEquipButton(parent: Frame, actions: BranchActions): TextLabel?
	local eq = ModalKit.addButton(parent, {
		text = "EQUIP FIRE",
		x = 0.06,
		y = 0.84,
		width = 0.88,
		height = 0.14,
		accent = UITheme.DivineGold,
		onClick = actions.OnEquip,
	}, actions.Cleanups)
	local cap = eq:FindFirstChild("Caption")
	return (cap and cap:IsA("TextLabel")) and cap or nil
end

function GrimoireBodyView.buildBranchPanel(
	surface: Frame,
	branches: { BranchDef },
	actions: BranchActions
): ({ [string]: UIStroke }, TextLabel?)
	local strokes: { [string]: UIStroke } = {}
	local right = Instance.new("Frame")
	right.Name, right.BackgroundTransparency = "BranchPanel", 1
	right.Position, right.Size, right.Parent = UDim2.fromScale(0.60, 0.14), UDim2.fromScale(0.40, 0.86), surface
	local hdr = ModalKit.makeLabel(right, "PathHeader", 12)
	hdr.Size, hdr.FontFace, hdr.TextColor3 = UDim2.fromScale(1, 0.08), UITheme.FontDisplay, UITheme.DivineGold
	hdr.TextXAlignment, hdr.Text = Enum.TextXAlignment.Center, "MASTERY PATHS · MAX ±10% TRADE-OFF"
	for idx, branch in branches do
		local stroke, cleanup = buildBranchCard(right, idx, branch, actions.OnSelect)
		if stroke then
			strokes[branch.Id] = stroke
		end
		actions.Cleanups[#actions.Cleanups + 1] = cleanup
	end
	return strokes, buildEquipButton(right, actions)
end

return table.freeze(GrimoireBodyView)
