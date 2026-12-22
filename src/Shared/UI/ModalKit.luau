--!strict
-- Kit Magitec compartido + gestor único de modales (exclusión mutua, foco Gamepad SelectedObject y Error #19/#26).
local GuiService = game:GetService("GuiService")
local ReplicatedStorage, UserInputService = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)

local ModalKit = {}
export type ButtonSpec = { [string]: any }
local registry: { [string]: (boolean) -> () }, backdropConnections: { RBXScriptConnection } = {}, {}
local activeId: string?, sharedBackdrop: TextButton?, prevSelected: GuiObject? = nil, nil, nil
local onActiveChanged: ((string?) -> ())? = nil

local function selectObject(obj: GuiObject?): ()
	if obj and not UserInputService.GamepadEnabled then
		return
	end
	pcall(function()
		GuiService.SelectedObject = obj
	end)
end
function ModalKit.focusFirstButton(container: Instance?): ()
	if not container then
		return
	end
	task.defer(function()
		for _, desc in (container.Parent and container:GetDescendants() or {}) do
			if desc:IsA("GuiButton") and desc.Visible and desc.Selectable and desc.Name ~= "MageiaModalBackdrop" then
				prevSelected = GuiService.SelectedObject
				selectObject(desc)
				return
			end
		end
	end)
end
function ModalKit.clearFocus(): ()
	selectObject((prevSelected and prevSelected.Parent) and prevSelected or nil)
	prevSelected = nil
end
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
	ModalKit.clearFocus()
	updateBackdrop()
end
local function clearBackdropConns(): ()
	for _, conn in backdropConnections do
		conn:Disconnect()
	end
	table.clear(backdropConnections)
end
function ModalKit.attachBackdrop(screenGui: ScreenGui, listener: ((string?) -> ())?): ()
	onActiveChanged = listener
	if sharedBackdrop and sharedBackdrop.Parent == screenGui then
		return
	end
	clearBackdropConns()
	local veil = Instance.new("TextButton")
	veil.Name, veil.Text, veil.AutoButtonColor = "MageiaModalBackdrop", "", false
	veil.Selectable, veil.Size, veil.ZIndex, veil.BorderSizePixel = false, UDim2.fromScale(1, 1), 22, 0
	veil.BackgroundColor3, veil.BackgroundTransparency = UITheme.BackgroundDeep, 0.72
	veil.Visible, veil.Parent = false, screenGui
	backdropConnections[#backdropConnections + 1] = veil.Activated:Connect(ModalKit.closeAll)
	backdropConnections[#backdropConnections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.Escape and activeId ~= nil then
			ModalKit.closeAll()
		end
	end)
	veil.Destroying:Once(function()
		clearBackdropConns()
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
	if sharedBackdrop and sharedBackdrop.Parent then
		for _, child in sharedBackdrop.Parent:GetChildren() do
			if child:IsA("CanvasGroup") and child.Visible and child.ZIndex >= 22 then
				ModalKit.focusFirstButton(child)
				break
			end
		end
	end
end
function ModalKit.notifyClosed(id: string): ()
	if activeId == id then
		activeId = nil
		ModalKit.clearFocus()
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
local function addGrad3(parent: Instance, name: string, colors: { Color3 }): ()
	local K, g = ColorSequenceKeypoint.new, Instance.new("UIGradient")
	g.Name, g.Rotation, g.Parent = name, 90, parent
	g.Color = ColorSequence.new({ K(0, colors[1]), K(0.45, colors[2]), K(1, colors[3]) })
end
function ModalKit.styleSurface(target: GuiObject, accent: Color3): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, UITheme.ModalCornerRadius), target
	addGrad3(target, "SurfaceGradient", { UITheme.SurfaceElevated, UITheme.SurfacePanel, UITheme.BackgroundDeep })
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = UITheme.SheenLight, 1.5
	stroke.ApplyStrokeMode, stroke.LineJoinMode, stroke.Parent =
		Enum.ApplyStrokeMode.Border, Enum.LineJoinMode.Bevel, target
	addGrad3(stroke, "StrokeGradient", { UITheme.SheenLight, accent, UITheme.DivineGoldDark })
end
function ModalKit.addDiamond(parent: GuiObject, color: Color3, pos: UDim2, sizeScale: number): Frame
	local gem = Instance.new("Frame")
	gem.Name, gem.AnchorPoint = "Crest", Vector2.new(0.5, 0.5)
	gem.Position, gem.Size = pos, UDim2.fromScale(sizeScale, sizeScale)
	gem.BackgroundColor3, gem.BorderSizePixel, gem.Rotation, gem.Parent = color, 0, 45, parent
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio, aspect.Parent = 1, gem
	return gem
end
function ModalKit.makeLabel(parent: GuiObject, name: string, maxPx: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency, label.FontFace, label.TextScaled = name, 1, UITheme.FontBody, true
	label.TextColor3, label.TextXAlignment, label.Parent = UITheme.TextPrimary, Enum.TextXAlignment.Left, parent
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = maxPx, 5, label
	return label
end
function ModalKit.makeBar(parent: GuiObject, pos: UDim2, size: UDim2, accent: Color3): Frame
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel, track.Position, track.Size = "BarTrack", 0, pos, size
	track.BackgroundColor3, track.Parent = UITheme.BackgroundDeep, parent
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.ApplyStrokeMode, stroke.Parent =
		UITheme.StrokeNeutral, 1, Enum.ApplyStrokeMode.Border, track
	local fill = Instance.new("Frame")
	fill.Name, fill.BorderSizePixel, fill.Size, fill.BackgroundColor3, fill.Parent =
		"Fill", 0, UDim2.fromScale(0.1, 1), accent, track
	return fill
end
function ModalKit.constrain(target: GuiObject, minSize: Vector2, maxSize: Vector2): ()
	local c = Instance.new("UISizeConstraint")
	c.MinSize, c.MaxSize, c.Parent = minSize, maxSize, target
end
function ModalKit.addButton(parent: GuiObject, spec: ButtonSpec, cleanups: { () -> () }): TextButton
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = spec.text .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale(spec.x, spec.y), UDim2.fromScale(spec.width, spec.height)
	btn.BackgroundColor3, btn.BorderSizePixel, btn.Parent = UITheme.SheenLight, 0, parent
	ModalKit.styleSurface(btn, spec.accent)
	local cap = ModalKit.makeLabel(btn, "Caption", 13)
	cap.Position, cap.Size = UDim2.fromScale(0.06, 0.12), UDim2.fromScale(0.88, 0.76)
	cap.FontFace, cap.Text = UITheme.FontDisplay, spec.text
	cap.TextColor3, cap.TextXAlignment = spec.accent, Enum.TextXAlignment.Center
	cleanups[#cleanups + 1] = UIAnimator.bindInteractiveButton(btn, UITheme.SheenLight, spec.onClick)
	return btn
end
local function makeBlocker(parent: GuiObject, name: string, zIndex: number, bgTrans: number): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.AutoButtonColor, b.Selectable, b.Active, b.ZIndex = name, "", false, false, true, zIndex
	b.Size, b.BorderSizePixel, b.BackgroundColor3, b.BackgroundTransparency, b.Parent =
		UDim2.fromScale(1, 1), 0, UITheme.SheenLight, bgTrans, parent
	return b
end
function ModalKit.createShell(gui: ScreenGui, name: string, size: UDim2, bounds: { Vector2 }): (CanvasGroup, Frame)
	local root = Instance.new("CanvasGroup")
	root.Name, root.AnchorPoint, root.ZIndex = name, Vector2.new(0.5, 0.5), 24
	root.Position, root.Size = UDim2.fromScale(0.5, 0.50), size
	root.BackgroundTransparency, root.Visible, root.Parent = 1, false, gui
	ModalKit.constrain(root, bounds[1], bounds[2])
	makeBlocker(root, "ClickShield", 1, 1)
	local surface = makeBlocker(root, "Surface", 2, 0)
	ModalKit.styleSurface(surface, UITheme.DivineGold)
	local content = Instance.new("Frame")
	content.Name, content.BackgroundTransparency, content.Size, content.Parent =
		"Content", 1, UDim2.fromScale(1, 1), surface
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom, pad.Parent =
		UDim.new(0.03, 0), UDim.new(0.03, 0), UDim.new(0.04, 0), UDim.new(0.04, 0), content
	return root, content
end
return table.freeze(ModalKit)
