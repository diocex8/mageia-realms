--!strict
-- Fusion Altar (Reference-First): 3 cámaras verticales esculpidas (Ice, Mist, Storm), cero jerga interna.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local FusionAltarModal = {}

local panel: CanvasGroup? = nil
local statusLabel: TextLabel? = nil
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

type ChamberSpec = {
	id: string, title: string, subtitle: string, parentA: string, parentB: string, affinity: string, index: number,
}

local CHAMBERS: { ChamberSpec } = {
	{ id = "Ice", title = "ICE", subtitle = "PATH A · TACTICAL", parentA = "Water", parentB = "Wind", affinity = "TACTICAL", index = 1 },
	{ id = "Mist", title = "MIST", subtitle = "PATH B · KINETIC", parentA = "Water", parentB = "Wind", affinity = "KINETIC", index = 2 },
	{ id = "Storm", title = "STORM", subtitle = "APEX · OFFENSIVE", parentA = "Water", parentB = "Lightning", affinity = "OFFENSIVE", index = 3 },
}

local function fireRemote(name: string, payload: any): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(payload)
	end
end

local function buildEquationRow(card: Frame, spec: ChamberSpec, accent: Color3): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = "EquationRow", 1
	row.Position, row.Size, row.Parent = UDim2.fromScale(0.06, 0.24), UDim2.fromScale(0.88, 0.20), card
	ModalKit.addDiamond(row, UITheme.getElementPalette(spec.parentA).Primary, UDim2.fromScale(0.16, 0.5), 0.42)
	local plus = ModalKit.makeLabel(row, "Plus", 14)
	plus.Position, plus.Size = UDim2.fromScale(0.26, 0.2), UDim2.fromScale(0.12, 0.6)
	plus.FontFace, plus.TextColor3, plus.TextXAlignment, plus.Text = UITheme.FontDisplay, UITheme.DivineGold, Enum.TextXAlignment.Center, "+"
	ModalKit.addDiamond(row, UITheme.getElementPalette(spec.parentB).Primary, UDim2.fromScale(0.48, 0.5), 0.42)
	local arrow = ModalKit.makeLabel(row, "Arrow", 14)
	arrow.Position, arrow.Size = UDim2.fromScale(0.58, 0.2), UDim2.fromScale(0.14, 0.6)
	arrow.FontFace, arrow.TextColor3, arrow.TextXAlignment, arrow.Text = UITheme.FontDisplay, UITheme.DivineGold, Enum.TextXAlignment.Center, "→"
	ModalKit.addDiamond(row, accent, UDim2.fromScale(0.83, 0.5), 0.56)
end

local function buildCostPanel(card: Frame, spec: ChamberSpec, accent: Color3): ()
	local req = ModalKit.makeLabel(card, "MasteryReq", 11)
	req.Position, req.Size = UDim2.fromScale(0.08, 0.46), UDim2.fromScale(0.84, 0.08)
	req.FontFace, req.TextColor3, req.TextXAlignment = UITheme.FontLabel, UITheme.TextMuted, Enum.TextXAlignment.Center
	req.Text = string.upper(spec.parentA) .. " + " .. string.upper(spec.parentB) .. " · LV. " .. tostring(MasteryFusionMath.FUSION_MASTERY_REQUIREMENT) .. "+"
	local bar = ModalKit.makeBar(card, UDim2.fromScale(0.08, 0.55), UDim2.fromScale(0.84, 0.045), accent)
	bar.Size = UDim2.fromScale(0.16, 1)
	local recipe = MasteryFusionMath.FUSION_RECIPES[spec.id]
	local cost = ModalKit.makeLabel(card, "Cost", 11)
	cost.Position, cost.Size = UDim2.fromScale(0.06, 0.63), UDim2.fromScale(0.88, 0.09)
	cost.FontFace, cost.TextColor3, cost.TextXAlignment = UITheme.FontLabel, UITheme.DivineGold, Enum.TextXAlignment.Center
	cost.Text = tostring(recipe.runeCost) .. " INT. RUNES  ·  " .. tostring(recipe.essenceCost) .. " ESSENCES"
	local ribbon = ModalKit.makeLabel(card, "Affinity", 10)
	ribbon.Position, ribbon.Size = UDim2.fromScale(0.06, 0.72), UDim2.fromScale(0.88, 0.08)
	ribbon.FontFace, ribbon.TextColor3, ribbon.TextXAlignment = UITheme.FontDisplay, UITheme.RunicCrystal, Enum.TextXAlignment.Center
	ribbon.Text = "-" .. tostring(MasteryFusionMath.AFFINITY_DISCOUNT_RATE * 100) .. "% AFFINITY: " .. spec.affinity
end

local function buildChamber(container: Frame, spec: ChamberSpec): ()
	local accent = UITheme.getElementPalette(spec.id).Primary
	local card = Instance.new("Frame")
	card.Name, card.BackgroundColor3, card.BorderSizePixel = spec.id .. "Chamber", UITheme.SheenLight, 0
	card.Position, card.Size, card.Parent = UDim2.fromScale((spec.index - 1) * 0.34, 0), UDim2.fromScale(0.32, 1), container
	ModalKit.styleSurface(card, accent)
	local title = ModalKit.makeLabel(card, "Title", 18)
	title.Position, title.Size = UDim2.fromScale(0.06, 0.05), UDim2.fromScale(0.88, 0.11)
	title.FontFace, title.TextColor3, title.TextXAlignment, title.Text = UITheme.FontDisplay, accent, Enum.TextXAlignment.Center, spec.title
	local sub = ModalKit.makeLabel(card, "Sub", 11)
	sub.Position, sub.Size = UDim2.fromScale(0.06, 0.155), UDim2.fromScale(0.88, 0.08)
	sub.FontFace, sub.TextColor3, sub.TextXAlignment, sub.Text = UITheme.FontLabel, UITheme.TextMuted, Enum.TextXAlignment.Center, spec.subtitle
	buildEquationRow(card, spec, accent)
	buildCostPanel(card, spec, accent)
	ModalKit.addButton(card, {
		text = "FUSE ELEMENT", x = 0.08, y = 0.82, width = 0.84, height = 0.13, accent = accent,
		onClick = function()
			fireRemote("FusionUnlockRequest", { recipeId = spec.id })
		end,
	}, buttonCleanups)
end

local function buildChrome(surface: Frame): ()
	local title = ModalKit.makeLabel(surface, "Title", 20)
	title.Position, title.Size = UDim2.fromScale(0.07, 0), UDim2.fromScale(0.86, 0.09)
	title.FontFace, title.TextColor3, title.TextXAlignment, title.Text = UITheme.FontDisplay, UITheme.DivineGold, Enum.TextXAlignment.Center, "FUSION ALTAR"
	statusLabel = ModalKit.makeLabel(surface, "FusionStatus", 11)
	statusLabel.Position, statusLabel.Size = UDim2.fromScale(0.07, 0.095), UDim2.fromScale(0.86, 0.065)
	statusLabel.FontFace, statusLabel.TextColor3, statusLabel.TextXAlignment = UITheme.FontLabel, UITheme.RunicCrystal, Enum.TextXAlignment.Center
	statusLabel.Text = "COMBINE MASTERED ELEMENTS TO AWAKEN HIGHER ARCANUM"
	ModalKit.addButton(surface, {
		text = "X", x = 0.92, y = 0, width = 0.08, height = 0.095, accent = UITheme.DivineGold,
		onClick = function()
			FusionAltarModal.setVisible(false)
			ModalKit.notifyClosed("ALTAR")
		end,
	}, buttonCleanups)
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel = "HeaderRule", 0
	rule.Position, rule.Size = UDim2.fromScale(0, 0.172), UDim2.fromScale(1, 0.004)
	rule.BackgroundColor3, rule.Parent = UITheme.DivineGoldDark, surface
end

local function onFusionSync(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.recipeId) ~= "string" or not statusLabel then
		return
	end
	statusLabel.Text = "AWAKENED ELEMENT: " .. string.upper(payload.recipeId)
end

function FusionAltarModal.mount(screenGui: ScreenGui): CanvasGroup
	if panel then
		FusionAltarModal.destroy()
	end
	local root, surface = ModalKit.createShell(
		screenGui, "FusionAltarModal", UDim2.fromScale(0.72, 0.60), { Vector2.new(650, 380), Vector2.new(960, 540) }
	)
	buildChrome(surface)
	local grid = Instance.new("Frame")
	grid.Name, grid.BackgroundTransparency = "Chambers", 1
	grid.Position, grid.Size, grid.Parent = UDim2.fromScale(0, 0.20), UDim2.fromScale(1, 0.80), surface
	for _, spec in CHAMBERS do
		buildChamber(grid, spec)
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("FusionStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onFusionSync)
	end
	root.Destroying:Once(FusionAltarModal.destroy)
	panel = root
	return root
end

function FusionAltarModal.setVisible(isOpen: boolean): ()
	if not panel then
		return
	end
	if isOpen then
		panel.Visible = true
		UIAnimator.openModal(panel)
	else
		panel.Visible = false
	end
end

function FusionAltarModal.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	statusLabel = nil
	if panel then
		local target = panel
		panel = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(FusionAltarModal)
