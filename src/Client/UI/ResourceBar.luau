--!strict
-- Barra líquida divina para Health / Mana: carcasa Obsidiana + Oro, frente luminoso de recarga y barra fantasma.
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(game.ReplicatedStorage.Shared.UIAnimator)
local RelicSkinDecorator = require(script.Parent.RelicSkinDecorator)

local ResourceBar = {}
local lastRatios = setmetatable({}, { __mode = "k" })

local function addCorner(parent: GuiObject, radius: number): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(radius, 0), parent
end

local function createShadow(parent: GuiObject): ()
	local shadow = Instance.new("Frame")
	shadow.Name, shadow.BorderSizePixel, shadow.ZIndex = "DropShadow", 0, 0
	shadow.Size, shadow.Position = UDim2.fromScale(0.98, 0.84), UDim2.fromScale(0.01, 0.14)
	shadow.BackgroundColor3, shadow.BackgroundTransparency, shadow.Parent = UITheme.ShadowTint, 0.45, parent
	addCorner(shadow, UITheme.CornerRadius)
end

local function createSurface(parent: GuiObject): Frame
	local surface = Instance.new("Frame")
	surface.Name, surface.BorderSizePixel, surface.ZIndex = "Surface", 0, 1
	surface.Size, surface.Position = UDim2.fromScale(0.98, 0.84), UDim2.fromScale(0.01, 0.06)
	surface.BackgroundColor3, surface.Parent = UITheme.SheenLight, parent
	addCorner(surface, UITheme.CornerRadius)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(UITheme.SurfacePanel, UITheme.BackgroundDeep)
	gradient.Parent = surface
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = UITheme.StrokeThickness, UITheme.SheenLight
	stroke.ApplyStrokeMode, stroke.Parent = Enum.ApplyStrokeMode.Border, surface
	local goldLight = Instance.new("UIGradient")
	goldLight.Rotation = 90
	goldLight.Color = ColorSequence.new(UITheme.DivineGold, UITheme.DivineGoldDark)
	goldLight.Parent = stroke
	return surface
end

local function addTextCap(label: TextLabel, maxSize: number): ()
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.Parent = maxSize, label
end

local function createTrack(surface: Frame): Frame
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel, track.ClipsDescendants = "Track", 0, true
	track.Size, track.Position = UDim2.fromScale(0.96, 0.76), UDim2.fromScale(0.02, 0.12)
	track.BackgroundColor3, track.ZIndex, track.Parent = UITheme.SheenLight, 2, surface
	addCorner(track, UITheme.CornerRadius)
	local depth = Instance.new("UIGradient")
	depth.Rotation = 90
	depth.Color = ColorSequence.new(UITheme.ShadowTint, UITheme.BackgroundDeep)
	depth.Parent = track
	return track
end

local function decorateLiquidFill(fill: Frame, order: number): ()
	local sheen = Instance.new("Frame")
	sheen.Name, sheen.BorderSizePixel, sheen.ZIndex = "Sheen", 0, order + 1
	sheen.Size, sheen.Position = UDim2.fromScale(0.96, 0.28), UDim2.fromScale(0.02, 0.08)
	sheen.BackgroundColor3, sheen.BackgroundTransparency, sheen.Parent = UITheme.SheenLight, 0.76, fill
	addCorner(sheen, UITheme.CornerRadius)
	local edge = Instance.new("Frame")
	edge.Name, edge.BorderSizePixel, edge.ZIndex = "RegenEdge", 0, order + 2
	edge.AnchorPoint, edge.Position = Vector2.new(1, 0.5), UDim2.fromScale(1, 0.5)
	edge.Size, edge.BackgroundColor3 = UDim2.fromScale(0.055, 0.92), UITheme.ManaGlow
	edge.BackgroundTransparency, edge.Parent = 1, fill
	addCorner(edge, UITheme.CornerRadius)
	local grad = Instance.new("UIGradient")
	grad.Rotation, grad.Color = 90, ColorSequence.new(UITheme.SheenLight, UITheme.TextMuted)
	grad.Parent = fill
end

local function createFill(track: Frame, name: string, color: Color3, order: number): Frame
	local fill = Instance.new("Frame")
	fill.Name, fill.BorderSizePixel, fill.ClipsDescendants = name, 0, true
	fill.Size, fill.BackgroundColor3, fill.ZIndex, fill.Parent = UDim2.fromScale(1, 1), color, order, track
	addCorner(fill, UITheme.CornerRadius)
	if name == "Fill" then
		decorateLiquidFill(fill, order)
	end
	return fill
end

local function createTitleLabel(surface: Frame, labelText: string): ()
	local label = Instance.new("TextLabel")
	label.Name, label.BorderSizePixel, label.BackgroundTransparency = "Label", 0, 1
	label.Size, label.Position = UDim2.fromScale(0.55, 0.84), UDim2.fromScale(0.04, 0.08)
	label.Text, label.FontFace, label.TextSize = string.upper(labelText), UITheme.FontDisplay, UITheme.FontSizeLabel
	label.TextColor3, label.TextStrokeColor3 = UITheme.TextPrimary, UITheme.BackgroundDeep
	label.TextStrokeTransparency, label.TextXAlignment = 0.5, Enum.TextXAlignment.Left
	label.TextScaled, label.ZIndex, label.Parent = true, 5, surface
	addTextCap(label, UITheme.FontSizeLabel)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingTop = UDim.new(0.04, 0), UDim.new(0.1, 0)
	padding.PaddingBottom, padding.Parent = UDim.new(0.1, 0), label
end

local function createValueLabel(surface: Frame): ()
	local value = Instance.new("TextLabel")
	value.Name, value.BorderSizePixel, value.BackgroundTransparency = "ValueText", 0, 1
	value.Size, value.Position = UDim2.fromScale(0.36, 0.84), UDim2.fromScale(0.6, 0.08)
	value.Text, value.FontFace, value.TextSize = "100%", UITheme.FontLabel, UITheme.FontSizeLabel
	value.TextColor3, value.TextStrokeColor3 = UITheme.TextPrimary, UITheme.BackgroundDeep
	value.TextStrokeTransparency, value.TextXAlignment = 0.5, Enum.TextXAlignment.Right
	value.TextScaled, value.ZIndex, value.Parent = true, 5, surface
	addTextCap(value, UITheme.FontSizeLabel)
end

function ResourceBar.new(parent: GuiObject, labelText: string, fillColor: Color3): CanvasGroup
	local group = Instance.new("CanvasGroup")
	group.Name = labelText .. "Bar"
	group.BackgroundTransparency = 1
	group.Size, group.Parent = UDim2.fromScale(0.485, 0.96), parent
	createShadow(group)
	local surface = createSurface(group)
	local track = createTrack(surface)
	createFill(track, "GhostFill", UITheme.GhostFill, 2)
	createFill(track, "Fill", fillColor, 3)
	createTitleLabel(surface, labelText)
	createValueLabel(surface)
	RelicSkinDecorator.applyBarSkin(group, labelText == "Health")
	lastRatios[group] = 1
	group.Destroying:Once(function()
		group:ClearAllChildren()
	end)
	return group
end

local function updateRegenFeedback(group: CanvasGroup, fill: GuiObject, rising: boolean, hitFull: boolean): ()
	local edge, sheen = fill:FindFirstChild("RegenEdge"), fill:FindFirstChild("Sheen")
	local edgeGui: GuiObject?, sheenGui: GuiObject? = nil, nil
	if edge and edge:IsA("GuiObject") then
		edgeGui = edge
	end
	if sheen and sheen:IsA("GuiObject") then
		sheenGui = sheen
	end
	UIAnimator.setBarRegenGlow(edgeGui, sheenGui, rising and not hitFull)
	if hitFull then
		local surface = group:FindFirstChild("Surface")
		if surface and surface:IsA("GuiObject") then
			UIAnimator.pulseReady(surface)
		end
	end
end

function ResourceBar.update(group: CanvasGroup, ratio: number, color: Color3): ()
	local safeRatio = math.clamp(ratio, 0, 1)
	local fill, ghost = group:FindFirstChild("Fill", true), group:FindFirstChild("GhostFill", true)
	local value = group:FindFirstChild("ValueText", true)
	local previous = lastRatios[group] or 1
	local rising, hitFull = safeRatio > previous + 1e-4, safeRatio >= 0.999 and previous < 0.999
	lastRatios[group] = safeRatio
	if value and value:IsA("TextLabel") then
		value.Text = string.format("%d%%", math.floor(safeRatio * 100 + 0.5))
	end
	if fill and fill:IsA("GuiObject") then
		local activeColor = color
		if rising and not hitFull and color == UITheme.ManaFill then
			activeColor = UITheme.ManaGlow
		end
		UIAnimator.tweenBarFill(fill, safeRatio, rising and 0.12 or 0.18, activeColor)
		updateRegenFeedback(group, fill, rising, hitFull)
	end
	if ghost and ghost:IsA("GuiObject") then
		local function tweenGhost()
			UIAnimator.tweenBarFill(ghost, safeRatio, rising and 0.14 or 0.35, UITheme.GhostFill)
		end
		if safeRatio < previous then
			task.delay(0.1, tweenGhost)
		else
			tweenGhost()
		end
	end
end

return table.freeze(ResourceBar)
