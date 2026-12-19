--!strict
-- Dock lateral de economía (100% inglés): GRIMOIRE, ALTAR, SHOP y contadores reactivos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)

local EconomyDockView = {}

local dockFrame: Frame? = nil
local essenceLabel: TextLabel? = nil
local runeLabels: { [string]: TextLabel } = {}
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}

local function stylePanel(panel: GuiObject): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(UITheme.CornerRadius, 0)
	corner.Parent = panel
	local stroke = Instance.new("UIStroke")
	stroke.Color = UITheme.DivineGoldDark
	stroke.Thickness = UITheme.StrokeThickness
	stroke.Parent = panel
end

local function makeLabel(parent: GuiObject, name: string, pos: UDim2, size: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = pos
	label.Size = size
	label.FontFace = UITheme.FontLabel
	label.TextScaled = true
	label.TextColor3 = UITheme.TextPrimary
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makeNavButton(parent: GuiObject, text: string, posY: number, onClick: (() -> ())?): TextButton
	local button = Instance.new("TextButton")
	button.Name = text .. "Button"
	button.Position = UDim2.fromScale(0.06, posY)
	button.Size = UDim2.fromScale(0.88, 0.13)
	button.BackgroundColor3 = UITheme.SurfaceElevated
	button.BorderSizePixel = 0
	button.FontFace = UITheme.FontDisplay
	button.TextScaled = true
	button.TextColor3 = UITheme.DivineGold
	button.Text = text
	button.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(UITheme.SlotCornerRadius, 0)
	corner.Parent = button
	local cleanup = UIAnimator.bindInteractiveButton(button, UITheme.DivineGold, onClick)
	buttonCleanups[#buttonCleanups + 1] = cleanup
	return button
end

local function buildCounters(panel: Frame): ()
	essenceLabel = makeLabel(panel, "EssencesValue", UDim2.fromScale(0.08, 0.04), UDim2.fromScale(0.84, 0.09))
	if essenceLabel then
		essenceLabel.TextColor3 = UITheme.DivineGold
		essenceLabel.Text = "Essences: 100"
	end
	local tiers = { "Basic", "Intermediate", "Master", "Arcane" }
	for index, tier in tiers do
		local posY = 0.14 + (index - 1) * 0.085
		local label = makeLabel(panel, tier .. "RuneValue", UDim2.fromScale(0.08, posY), UDim2.fromScale(0.84, 0.075))
		label.TextColor3 = UITheme.TextMuted
		if tier == "Basic" then
			label.Text = "Basic: 100"
		else
			label.Text = tier .. ": 0"
		end
		runeLabels[tier] = label
	end
end

local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if essenceLabel and typeof(payload.Essences) == "number" then
		essenceLabel.Text = "Essences: " .. tostring(math.floor(payload.Essences))
	end
	if typeof(payload.Runes) == "table" then
		for tier, label in runeLabels do
			local amount = payload.Runes[tier]
			if typeof(amount) == "number" then
				label.Text = tier .. ": " .. tostring(math.floor(amount))
			end
		end
	end
end

local function bindSyncRemote(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local syncObj = remotes:FindFirstChild("EconomyStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onEconomySync)
	end
end

function EconomyDockView.mount(screenGui: ScreenGui, onOpenForge: (() -> ())?): Frame
	if dockFrame then
		EconomyDockView.destroy()
	end
	local panel = Instance.new("Frame")
	panel.Name = "EconomyDockView"
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.fromScale(0.985, 0.5)
	panel.Size = UDim2.fromScale(0.145, 0.36)
	panel.BackgroundColor3 = UITheme.SurfacePanel
	panel.BackgroundTransparency = 0.14
	panel.BorderSizePixel = 0
	panel.Parent = screenGui
	stylePanel(panel)
	buildCounters(panel)
	makeNavButton(panel, "GRIMOIRE", 0.52, nil)
	makeNavButton(panel, "ALTAR", 0.67, onOpenForge)
	makeNavButton(panel, "SHOP", 0.82, nil)
	bindSyncRemote()
	panel.Destroying:Once(EconomyDockView.destroy)
	dockFrame = panel
	return panel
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
	if dockFrame then
		local target = dockFrame
		dockFrame = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(EconomyDockView)
