--!strict
-- Cámaras de fusión: ecuaciones de cristales, requisitos y cintas de afinidad (Reference-First).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local FusionAltarBody = {}

export type ChamberSpec = {
	id: string,
	title: string,
	subtitle: string,
	parentA: string,
	parentB: string,
	affinity: string,
	index: number,
}

FusionAltarBody.CHAMBERS = table.freeze({
	{ id = "Ice", title = "ICE", subtitle = "PATH A · TACTICAL", parentA = "Water", parentB = "Wind", affinity = "TACTICAL", index = 1 },
	{ id = "Mist", title = "MIST", subtitle = "PATH B · KINETIC", parentA = "Water", parentB = "Wind", affinity = "KINETIC", index = 2 },
	{ id = "Storm", title = "STORM", subtitle = "APEX · OFFENSIVE", parentA = "Water", parentB = "Lightning", affinity = "OFFENSIVE", index = 3 },
})

function FusionAltarBody.buildEquationRow(card: Frame, spec: ChamberSpec, accent: Color3): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = "EquationRow", 1
	row.Position, row.Size, row.Parent = UDim2.fromScale(0.06, 0.24), UDim2.fromScale(0.88, 0.20), card
	ModalKit.addDiamond(row, UITheme.getElementPalette(spec.parentA).Primary, UDim2.fromScale(0.16, 0.5), 0.42)
	local plus = ModalKit.makeLabel(row, "Plus", 14)
	plus.Position, plus.Size = UDim2.fromScale(0.26, 0.2), UDim2.fromScale(0.12, 0.6)
	plus.FontFace, plus.TextColor3, plus.TextXAlignment, plus.Text =
		UITheme.FontDisplay, UITheme.DivineGold, Enum.TextXAlignment.Center, "+"
	ModalKit.addDiamond(row, UITheme.getElementPalette(spec.parentB).Primary, UDim2.fromScale(0.48, 0.5), 0.42)
	local arrow = ModalKit.makeLabel(row, "Arrow", 14)
	arrow.Position, arrow.Size = UDim2.fromScale(0.58, 0.2), UDim2.fromScale(0.14, 0.6)
	arrow.FontFace, arrow.TextColor3, arrow.TextXAlignment, arrow.Text =
		UITheme.FontDisplay, UITheme.DivineGold, Enum.TextXAlignment.Center, "→"
	ModalKit.addDiamond(row, accent, UDim2.fromScale(0.83, 0.5), 0.56)
end

function FusionAltarBody.buildCostPanel(card: Frame, spec: ChamberSpec, accent: Color3): ()
	local req = ModalKit.makeLabel(card, "MasteryReq", 11)
	req.Position, req.Size = UDim2.fromScale(0.08, 0.46), UDim2.fromScale(0.84, 0.08)
	req.FontFace, req.TextColor3, req.TextXAlignment = UITheme.FontLabel, UITheme.TextMuted, Enum.TextXAlignment.Center
	local parents = string.upper(spec.parentA) .. " + " .. string.upper(spec.parentB)
	req.Text = parents .. " · LV. " .. tostring(MasteryFusionMath.FUSION_MASTERY_REQUIREMENT) .. "+"
	local bar = ModalKit.makeBar(card, UDim2.fromScale(0.08, 0.55), UDim2.fromScale(0.84, 0.045), accent)
	bar.Size = UDim2.fromScale(0.16, 1)
	local recipe = MasteryFusionMath.FUSION_RECIPES[spec.id]
	local cost = ModalKit.makeLabel(card, "Cost", 11)
	cost.Position, cost.Size = UDim2.fromScale(0.06, 0.63), UDim2.fromScale(0.88, 0.09)
	cost.FontFace, cost.TextColor3, cost.TextXAlignment =
		UITheme.FontLabel, UITheme.DivineGold, Enum.TextXAlignment.Center
	cost.Text = tostring(recipe.runeCost) .. " INT. RUNES  ·  " .. tostring(recipe.essenceCost) .. " ESSENCES"
	local ribbon = ModalKit.makeLabel(card, "Affinity", 10)
	ribbon.Position, ribbon.Size = UDim2.fromScale(0.06, 0.72), UDim2.fromScale(0.88, 0.08)
	ribbon.FontFace, ribbon.TextColor3, ribbon.TextXAlignment =
		UITheme.FontDisplay, UITheme.RunicCrystal, Enum.TextXAlignment.Center
	ribbon.Text = "-" .. tostring(MasteryFusionMath.AFFINITY_DISCOUNT_RATE * 100) .. "% AFFINITY: " .. spec.affinity
end

return table.freeze(FusionAltarBody)
