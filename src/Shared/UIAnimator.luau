--!strict
-- Motor central de microinteracciones: Activated, Exponential/Quint/Back en UI, Quad en barras líquidas.
local TweenService = game:GetService("TweenService")
local UIAnimator = {}

local HOVER_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local PRESS_INFO = TweenInfo.new(0.10, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local RELEASE_INFO = TweenInfo.new(0.16, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local CLOSE_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local BAR_INFO = Enum.EasingStyle.Quad
local REGEN_SETTLE = TweenInfo.new(0.24, BAR_INFO, Enum.EasingDirection.Out)
local activeSweeps = setmetatable({}, { __mode = "k" })

type BindingContext = {
	button: GuiButton,
	target: GuiObject,
	scale: UIScale,
	stroke: UIStroke,
	baseColor: Color3,
	baseThickness: number,
	accentColor: Color3,
	onClick: (() -> ())?,
	isHovered: boolean,
	connections: { RBXScriptConnection },
}

local function ensureScale(target: GuiObject): UIScale
	local found = target:FindFirstChildOfClass("UIScale")
	if found then
		return found
	end
	local scale = Instance.new("UIScale")
	scale.Name, scale.Parent = "AnimScale", target
	return scale
end

local function ensureStroke(target: GuiObject): UIStroke
	local found = target:FindFirstChildOfClass("UIStroke")
	if found then
		return found
	end
	local stroke = Instance.new("UIStroke")
	stroke.Name, stroke.Thickness = "AnimStroke", 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode, stroke.Parent = Enum.LineJoinMode.Bevel, target
	return stroke
end

local function tweenScale(scale: UIScale, targetScale: number, info: TweenInfo): ()
	TweenService:Create(scale, info, { Scale = targetScale }):Play()
end

local function shiftSurfaceGradient(target: GuiObject, offsetY: number, info: TweenInfo): ()
	local grad = target:FindFirstChild("SurfaceGradient")
	if grad and grad:IsA("UIGradient") then
		TweenService:Create(grad, info, { Offset = Vector2.new(0, offsetY) }):Play()
	end
end

local function track(context: BindingContext, signal: RBXScriptSignal, callback: () -> ()): ()
	context.connections[#context.connections + 1] = signal:Connect(callback)
end

local function setHoverVisual(context: BindingContext, active: boolean): ()
	context.isHovered = active
	if active then
		tweenScale(context.scale, 1.04, HOVER_INFO)
		shiftSurfaceGradient(context.target, -0.14, HOVER_INFO)
		context.stroke.Color, context.stroke.Thickness = context.accentColor, context.baseThickness + 0.8
	else
		tweenScale(context.scale, 1, RELEASE_INFO)
		shiftSurfaceGradient(context.target, 0, RELEASE_INFO)
		context.stroke.Color, context.stroke.Thickness = context.baseColor, context.baseThickness
	end
end

local function bindPointer(context: BindingContext): ()
	local function onHover()
		setHoverVisual(context, true)
	end
	local function onLeave()
		setHoverVisual(context, false)
	end
	track(context, context.button.MouseEnter, onHover)
	track(context, context.button.MouseLeave, onLeave)
	track(context, context.button.SelectionGained, onHover)
	track(context, context.button.SelectionLost, onLeave)
	track(context, context.button.MouseButton1Down, function()
		tweenScale(context.scale, 0.95, PRESS_INFO)
	end)
	track(context, context.button.MouseButton1Up, function()
		tweenScale(context.scale, context.isHovered and 1.04 or 1, RELEASE_INFO)
	end)
	track(context, context.button.Activated, function()
		if context.onClick then
			context.onClick()
		end
	end)
end

function UIAnimator.bindInteractiveButton(
	button: GuiButton,
	accentColor: Color3,
	onClick: (() -> ())?,
	visualTarget: GuiObject?
): () -> ()
	local target = visualTarget or button
	local stroke = ensureStroke(target)
	local context: BindingContext = {
		button = button,
		target = target,
		scale = ensureScale(target),
		stroke = stroke,
		baseColor = stroke.Color,
		baseThickness = stroke.Thickness,
		accentColor = accentColor,
		onClick = onClick,
		isHovered = false,
		connections = {},
	}
	bindPointer(context)
	local function cleanup()
		for _, connection in context.connections do
			connection:Disconnect()
		end
	end
	target.Destroying:Once(cleanup)
	return cleanup
end

function UIAnimator.animateCooldownSweep(mask: GuiObject, seconds: number, startRatio: number?): ()
	local previous = activeSweeps[mask]
	if previous then
		activeSweeps[mask] = nil
		previous:Cancel()
	end
	if seconds <= 0 or seconds ~= seconds then
		mask.Size = UDim2.fromScale(1, 0)
		return
	end
	local ratio = math.clamp(startRatio or 1, 0, 1)
	mask.Size = UDim2.fromScale(1, ratio)
	local sweep = TweenService:Create(mask, TweenInfo.new(seconds, Enum.EasingStyle.Linear), {
		Size = UDim2.fromScale(1, 0),
	})
	activeSweeps[mask] = sweep
	sweep.Completed:Once(function()
		if activeSweeps[mask] == sweep then
			activeSweeps[mask] = nil
		end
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
	local shake = TweenService:Create(instance, PRESS_INFO, { Position = original + UDim2.fromScale(0.012, 0) })
	shake.Completed:Once(function()
		TweenService:Create(instance, RELEASE_INFO, { Position = original }):Play()
	end)
	shake:Play()
end

function UIAnimator.tweenBarFill(bar: GuiObject, ratio: number, seconds: number, color: Color3): ()
	local safeRatio = math.clamp(ratio, 0, 1)
	TweenService:Create(bar, TweenInfo.new(seconds, BAR_INFO, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(safeRatio, 1),
		BackgroundColor3 = color,
	}):Play()
end

function UIAnimator.setBarRegenGlow(edge: GuiObject?, sheen: GuiObject?, active: boolean): ()
	local edgeAlpha, sheenAlpha, info = 1, 0.76, REGEN_SETTLE
	if active then
		edgeAlpha, sheenAlpha, info = 0.14, 0.34, HOVER_INFO
	end
	if edge then
		TweenService:Create(edge, info, { BackgroundTransparency = edgeAlpha }):Play()
	end
	if sheen then
		TweenService:Create(sheen, info, { BackgroundTransparency = sheenAlpha }):Play()
	end
end

function UIAnimator.openModal(panel: CanvasGroup): ()
	local scale = ensureScale(panel)
	panel.GroupTransparency, scale.Scale = 1, 0.94
	local info = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(panel, info, { GroupTransparency = 0 }):Play()
	TweenService:Create(scale, info, { Scale = 1 }):Play()
end

function UIAnimator.closeModal(panel: CanvasGroup, onDone: (() -> ())?): ()
	local scale = ensureScale(panel)
	local fade = TweenService:Create(panel, CLOSE_INFO, { GroupTransparency = 1 })
	TweenService:Create(scale, CLOSE_INFO, { Scale = 0.96 }):Play()
	fade.Completed:Once(function()
		panel.Visible, scale.Scale, panel.GroupTransparency = false, 1, 0
		if onDone then
			onDone()
		end
	end)
	fade:Play()
end

return UIAnimator
