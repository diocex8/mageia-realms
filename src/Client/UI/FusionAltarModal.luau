--!strict
-- Fusion Altar reactivo (Ice, Mist, Storm): barras reales de MasteryStateSync y feedback de requisitos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local ModalHeaderTitle = require(ReplicatedStorage.Shared.UI.ModalHeaderTitle)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local FusionAltarModal = {}

type ChamberRefs = { fill: Frame, reqLabel: TextLabel, buttonCap: TextLabel?, parents: { string } }
local panel: CanvasGroup?, statusLabel: TextLabel? = nil, nil
local chamberRefs: { [string]: ChamberRefs } = {}
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local CHAMBERS: { { string } } = {
	{ "Ice", "PATH A · TACTICAL", "Water", "Wind", "TACTICAL" },
	{ "Mist", "PATH B · KINETIC", "Water", "Wind", "KINETIC" },
	{ "Storm", "APEX · OFFENSIVE", "Water", "Lightning", "OFFENSIVE" },
}

local function setCentered(lbl: TextLabel, font: Font, color: Color3, text: string): ()
	lbl.FontFace, lbl.TextColor3, lbl.TextXAlignment, lbl.Text = font, color, Enum.TextXAlignment.Center, text
end
local function onCloseClick(): ()
	FusionAltarModal.setVisible(false)
	ModalKit.notifyClosed("ALTAR")
end
local function buildEquationRow(card: Frame, spec: { string }): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = "EquationRow", 1
	row.Position, row.Size, row.Parent = UDim2.fromScale(0.06, 0.24), UDim2.fromScale(0.88, 0.20), card
	MagitecKit.createAtlasBadge(row, SpriteAtlasCatalog.emblem(spec[3]), UDim2.fromScale(0.16, 0.5), 0.60)
	local plus = ModalKit.makeLabel(row, "Plus", 14)
	plus.Position, plus.Size = UDim2.fromScale(0.26, 0.2), UDim2.fromScale(0.12, 0.6)
	setCentered(plus, UITheme.FontDisplay, UITheme.DivineGold, "+")
	MagitecKit.createAtlasBadge(row, SpriteAtlasCatalog.emblem(spec[4]), UDim2.fromScale(0.48, 0.5), 0.60)
	local arrow = ModalKit.makeLabel(row, "Arrow", 14)
	arrow.Position, arrow.Size = UDim2.fromScale(0.58, 0.2), UDim2.fromScale(0.14, 0.6)
	setCentered(arrow, UITheme.FontDisplay, UITheme.DivineGold, "→")
	MagitecKit.createAtlasBadge(row, SpriteAtlasCatalog.emblem(spec[1]), UDim2.fromScale(0.83, 0.5), 0.74)
end

local function buildCostPanel(card: Frame, spec: { string }, accent: Color3): (Frame, TextLabel)
	local req = ModalKit.makeLabel(card, "MasteryReq", 11)
	req.Position, req.Size = UDim2.fromScale(0.08, 0.46), UDim2.fromScale(0.84, 0.08)
	local reqLvl = tostring(MasteryFusionMath.FUSION_MASTERY_REQUIREMENT)
	setCentered(req, UITheme.FontLabel, UITheme.TextMuted, spec[3] .. " + " .. spec[4] .. " · LV." .. reqLvl .. "+")
	local bar = ModalKit.makeBar(card, UDim2.fromScale(0.08, 0.55), UDim2.fromScale(0.84, 0.045), accent)
	bar.Size = UDim2.fromScale(0.04, 1)
	local recipe, cost = MasteryFusionMath.FUSION_RECIPES[spec[1]], ModalKit.makeLabel(card, "Cost", 11)
	cost.Position, cost.Size = UDim2.fromScale(0.06, 0.63), UDim2.fromScale(0.88, 0.09)
	local costText = recipe.runeCost .. " INT. RUNES  ·  " .. recipe.essenceCost .. " ESSENCES"
	setCentered(cost, UITheme.FontLabel, UITheme.DivineGold, costText)
	local ribbon = ModalKit.makeLabel(card, "Affinity", 10)
	ribbon.Position, ribbon.Size = UDim2.fromScale(0.06, 0.72), UDim2.fromScale(0.88, 0.08)
	local pct = tostring(MasteryFusionMath.AFFINITY_DISCOUNT_RATE * 100)
	setCentered(ribbon, UITheme.FontDisplay, UITheme.RunicCrystal, "-" .. pct .. "% AFFINITY: " .. spec[5])
	return bar, req
end

local function makeFuseButton(card: Frame, recipeId: string, accent: Color3): TextLabel?
	local spec: ModalKit.ButtonSpec = {
		text = "FUSE ELEMENT",
		x = 0.08,
		y = 0.82,
		width = 0.84,
		height = 0.13,
		accent = accent,
		onClick = function()
			ModalKit.fireRemote("FusionUnlockRequest", { recipeId = recipeId })
		end,
	}
	local cap = ModalKit.addButton(card, spec, buttonCleanups):FindFirstChild("Caption")
	return (cap and cap:IsA("TextLabel")) and cap or nil
end

local function buildChamber(container: Frame, index: number, spec: { string }): ()
	local accent = UITheme.getElementPalette(spec[1]).Primary
	local card = Instance.new("Frame")
	card.Name, card.BackgroundColor3, card.BorderSizePixel = spec[1] .. "Chamber", UITheme.SheenLight, 0
	card.Position, card.Size, card.Parent = UDim2.fromScale((index - 1) * 0.34, 0), UDim2.fromScale(0.32, 1), container
	ModalKit.styleSurface(card, accent)
	local title = ModalKit.makeLabel(card, "Title", 18)
	title.Position, title.Size = UDim2.fromScale(0.06, 0.05), UDim2.fromScale(0.88, 0.11)
	setCentered(title, UITheme.FontDisplay, accent, string.upper(spec[1]))
	local sub = ModalKit.makeLabel(card, "Sub", 11)
	sub.Position, sub.Size = UDim2.fromScale(0.06, 0.155), UDim2.fromScale(0.88, 0.08)
	setCentered(sub, UITheme.FontLabel, UITheme.TextMuted, spec[2])
	buildEquationRow(card, spec)
	local fill, req = buildCostPanel(card, spec, accent)
	chamberRefs[spec[1]] = {
		fill = fill,
		reqLabel = req,
		buttonCap = makeFuseButton(card, spec[1], accent),
		parents = { spec[3], spec[4] },
	}
end

local function buildChrome(surface: Frame): ()
	local headerBounds = { UDim2.fromScale(0.14, 0), UDim2.fromScale(0.72, 0.095) }
	ModalHeaderTitle.mount(surface, "FusionAltar", "FUSION ALTAR", headerBounds)
	local status = ModalKit.makeLabel(surface, "FusionStatus", 11)
	status.Position, status.Size = UDim2.fromScale(0.07, 0.095), UDim2.fromScale(0.86, 0.065)
	setCentered(status, UITheme.FontLabel, UITheme.RunicCrystal, "COMBINE MASTERED ELEMENTS TO AWAKEN HIGHER ARCANUM")
	statusLabel = status
	local closeSpec: ModalKit.ButtonSpec = {
		text = "X",
		x = 0.92,
		y = 0,
		width = 0.08,
		height = 0.095,
		accent = UITheme.DivineGold,
		onClick = onCloseClick,
	}
	ModalKit.addButton(surface, closeSpec, buttonCleanups)
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel = "HeaderRule", 0
	rule.Position, rule.Size = UDim2.fromScale(0, 0.172), UDim2.fromScale(1, 0.004)
	rule.BackgroundColor3, rule.Parent = UITheme.DivineGoldDark, surface
end

local function onMasterySync(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.mastery) ~= "table" then
		return
	end
	local reqLv = MasteryFusionMath.FUSION_MASTERY_REQUIREMENT
	local unlocked = typeof(payload.unlocked) == "table" and payload.unlocked or {}
	for recipeId, refs in chamberRefs do
		local lvA, lvB = payload.mastery[refs.parents[1]] or 1, payload.mastery[refs.parents[2]] or 1
		local ratio = math.clamp(math.min(lvA, lvB) / reqLv, 0, 1)
		UIAnimator.tweenBarFill(
			refs.fill,
			unlocked[recipeId] and 1 or ratio,
			0.2,
			UITheme.getElementPalette(recipeId).Primary
		)
		refs.reqLabel.Text =
			string.format("%s %d/%d · %s %d/%d", refs.parents[1], lvA, reqLv, refs.parents[2], lvB, reqLv)
		if refs.buttonCap then
			refs.buttonCap.Text = unlocked[recipeId] and "UNLOCKED" or "FUSE ELEMENT"
		end
	end
end

local function onFusionSync(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.recipeId) ~= "string" or not statusLabel then
		return
	end
	if payload.unlocked == true then
		statusLabel.TextColor3 = UITheme.DivineGold
		statusLabel.Text = "AWAKENED ELEMENT: " .. string.upper(payload.recipeId)
	else
		statusLabel.TextColor3 = UITheme.HealthGlow
		statusLabel.Text = typeof(payload.reason) == "string" and payload.reason or "Requirements not met"
	end
end

local function mountModalRemotes(root: CanvasGroup): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("FusionStateSync")
	local masteryObj = remotes and remotes:FindFirstChild("MasteryStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onFusionSync)
	end
	if masteryObj and masteryObj:IsA("RemoteEvent") then
		connections[#connections + 1] = masteryObj.OnClientEvent:Connect(onMasterySync)
	end
	root.Destroying:Once(FusionAltarModal.destroy)
end

function FusionAltarModal.mount(screenGui: ScreenGui): CanvasGroup
	if panel then
		FusionAltarModal.destroy()
	end
	local bounds = { Vector2.new(640, 340), Vector2.new(940, 490) }
	local root, surface = ModalKit.createShell(screenGui, "FusionAltarModal", UDim2.fromScale(0.70, 0.54), bounds)
	buildChrome(surface)
	local grid = Instance.new("Frame")
	grid.Name, grid.BackgroundTransparency = "Chambers", 1
	grid.Position, grid.Size, grid.Parent = UDim2.fromScale(0, 0.20), UDim2.fromScale(1, 0.80), surface
	for index, spec in CHAMBERS do
		buildChamber(grid, index, spec)
	end
	mountModalRemotes(root)
	panel = root
	return root
end

function FusionAltarModal.setVisible(isOpen: boolean): ()
	if panel then
		panel.Visible = isOpen
		if isOpen then
			UIAnimator.openModal(panel)
		end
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
	table.clear(chamberRefs)
	statusLabel = nil
	if panel and panel.Parent then
		panel:Destroy()
	end
	panel = nil
end

return table.freeze(FusionAltarModal)
