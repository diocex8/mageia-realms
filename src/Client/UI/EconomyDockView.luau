--!strict
-- Dock Top-Right Twin Relic Bar (100% inglés): CurrencyStrip (Essences + 4 Runes) y ActionRail.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)

local EconomyDockView = {}

local dockRoot: Frame? = nil
local essenceLabel: TextLabel? = nil
local runeLabels: { [string]: TextLabel } = {}
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}

local RUNE_META = {
	{ Tier = "Basic", Tag = "B", ColorKey = "TextMuted" },
	{ Tier = "Intermediate", Tag = "I", ColorKey = "ManaGlow" },
	{ Tier = "Master", Tag = "M", ColorKey = "Lightning" },
	{ Tier = "Arcane", Tag = "A", ColorKey = "DivineGold" },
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

local function applyRelicStyle(frame: GuiObject, radiusPx: number, brightBorder: boolean): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = frame
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Color = ColorSequence.new(UITheme.SurfaceElevated, UITheme.BackgroundDeep)
	bgGrad.Rotation = 90
	bgGrad.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.2
	stroke.Color = UITheme.DivineGold
	if not brightBorder then
		stroke.Color = UITheme.DivineGoldDark
	end
	stroke.Parent = frame
	local strokeGrad = Instance.new("UIGradient")
	strokeGrad.Color = ColorSequence.new(UITheme.DivineGold, UITheme.DivineGoldDark)
	strokeGrad.Rotation = 90
	strokeGrad.Parent = stroke
	local topGlow = Instance.new("Frame")
	topGlow.Name, topGlow.Size, topGlow.Position = "TopGlow", UDim2.fromScale(0.88, 0.04), UDim2.fromScale(0.06, 0.02)
	topGlow.BackgroundColor3, topGlow.BackgroundTransparency = UITheme.SheenLight, 0.72
	topGlow.BorderSizePixel, topGlow.Parent = 0, frame
end

local function addDiamond(parent: GuiObject, color: Color3, posScale: UDim2, sizeScale: number): Frame
	local gem = Instance.new("Frame")
	gem.Name, gem.AnchorPoint = "Glyph", Vector2.new(0.5, 0.5)
	gem.Position, gem.Size = posScale, UDim2.fromScale(sizeScale, sizeScale)
	gem.BackgroundColor3, gem.BorderSizePixel, gem.Rotation = color, 0, 45
	gem.Parent = parent
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = 1
	aspect.Parent = gem
	return gem
end

local function makeCappedText(parent: GuiObject, name: string, maxPx: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency = name, 1
	label.FontFace, label.TextScaled = UITheme.FontLabel, true
	label.TextColor3, label.TextXAlignment = UITheme.TextPrimary, Enum.TextXAlignment.Left
	label.Parent = parent
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = maxPx, 8, label
	return label
end

local function addRuneCounters(strip: Frame): ()
	for idx, entry in RUNE_META do
		local baseX = 0.365 + (idx - 1) * 0.162
		addDiamond(strip, getRuneColor(entry.ColorKey), UDim2.fromScale(baseX + 0.016, 0.5), 0.20)
		local label = makeCappedText(strip, entry.Tier .. "RuneValue", 12)
		label.Position, label.Size = UDim2.fromScale(baseX + 0.042, 0.16), UDim2.fromScale(0.116, 0.68)
		if entry.Tier == "Basic" then
			label.Text = "B 100"
		else
			label.Text = entry.Tag .. " 0"
		end
		runeLabels[entry.Tier] = label
	end
end

local function buildCurrencyStrip(root: Frame): ()
	local strip = Instance.new("Frame")
	strip.Name, strip.Size = "CurrencyStrip", UDim2.fromScale(1, 0.44)
	strip.BackgroundColor3, strip.BackgroundTransparency, strip.BorderSizePixel = UITheme.SheenLight, 0.05, 0
	strip.Parent = root
	applyRelicStyle(strip, 6, false)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.025, 0), UDim.new(0.025, 0)
	pad.Parent = strip
	addDiamond(strip, UITheme.DivineGold, UDim2.fromScale(0.025, 0.5), 0.25)
	local ess = makeCappedText(strip, "EssencesValue", 12)
	ess.Position, ess.Size = UDim2.fromScale(0.058, 0.14), UDim2.fromScale(0.268, 0.72)
	ess.FontFace, ess.TextColor3, ess.Text = UITheme.FontDisplay, UITheme.DivineGold, "ESSENCES 100"
	essenceLabel = ess
	local divider = Instance.new("Frame")
	divider.Name, divider.AnchorPoint = "Divider", Vector2.new(0.5, 0.5)
	divider.Position, divider.Size = UDim2.fromScale(0.34, 0.5), UDim2.fromScale(0.003, 0.56)
	divider.BackgroundColor3, divider.BorderSizePixel, divider.Parent = UITheme.DivineGoldDark, 0, strip
	addRuneCounters(strip)
end

local function makeRailButton(rail: Frame, labelText: string, index: number, onClick: (() -> ())?): ()
	local isAccent = labelText == "ALTAR"
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor = labelText .. "Button", false
	btn.Position = UDim2.fromScale((index - 1) * 0.34, 0)
	btn.Size = UDim2.fromScale(0.32, 1)
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel = UITheme.SheenLight, 0.05, 0
	btn.Text, btn.Parent = "", rail
	applyRelicStyle(btn, 5, isAccent)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.08, 0), UDim.new(0.06, 0)
	pad.Parent = btn
	local glyphColor = UITheme.DivineGold
	if isAccent then
		glyphColor = UITheme.RunicCrystal
	end
	addDiamond(btn, glyphColor, UDim2.fromScale(0.12, 0.5), 0.24)
	local caption = makeCappedText(btn, "Label", 12)
	caption.Position, caption.Size = UDim2.fromScale(0.24, 0.16), UDim2.fromScale(0.74, 0.68)
	caption.FontFace, caption.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
	caption.Text = labelText
	if isAccent then
		caption.TextColor3 = UITheme.DivineGold
	end
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(btn, glyphColor, onClick)
end

export type DockActions = {
	OnGrimoire: (() -> ())?,
	OnAltar: (() -> ())?,
	OnShop: (() -> ())?,
}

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

local function bindSyncRemote(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("EconomyStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onEconomySync)
	end
end

function EconomyDockView.mount(screenGui: ScreenGui, actions: DockActions?): Frame
	if dockRoot then
		EconomyDockView.destroy()
	end
	local root = Instance.new("Frame")
	root.Name, root.BackgroundTransparency = "EconomyDockView", 1
	root.AnchorPoint = Vector2.new(1, 0)
	root.Position, root.Size = UDim2.fromScale(0.988, 0.018), UDim2.fromScale(0.24, 0.086)
	root.Parent = screenGui
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize, constraint.MaxSize, constraint.Parent = Vector2.new(360, 78), Vector2.new(470, 96), root
	buildCurrencyStrip(root)
	local rail = Instance.new("Frame")
	rail.Name, rail.BackgroundTransparency = "ActionRail", 1
	rail.Position, rail.Size, rail.Parent = UDim2.fromScale(0, 0.54), UDim2.fromScale(1, 0.46), root
	makeRailButton(rail, "GRIMOIRE", 1, actions and actions.OnGrimoire)
	makeRailButton(rail, "ALTAR", 2, actions and actions.OnAltar)
	makeRailButton(rail, "SHOP", 3, actions and actions.OnShop)
	bindSyncRemote()
	root.Destroying:Once(EconomyDockView.destroy)
	dockRoot = root
	return root
end

function EconomyDockView.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(buttonCleanups)
	table.clear(runeLabels)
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
