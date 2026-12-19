--!strict
-- Fusion Altar (Reference-First): 3 cámaras verticales esculpidas (Ice, Mist, Storm), cero jerga interna.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local FusionAltarBody = require(script.Parent.FusionAltarBody)

local FusionAltarModal = {}

local panel: CanvasGroup? = nil
local statusLabel: TextLabel? = nil
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local function buildChamber(container: Frame, spec: FusionAltarBody.ChamberSpec): ()
	local accent = UITheme.getElementPalette(spec.id).Primary
	local card = Instance.new("Frame")
	card.Name, card.BackgroundColor3, card.BorderSizePixel = spec.id .. "Chamber", UITheme.SheenLight, 0
	card.Position, card.Size, card.Parent =
		UDim2.fromScale((spec.index - 1) * 0.34, 0), UDim2.fromScale(0.32, 1), container
	ModalKit.styleSurface(card, accent)
	local title = ModalKit.makeLabel(card, "Title", 18)
	title.Position, title.Size = UDim2.fromScale(0.06, 0.05), UDim2.fromScale(0.88, 0.11)
	title.FontFace, title.TextColor3, title.TextXAlignment, title.Text =
		UITheme.FontDisplay, accent, Enum.TextXAlignment.Center, spec.title
	local sub = ModalKit.makeLabel(card, "Sub", 11)
	sub.Position, sub.Size = UDim2.fromScale(0.06, 0.155), UDim2.fromScale(0.88, 0.08)
	sub.FontFace, sub.TextColor3, sub.TextXAlignment, sub.Text =
		UITheme.FontLabel, UITheme.TextMuted, Enum.TextXAlignment.Center, spec.subtitle
	FusionAltarBody.buildEquationRow(card, spec, accent)
	FusionAltarBody.buildCostPanel(card, spec, accent)
	ModalKit.addButton(card, {
		text = "FUSE ELEMENT",
		x = 0.08,
		y = 0.82,
		width = 0.84,
		height = 0.13,
		accent = accent,
		onClick = function()
			ModalKit.fireRemote("FusionUnlockRequest", { recipeId = spec.id })
		end,
	}, buttonCleanups)
end

local function buildChrome(surface: Frame): ()
	local title = ModalKit.makeLabel(surface, "Title", 20)
	title.Position, title.Size = UDim2.fromScale(0.07, 0), UDim2.fromScale(0.86, 0.09)
	title.FontFace, title.TextColor3, title.TextXAlignment, title.Text =
		UITheme.FontDisplay, UITheme.DivineGold, Enum.TextXAlignment.Center, "FUSION ALTAR"
	statusLabel = ModalKit.makeLabel(surface, "FusionStatus", 11)
	statusLabel.Position, statusLabel.Size = UDim2.fromScale(0.07, 0.095), UDim2.fromScale(0.86, 0.065)
	statusLabel.FontFace, statusLabel.TextColor3, statusLabel.TextXAlignment =
		UITheme.FontLabel, UITheme.RunicCrystal, Enum.TextXAlignment.Center
	statusLabel.Text = "COMBINE MASTERED ELEMENTS TO AWAKEN HIGHER ARCANUM"
	ModalKit.addButton(surface, {
		text = "X",
		x = 0.92,
		y = 0,
		width = 0.08,
		height = 0.095,
		accent = UITheme.DivineGold,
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
		screenGui,
		"FusionAltarModal",
		UDim2.fromScale(0.72, 0.60),
		{ Vector2.new(650, 380), Vector2.new(960, 540) }
	)
	buildChrome(surface)
	local grid = Instance.new("Frame")
	grid.Name, grid.BackgroundTransparency = "Chambers", 1
	grid.Position, grid.Size, grid.Parent = UDim2.fromScale(0, 0.20), UDim2.fromScale(1, 0.80), surface
	for _, spec in FusionAltarBody.CHAMBERS do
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
