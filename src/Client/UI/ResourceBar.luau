--!strict
-- Barra líquida divina para Health / Mana: carcasa Obsidiana + Oro, track interno, brillo y barra fantasma.
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(game.ReplicatedStorage.Shared.UIAnimator)
local RelicSkinDecorator = require(script.Parent.RelicSkinDecorator)

local ResourceBar = {}
local lastRatios = setmetatable({}, { __mode = "k" })

local function addCorner(parent: GuiObject, radius: number): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(radius, 0)
	corner.Parent = parent
end

local function createShadow(parent: GuiObject): ()
	local shadow = Instance.new("Frame")
	shadow.Name = "DropShadow"
	shadow.BorderSizePixel = 0
	shadow.Size = UDim2.fromScale(0.98, 0.84)
	shadow.Position = UDim2.fromScale(0.01, 0.14)
	shadow.BackgroundColor3 = UITheme.ShadowTint
	shadow.BackgroundTransparency = 0.45
	shadow.ZIndex = 0
	shadow.Parent = parent
	addCorner(shadow, UITheme.CornerRadius)
end

local function createSurface(parent: GuiObject): Frame
	local surface = Instance.new("Frame")
	surface.Name = "Surface"
	surface.BorderSizePixel = 0
	surface.Size = UDim2.fromScale(0.98, 0.84)
	surface.Position = UDim2.fromScale(0.01, 0.06)
	surface.BackgroundColor3 = UITheme.SheenLight
	surface.ZIndex = 1
	surface.Parent = parent
	addCorner(surface, UITheme.CornerRadius)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(UITheme.SurfacePanel, UITheme.BackgroundDeep)
	gradient.Parent = surface
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = UITheme.StrokeThickness
	stroke.Color = UITheme.SheenLight
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = surface
	local goldLight = Instance.new("UIGradient")
	goldLight.Rotation = 90
	goldLight.Color = ColorSequence.new(UITheme.DivineGold, UITheme.DivineGoldDark)
	goldLight.Parent = stroke
	return surface
end

local function addTextCap(label: TextLabel, maxSize: number): ()
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = maxSize
	cap.Parent = label
end

local function createTrack(surface: Frame): Frame
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.Size = UDim2.fromScale(0.96, 0.76)
	track.Position = UDim2.fromScale(0.02, 0.12)
	track.BackgroundColor3 = UITheme.SheenLight
	track.ZIndex = 2
	track.Parent = surface
	addCorner(track, UITheme.CornerRadius)
	local depth = Instance.new("UIGradient")
	depth.Rotation = 90
	depth.Color = ColorSequence.new(UITheme.ShadowTint, UITheme.BackgroundDeep)
	depth.Parent = track
	return track
end

local function createFill(track: Frame, name: string, color: Color3, order: number): Frame
	local fill = Instance.new("Frame")
	fill.Name = name
	fill.BorderSizePixel = 0
	fill.ClipsDescendants = true
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.ZIndex = order
	fill.Parent = track
	addCorner(fill, UITheme.CornerRadius)
	if name == "Fill" then
		local sheen = Instance.new("Frame")
		sheen.Name = "Sheen"
		sheen.BorderSizePixel = 0
		sheen.Size = UDim2.fromScale(0.96, 0.28)
		sheen.Position = UDim2.fromScale(0.02, 0.08)
		sheen.BackgroundColor3 = UITheme.SheenLight
		sheen.BackgroundTransparency = 0.76
		sheen.ZIndex = order + 1
		sheen.Parent = fill
		addCorner(sheen, UITheme.CornerRadius)
		local grad = Instance.new("UIGradient")
		grad.Rotation = 90
		grad.Color = ColorSequence.new(UITheme.SheenLight, UITheme.TextMuted)
		grad.Parent = fill
	end
	return fill
end

local function createTitleLabel(surface: Frame, labelText: string): ()
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BorderSizePixel = 0
	label.Size = UDim2.fromScale(0.55, 0.84)
	label.Position = UDim2.fromScale(0.04, 0.08)
	label.BackgroundTransparency = 1
	label.Text = string.upper(labelText)
	label.FontFace = UITheme.FontDisplay
	label.TextSize = UITheme.FontSizeLabel
	label.TextColor3 = UITheme.TextPrimary
	label.TextStrokeColor3 = UITheme.BackgroundDeep
	label.TextStrokeTransparency = 0.5
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextScaled = true
	label.ZIndex = 5
	label.Parent = surface
	addTextCap(label, UITheme.FontSizeLabel)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.04, 0)
	padding.PaddingTop = UDim.new(0.1, 0)
	padding.PaddingBottom = UDim.new(0.1, 0)
	padding.Parent = label
end

local function createValueLabel(surface: Frame): ()
	local value = Instance.new("TextLabel")
	value.Name = "ValueText"
	value.BorderSizePixel = 0
	value.Size = UDim2.fromScale(0.36, 0.84)
	value.Position = UDim2.fromScale(0.6, 0.08)
	value.BackgroundTransparency = 1
	value.Text = "100%"
	value.FontFace = UITheme.FontLabel
	value.TextSize = UITheme.FontSizeLabel
	value.TextColor3 = UITheme.TextPrimary
	value.TextStrokeColor3 = UITheme.BackgroundDeep
	value.TextStrokeTransparency = 0.5
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.TextScaled = true
	value.ZIndex = 5
	value.Parent = surface
	addTextCap(value, UITheme.FontSizeLabel)
end

function ResourceBar.new(parent: GuiObject, labelText: string, fillColor: Color3): CanvasGroup
	local group = Instance.new("CanvasGroup")
	group.Name = labelText .. "Bar"
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(0.485, 0.96)
	group.Parent = parent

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

function ResourceBar.update(group: CanvasGroup, ratio: number, color: Color3): ()
	local safeRatio = math.clamp(ratio, 0, 1)
	local fill = group:FindFirstChild("Fill", true)
	local ghost = group:FindFirstChild("GhostFill", true)
	local value = group:FindFirstChild("ValueText", true)
	local previous = lastRatios[group] or 1
	lastRatios[group] = safeRatio

	if value and value:IsA("TextLabel") then
		value.Text = string.format("%d%%", math.floor(safeRatio * 100 + 0.5))
	end
	if fill then
		UIAnimator.tweenBarFill(fill :: GuiObject, safeRatio, 0.18, color)
	end
	if ghost then
		local function tweenGhost()
			UIAnimator.tweenBarFill(ghost :: GuiObject, safeRatio, 0.35, UITheme.GhostFill)
		end
		if safeRatio < previous then
			task.delay(0.1, tweenGhost)
		else
			tweenGhost()
		end
	end
end

return table.freeze(ResourceBar)
