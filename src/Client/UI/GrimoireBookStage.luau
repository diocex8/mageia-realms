--!strict
-- Escenario 3D ViewportFrame del Grimorio ancestral: libro articulado abriéndose y pasando hojas (X=0).
local ReplicatedStorage, RunService = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local GrimoireBookStage = {}
local BOOK_ORIGIN = Vector3.new(0, 0, 0)
local CLOSED_RAD, OPEN_RAD = math.rad(82), math.rad(8)
local OPEN_DUR, FLIP_DUR = 0.48, 0.34

local viewport: ViewportFrame? = nil
local leftCover: BasePart?, rightCover: BasePart?, spinePart: BasePart? = nil, nil, nil
local flipLeaf: BasePart?, staticLeaves: { BasePart } = nil, {}
local leftScale, rightScale = Vector3.new(2.35, 3.24, 0.16), Vector3.new(2.35, 3.24, 0.16)
local stepConn: RBXScriptConnection? = nil
local isOpen, openT, flipT, flipDir, idleT = false, 1, 1, 1, 0
local currentAccent = UITheme.Elements.Fire.Primary

local function makeFallback(name: string, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CastShadow = name, true, false, false
	p.Size, p.Color, p.Material = size, color, Enum.Material.SmoothPlastic
	return p
end

local function cloneOrFallback(prefabName: string, fbSize: Vector3, color: Color3, texUri: string): BasePart
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = assets and assets:FindFirstChild("UI")
	local prefab = ui and ui:FindFirstChild(prefabName)
	if prefab and prefab:IsA("MeshPart") then
		local copy = prefab:Clone()
		copy.Anchored, copy.CanCollide, copy.CanTouch, copy.CanQuery, copy.CastShadow = true, false, false, false, false
		copy.TextureID, copy.Color = texUri, color
		return copy
	end
	return makeFallback(prefabName, fbSize, color)
end

local function normalizeSize(part: BasePart, targetMaxX: number): ()
	if part.Size.X > 10 then
		part.Size = part.Size * (targetMaxX / part.Size.X)
	end
end

local function easeOutCubic(t: number): number
	local inv = 1 - math.clamp(t, 0, 1)
	return 1 - inv * inv * inv
end

local function positionLeaves(rootCf: CFrame): ()
	for idx, leaf in staticLeaves do
		local ang = idx == 1 and (OPEN_RAD + 0.04) or (-OPEN_RAD - 0.04)
		local mirror = idx == 1 and CFrame.Angles(0, math.pi, 0) or CFrame.identity
		local cf = rootCf * CFrame.new(0, 0.08 + idx * 0.02, 0) * CFrame.Angles(0, 0, ang) * mirror
		leaf.CFrame = cf * CFrame.new(leaf.Size.X * 0.5, 0, 0)
	end
	if flipLeaf then
		local f = easeOutCubic(flipT)
		local ang = flipDir > 0 and (math.pi * f) or (math.pi * (1 - f))
		flipLeaf.Transparency = flipT >= 0.99 and 1 or 0.04
		local cf = rootCf * CFrame.new(0, 0.18 + math.sin(f * math.pi) * 0.16, 0) * CFrame.Angles(0, 0, ang)
		flipLeaf.CFrame = cf * CFrame.new(flipLeaf.Size.X * 0.5, 0, 0)
	end
end
local function applyBookPose(): ()
	local o, bob = easeOutCubic(openT), math.sin(idleT * 1.6) * 0.08
	local tiltX = math.rad(56) - math.rad(8) * o + math.sin(idleT * 1.1) * 0.02
	local rootCf = CFrame.new(BOOK_ORIGIN + Vector3.new(0, bob, 0)) * CFrame.Angles(tiltX, 0, 0)
	local coverAngle = CLOSED_RAD + (OPEN_RAD - CLOSED_RAD) * o
	if spinePart then
		spinePart.CFrame = rootCf * CFrame.new(0, -0.08, 0)
	end
	if rightCover then
		rightCover.CFrame = rootCf * CFrame.Angles(0, 0, -coverAngle) * CFrame.new(rightCover.Size.X * 0.5, 0, 0)
	end
	if leftCover then
		leftCover.CFrame = rootCf
			* CFrame.Angles(0, 0, coverAngle)
			* CFrame.Angles(0, math.pi, 0)
			* CFrame.new(leftCover.Size.X * 0.5, 0, 0)
	end
	positionLeaves(rootCf)
end

local function onRenderStep(dt: number): ()
	if not isOpen or not viewport then
		return
	end
	idleT += dt
	if openT < 1 then
		openT = math.min(1, openT + dt / OPEN_DUR)
	end
	if flipT < 1 then
		flipT = math.min(1, flipT + dt / FLIP_DUR)
	end
	applyBookPose()
end

local function buildBookParts(wm: WorldModel): ()
	local covTex, leafTex = Themes.CoverTexture, Themes.ParchmentTexture
	spinePart = cloneOrFallback("GrimoireSpine", Vector3.new(0.45, 3.24, 0.28), UITheme.LeatherCover, covTex)
	leftCover = cloneOrFallback("GrimoireCoverHalf", leftScale, UITheme.SheenLight, covTex)
	rightCover = cloneOrFallback("GrimoireCoverHalf", rightScale, UITheme.SheenLight, covTex)
	flipLeaf = cloneOrFallback("GrimoirePageLeaf", Vector3.new(2.15, 2.96, 0.04), UITheme.SheenLight, leafTex)
	normalizeSize(spinePart, 0.65)
	normalizeSize(leftCover, 2.38)
	normalizeSize(rightCover, 2.38)
	normalizeSize(flipLeaf, 2.18)
	spinePart.Parent, leftCover.Parent, rightCover.Parent, flipLeaf.Parent = wm, wm, wm, wm
	for i = 1, 2 do
		local leaf = cloneOrFallback("GrimoirePageLeaf", Vector3.new(2.15, 2.96, 0.04), UITheme.SheenLight, leafTex)
		leaf.Name = "StaticLeaf" .. tostring(i)
		normalizeSize(leaf, 2.18)
		leaf.Parent = wm
		staticLeaves[#staticLeaves + 1] = leaf
	end
end

function GrimoireBookStage.mount(parent: GuiObject): ViewportFrame
	if viewport then
		GrimoireBookStage.destroy()
	end
	local vp = Instance.new("ViewportFrame")
	vp.Name, vp.BackgroundTransparency, vp.ZIndex = "LivingBookStage", 1, 1
	vp.AnchorPoint, vp.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	vp.Size = UDim2.fromScale(1.26, 1.28)
	vp.Ambient, vp.LightColor, vp.LightDirection = UITheme.ParchmentMid, UITheme.FiligreeGold, Vector3.new(-1, -1.2, -1)
	local cam = Instance.new("Camera")
	cam.FieldOfView, cam.CFrame, cam.Parent = 38, CFrame.lookAt(Vector3.new(0, 0.55, 5.4), Vector3.new(0, -0.06, 0)), vp
	vp.CurrentCamera = cam
	local wm = Instance.new("WorldModel")
	wm.Parent = vp
	buildBookParts(wm)
	vp.Parent = parent
	viewport = vp
	vp.Destroying:Once(GrimoireBookStage.destroy)
	applyBookPose()
	return vp
end

local function ensureLoop(): ()
	if not stepConn then
		stepConn = RunService.RenderStepped:Connect(onRenderStep)
	end
end

function GrimoireBookStage.playOpen(element: string): ()
	isOpen, openT, flipT = true, 0, 1
	currentAccent = UITheme.getElementPalette(element).Primary
	if viewport then
		viewport.LightColor = currentAccent
	end
	applyBookPose()
	ensureLoop()
end

function GrimoireBookStage.playPageFlip(element: string, direction: number): ()
	isOpen, flipT, flipDir = true, 0, direction >= 0 and 1 or -1
	currentAccent = UITheme.getElementPalette(element).Primary
	if viewport then
		viewport.LightColor = currentAccent
	end
	applyBookPose()
	ensureLoop()
end

function GrimoireBookStage.setVisible(visible: boolean): ()
	isOpen = visible
	if not visible and stepConn then
		stepConn:Disconnect()
		stepConn = nil
	end
end

function GrimoireBookStage.destroy(): ()
	isOpen = false
	if stepConn then
		stepConn:Disconnect()
		stepConn = nil
	end
	table.clear(staticLeaves)
	spinePart, leftCover, rightCover, flipLeaf = nil, nil, nil, nil
	if viewport and viewport.Parent then
		viewport:Destroy()
	end
	viewport = nil
end

return table.freeze(GrimoireBookStage)
