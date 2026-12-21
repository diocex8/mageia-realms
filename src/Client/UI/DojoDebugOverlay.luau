--!strict
-- Overlay táctico del Arcane Dojo: DPS en vivo, barra de Stun y toggle de visualizador de Hitboxes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)

local DojoDebugOverlay = {}

local panelFrame: Frame? = nil
local dpsLabel: TextLabel? = nil
local stunFill: Frame? = nil
local hitboxBoxes: { SelectionBox } = {}
local connections: { RBXScriptConnection } = {}
local visible = false
local hitboxesEnabled = false
local initialized = false

local function clearHitboxVisuals(): ()
	for _, box in hitboxBoxes do
		box:Destroy()
	end
	table.clear(hitboxBoxes)
end

local function attachBox(root: Instance?): ()
	if root and root:IsA("BasePart") then
		local box = Instance.new("SelectionBox")
		box.Name = "DojoHitboxVisual"
		box.Adornee = root
		box.Color3 = UITheme.RunicCrystal
		box.LineThickness = 0.04
		box.Transparency = 0.35
		box.Parent = root
		hitboxBoxes[#hitboxBoxes + 1] = box
	end
end

local function rebuildHitboxVisuals(): ()
	clearHitboxVisuals()
	if not hitboxesEnabled then
		return
	end
	for _, player in Players:GetPlayers() do
		attachBox(player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
	end
	local dummies = Workspace:FindFirstChild("DojoDummies")
	if dummies then
		for _, child in dummies:GetChildren() do
			if child:IsA("Model") then
				attachBox(child:FindFirstChild("HumanoidRootPart"))
			end
		end
	end
end

local function createText(parent: GuiObject, name: string, pos: UDim2, size: UDim2): TextLabel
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

local function buildControls(panel: Frame): ()
	local track = Instance.new("Frame")
	track.Name, track.Position, track.Size = "StunTrack", UDim2.fromScale(0.06, 0.60), UDim2.fromScale(0.88, 0.10)
	track.BackgroundColor3, track.BorderSizePixel = UITheme.BackgroundDeep, 0
	track.Parent = panel
	local fill = Instance.new("Frame")
	fill.Name, fill.Size, fill.BorderSizePixel = "StunFill", UDim2.fromScale(0, 1), 0
	fill.BackgroundColor3, fill.Parent = UITheme.RunicCrystal, track
	stunFill = fill

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name, toggleBtn.Position = "HitboxButton", UDim2.fromScale(0.06, 0.74)
	toggleBtn.Size, toggleBtn.BackgroundColor3 = UDim2.fromScale(0.88, 0.20), UITheme.BackgroundDeep
	toggleBtn.FontFace, toggleBtn.TextScaled = UITheme.FontLabel, true
	toggleBtn.TextColor3, toggleBtn.Text = UITheme.TextPrimary, "HITBOXES: OFF"
	toggleBtn.Parent = panel
	UIAnimator.bindInteractiveButton(toggleBtn, UITheme.RunicCrystal, function()
		DojoDebugOverlay.toggleHitboxes()
		if hitboxesEnabled then
			toggleBtn.Text = "HITBOXES: ON"
		else
			toggleBtn.Text = "HITBOXES: OFF"
		end
	end)
end

local function buildPanel(screenGui: ScreenGui): Frame
	local panel = Instance.new("Frame")
	panel.Name, panel.Position = "DojoDebugOverlay", UDim2.fromScale(0.02, 0.24)
	panel.Size, panel.BackgroundColor3 = UDim2.fromScale(0.18, 0.14), UITheme.SurfacePanel
	panel.BackgroundTransparency, panel.BorderSizePixel, panel.Visible = 0.18, 0, visible
	panel.Parent = screenGui
	MagitecKit.applyBevelStroke(panel, UITheme.DivineGoldDark, UITheme.StrokeThickness, nil)
	local header = createText(panel, "Header", UDim2.fromScale(0.06, 0.08), UDim2.fromScale(0.88, 0.22))
	header.Text, header.FontFace, header.TextColor3 = "DOJO TELEMETRY", UITheme.FontDisplay, UITheme.DivineGold
	dpsLabel = createText(panel, "DpsValue", UDim2.fromScale(0.06, 0.32), UDim2.fromScale(0.88, 0.24))
	if dpsLabel then
		dpsLabel.Text = "DPS: 0.0  ·  TOTAL: 0"
	end
	buildControls(panel)
	return panel
end

local function onTelemetry(stats: any): ()
	if typeof(stats) ~= "table" then
		return
	end
	if dpsLabel and typeof(stats.dps) == "number" and typeof(stats.totalDamage) == "number" then
		dpsLabel.Text = string.format("DPS: %.1f  ·  TOTAL: %d", stats.dps, math.floor(stats.totalDamage + 0.5))
	end
	if stunFill and typeof(stats.stunRemaining) == "number" then
		local ratio = math.clamp(stats.stunRemaining / 2.0, 0, 1)
		UIAnimator.tweenBarFill(stunFill, ratio, 0.12, UITheme.RunicCrystal)
	end
end

function DojoDebugOverlay.init(screenGui: ScreenGui?): ()
	if initialized then
		return
	end
	initialized = true
	if screenGui then
		panelFrame = buildPanel(screenGui)
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
	local syncObj = remotes and remotes:WaitForChild("DummyTelemetrySync", 8)
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onTelemetry)
	end
	script.Destroying:Once(DojoDebugOverlay.destroy)
end

function DojoDebugOverlay.toggle(): ()
	visible = not visible
	if panelFrame then
		panelFrame.Visible = visible
	end
end

function DojoDebugOverlay.toggleHitboxes(): ()
	hitboxesEnabled = not hitboxesEnabled
	rebuildHitboxVisuals()
end

function DojoDebugOverlay.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	clearHitboxVisuals()
	if panelFrame then
		panelFrame:Destroy()
		panelFrame = nil
	end
	dpsLabel = nil
	stunFill = nil
	initialized = false
end

return table.freeze(DojoDebugOverlay)
