--!strict
-- Modal compacto de remapeo de Keybinds (IAS) conectado a KeybindController y ModalKit ("KEYS").
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local AudioController = require(script.Parent.Parent.AudioController)
local KeybindController = require(script.Parent.Parent.KeybindController)

local KeybindModal = {}

type ActionSpec = { id: string, label: string, col: number, row: number }
local ACTION_SPECS: { ActionSpec } = {
	{ id = "Spell1", label = "SPELL SLOT 1", col = 0, row = 0 },
	{ id = "Spell2", label = "SPELL SLOT 2", col = 0, row = 1 },
	{ id = "Spell3", label = "SPELL SLOT 3", col = 0, row = 2 },
	{ id = "Spell4", label = "SPELL SLOT 4", col = 0, row = 3 },
	{ id = "Spell5", label = "SPELL SLOT 5", col = 0, row = 4 },
	{ id = "ManaStep", label = "MANA-STEP", col = 1, row = 0 },
	{ id = "Guard", label = "ARCANE GUARD", col = 1, row = 1 },
	{ id = "Evasive", label = "EVASIVE BREAK", col = 1, row = 2 },
	{ id = "Slide", label = "SLIDE", col = 1, row = 3 },
	{ id = "SoftLock", label = "SOFT-LOCK", col = 1, row = 4 },
}

local panel: CanvasGroup? = nil
local statusLabel: TextLabel? = nil
local keyCaptions: { [string]: TextLabel } = {}
local listeningAction: string? = nil
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}
local unsubKeys: (() -> ())? = nil

local function refreshKeys(): ()
	for _, spec in ACTION_SPECS do
		local cap = keyCaptions[spec.id]
		if cap then
			if listeningAction == spec.id then
				cap.Text = "PRESS..."
			else
				cap.Text = KeybindController.getDisplayName(spec.id)
			end
		end
	end
end

local function setStatus(text: string, isError: boolean): ()
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = isError and UITheme.HealthGlow or UITheme.RunicCrystal
	end
end

local function onCloseClick(): ()
	listeningAction = nil
	KeybindModal.setVisible(false)
	ModalKit.notifyClosed("KEYS")
end

local function beginListen(specId: string, specLabel: string): ()
	listeningAction = specId
	setStatus("Press new key for " .. specLabel .. " (W/A/S/D/Space/Shift/Esc blocked)", false)
	refreshKeys()
end

local function buildRow(grid: Frame, spec: ActionSpec): ()
	local frame = Instance.new("Frame")
	frame.Name, frame.BorderSizePixel, frame.BackgroundColor3 = spec.id .. "Row", 0, UITheme.SheenLight
	frame.Position, frame.Size, frame.Parent =
		UDim2.fromScale(spec.col * 0.515, spec.row * 0.20), UDim2.fromScale(0.485, 0.175), grid
	ModalKit.styleSurface(frame, UITheme.StrokeNeutral)
	local nameLbl = ModalKit.makeLabel(frame, "ActionName", 11)
	nameLbl.Position, nameLbl.Size = UDim2.fromScale(0.05, 0.14), UDim2.fromScale(0.56, 0.72)
	nameLbl.FontFace, nameLbl.Text = UITheme.FontLabel, spec.label
	local btn = ModalKit.addButton(frame, {
		text = KeybindController.getDisplayName(spec.id),
		x = 0.64,
		y = 0.14,
		width = 0.32,
		height = 0.72,
		accent = UITheme.DivineGold,
		onClick = function()
			beginListen(spec.id, spec.label)
		end,
	}, buttonCleanups)
	local cap = btn:FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		keyCaptions[spec.id] = cap
	end
end

local function onResetClick(): ()
	listeningAction = nil
	KeybindController.resetDefaults()
	AudioController.playUiSfx("Click")
	setStatus("Restored default keybinds", false)
end

local function addChromeBtn(surface: Frame, text: string, box: { number }, cb: () -> ()): ()
	local accent = (text == "RESET") and UITheme.RunicCrystal or UITheme.DivineGold
	ModalKit.addButton(surface, {
		text = text,
		x = box[1],
		y = 0,
		width = box[2],
		height = 0.095,
		accent = accent,
		onClick = cb,
	}, buttonCleanups)
end

local function buildChrome(surface: Frame): ()
	local title = ModalKit.makeLabel(surface, "Title", 18)
	title.Size, title.FontFace = UDim2.fromScale(0.70, 0.10), UITheme.FontDisplay
	title.TextColor3, title.Text = UITheme.DivineGold, "KEYBINDS (IAS)"
	addChromeBtn(surface, "RESET", { 0.72, 0.16 }, onResetClick)
	addChromeBtn(surface, "X", { 0.90, 0.10 }, onCloseClick)
	local status = ModalKit.makeLabel(surface, "KeybindStatus", 11)
	status.Position, status.Size = UDim2.fromScale(0, 0.11), UDim2.fromScale(1, 0.07)
	status.FontFace, status.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	status.Text = "Click any action to rebind · Reserved movement keys are protected"
	statusLabel = status
end

local function onInputBegan(input: InputObject): ()
	if not listeningAction or not panel or not panel.Visible then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	local action = listeningAction
	listeningAction = nil
	local ok, reason = KeybindController.setKey(action, input.KeyCode)
	if ok then
		AudioController.playUiSfx("Click")
		setStatus("Bound " .. action .. " → " .. KeybindController.getDisplayName(action), false)
	else
		AudioController.playUiSfx("Error")
		setStatus(reason or "Reserved key blocked", true)
	end
	refreshKeys()
end

function KeybindModal.mount(screenGui: ScreenGui): CanvasGroup
	if panel then
		KeybindModal.destroy()
	end
	local bounds = { Vector2.new(540, 340), Vector2.new(740, 440) }
	local root, surface = ModalKit.createShell(screenGui, "KeybindModal", UDim2.fromScale(0.52, 0.52), bounds)
	buildChrome(surface)
	local grid = Instance.new("Frame")
	grid.Name, grid.BackgroundTransparency = "KeyGrid", 1
	grid.Position, grid.Size, grid.Parent = UDim2.fromScale(0, 0.21), UDim2.fromScale(1, 0.78), surface
	for _, spec in ACTION_SPECS do
		buildRow(grid, spec)
	end
	connections[#connections + 1] = UserInputService.InputBegan:Connect(onInputBegan)
	unsubKeys = KeybindController.onChanged(refreshKeys)
	root.Destroying:Once(KeybindModal.destroy)
	panel = root
	return root
end

function KeybindModal.setVisible(isOpen: boolean): ()
	if not panel then
		return
	end
	if not isOpen then
		listeningAction = nil
	end
	panel.Visible = isOpen
	if isOpen then
		refreshKeys()
		UIAnimator.openModal(panel)
	end
end

function KeybindModal.destroy(): ()
	listeningAction, statusLabel = nil, nil
	if unsubKeys then
		unsubKeys()
		unsubKeys = nil
	end
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(keyCaptions)
	if panel and panel.Parent then
		panel:Destroy()
	end
	panel = nil
end

return table.freeze(KeybindModal)
