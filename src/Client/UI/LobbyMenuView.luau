--!strict
-- Main Menu Cinematográfico In-World (Paso 2A): rail vertical izquierdo + Logo oficial + Arena 3D viva (0 rombos).
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local AssetManifest, UITheme =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local AudioController = require(script.Parent.Parent.AudioController)
local CharacterAnimationController = require(script.Parent.Parent.CharacterAnimationController)
local LobbyCameraController = require(script.Parent.Parent.LobbyCameraController)
local LobbyMenuView = {}

export type LobbyCallbacks = { [string]: () -> () }
type ActionEntry = { id: string, title: string, subtitle: string, primary: boolean }
local ACTIONS: { ActionEntry } = {
	{ id = "PLAY", title = "PLAY", subtitle = "Enter the Arcane Sanctuary & elemental combat arena.", primary = true },
	{ id = "GRIMOIRE", title = "GRIMOIRE", subtitle = "Master 7 elements & loadout presets.", primary = false },
	{ id = "ALTAR", title = "FUSION ALTAR", subtitle = "Awaken Ice, Mist & Storm convergence.", primary = false },
	{ id = "SHOP", title = "RUNE FORGE", subtitle = "Transmute 5->1 runes & roll relic traits.", primary = false },
}
local SLIDE_OUT = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local HOVER_TWEEN = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local rootFrame: Frame?, railFrame: Frame?, subtitleLabel: TextLabel? = nil, nil, nil
local activeTween: Tween?, isOpenFlag, isTransitioning = nil, false, false
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local function makeScrimPanel(root: Frame): Frame
	local rail = Instance.new("Frame")
	rail.Name, rail.BorderSizePixel = "LeftRail", 0
	rail.Position, rail.Size = UDim2.fromScale(0, 0), UDim2.fromScale(0.40, 1)
	rail.BackgroundColor3, rail.BackgroundTransparency, rail.ZIndex, rail.Parent = UITheme.BackgroundDeep, 0, 4, root
	MagitecKit.applyHorizontalScrim(rail)
	local line = Instance.new("Frame")
	line.Name, line.BorderSizePixel = "RailAccentLine", 0
	line.Position, line.Size = UDim2.fromScale(0.08, 0.06), UDim2.new(0, 2, 0.86, 0)
	line.BackgroundColor3, line.BackgroundTransparency, line.Parent = UITheme.DivineGoldDark, 0.35, rail
	return rail
end
local function buildLogoHeader(rail: Frame): ()
	local haloUri = AssetManifest.UI.LobbyLogoHalo
	if typeof(haloUri) == "string" and haloUri ~= "" and haloUri ~= "rbxassetid://0" then
		local halo = Instance.new("ImageLabel")
		halo.Name, halo.BackgroundTransparency, halo.ScaleType = "LogoHalo", 1, Enum.ScaleType.Fit
		halo.Position, halo.Size = UDim2.fromScale(0.03, 0.05), UDim2.fromScale(0.92, 0.30)
		halo.Image, halo.ImageTransparency, halo.ZIndex, halo.Parent = haloUri, 0.72, 4, rail
	end
	local titleUri = AssetManifest.Wordmarks.Title
	if typeof(titleUri) == "string" and titleUri ~= "" and titleUri ~= "rbxassetid://0" then
		local logo = Instance.new("ImageLabel")
		logo.Name, logo.BackgroundTransparency, logo.ScaleType = "TitleWordmark", 1, Enum.ScaleType.Fit
		logo.Position, logo.Size = UDim2.fromScale(0.09, 0.065), UDim2.fromScale(0.80, 0.27)
		logo.Image, logo.ZIndex, logo.Parent = titleUri, 5, rail
		return
	end
	local fallback = ModalKit.makeLabel(rail, "TitleFallback", 32)
	fallback.Position, fallback.Size = UDim2.fromScale(0.12, 0.10), UDim2.fromScale(0.76, 0.12)
	fallback.FontFace, fallback.TextColor3, fallback.Text = UITheme.FontDisplay, UITheme.DivineGold, "MAGEIA REALMS"
end
local function runPlayTransition(callbacks: LobbyCallbacks): ()
	isTransitioning = true
	ModalKit.clearFocus()
	CharacterAnimationController.play("EnterCombat", 0.70)
	if railFrame then
		activeTween = TweenService:Create(railFrame, SLIDE_OUT, { Position = UDim2.fromScale(-0.42, 0) })
		activeTween:Play()
	end
	LobbyCameraController.flyInToCombat(function()
		isTransitioning, isOpenFlag = false, false
		if rootFrame then
			rootFrame.Visible = false
		end
		if callbacks.OnPlayArena then
			callbacks.OnPlayArena()
		end
	end)
end
local function invokeAction(actionId: string, callbacks: LobbyCallbacks): ()
	if isTransitioning then
		return
	end
	AudioController.playUiSfx("Click")
	if actionId == "PLAY" then
		runPlayTransition(callbacks)
		return
	end
	local key = (actionId == "GRIMOIRE" and "OnOpenGrimoire")
		or (actionId == "ALTAR" and "OnOpenAltar")
		or (actionId == "SHOP" and "OnOpenShop")
		or "OnOpenKeys"
	if callbacks[key] then
		callbacks[key]()
	end
end
local function bindRowHover(btn: TextButton, bar: Frame, label: TextLabel, entry: ActionEntry): ()
	local function setFocus(focused: boolean): ()
		if focused and subtitleLabel then
			subtitleLabel.Text = entry.subtitle
		end
		local barH = focused and 0.78 or (entry.primary and 0.56 or 0.24)
		local barCol = (focused or entry.primary) and UITheme.DivineGold or UITheme.DivineGoldDark
		TweenService:Create(bar, HOVER_TWEEN, { Size = UDim2.new(0, 4, barH, 0), BackgroundColor3 = barCol }):Play()
		TweenService:Create(label, HOVER_TWEEN, { Position = UDim2.fromScale(focused and 0.11 or 0.08, 0.12) }):Play()
		TweenService:Create(btn, HOVER_TWEEN, { BackgroundTransparency = focused and 0.42 or 0.88 }):Play()
	end
	local function onIn()
		setFocus(true)
	end
	local function onOut()
		setFocus(false)
	end
	connections[#connections + 1], connections[#connections + 2] =
		btn.MouseEnter:Connect(onIn), btn.MouseLeave:Connect(onOut)
	connections[#connections + 3], connections[#connections + 4] =
		btn.SelectionGained:Connect(onIn), btn.SelectionLost:Connect(onOut)
end
local function buildActionRow(rail: Frame, idx: number, entry: ActionEntry, callbacks: LobbyCallbacks): ()
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = entry.id .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale(0.12, 0.37 + (idx - 1) * 0.086), UDim2.fromScale(0.68, 0.072)
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel, btn.ZIndex, btn.Parent =
		UITheme.SurfacePanel, 0.88, 0, 5, rail
	local rowStroke = MagitecKit.applyBevelStroke(btn, UITheme.DivineGoldDark, 1, nil)
	rowStroke.Transparency = 0.78
	local bar = Instance.new("Frame")
	bar.Name, bar.BorderSizePixel, bar.AnchorPoint, bar.Position =
		"HoverBar", 0, Vector2.new(0, 0.5), UDim2.fromScale(0.02, 0.5)
	bar.Size = UDim2.new(0, 4, entry.primary and 0.56 or 0.24, 0)
	bar.BackgroundColor3, bar.Parent = entry.primary and UITheme.DivineGold or UITheme.DivineGoldDark, btn
	local label = ModalKit.makeLabel(btn, "Label", entry.primary and 22 or 18)
	label.Position, label.Size = UDim2.fromScale(0.08, 0.12), UDim2.fromScale(0.88, 0.76)
	label.FontFace, label.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Left
	label.TextColor3, label.Text = entry.primary and UITheme.DivineGold or UITheme.TextPrimary, entry.title
	label.TextStrokeColor3, label.TextStrokeTransparency = UITheme.BackgroundDeep, 0.35
	bindRowHover(btn, bar, label, entry)
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(
		btn,
		entry.primary and UITheme.DivineGold or UITheme.RunicCrystal,
		function()
			invokeAction(entry.id, callbacks)
		end
	)
end
local function buildFooter(rail: Frame, callbacks: LobbyCallbacks): ()
	local sub = ModalKit.makeLabel(rail, "ActionSubtitle", 12)
	sub.Position, sub.Size = UDim2.fromScale(0.12, 0.74), UDim2.fromScale(0.72, 0.06)
	sub.FontFace, sub.TextColor3, sub.TextWrapped = UITheme.FontBody, UITheme.TextMuted, true
	sub.TextXAlignment, sub.Text = Enum.TextXAlignment.Left, ACTIONS[1].subtitle
	subtitleLabel = sub
	local spec = { text = "KEYBINDS", x = 0.12, y = 0.84, width = 0.34, height = 0.056, accent = UITheme.RunicCrystal }
	spec.onClick = function()
		invokeAction("KEYS", callbacks)
	end
	ModalKit.addButton(rail, spec, buttonCleanups)
end
function LobbyMenuView.mount(screenGui: ScreenGui, callbacks: LobbyCallbacks): Frame
	if rootFrame then
		LobbyMenuView.destroy()
	end
	local root = Instance.new("Frame")
	root.Name, root.BorderSizePixel, root.Size, root.BackgroundTransparency, root.ZIndex, root.Visible, root.Parent =
		"LobbyMenuView", 0, UDim2.fromScale(1, 1), 1, 4, false, screenGui
	local rail = makeScrimPanel(root)
	buildLogoHeader(rail)
	for idx, entry in ACTIONS do
		buildActionRow(rail, idx, entry, callbacks)
	end
	buildFooter(rail, callbacks)
	root.Destroying:Once(LobbyMenuView.destroy)
	rootFrame, railFrame = root, rail
	return root
end
function LobbyMenuView.setOpen(open: boolean): ()
	isOpenFlag, isTransitioning = open, false
	if activeTween then
		activeTween:Cancel()
		activeTween = nil
	end
	if rootFrame then
		rootFrame.Visible = open
		if railFrame then
			railFrame.Position = UDim2.fromScale(0, 0)
		end
		if open then
			LobbyCameraController.activate()
			ModalKit.focusFirstButton(rootFrame)
		else
			LobbyCameraController.deactivate()
			ModalKit.clearFocus()
		end
	end
end
function LobbyMenuView.setRailHidden(hidden: boolean): ()
	if railFrame then
		railFrame.Visible = not hidden
	end
end
function LobbyMenuView.isOpen(): boolean
	return isOpenFlag
end
function LobbyMenuView.destroy(): ()
	if activeTween then
		activeTween:Cancel()
	end
	LobbyCameraController.deactivate()
	activeTween, isOpenFlag, isTransitioning, railFrame, subtitleLabel = nil, false, false, nil, nil
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	if rootFrame and rootFrame.Parent then
		rootFrame:Destroy()
	end
	rootFrame = nil
end
return table.freeze(LobbyMenuView)
