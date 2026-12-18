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
	target: GuiObject,
	scale: UIScale,
	stroke: UIStroke,
	baseColor: Color3,
	accentColor: Color3,
	onClick: (() -> ())?,
	isHovered: boolean,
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
		context.isHovered = true
		tweenScale(context.scale, 1.05, HOVER_INFO)
		context.stroke.Color = context.accentColor
	end)
	track(context, context.button.MouseLeave, function()
		context.isHovered = false
		tweenScale(context.scale, 1, RELEASE_INFO)
		context.stroke.Color = context.baseColor
	end)
	track(context, context.button.MouseButton1Down, function()
		tweenScale(context.scale, 0.95, PRESS_INFO)
	end)
	track(context, context.button.MouseButton1Up, function()
		local target = 1
		if context.isHovered then
			target = 1.05
		end
		tweenScale(context.scale, target, RELEASE_INFO)
		if context.onClick then
			context.onClick()
		end
	end)
end

local function bindGamepad(context: BindingContext): ()
	track(context, context.button.SelectionGained, function()
		context.isHovered = true
		tweenScale(context.scale, 1.05, HOVER_INFO)
		context.stroke.Color = context.accentColor
	end)
	track(context, context.button.SelectionLost, function()
		context.isHovered = false
		tweenScale(context.scale, 1, RELEASE_INFO)
		context.stroke.Color = context.baseColor
	end)
end

local function createContext(
	button: GuiButton,
	target: GuiObject,
	accentColor: Color3,
	onClick: (() -> ())?
): BindingContext
	local stroke = ensureStroke(target)
	return {
		button = button,
		target = target,
		scale = ensureScale(target),
		stroke = stroke,
		baseColor = stroke.Color,
		accentColor = accentColor,
		onClick = onClick,
		isHovered = false,
		connections = {},
	}
end

function UIAnimator.bindInteractiveButton(
	button: GuiButton,
	accentColor: Color3,
	onClick: (() -> ())?,
	visualTarget: GuiObject?
): () -> ()
	local target = visualTarget or button
	local context = createContext(button, target, accentColor, onClick)
	bindPointer(context)
	bindGamepad(context)

	local function cleanup()
		for _, connection in context.connections do
			connection:Disconnect()
		end
	end

	target.Destroying:Once(cleanup)
	return cleanup
end

function UIAnimator.animateCooldownSweep(mask: GuiObject, seconds: number): ()
	local previous = activeSweeps[mask]
	if previous then
		previous:Cancel()
	end
	mask.Size = UDim2.fromScale(1, 1)
	local sweep = TweenService:Create(mask, TweenInfo.new(seconds, Enum.EasingStyle.Linear), {
		Size = UDim2.fromScale(1, 0),
	})
	activeSweeps[mask] = sweep
	sweep.Completed:Once(function()
		activeSweeps[mask] = nil
	end)
	sweep:Play()
end

function UIAnimator.pulseReady(button: GuiObject): ()
	local stroke = button:FindFirstChildOfClass("UIStroke")
	if not stroke then
		return
	end
	local original = stroke.Transparency
	local flash = TweenService:Create(stroke, HOVER_INFO, { Transparency = 0 })
	flash.Completed:Once(function()
		TweenService:Create(stroke, RELEASE_INFO, { Transparency = original }):Play()
	end)
	flash:Play()
end

function UIAnimator.shakeRejected(instance: GuiObject): ()
	local original = instance.Position
	local offset = UDim2.fromScale(0.012, 0)
	local shake = TweenService:Create(instance, PRESS_INFO, { Position = original + offset })
	shake.Completed:Once(function()
		TweenService:Create(instance, RELEASE_INFO, { Position = original }):Play()
	end)
	shake:Play()
end

function UIAnimator.tweenBarFill(bar: GuiObject, ratio: number, seconds: number, color: Color3): ()
	local safeRatio = math.clamp(ratio, 0, 1)
	TweenService:Create(bar, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(safeRatio, 1),
		BackgroundColor3 = color,
	}):Play()
end

function UIAnimator.openModal(panel: CanvasGroup): ()
	panel.GroupTransparency = 1
	local info = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(panel, info, { GroupTransparency = 0 }):Play()
end

return UIAnimator
