--!strict
-- Pantalla de carga rúnica "Astrolabe Awakening" v2: círculo multicapa, PreloadAsync, % real, Skip y failsafe 3.5s.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService, TweenService = game:GetService("RunService"), game:GetService("TweenService")
local AssetManifest, UITheme =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local LoadingPreloadHelper = require(script.Parent.LoadingPreloadHelper)
local LoadingScreen = {}
local NODE_SPECS = {
	{ Name = "Fire", Threshold = 0.25, Pos = UDim2.fromScale(0.5, 0.04) },
	{ Name = "Water", Threshold = 0.50, Pos = UDim2.fromScale(0.96, 0.5) },
	{ Name = "Wind", Threshold = 0.75, Pos = UDim2.fromScale(0.5, 0.96) },
	{ Name = "Lightning", Threshold = 1.00, Pos = UDim2.fromScale(0.04, 0.5) },
}
local FADE_OUT = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
export type LoadingHandle = {
	Gui: ScreenGui,
	Backdrop: CanvasGroup,
	Fill: Frame,
	PercentLabel: TextLabel,
	Nodes: { { Threshold: number, Frame: Frame } },
	Connection: RBXScriptConnection?,
	CleanupBtn: (() -> ())?,
	Dismissed: boolean,
}
type RingSpec = { color: Color3, scale: number }
local function hasAsset(assetId: any): boolean
	return typeof(assetId) == "string" and assetId ~= "" and assetId ~= "rbxassetid://0"
end
local function createRing(parent: GuiObject, name: string, assetId: string, spec: RingSpec): ImageLabel
	local ring = Instance.new("ImageLabel")
	ring.Name, ring.BackgroundTransparency, ring.ScaleType = name, 1, Enum.ScaleType.Fit
	ring.AnchorPoint, ring.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	ring.Size, ring.ImageColor3 = UDim2.fromScale(spec.scale, spec.scale), spec.color
	local ready = hasAsset(assetId)
	ring.Image, ring.Visible, ring.Parent = ready and assetId or "", ready, parent
	return ring
end
local function createNodes(hub: Frame): { { Threshold: number, Frame: Frame } }
	local nodes: { { Threshold: number, Frame: Frame } } = {}
	for _, spec in NODE_SPECS do
		local node = Instance.new("Frame")
		node.Name, node.AnchorPoint = "Node_" .. spec.Name, Vector2.new(0.5, 0.5)
		node.Position, node.Size = spec.Pos, UDim2.fromScale(0.055, 0.055)
		node.Rotation, node.BackgroundColor3, node.BorderSizePixel = 45, UITheme.SurfacePanel, 0
		node.ZIndex, node.Parent = 4, hub
		MagitecKit.applyBevelStroke(node, UITheme.DivineGoldDark, 1.5, nil)
		nodes[#nodes + 1] = { Threshold = spec.Threshold, Frame = node }
	end
	return nodes
end
local function createAstrolabe(root: GuiObject): ({ ImageLabel }, UIScale, { { Threshold: number, Frame: Frame } })
	local hub = Instance.new("Frame")
	hub.Name, hub.BackgroundTransparency = "AstrolabeHub", 1
	hub.AnchorPoint, hub.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.44)
	hub.Size, hub.Parent = UDim2.fromScale(0.42, 0.54), root
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, hub
	local ui = AssetManifest.UI
	local outer =
		createRing(hub, "AstrolabeRingOuter", ui.AstrolabeRingOuter, { color = UITheme.DivineGold, scale = 0.96 })
	local inner =
		createRing(hub, "AstrolabeRingInner", ui.AstrolabeRingInner, { color = UITheme.RunicCrystal, scale = 0.74 })
	local glyph = createRing(hub, "AstrolabeGlyphRing", ui.LobbyLogoHalo, { color = UITheme.DivineGold, scale = 0.50 })
	glyph.ImageTransparency = 0.25
	local core = createRing(hub, "CoreSigil", ui.ElementCoreSigil, { color = UITheme.SheenLight, scale = 0.24 })
	local coreScale = Instance.new("UIScale")
	coreScale.Name, coreScale.Parent = "PulseScale", core
	return { outer, inner, glyph, core }, coreScale, createNodes(hub)
end
local function addLabel(root: GuiObject, name: string, pos: UDim2, size: UDim2): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Name, lbl.BackgroundTransparency, lbl.Position, lbl.Size = name, 1, pos, size
	lbl.TextScaled, lbl.TextXAlignment, lbl.Parent = true, Enum.TextXAlignment.Left, root
	return lbl
end
local function createSkipButton(root: GuiObject, onSkip: () -> ()): () -> ()
	local btn = Instance.new("TextButton")
	btn.Name, btn.AnchorPoint, btn.Position = "SkipButton", Vector2.new(1, 1), UDim2.fromScale(0.94, 0.855)
	btn.Size, btn.BackgroundColor3, btn.BorderSizePixel = UDim2.fromScale(0.11, 0.055), UITheme.SurfacePanel, 0
	btn.Text, btn.ZIndex, btn.Parent = "", 6, root
	MagitecKit.applyRunicPanel(btn, UITheme.DivineGold, UDim.new(0, 6), UITheme.BackgroundDeep)
	local lbl = Instance.new("TextLabel")
	lbl.Name, lbl.BackgroundTransparency, lbl.Size = "SkipLabel", 1, UDim2.fromScale(1, 1)
	lbl.FontFace, lbl.Text, lbl.TextColor3, lbl.TextScaled, lbl.ZIndex, lbl.Parent =
		UITheme.FontDisplay, "SKIP", UITheme.DivineGold, true, 7, btn
	local pad = Instance.new("UITextSizeConstraint")
	pad.MaxTextSize, pad.MinTextSize, pad.Parent = 18, 10, lbl
	return UIAnimator.bindInteractiveButton(btn, UITheme.RunicCrystal, onSkip, btn)
end
local function createBrandMark(root: GuiObject): ()
	local wordmarkUri = AssetManifest.Wordmarks.Title
	if hasAsset(wordmarkUri) then
		local logo = Instance.new("ImageLabel")
		logo.Name, logo.BackgroundTransparency, logo.ScaleType = "TitleWordmark", 1, Enum.ScaleType.Fit
		logo.AnchorPoint, logo.Position, logo.Size, logo.Image, logo.Parent =
			Vector2.new(0, 0), UDim2.fromScale(0.02, 0.03), UDim2.fromScale(0.18, 0.24), wordmarkUri, root
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio, aspect.Parent = 1, logo
	else
		local title = addLabel(root, "TitleFallback", UDim2.fromScale(0.02, 0.03), UDim2.fromScale(0.28, 0.06))
		title.FontFace, title.TextColor3, title.Text = UITheme.FontDisplay, UITheme.DivineGold, "MAGEIA REALMS"
	end
end
local function createChrome(root: GuiObject): (Frame, TextLabel)
	createBrandMark(root)
	local pct = addLabel(root, "PercentLabel", UDim2.fromScale(0.06, 0.77), UDim2.fromScale(0.55, 0.045))
	pct.FontFace, pct.TextColor3, pct.Text = UITheme.FontDisplay, UITheme.DivineGold, "AWAKENING ARCANE REALMS · 0%"
	local lore = addLabel(root, "LoreTip", UDim2.fromScale(0.06, 0.82), UDim2.fromScale(0.72, 0.042))
	lore.FontFace, lore.TextColor3, lore.Text =
		UITheme.FontBody, UITheme.TextMuted, "Parry within 0.28s to deflect incoming spells with zero damage."
	local track = Instance.new("Frame")
	track.Name, track.Position, track.Size = "ProgressTrack", UDim2.fromScale(0.06, 0.885), UDim2.fromScale(0.88, 0.026)
	track.BackgroundColor3, track.BorderSizePixel, track.Parent = UITheme.SurfacePanel, 0, root
	MagitecKit.applyRunicPanel(track, UITheme.DivineGoldDark, UDim.new(0.5, 0), UITheme.BackgroundDeep)
	local fill = Instance.new("Frame")
	fill.Name, fill.Size, fill.BorderSizePixel, fill.BackgroundColor3, fill.Parent =
		"ProgressFill", UDim2.fromScale(0, 1), 0, UITheme.DivineGold, track
	MagitecKit.applyCorner(fill, UDim.new(0.5, 0))
	return fill, pct
end
function LoadingScreen.preloadCoreAssets(handle: LoadingHandle, onComplete: (() -> ())?): ()
	LoadingPreloadHelper.run(function(ratio: number)
		if not handle.Dismissed then
			LoadingScreen.setProgress(handle, ratio)
		end
	end, onComplete)
end
local function bindLifecycle(handle: LoadingHandle, rings: { ImageLabel }, coreScale: UIScale): ()
	local elapsed = 0
	handle.Connection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		rings[1].Rotation = (rings[1].Rotation + 14 * dt) % 360
		rings[2].Rotation = (rings[2].Rotation - 24 * dt) % 360
		rings[3].Rotation = (rings[3].Rotation + 36 * dt) % 360
		local pulse = math.sin(elapsed * 3.8)
		coreScale.Scale, rings[4].ImageTransparency = 1.0 + pulse * 0.08, 0.14 - pulse * 0.10
	end)
	handle.CleanupBtn = createSkipButton(handle.Backdrop, function()
		LoadingScreen.dismiss(handle)
	end)
	task.delay(3.5, function()
		if not handle.Dismissed then
			LoadingScreen.dismiss(handle)
		end
	end)
	handle.Gui.Destroying:Once(function()
		handle.Dismissed = true
		if handle.Connection then
			handle.Connection:Disconnect()
			handle.Connection = nil
		end
		if handle.CleanupBtn then
			handle.CleanupBtn()
			handle.CleanupBtn = nil
		end
	end)
end
function LoadingScreen.mount(parent: Instance): LoadingHandle
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "MageiaLoadingScreen", false, true
	gui.ScreenInsets, gui.DisplayOrder, gui.Parent = Enum.ScreenInsets.DeviceSafeInsets, 100, parent
	local root = Instance.new("CanvasGroup")
	root.Name, root.Size, root.BorderSizePixel = "Backdrop", UDim2.fromScale(1, 1), 0
	root.BackgroundColor3, root.GroupTransparency, root.Parent = UITheme.BackgroundDeep, 0, gui
	local rings, coreScale, nodes = createAstrolabe(root)
	local fill, pct = createChrome(root)
	local handle: LoadingHandle =
		{ Gui = gui, Backdrop = root, Fill = fill, PercentLabel = pct, Nodes = nodes, Dismissed = false }
	bindLifecycle(handle, rings, coreScale)
	return handle
end
function LoadingScreen.setProgress(handle: LoadingHandle, ratio: number): ()
	if typeof(ratio) ~= "number" or ratio ~= ratio then
		return
	end
	local safe = math.clamp(ratio, 0, 1)
	handle.Fill.Size = UDim2.fromScale(safe, 1)
	handle.PercentLabel.Text = string.format("AWAKENING ARCANE REALMS · %d%%", math.floor(safe * 100 + 0.5))
	for _, entry in handle.Nodes do
		entry.Frame.BackgroundColor3 = safe >= entry.Threshold and UITheme.RunicCrystal or UITheme.SurfacePanel
	end
end
function LoadingScreen.dismiss(handle: LoadingHandle): ()
	if handle.Dismissed then
		return
	end
	handle.Dismissed = true
	if handle.Connection then
		handle.Connection:Disconnect()
		handle.Connection = nil
	end
	if handle.Backdrop and handle.Backdrop.Parent then
		local tw = TweenService:Create(handle.Backdrop, FADE_OUT, { GroupTransparency = 1 })
		tw.Completed:Once(function()
			if handle.Gui and handle.Gui.Parent then
				handle.Gui:Destroy()
			end
		end)
		tw:Play()
	elseif handle.Gui and handle.Gui.Parent then
		handle.Gui:Destroy()
	end
end
return table.freeze(LoadingScreen)
