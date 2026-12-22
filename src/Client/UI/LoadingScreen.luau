--!strict
-- Pantalla de carga original "Astrolabe Awakening" v1.2 (anillos reactivos + 4 nodos cardinales).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local LoadingScreen = {}

local NODE_SPECS = {
	{ Name = "Fire", Threshold = 0.25, Pos = UDim2.fromScale(0.5, 0.08) },
	{ Name = "Water", Threshold = 0.50, Pos = UDim2.fromScale(0.92, 0.5) },
	{ Name = "Wind", Threshold = 0.75, Pos = UDim2.fromScale(0.5, 0.92) },
	{ Name = "Lightning", Threshold = 1.00, Pos = UDim2.fromScale(0.08, 0.5) },
}

export type LoadingHandle = {
	Gui: ScreenGui,
	Fill: Frame,
	Nodes: { { Threshold: number, Frame: Frame } },
	Connection: RBXScriptConnection?,
	Dismissed: boolean,
}

local function hasValidAsset(assetId: string): boolean
	return typeof(assetId) == "string" and assetId ~= "" and assetId ~= "rbxassetid://0"
end

local function createRing(parent: GuiObject, name: string, assetId: string, color: Color3): ImageLabel
	local ring = Instance.new("ImageLabel")
	ring.Name = name
	ring.BackgroundTransparency = 1
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(0.96, 0.96)
	ring.ImageColor3 = color
	local ready = hasValidAsset(assetId)
	ring.Image = ""
	ring.Visible = ready
	if ready then
		ring.Image = assetId
	end
	ring.Parent = parent
	return ring
end

local function createNodes(hub: Frame): { { Threshold: number, Frame: Frame } }
	local nodes: { { Threshold: number, Frame: Frame } } = {}
	for _, spec in NODE_SPECS do
		local node = Instance.new("Frame")
		node.Name, node.AnchorPoint = "Node_" .. spec.Name, Vector2.new(0.5, 0.5)
		node.Position, node.Size = spec.Pos, UDim2.fromScale(0.06, 0.06)
		node.Rotation, node.BackgroundColor3, node.BorderSizePixel = 45, UITheme.SurfacePanel, 0
		node.Parent = hub
		MagitecKit.applyBevelStroke(node, UITheme.DivineGoldDark, 1.5, nil)
		nodes[#nodes + 1] = { Threshold = spec.Threshold, Frame = node }
	end
	return nodes
end

local function createAstrolabe(root: Frame): (ImageLabel, ImageLabel, { { Threshold: number, Frame: Frame } })
	local hub = Instance.new("Frame")
	hub.Name, hub.BackgroundTransparency = "AstrolabeHub", 1
	hub.AnchorPoint, hub.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.64, 0.46)
	hub.Size, hub.Parent = UDim2.fromScale(0.46, 0.62), root
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, hub
	local outer = createRing(hub, "AstrolabeRingOuter", AssetManifest.UI.AstrolabeRingOuter, UITheme.DivineGold)
	local inner = createRing(hub, "AstrolabeRingInner", AssetManifest.UI.AstrolabeRingInner, UITheme.RunicCrystal)
	return outer, inner, createNodes(hub)
end

local function addLabel(root: Frame, name: string, pos: UDim2, size: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency, label.Position, label.Size = name, 1, pos, size
	label.TextScaled, label.TextXAlignment = true, Enum.TextXAlignment.Left
	label.Parent = root
	return label
end

local function createChrome(root: Frame): Frame
	local wordmarkUri = AssetManifest.Wordmarks.Title
	if hasValidAsset(wordmarkUri) then
		local logo = Instance.new("ImageLabel")
		logo.Name, logo.BackgroundTransparency, logo.ScaleType = "TitleWordmark", 1, Enum.ScaleType.Fit
		logo.Position, logo.Size = UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.34, 0.36)
		logo.Image, logo.Parent = wordmarkUri, root
	else
		local title = addLabel(root, "Title", UDim2.fromScale(0.06, 0.14), UDim2.fromScale(0.36, 0.12))
		title.FontFace, title.TextColor3, title.Text = UITheme.FontDisplay, UITheme.DivineGold, "MAGEIA REALMS"
	end
	local lore = addLabel(root, "LoreTip", UDim2.fromScale(0.06, 0.80), UDim2.fromScale(0.56, 0.06))
	lore.FontFace, lore.TextColor3 = UITheme.FontBody, UITheme.TextMuted
	lore.Text = "Parry within 0.28s to deflect incoming spells with zero damage."
	local track = Instance.new("Frame")
	track.Name, track.Position = "ProgressTrack", UDim2.fromScale(0.06, 0.88)
	track.Size, track.BackgroundColor3, track.BorderSizePixel = UDim2.fromScale(0.88, 0.03), UITheme.SurfacePanel, 0
	track.Parent = root
	local fill = Instance.new("Frame")
	fill.Name, fill.Size, fill.BorderSizePixel = "ProgressFill", UDim2.fromScale(0, 1), 0
	fill.BackgroundColor3, fill.Parent = UITheme.DivineGold, track
	return fill
end

function LoadingScreen.mount(parent: Instance): LoadingHandle
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "MageiaLoadingScreen", false, true
	gui.ScreenInsets, gui.DisplayOrder, gui.Parent = Enum.ScreenInsets.DeviceSafeInsets, 100, parent
	local root = Instance.new("Frame")
	root.Name, root.Size, root.BorderSizePixel = "Backdrop", UDim2.fromScale(1, 1), 0
	root.BackgroundColor3, root.Parent = UITheme.BackgroundDeep, gui
	local outer, inner, nodes = createAstrolabe(root)
	local fill = createChrome(root)
	local conn = RunService.RenderStepped:Connect(function(dt)
		outer.Rotation = (outer.Rotation + 12 * dt) % 360
		inner.Rotation = (inner.Rotation - 18 * dt) % 360
	end)
	local handle: LoadingHandle = { Gui = gui, Fill = fill, Nodes = nodes, Connection = conn, Dismissed = false }
	task.delay(3.5, function()
		if not handle.Dismissed then
			LoadingScreen.dismiss(handle)
		end
	end)
	gui.Destroying:Once(function()
		handle.Dismissed = true
		if handle.Connection then
			handle.Connection:Disconnect()
			handle.Connection = nil
		end
	end)
	return handle
end

function LoadingScreen.setProgress(handle: LoadingHandle, ratio: number): ()
	if typeof(ratio) ~= "number" or ratio ~= ratio then
		return
	end
	local safeRatio = math.clamp(ratio, 0, 1)
	handle.Fill.Size = UDim2.fromScale(safeRatio, 1)
	for _, entry in handle.Nodes do
		if safeRatio >= entry.Threshold then
			entry.Frame.BackgroundColor3 = UITheme.RunicCrystal
		else
			entry.Frame.BackgroundColor3 = UITheme.SurfacePanel
		end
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
	if handle.Gui and handle.Gui.Parent then
		handle.Gui:Destroy()
	end
end

return table.freeze(LoadingScreen)
