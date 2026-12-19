--!strict
-- Dock Top-Right Magitec seguro bajo TopBar (ZIndex 20, 100% inglés): CurrencyStrip + ActionRail (4 botones).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local EconomyDockView = {}

local dockRoot: Frame?, essenceLabel: TextLabel? = nil, nil
local runeLabels: { [string]: TextLabel }, tabStrokes: { [string]: UIStroke } = {}, {}
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local RUNE_META = {
	{ Tier = "Basic", Tag = "B", ColorKey = "TextMuted", X = 0.352, W = 0.145 },
	{ Tier = "Intermediate", Tag = "I", ColorKey = "ManaGlow", X = 0.525, W = 0.12 },
	{ Tier = "Master", Tag = "M", ColorKey = "Lightning", X = 0.678, W = 0.12 },
	{ Tier = "Arcane", Tag = "A", ColorKey = "DivineGold", X = 0.830, W = 0.12 },
}

export type DockActions = {
	OnGrimoire: (() -> ())?,
	OnAltar: (() -> ())?,
	OnShop: (() -> ())?,
	OnQuests: (() -> ())?,
}

local function getRuneColor(colorKey: string): Color3
	if colorKey == "ManaGlow" then
		return UITheme.ManaGlow
	elseif colorKey == "Lightning" then
		return UITheme.Elements.Lightning.Primary
	elseif colorKey == "DivineGold" then
		return UITheme.DivineGold
	end
	return UITheme.TextMuted
end

local function addRuneCounters(strip: Frame): ()
	for _, entry in RUNE_META do
		ModalKit.addDiamond(strip, getRuneColor(entry.ColorKey), UDim2.fromScale(entry.X + 0.012, 0.5), 0.2)
		local label = ModalKit.makeLabel(strip, entry.Tier .. "RuneValue", 12)
		label.FontFace = UITheme.FontLabel
		label.Position, label.Size = UDim2.fromScale(entry.X + 0.034, 0.16), UDim2.fromScale(entry.W, 0.68)
		label.Text = entry.Tag .. " 0"
		if entry.Tier == "Basic" then
			label.Text = "B 100"
		end
		runeLabels[entry.Tier] = label
	end
end

local function buildCurrencyStrip(root: Frame): ()
	local strip = Instance.new("Frame")
	strip.Name, strip.Size = "CurrencyStrip", UDim2.fromScale(1, 0.44)
	strip.BackgroundColor3, strip.BackgroundTransparency, strip.BorderSizePixel = UITheme.SheenLight, 0.04, 0
	strip.Parent = root
	ModalKit.styleSurface(strip, UITheme.DivineGoldDark)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.Parent = UDim.new(0.025, 0), UDim.new(0.025, 0), strip
	ModalKit.addDiamond(strip, UITheme.DivineGold, UDim2.fromScale(0.022, 0.5), 0.24)
	local ess = ModalKit.makeLabel(strip, "EssencesValue", 12)
	ess.Position, ess.Size = UDim2.fromScale(0.052, 0.14), UDim2.fromScale(0.27, 0.72)
	ess.FontFace, ess.TextColor3, ess.Text = UITheme.FontDisplay, UITheme.DivineGold, "ESSENCES 100"
	essenceLabel = ess
	local divider = Instance.new("Frame")
	divider.Name, divider.AnchorPoint = "Divider", Vector2.new(0.5, 0.5)
	divider.Position, divider.Size = UDim2.fromScale(0.332, 0.5), UDim2.fromScale(0.004, 0.56)
	divider.BackgroundColor3, divider.BorderSizePixel, divider.Parent = UITheme.DivineGoldDark, 0, strip
	addRuneCounters(strip)
end

local function makeRailButton(rail: Frame, labelText: string, index: number, onClick: (() -> ())?): ()
	local isAccent = labelText == "ALTAR"
	local border = UITheme.DivineGoldDark
	local glyph = UITheme.DivineGold
	if isAccent then
		border, glyph = UITheme.DivineGold, UITheme.RunicCrystal
	end
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = labelText .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale((index - 1) * 0.255, 0), UDim2.fromScale(0.235, 1)
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel = UITheme.SheenLight, 0.04, 0
	btn.Parent = rail
	ModalKit.styleSurface(btn, border)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		tabStrokes[labelText] = stroke
	end
	ModalKit.addDiamond(btn, glyph, UDim2.fromScale(0.14, 0.5), 0.22)
	local caption = ModalKit.makeLabel(btn, "Label", 11)
	caption.Position, caption.Size = UDim2.fromScale(0.24, 0.16), UDim2.fromScale(0.70, 0.68)
	caption.FontFace, caption.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
	caption.Text = labelText
	if isAccent then
		caption.TextColor3 = UITheme.DivineGold
	end
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(btn, glyph, onClick)
end

local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if essenceLabel and typeof(payload.Essences) == "number" then
		essenceLabel.Text = "ESSENCES " .. tostring(math.floor(payload.Essences))
	end
	if typeof(payload.Runes) == "table" then
		for _, entry in RUNE_META do
			local amount = payload.Runes[entry.Tier]
			local label = runeLabels[entry.Tier]
			if label and typeof(amount) == "number" then
				label.Text = entry.Tag .. " " .. tostring(math.floor(amount))
			end
		end
	end
end

function EconomyDockView.setActiveTab(activeTab: string?): ()
	for name, stroke in tabStrokes do
		if name == activeTab then
			stroke.Color, stroke.Thickness = UITheme.RunicCrystal, 2.0
		else
			stroke.Color, stroke.Thickness = UITheme.DivineGoldDark, 1.4
		end
	end
end

function EconomyDockView.mount(screenGui: ScreenGui, actions: DockActions?): Frame
	if dockRoot then
		EconomyDockView.destroy()
	end
	local root = Instance.new("Frame")
	root.Name, root.BackgroundTransparency, root.ZIndex = "EconomyDockView", 1, 20
	root.AnchorPoint = Vector2.new(1, 0)
	root.Position, root.Size = UDim2.fromScale(0.988, 0.085), UDim2.fromScale(0.26, 0.084)
	root.Parent = screenGui
	ModalKit.constrain(root, Vector2.new(380, 74), Vector2.new(490, 92))
	buildCurrencyStrip(root)
	local rail = Instance.new("Frame")
	rail.Name, rail.BackgroundTransparency, rail.ZIndex = "ActionRail", 1, 20
	rail.Position, rail.Size, rail.Parent = UDim2.fromScale(0, 0.54), UDim2.fromScale(1, 0.46), root
	makeRailButton(rail, "GRIMOIRE", 1, actions and actions.OnGrimoire)
	makeRailButton(rail, "ALTAR", 2, actions and actions.OnAltar)
	makeRailButton(rail, "SHOP", 3, actions and actions.OnShop)
	makeRailButton(rail, "QUESTS", 4, actions and actions.OnQuests)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("EconomyStateSync")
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
	table.clear(runeLabels)
	table.clear(tabStrokes)
	essenceLabel = nil
	if dockRoot then
		local target = dockRoot
		dockRoot = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(EconomyDockView)
