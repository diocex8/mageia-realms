--!strict
-- Motor central de microinteracciones. Un botón = un tween + un sonido opcional.
local TweenService = game:GetService("TweenService")

local UIAnimator = {}

local HOVER_INFO = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PRESS_INFO = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local RELEASE_INFO = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local activeSweeps = setmetatable({}, { __mode = "k" })

type BindingContext = {
	button: GuiButton,
	scale: UIScale,
	stroke: UIStroke,
	baseColor: Color3,
	accentColor: Color3,
	onClick: (( ) -> ())?,
	connections: { RBXScriptConnection },
}

local function ensureScale(button: GuiObject): UIScale
	local found = button:FindFirstChildOfClass("UIScale")
	if found then
		return found
	end
	local scale = Instance.new("UIScale")
	scale.Name = "AnimScale"
	scale.Parent = button
	return scale
end

local function ensureStroke(button: GuiObject): UIStroke
	local found = button:FindFirstChildOfClass("UIStroke")
	if found then
		return found
	end
	local stroke = Instance.new("UIStroke")
	stroke.Name = "AnimStroke"
	stroke.Thickness = 2
	stroke.Parent = button
	return stroke
end

local function tweenScale(scale: UIScale, target: number, info: TweenInfo): ()
	TweenService:Create(scale, info, { Scale = target }):Play()
end

local function track(context: BindingContext, signal: RBXScriptSignal, callback: () -> ()): ()
	context.connections[#context.connections + 1] = signal:Connect(callback)
end

local function bindPointer(context: BindingContext): ()
	track(context, context.button.MouseEnter, function()
		tweenScale(context.scale, 1.05, HOVER_INFO)
		context.stroke.Color = context.accentColor
	end)
	track(context, context.button.MouseLeave, function()
		tweenScale(context.scale, 1, RELEASE_INFO)
		context.stroke.Color = context.baseColor
	end)
	track(context, context.button.MouseButton1Down, function()
		tweenScale(context.scale, 0.95, PRESS_INFO)
	end)
	track(context, context.button.MouseButton1Up, function()
		tweenScale(context.scale, 1.05, RELEASE_INFO)
		if context.onClick then
			context.onClick()
		end
	end)
end

local function bindGamepad(context: BindingContext): ()
	track(context, context.button.SelectionGained, function()
		tweenScale(context.scale, 1.05, HOVER_INFO)
		context.stroke.Color = context.accentColor
	end)
	track(context, context.button.SelectionLost, function()
		tweenScale(context.scale, 1, RELEASE_INFO)
		context.stroke.Color = context.baseColor
	end)
end

function UIAnimator.bindInteractiveButton(button: GuiButton, accentColor: Color3, onClick: (( ) -> ())?): (() -> ())
	local stroke = ensureStroke(button)
	local context: BindingContext = {
		button = button,
		scale = ensureScale(button),
		stroke = stroke,
		baseColor = stroke.Color,
		accentColor = accentColor,
		onClick = onClick,
		connections = {},
	}
	bindPointer(context)
	bindGamepad(context)

	local function cleanup()
		for _, connection in context.connections do
			connection:Disconnect()
		end
	end

	button.Destroying:Once(cleanup)
	return cleanup
end

function UIAnimator.animateCooldownSweep(mask: GuiObject, seconds: number): ()
	local previous = activeSweeps[mask]
	if previous then
		previous:Cancel()
	end
	local target = mask.Size
	mask.Size = UDim2.fromScale(1, 1)
	local sweep = TweenService:Create(mask, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Size = target })
	activeSweeps[mask] = sweep
	sweep.Completed:Once(function()
		activeSweeps[mask] = nil
	end)
	sweep:Play()
end

return UIAnimator
