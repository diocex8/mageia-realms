--!strict
-- Cámara cinematográfica In-World Main Menu (Error #48): Raycast altar +0.16, oculta billboards Golem y LobbyIdle.
local Lighting, Players = game:GetService("Lighting"), game:GetService("Players")
local ReplicatedStorage, RunService = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local TweenService, UserInputService = game:GetService("TweenService"), game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local AssetManifest, UITheme =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.UITheme)
local CharacterAnimationController = require(script.Parent.CharacterAnimationController)
local LobbyAvatarLock = require(script.Parent.LobbyAvatarLock)

local LobbyCameraController = {}
local STEP_NAME, MAX_SWAY = "MageiaLobbyCameraStep", math.rad(1.5)
local DEFAULT_ANCHOR = CFrame.lookAt(Vector3.new(-7.5, 5.6, 12.2), Vector3.new(-3.2, 4.2, -4.0))
local active, swayX, swayY, posedOnce = false, 0, 0, false
local circlePart: Part?, outerRing: ImageLabel?, innerRing: ImageLabel?, flyTween: Tween? = nil, nil, nil, nil
local dummyConn: RBXScriptConnection? = nil

local function setDepthOfField(enabled: boolean): ()
	local dof = Lighting:FindFirstChild("LobbyDepthOfField")
	if dof and dof:IsA("DepthOfFieldEffect") then
		dof.Enabled = enabled
		dof.FocusDistance, dof.InFocusRadius, dof.FarIntensity, dof.NearIntensity = 15, 26, 0.28, 0
	end
end
local function setDummyBillboardsEnabled(enabled: boolean): ()
	local folder = Workspace:FindFirstChild("DojoDummies")
	if not folder then
		return
	end
	for _, desc in folder:GetDescendants() do
		if desc:IsA("BillboardGui") then
			desc.Enabled = enabled
		end
	end
end
local function watchDummyBillboards(hide: boolean): ()
	if dummyConn then
		dummyConn:Disconnect()
		dummyConn = nil
	end
	setDummyBillboardsEnabled(not hide)
	if not hide then
		return
	end
	local folder = Workspace:FindFirstChild("DojoDummies")
	if folder then
		dummyConn = folder.DescendantAdded:Connect(function(desc)
			if active and desc:IsA("BillboardGui") then
				desc.Enabled = false
			end
		end)
	end
end
local function sampleAltarSurfaceY(): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = {}
	local ch = Players.LocalPlayer and Players.LocalPlayer.Character
	if ch then
		exclude[#exclude + 1] = ch
	end
	if circlePart then
		exclude[#exclude + 1] = circlePart
	end
	for _, name in { "DojoDummies", "Drops", "MageiaVFX" } do
		local found = Workspace:FindFirstChild(name)
		if found then
			exclude[#exclude + 1] = found
		end
	end
	params.FilterDescendantsInstances = exclude
	local hit = Workspace:Raycast(Vector3.new(0, 8, 0), Vector3.new(0, -16, 0), params)
	return hit and hit.Position.Y or 0.76
end
local function getAnchorCFrame(): CFrame
	local arena = Workspace:FindFirstChild("ArenaGeometry")
	local anchor = arena and arena:FindFirstChild("LobbyCameraAnchor")
	return (anchor and anchor:IsA("BasePart")) and anchor.CFrame or DEFAULT_ANCHOR
end
local function poseAvatarOnAltar(): ()
	local ch = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local y = sampleAltarSurfaceY() + 3.1
		root.CFrame, posedOnce = CFrame.lookAt(Vector3.new(0, y, 0), Vector3.new(-4.5, y, 9.5)), true
		LobbyAvatarLock.apply(true)
		CharacterAnimationController.playLoop("LobbyIdle")
	end
end
local function destroyCircle(): ()
	if circlePart and circlePart.Parent then
		circlePart:Destroy()
	end
	circlePart, outerRing, innerRing = nil, nil, nil
end
local function addRing(sgui: SurfaceGui, uri: string, col: Color3, sc: number): ImageLabel
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.AnchorPoint = 1, Vector2.new(0.5, 0.5)
	img.Position, img.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(sc, sc)
	img.Image, img.ImageColor3, img.ImageTransparency, img.Parent = uri, col, 0.15, sgui
	return img
end
local function spawnCircle(): ()
	destroyCircle()
	local surfaceY = sampleAltarSurfaceY()
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.Transparency = "LobbyAvatarCircle", true, 1
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.Size, part.CFrame, part.Parent = Vector3.new(8.5, 0.08, 8.5), CFrame.new(0, surfaceY + 0.16, 0), Workspace
	local sgui = Instance.new("SurfaceGui")
	sgui.Face, sgui.SizingMode, sgui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize, 0
	sgui.CanvasSize, sgui.Parent = Vector2.new(512, 512), part
	outerRing = addRing(sgui, AssetManifest.UI.AstrolabeRingOuter, UITheme.DivineGold, 0.96)
	innerRing = addRing(sgui, AssetManifest.UI.AstrolabeRingInner, UITheme.RunicCrystal, 0.72)
	circlePart = part
end
local function onRenderStep(dt: number): ()
	local cam = Workspace.CurrentCamera
	if not active or not cam then
		return
	end
	if not posedOnce then
		poseAvatarOnAltar()
	end
	local vp, mouse, alpha = cam.ViewportSize, UserInputService:GetMouseLocation(), math.clamp(dt * 6, 0, 1)
	local nx = vp.X > 1 and math.clamp((mouse.X / vp.X) * 2 - 1, -1, 1) or 0
	local ny = vp.Y > 1 and math.clamp((mouse.Y / vp.Y) * 2 - 1, -1, 1) or 0
	swayX, swayY = swayX + (-nx * MAX_SWAY - swayX) * alpha, swayY + (-ny * MAX_SWAY - swayY) * alpha
	cam.CameraType, cam.FieldOfView, cam.CFrame =
		Enum.CameraType.Scriptable, 58, getAnchorCFrame() * CFrame.Angles(swayY, swayX, 0)
	if outerRing and innerRing then
		outerRing.Rotation, innerRing.Rotation =
			(outerRing.Rotation + 14 * dt) % 360, (innerRing.Rotation - 22 * dt) % 360
	end
end
function LobbyCameraController.activate(): ()
	if flyTween then
		flyTween:Cancel()
		flyTween = nil
	end
	active, swayX, swayY, posedOnce = true, 0, 0, false
	watchDummyBillboards(true)
	LobbyAvatarLock.setLocked(true, function()
		posedOnce = false
	end)
	poseAvatarOnAltar()
	spawnCircle()
	setDepthOfField(true)
	RunService:UnbindFromRenderStep(STEP_NAME)
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 5, onRenderStep)
end
function LobbyCameraController.deactivate(): ()
	active = false
	RunService:UnbindFromRenderStep(STEP_NAME)
	watchDummyBillboards(false)
	LobbyAvatarLock.setLocked(false, nil)
	CharacterAnimationController.stopLoop()
	setDepthOfField(false)
	destroyCircle()
	local cam = Workspace.CurrentCamera
	if cam then
		cam.FieldOfView, cam.CameraType = 70, Enum.CameraType.Custom
	end
end
function LobbyCameraController.flyInToCombat(onDone: (() -> ())?): ()
	active = false
	RunService:UnbindFromRenderStep(STEP_NAME)
	watchDummyBillboards(false)
	LobbyAvatarLock.setLocked(false, nil)
	CharacterAnimationController.stopLoop()
	setDepthOfField(false)
	destroyCircle()
	local cam, ch = Workspace.CurrentCamera, Players.LocalPlayer and Players.LocalPlayer.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not (cam and root and root:IsA("BasePart")) then
		LobbyCameraController.deactivate()
		if onDone then
			onDone()
		end
		return
	end
	local goal = {
		CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 6.5, 13), root.Position + Vector3.new(0, 2, 0)),
		FieldOfView = 70,
	}
	flyTween = TweenService:Create(cam, TweenInfo.new(0.60, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), goal)
	flyTween.Completed:Once(function()
		flyTween, cam.CameraType = nil, Enum.CameraType.Custom
		if onDone then
			onDone()
		end
	end)
	flyTween:Play()
end
script.Destroying:Once(LobbyCameraController.deactivate)
return table.freeze(LobbyCameraController)
