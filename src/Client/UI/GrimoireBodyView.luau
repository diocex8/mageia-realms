--!strict
-- Sub-vistas del Arcane Grimoire: Cámara de Maestría + Preview de 5 Hechizos + 3 Tarjetas de Rama.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local GrimoireBodyView = {}

export type CenterRefs = {
	LevelLabel: TextLabel,
	TierLabel: TextLabel,
	XpFill: Frame,
	KitRows: { TextLabel },
}

export type BranchDef = {
	Label: string,
	Id: string,
	Stat: string,
	Fill: number,
	Accent: string,
}

local function branchAccent(key: string): Color3
	if key == "HealthFill" then
		return UITheme.HealthFill
	elseif key == "RunicCrystal" then
		return UITheme.RunicCrystal
	end
	return UITheme.DivineGold
end

local function buildCrestBox(col: Frame): (TextLabel, TextLabel, Frame)
	local crest = Instance.new("Frame")
	crest.Name, crest.BackgroundColor3, crest.BorderSizePixel = "CircleChamber", UITheme.SheenLight, 0
	crest.Size, crest.Parent = UDim2.fromScale(1, 0.41), col
	ModalKit.styleSurface(crest, UITheme.DivineGold)
	ModalKit.addDiamond(crest, UITheme.DivineGold, UDim2.fromScale(0.5, 0.16), 0.14)
	local levelLabel = ModalKit.makeLabel(crest, "MasteryLevel", 18)
	levelLabel.Position, levelLabel.Size = UDim2.fromScale(0.06, 0.28), UDim2.fromScale(0.88, 0.24)
	levelLabel.FontFace, levelLabel.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
	levelLabel.TextColor3 = UITheme.DivineGold
	levelLabel.Text = "LV. 1 / " .. tostring(MasteryFusionMath.MAX_MASTERY_LEVEL)
	local tierLabel = ModalKit.makeLabel(crest, "CircleTier", 11)
	tierLabel.Position, tierLabel.Size = UDim2.fromScale(0.06, 0.54), UDim2.fromScale(0.88, 0.18)
	tierLabel.FontFace, tierLabel.TextXAlignment = UITheme.FontLabel, Enum.TextXAlignment.Center
	tierLabel.TextColor3, tierLabel.Text = UITheme.RunicCrystal, "CIRCLE TIER 1 · AURA LOCKED"
	local xpFill = ModalKit.makeBar(crest, UDim2.fromScale(0.1, 0.79), UDim2.fromScale(0.8, 0.09), UITheme.DivineGold)
	return levelLabel, tierLabel, xpFill
end

function GrimoireBodyView.buildCenterChamber(surface: Frame): CenterRefs
	local col = Instance.new("Frame")
	col.Name, col.BackgroundTransparency = "CenterChamber", 1
	col.Position, col.Size, col.Parent = UDim2.fromScale(0.26, 0.14), UDim2.fromScale(0.32, 0.86), surface
	local levelLabel, tierLabel, xpFill = buildCrestBox(col)
	local kitBox = Instance.new("Frame")
	kitBox.Name, kitBox.BackgroundColor3, kitBox.BorderSizePixel = "SpellKitBox", UITheme.SheenLight, 0
	kitBox.Position, kitBox.Size, kitBox.Parent = UDim2.fromScale(0, 0.45), UDim2.fromScale(1, 0.55), col
	ModalKit.styleSurface(kitBox, UITheme.StrokeNeutral)
	local kitTitle = ModalKit.makeLabel(kitBox, "KitTitle", 11)
	kitTitle.Position, kitTitle.Size = UDim2.fromScale(0.06, 0.05), UDim2.fromScale(0.88, 0.12)
	kitTitle.FontFace, kitTitle.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	kitTitle.Text = "SPELL KIT PREVIEW"
	local kitRows: { TextLabel } = {}
	for slot = 1, 5 do
		local row = ModalKit.makeLabel(kitBox, "SpellRow" .. tostring(slot), 11)
		row.Position, row.Size = UDim2.fromScale(0.06, 0.19 + (slot - 1) * 0.155), UDim2.fromScale(0.88, 0.13)
		kitRows[slot] = row
	end
	return { LevelLabel = levelLabel, TierLabel = tierLabel, XpFill = xpFill, KitRows = kitRows }
end

function GrimoireBodyView.buildBranchCard(
	parent: Frame,
	index: number,
	branch: BranchDef,
	onSelect: (string) -> ()
): (UIStroke?, () -> ())
	local accent = branchAccent(branch.Accent)
	local card = Instance.new("TextButton")
	card.Name, card.AutoButtonColor, card.Text = branch.Id .. "Card", false, ""
	card.Position, card.Size = UDim2.fromScale((index - 1) * 0.34, 0.10), UDim2.fromScale(0.32, 0.67)
	card.BackgroundColor3, card.BorderSizePixel, card.Parent = UITheme.SheenLight, 0, parent
	ModalKit.styleSurface(card, accent)
	ModalKit.addDiamond(card, accent, UDim2.fromScale(0.5, 0.24), 0.28)
	local lbl = ModalKit.makeLabel(card, "BranchName", 11)
	lbl.Position, lbl.Size = UDim2.fromScale(0.06, 0.44), UDim2.fromScale(0.88, 0.14)
	lbl.FontFace, lbl.TextXAlignment, lbl.Text = UITheme.FontDisplay, Enum.TextXAlignment.Center, branch.Label
	local stat = ModalKit.makeLabel(card, "BranchStat", 12)
	stat.Position, stat.Size = UDim2.fromScale(0.06, 0.62), UDim2.fromScale(0.88, 0.14)
	stat.FontFace, stat.TextColor3 = UITheme.FontLabel, accent
	stat.TextXAlignment, stat.Text = Enum.TextXAlignment.Center, branch.Stat
	local fill = ModalKit.makeBar(card, UDim2.fromScale(0.12, 0.82), UDim2.fromScale(0.76, 0.07), accent)
	fill.Size = UDim2.fromScale(branch.Fill, 1)
	local cleanup = UIAnimator.bindInteractiveButton(card, accent, function()
		onSelect(branch.Id)
	end)
	return card:FindFirstChildOfClass("UIStroke"), cleanup
end

return table.freeze(GrimoireBodyView)
