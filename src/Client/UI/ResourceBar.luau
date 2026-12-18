--!strict
-- Barra líquida reutilizable para Health / Mana, con barra fantasma de daño.
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(game.ReplicatedStorage.Shared.UIAnimator)

local ResourceBar = {}

local function createSurface(parent: GuiObject): Frame
	local surface = Instance.new("Frame")
	surface.Name = "Surface"
	surface.Size = UDim2.fromScale(1, 1)
	surface.BackgroundColor3 = UITheme.SurfacePanel
	surface.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(UITheme.CornerRadius, 0)
	corner.Parent = surface
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(UITheme.SurfacePanel, UITheme.BackgroundDeep)
	gradient.Parent = surface
	return surface
end

local function createFill(surface: Frame, name: string, color: Color3, order: number): Frame
	local fill = Instance.new("Frame")
	fill.Name = name
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.ZIndex = order
	fill.Parent = surface
	return fill
end

local function createLabel(surface: Frame, labelText: string): ()
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.FontFace = UITheme.FontLabel
	label.TextSize = UITheme.FontSizeLabel
	label.TextColor3 = UITheme.TextPrimary
	label.TextScaled = true
	label.ZIndex = 3
	label.Parent = surface
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.02, 0)
	padding.Parent = label
end

function ResourceBar.new(parent: GuiObject, labelText: string, fillColor: Color3): CanvasGroup
	local group = Instance.new("CanvasGroup")
	group.Name = labelText .. "Bar"
	group.Size = UDim2.fromScale(0.26, 0.1)
	group.Position = UDim2.fromScale(0.5, 0.94)
	group.AnchorPoint = Vector2.new(0.5, 1)
	group.Parent = parent

	local surface = createSurface(group)
	createFill(surface, "GhostFill", UITheme.GhostFill, 1)
	createFill(surface, "Fill", fillColor, 2)
	createLabel(surface, labelText)

	group.Destroying:Once(function()
		group:ClearAllChildren()
	end)
	return group
end

function ResourceBar.update(group: CanvasGroup, ratio: number, color: Color3): ()
	local fill = group:FindFirstChild("Fill")
	if fill then
		UIAnimator.tweenBarFill(fill :: GuiObject, ratio, 0.2, color)
	end
end

return table.freeze(ResourceBar)
