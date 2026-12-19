--!strict
-- Modal CanvasGroup de Rune Forge 5->1 y Relic Trait Roll con probabilidades visibles y Pity Counter (ToS).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)

local RuneForgeModal = {}

local modalGroup: CanvasGroup? = nil
local pityLabel: TextLabel? = nil
local traitLabel: TextLabel? = nil
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}

local function fireRemote(remoteName: string, firstArg: any, secondArg: any): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local remote = remotes:FindFirstChild(remoteName)
	if remote and remote:IsA("RemoteEvent") then
		if secondArg ~= nil then
			remote:FireServer(firstArg, secondArg)
		else
			remote:FireServer(firstArg)
		end
	end
end

local function makeLabel(parent: GuiObject, name: string, pos: UDim2, size: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = pos
	label.Size = size
	label.FontFace = UITheme.FontBody
	label.TextScaled = true
	label.TextColor3 = UITheme.TextPrimary
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

type ButtonSpec = { text: string, pos: UDim2, size: UDim2, onClick: () -> () }

local function makeActionButton(parent: GuiObject, spec: ButtonSpec): TextButton
	local button = Instance.new("TextButton")
	button.Name = spec.text .. "Button"
	button.Position = spec.pos
	button.Size = spec.size
	button.BackgroundColor3 = UITheme.SurfaceElevated
	button.BorderSizePixel = 0
	button.FontFace = UITheme.FontDisplay
	button.TextScaled = true
	button.TextColor3 = UITheme.DivineGold
	button.Text = spec.text
	button.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(UITheme.SlotCornerRadius, 0)
	corner.Parent = button
	local cleanup = UIAnimator.bindInteractiveButton(button, UITheme.RunicCrystal, spec.onClick)
	buttonCleanups[#buttonCleanups + 1] = cleanup
	return button
end

local function buildOddsPanel(panel: CanvasGroup): ()
	local odds = EconomyForgeMath.RELIC_ROLL_ODDS
	local oddsHeader = makeLabel(panel, "OddsHeader", UDim2.fromScale(0.06, 0.22), UDim2.fromScale(0.88, 0.08))
	oddsHeader.FontFace, oddsHeader.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	oddsHeader.Text = "RELIC ROLL ODDS (MAX ±10% COMBAT DELTA)"
	local oddsLine = makeLabel(panel, "OddsValues", UDim2.fromScale(0.06, 0.31), UDim2.fromScale(0.88, 0.09))
	oddsLine.Text = string.format(
		"Common %.0f%%  ·  Rare %.0f%%  ·  Epic %.0f%%  ·  Mythic %.0f%%",
		odds.Common * 100,
		odds.Rare * 100,
		odds.Epic * 100,
		odds.Mythic * 100
	)
	local pity = makeLabel(panel, "PityValue", UDim2.fromScale(0.06, 0.43), UDim2.fromScale(0.88, 0.09))
	pity.TextColor3 = UITheme.DivineGold
	pity.Text = string.format("PITY: 0 / %d (MYTHIC GUARANTEE)", EconomyForgeMath.PITY_GUARANTEE_THRESHOLD)
	pityLabel = pity
	local trait = makeLabel(panel, "TraitValue", UDim2.fromScale(0.06, 0.54), UDim2.fromScale(0.88, 0.09))
	trait.TextColor3, trait.Text = UITheme.TextMuted, "Equipped Trait: None"
	traitLabel = trait
end

local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if pityLabel and typeof(payload.PityCounter) == "number" then
		local count = math.floor(payload.PityCounter)
		pityLabel.Text =
			string.format("PITY: %d / %d (MYTHIC GUARANTEE)", count, EconomyForgeMath.PITY_GUARANTEE_THRESHOLD)
	end
	if traitLabel and typeof(payload.EquippedTrait) == "string" then
		local traitName = payload.EquippedTrait
		if traitName == "" then
			traitName = "None"
		end
		traitLabel.Text = "Equipped Trait: " .. traitName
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

local function decoratePanel(panel: CanvasGroup): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(UITheme.CornerRadius, 0), panel
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = UITheme.DivineGold, UITheme.StrokeThickness, panel
	local title = makeLabel(panel, "Title", UDim2.fromScale(0.06, 0.06), UDim2.fromScale(0.70, 0.12))
	title.FontFace, title.TextColor3, title.Text = UITheme.FontDisplay, UITheme.DivineGold, "RUNE FORGE & RELIC ALTAR"
end

local function buildActions(panel: CanvasGroup): ()
	makeActionButton(panel, {
		text = "CLOSE",
		pos = UDim2.fromScale(0.80, 0.07),
		size = UDim2.fromScale(0.14, 0.10),
		onClick = function()
			RuneForgeModal.setVisible(false)
		end,
	})
	makeActionButton(panel, {
		text = "FORGE 5→1",
		pos = UDim2.fromScale(0.06, 0.72),
		size = UDim2.fromScale(0.42, 0.18),
		onClick = function()
			fireRemote("RuneForgeRequest", "Basic", 1)
		end,
	})
	makeActionButton(panel, {
		text = "RELIC ROLL",
		pos = UDim2.fromScale(0.52, 0.72),
		size = UDim2.fromScale(0.42, 0.18),
		onClick = function()
			fireRemote("RelicRollRequest", 1, nil)
		end,
	})
end

function RuneForgeModal.mount(screenGui: ScreenGui): CanvasGroup
	if modalGroup then
		RuneForgeModal.destroy()
	end
	local panel = Instance.new("CanvasGroup")
	panel.Name, panel.AnchorPoint = "RuneForgeModal", Vector2.new(0.5, 0.5)
	panel.Position, panel.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.42, 0.44)
	panel.BackgroundColor3, panel.BorderSizePixel, panel.Visible = UITheme.SurfacePanel, 0, false
	panel.Parent = screenGui
	decoratePanel(panel)
	buildOddsPanel(panel)
	buildActions(panel)
	bindSyncRemote()
	panel.Destroying:Once(RuneForgeModal.destroy)
	modalGroup = panel
	return panel
end

function RuneForgeModal.setVisible(isOpen: boolean): ()
	if not modalGroup then
		return
	end
	modalGroup.Visible = isOpen
	if isOpen then
		UIAnimator.openModal(modalGroup)
	end
end

function RuneForgeModal.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(buttonCleanups)
	pityLabel = nil
	traitLabel = nil
	if modalGroup then
		local target = modalGroup
		modalGroup = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(RuneForgeModal)
