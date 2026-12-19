--!strict
-- Construcción compartida de modales Variant A (Error #19: gradiente en Surface, nunca en CanvasGroup).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)

local ModalKit = {}

export type ButtonSpec = {
	text: string,
	x: number,
	y: number,
	width: number,
	height: number,
	accent: Color3,
	onClick: () -> (),
}

function ModalKit.styleSurface(target: GuiObject, accent: Color3): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, UITheme.ModalCornerRadius)
	corner.Parent = target
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(UITheme.SurfaceElevated, UITheme.BackgroundDeep)
	gradient.Rotation = 90
	gradient.Parent = target
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = accent, 1.4
	stroke.Parent = target
end

function ModalKit.makeLabel(parent: GuiObject, name: string, maxPx: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency = name, 1
	label.FontFace, label.TextScaled = UITheme.FontBody, true
	label.TextColor3, label.TextXAlignment = UITheme.TextPrimary, Enum.TextXAlignment.Left
	label.Parent = parent
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = maxPx, 8, label
	return label
end

function ModalKit.constrain(target: GuiObject, minSize: Vector2, maxSize: Vector2): ()
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize, constraint.MaxSize = minSize, maxSize
	constraint.Parent = target
end

function ModalKit.addButton(parent: GuiObject, spec: ButtonSpec, cleanups: { () -> () }): ()
	local button = Instance.new("TextButton")
	button.Name, button.AutoButtonColor = spec.text .. "Button", false
	button.Position, button.Size = UDim2.fromScale(spec.x, spec.y), UDim2.fromScale(spec.width, spec.height)
	button.BackgroundColor3, button.BorderSizePixel = UITheme.SheenLight, 0
	button.Parent = parent
	ModalKit.styleSurface(button, spec.accent)
	local caption = ModalKit.makeLabel(button, "Caption", 13)
	caption.Size, caption.FontFace = UDim2.fromScale(1, 1), UITheme.FontDisplay
	caption.Text, caption.TextColor3 = spec.text, spec.accent
	caption.TextXAlignment = Enum.TextXAlignment.Center
	cleanups[#cleanups + 1] = UIAnimator.bindInteractiveButton(button, spec.accent, spec.onClick)
end

return table.freeze(ModalKit)
