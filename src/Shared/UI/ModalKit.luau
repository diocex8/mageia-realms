--!strict
-- Kit Magitec compartido + gestor único de modales (exclusión mutua, backdrop único sutil y Error #19/#26).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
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

local registry: { [string]: (boolean) -> () } = {}
local activeId: string? = nil
local sharedBackdrop: TextButton? = nil
local onActiveChanged: ((string?) -> ())? = nil
local backdropConnections: { RBXScriptConnection } = {}

local function updateBackdrop(): ()
	if sharedBackdrop then
		sharedBackdrop.Visible = activeId ~= nil
	end
	if onActiveChanged then
		onActiveChanged(activeId)
	end
end

function ModalKit.closeAll(): ()
	local previous = activeId
	activeId = nil
	if previous and registry[previous] then
		registry[previous](false)
	end
	updateBackdrop()
end

function ModalKit.attachBackdrop(screenGui: ScreenGui, listener: ((string?) -> ())?): ()
	onActiveChanged = listener
	if sharedBackdrop and sharedBackdrop.Parent == screenGui then
		return
	end
	for _, conn in backdropConnections do
		conn:Disconnect()
	end
	table.clear(backdropConnections)
	local veil = Instance.new("TextButton")
	veil.Name, veil.Text, veil.AutoButtonColor = "MageiaModalBackdrop", "", false
	veil.Size, veil.ZIndex, veil.BorderSizePixel = UDim2.fromScale(1, 1), 9, 0
	veil.BackgroundColor3, veil.BackgroundTransparency = UITheme.BackgroundDeep, 0.72
	veil.Visible, veil.Parent = false, screenGui
	backdropConnections[#backdropConnections + 1] = veil.Activated:Connect(ModalKit.closeAll)
	backdropConnections[#backdropConnections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.Escape and activeId ~= nil then
			ModalKit.closeAll()
		end
	end)
	veil.Destroying:Once(function()
		for _, conn in backdropConnections do
			conn:Disconnect()
		end
		table.clear(backdropConnections)
		sharedBackdrop = nil
	end)
	sharedBackdrop = veil
end

function ModalKit.registerModal(id: string, setVisibleFn: (boolean) -> ()): ()
	registry[id] = setVisibleFn
end

function ModalKit.toggleModal(id: string): ()
	if activeId == id then
		ModalKit.closeAll()
		return
	end
	if activeId and registry[activeId] then
		registry[activeId](false)
	end
	activeId = id
	if registry[id] then
		registry[id](true)
	end
	updateBackdrop()
end

function ModalKit.notifyClosed(id: string): ()
	if activeId == id then
		activeId = nil
		updateBackdrop()
	end
end

function ModalKit.isOpen(): boolean
	return activeId ~= nil
end

function ModalKit.fireRemote(name: string, payload: any): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(payload)
	end
end

function ModalKit.styleSurface(target: GuiObject, accent: Color3): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, UITheme.ModalCornerRadius)
	corner.Parent = target
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(UITheme.SurfaceElevated, UITheme.BackgroundDeep)
	gradient.Rotation = 90
	gradient.Parent = target
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = accent, 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Bevel
	stroke.Parent = target
end

function ModalKit.addDiamond(parent: GuiObject, color: Color3, pos: UDim2, sizeScale: number): Frame
	local gem = Instance.new("Frame")
	gem.Name, gem.AnchorPoint = "Crest", Vector2.new(0.5, 0.5)
	gem.Position, gem.Size = pos, UDim2.fromScale(sizeScale, sizeScale)
	gem.BackgroundColor3, gem.BorderSizePixel, gem.Rotation = color, 0, 45
	gem.Parent = parent
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = 1
	aspect.Parent = gem
	return gem
end

function ModalKit.makeLabel(parent: GuiObject, name: string, maxPx: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency = name, 1
	label.FontFace, label.TextScaled = UITheme.FontBody, true
	label.TextColor3, label.TextXAlignment = UITheme.TextPrimary, Enum.TextXAlignment.Left
	label.Parent = parent
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = maxPx, 5, label
	return label
end

function ModalKit.makeBar(parent: GuiObject, pos: UDim2, size: UDim2, accent: Color3): Frame
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel = "BarTrack", 0
	track.Position, track.Size = pos, size
	track.BackgroundColor3, track.Parent = UITheme.BackgroundDeep, parent
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = UITheme.StrokeNeutral, 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = track
	local fill = Instance.new("Frame")
	fill.Name, fill.BorderSizePixel = "Fill", 0
	fill.Size, fill.BackgroundColor3, fill.Parent = UDim2.fromScale(0.1, 1), accent, track
	return fill
end

function ModalKit.constrain(target: GuiObject, minSize: Vector2, maxSize: Vector2): ()
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize, constraint.MaxSize = minSize, maxSize
	constraint.Parent = target
end

function ModalKit.addButton(parent: GuiObject, spec: ButtonSpec, cleanups: { () -> () }): TextButton
	local button = Instance.new("TextButton")
	button.Name, button.AutoButtonColor, button.Text = spec.text .. "Button", false, ""
	button.Position, button.Size = UDim2.fromScale(spec.x, spec.y), UDim2.fromScale(spec.width, spec.height)
	button.BackgroundColor3, button.BorderSizePixel = UITheme.SheenLight, 0
	button.Parent = parent
	ModalKit.styleSurface(button, spec.accent)
	local caption = ModalKit.makeLabel(button, "Caption", 13)
	caption.Position, caption.Size = UDim2.fromScale(0.06, 0.12), UDim2.fromScale(0.88, 0.76)
	caption.FontFace, caption.Text = UITheme.FontDisplay, spec.text
	caption.TextColor3, caption.TextXAlignment = spec.accent, Enum.TextXAlignment.Center
	cleanups[#cleanups + 1] = UIAnimator.bindInteractiveButton(button, UITheme.SheenLight, spec.onClick)
	return button
end

local function makeBlocker(parent: GuiObject, name: string, zIndex: number, bgTrans: number): TextButton
	local btn = Instance.new("TextButton")
	btn.Name, btn.Text, btn.AutoButtonColor = name, "", false
	btn.Selectable, btn.Active, btn.ZIndex = false, true, zIndex
	btn.Size, btn.BorderSizePixel = UDim2.fromScale(1, 1), 0
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.Parent = UITheme.SheenLight, bgTrans, parent
	return btn
end

function ModalKit.createShell(
	screenGui: ScreenGui,
	name: string,
	size: UDim2,
	bounds: { Vector2 }
): (CanvasGroup, Frame)
	local root = Instance.new("CanvasGroup")
	root.Name, root.AnchorPoint, root.ZIndex = name, Vector2.new(0.5, 0.5), 12
	root.Position, root.Size = UDim2.fromScale(0.5, 0.455), size
	root.BackgroundTransparency, root.Visible, root.Parent = 1, false, screenGui
	ModalKit.constrain(root, bounds[1], bounds[2])
	makeBlocker(root, "ClickShield", 1, 1)
	local surface = makeBlocker(root, "Surface", 2, 0)
	ModalKit.styleSurface(surface, UITheme.DivineGold)
	local content = Instance.new("Frame")
	content.Name, content.BackgroundTransparency, content.Size, content.Parent =
		"Content", 1, UDim2.fromScale(1, 1), surface
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.03, 0), UDim.new(0.03, 0)
	pad.PaddingTop, pad.PaddingBottom, pad.Parent = UDim.new(0.04, 0), UDim.new(0.04, 0), content
	return root, content
end

return table.freeze(ModalKit)
