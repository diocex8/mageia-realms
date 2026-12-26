--!strict
-- Dock Top-Right Magitec v2 (IDEA-135): sin abreviaturas B/I/M/A, sin solapes, pulso + modo combate.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InteractionMatrixRules = require(ReplicatedStorage.Shared.Logic.InteractionMatrixRules)
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local AudioController = require(script.Parent.Parent.AudioController)
local EconomyDockView = {}

type CurrencySpec = { key: string, shortTag: string, fullName: string, colorKey: string, initial: number }
local CURRENCIES: { CurrencySpec } = {
	{ key = "Essences", shortTag = "ESS", fullName = "Essences", colorKey = "DivineGold", initial = 100 },
	{ key = "Basic", shortTag = "BAS", fullName = "Basic Runes", colorKey = "TextMuted", initial = 100 },
	{ key = "Intermediate", shortTag = "INT", fullName = "Intermediate Runes", colorKey = "ManaGlow", initial = 0 },
	{ key = "Master", shortTag = "MST", fullName = "Master Runes", colorKey = "Lightning", initial = 0 },
	{ key = "Arcane", shortTag = "ARC", fullName = "Arcane Runes", colorKey = "DivineGold", initial = 0 },
}
export type DockActions = {
	OnGrimoire: (() -> ())?,
	OnAltar: (() -> ())?,
	OnForge: (() -> ())?,
	OnShop: (() -> ())?,
	OnQuests: (() -> ())?,
	OnKeys: (() -> ())?,
}

local dockRoot: Frame?, stripFrame: Frame?, tooltipLabel: TextLabel? = nil, nil, nil
local valueLabels: { [string]: TextLabel }, prevBalances: { [string]: number } = {}, {}
local tabStrokes: { [string]: UIStroke }, railButtons: { [string]: TextButton } = {}, {}
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () }, syncedOnce = {}, {}, false

local function resolveColor(colorKey: string): Color3
	if colorKey == "ManaGlow" then
		return UITheme.ManaGlow
	elseif colorKey == "Lightning" then
		return UITheme.Elements.Lightning.Primary
	elseif colorKey == "DivineGold" then
		return UITheme.DivineGold
	end
	return UITheme.TextMuted
end
local function bindCellHover(cell: Frame, fullName: string): ()
	connections[#connections + 1] = cell.MouseEnter:Connect(function()
		if tooltipLabel then
			tooltipLabel.Text, tooltipLabel.Visible = fullName, true
		end
	end)
	connections[#connections + 1] = cell.MouseLeave:Connect(function()
		if tooltipLabel then
			tooltipLabel.Visible = false
		end
	end)
end
local function buildCurrencyCell(strip: Frame, index: number, spec: CurrencySpec): ()
	local cell = Instance.new("Frame")
	cell.Name, cell.BackgroundTransparency = spec.key .. "Cell", 1
	cell.Position, cell.Size, cell.Parent =
		UDim2.fromScale((index - 1) * 0.20, 0.08), UDim2.fromScale(0.194, 0.84), strip
	local color = resolveColor(spec.colorKey)
	local img = Instance.new("ImageLabel")
	img.Name, img.BackgroundTransparency, img.ImageColor3 = "Icon", 1, UITheme.SheenLight
	img.Position, img.Size, img.ScaleType, img.Parent =
		UDim2.fromScale(0.01, 0.10), UDim2.fromScale(0.28, 0.80), Enum.ScaleType.Fit, cell
	if not MagitecKit.applySpriteAtlas(img, SpriteAtlasCatalog.economy(spec.key)) then
		img:Destroy()
		MagitecKit.createCrestBadge(cell, color, UDim2.fromScale(0.14, 0.5), 0.34)
	end
	local lbl = ModalKit.makeLabel(cell, spec.key .. "Value", 10)
	lbl.Position, lbl.Size = UDim2.fromScale(0.30, 0.12), UDim2.fromScale(0.69, 0.76)
	lbl.FontFace, lbl.TextColor3, lbl.Text = UITheme.FontDisplay, color, spec.shortTag .. " " .. tostring(spec.initial)
	valueLabels[spec.key] = lbl
	bindCellHover(cell, spec.fullName)
end
local function buildCurrencyStrip(root: Frame): ()
	local strip = Instance.new("Frame")
	strip.Name, strip.Size = "CurrencyStrip", UDim2.fromScale(1, 0.44)
	strip.BackgroundColor3, strip.BackgroundTransparency, strip.BorderSizePixel = UITheme.SheenLight, 0.04, 0
	strip.Parent = root
	ModalKit.styleSurface(strip, UITheme.DivineGoldDark)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.Parent = UDim.new(0.012, 0), UDim.new(0.012, 0), strip
	for idx, spec in CURRENCIES do
		buildCurrencyCell(strip, idx, spec)
	end
	stripFrame = strip
end
local function makeRailButton(rail: Frame, labelText: string, index: number, onClick: (() -> ())?): ()
	local isAccent = labelText == "ALTAR" or labelText == "SHOP"
	local border = labelText == "SHOP" and UITheme.ShopEmerald
		or (isAccent and UITheme.DivineGold or UITheme.DivineGoldDark)
	local glyph = labelText == "SHOP" and UITheme.ShopEmerald
		or (isAccent and UITheme.RunicCrystal or UITheme.DivineGold)
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = labelText .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale((index - 1) * 0.202, 0), UDim2.fromScale(0.190, 1)
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel, btn.Parent =
		UITheme.SheenLight, 0.04, 0, rail
	ModalKit.styleSurface(btn, border)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		tabStrokes[labelText] = stroke
	end
	local caption = ModalKit.makeLabel(btn, "Label", 11)
	caption.Position, caption.Size = UDim2.fromScale(0.06, 0.14), UDim2.fromScale(0.88, 0.72)
	caption.FontFace, caption.TextXAlignment, caption.Text = UITheme.FontDisplay, Enum.TextXAlignment.Center, labelText
	caption.TextColor3 = isAccent and UITheme.DivineGold or UITheme.TextPrimary
	railButtons[labelText] = btn
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(btn, glyph, onClick)
end
local function updateSingleBalance(spec: CurrencySpec, amount: any): boolean
	if typeof(amount) ~= "number" then
		return false
	end
	local floored, lbl = math.floor(amount), valueLabels[spec.key]
	if lbl then
		lbl.Text = spec.shortTag .. " " .. tostring(floored)
	end
	local gained = syncedOnce and prevBalances[spec.key] ~= nil and floored > prevBalances[spec.key]
	prevBalances[spec.key] = floored
	return gained
end
local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	local gained = updateSingleBalance(CURRENCIES[1], payload.Essences)
	if typeof(payload.Runes) == "table" then
		for idx = 2, #CURRENCIES do
			if updateSingleBalance(CURRENCIES[idx], payload.Runes[CURRENCIES[idx].key]) then
				gained = true
			end
		end
	end
	syncedOnce = true
	if gained and stripFrame then
		UIAnimator.pulseReady(stripFrame)
		AudioController.playUiSfx("CurrencyGain")
	end
end
function EconomyDockView.setActiveTab(activeTab: string?): ()
	for name, stroke in tabStrokes do
		stroke.Color = (name == activeTab) and UITheme.RunicCrystal or UITheme.DivineGoldDark
		stroke.Thickness = (name == activeTab) and 2.0 or 1.4
	end
end
function EconomyDockView.setVisible(visible: boolean): ()
	if dockRoot then
		dockRoot.Visible = visible
	end
end
-- Fix Error #37: los 5 botones (GRIMOIRE/ALTAR/SHOP/QUESTS/KEYS) permanecen Visible=true SIEMPRE (también al pulsar F o en combate).
function EconomyDockView.setCombatMode(inCombat: boolean): ()
	local vis = InteractionMatrixRules.computeHudRailVisibility(true, inCombat, false)
	for name, btn in railButtons do
		btn.Visible = (vis :: any)[name] ~= false
	end
	if stripFrame then
		local stroke = stripFrame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = inCombat and UITheme.HealthFill or UITheme.DivineGoldDark
		end
	end
end
local function buildActionRail(root: Frame, actions: DockActions?): ()
	local rail = Instance.new("Frame")
	rail.Name, rail.BackgroundTransparency, rail.ZIndex = "ActionRail", 1, 20
	rail.Position, rail.Size, rail.Parent = UDim2.fromScale(0, 0.54), UDim2.fromScale(1, 0.46), root
	makeRailButton(rail, "GRIMOIRE", 1, actions and actions.OnGrimoire)
	makeRailButton(rail, "ALTAR", 2, actions and actions.OnAltar)
	makeRailButton(rail, "FORGE", 3, actions and actions.OnForge)
	makeRailButton(rail, "SHOP", 4, actions and actions.OnShop)
	makeRailButton(rail, "KEYS", 5, actions and actions.OnKeys)
	local tip = ModalKit.makeLabel(root, "CurrencyTooltip", 11)
	tip.Position, tip.Size = UDim2.fromScale(0, 1.04), UDim2.fromScale(1, 0.24)
	tip.FontFace, tip.TextColor3, tip.TextXAlignment, tip.Visible =
		UITheme.FontLabel, UITheme.DivineGold, Enum.TextXAlignment.Right, false
	tooltipLabel = tip
end
function EconomyDockView.mount(screenGui: ScreenGui, actions: DockActions?): Frame
	if dockRoot then
		EconomyDockView.destroy()
	end
	local root = Instance.new("Frame")
	root.Name, root.BackgroundTransparency, root.ZIndex = "EconomyDockView", 1, 20
	root.AnchorPoint, root.Position = Vector2.new(1, 0), UDim2.fromScale(0.992, 0.014)
	root.Size, root.Parent = UDim2.fromScale(0.38, 0.080), screenGui
	ModalKit.constrain(root, Vector2.new(500, 72), Vector2.new(600, 86))
	buildCurrencyStrip(root)
	buildActionRail(root, actions)
	local syncObj = ReplicatedStorage:FindFirstChild("Remotes")
		and ReplicatedStorage.Remotes:FindFirstChild("EconomyStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onEconomySync)
	end
	root.Destroying:Once(EconomyDockView.destroy)
	dockRoot = root
	return root
end
function EconomyDockView.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(valueLabels)
	table.clear(prevBalances)
	table.clear(tabStrokes)
	table.clear(railButtons)
	stripFrame, tooltipLabel, syncedOnce = nil, nil, false
	if dockRoot and dockRoot.Parent then
		dockRoot:Destroy()
	end
	dockRoot = nil
end
return table.freeze(EconomyDockView)
