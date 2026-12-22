--!strict
-- Constructor del Gólem Arcano 3D (MeshPart Blender con Trim Sheet + fallback estilizado en tokens UITheme).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local DummyRigBuilder = {}

local function makePart(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color = name, size, color
	part.Anchored, part.CanCollide = true, true
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Material, part.Parent = Enum.Material.SmoothPlastic, parent
	return part
end

local function makeDecor(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local part = makePart(name, size, color, parent)
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	return part
end

local function buildFallbackVisuals(model: Model, center: Vector3): ()
	local base = makePart("PedestalBase", Vector3.new(5.4, 0.65, 5.4), UITheme.BackgroundDeep, model)
	base.Material, base.CFrame = Enum.Material.Slate, CFrame.new(center + Vector3.new(0, -3.55, 0))
	local core = makeDecor("ChestCore", Vector3.new(1.05, 1.05, 0.45), UITheme.RunicCrystal, model)
	core.Material, core.CFrame =
		Enum.Material.Neon, CFrame.new(center + Vector3.new(0, 0.35, 0.82)) * CFrame.Angles(0, 0, math.rad(45))
	local leftP = makeDecor("LeftPauldron", Vector3.new(1.15, 1.05, 1.55), UITheme.DivineGoldDark, model)
	leftP.CFrame = CFrame.new(center + Vector3.new(-1.8, 1.25, 0)) * CFrame.Angles(0, 0, math.rad(16))
	local rightP = makeDecor("RightPauldron", Vector3.new(1.35, 1.2, 1.65), UITheme.DivineGold, model)
	rightP.CFrame = CFrame.new(center + Vector3.new(1.85, 1.35, 0)) * CFrame.Angles(0, 0, math.rad(-14))
	local crown = makeDecor("RunicCrown", Vector3.new(0.16, 2.35, 2.35), UITheme.DivineGold, model)
	crown.Shape, crown.Material = Enum.PartType.Cylinder, Enum.Material.Neon
	crown.CFrame = CFrame.new(center + Vector3.new(0, 3.95, 0)) * CFrame.Angles(0, 0, math.rad(90))
end

local function attachBlenderGolem(model: Model, center: Vector3): boolean
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local vfx = assets and assets:FindFirstChild("VFX")
	local prefab = vfx and vfx:FindFirstChild("ArcaneGolemBody")
	if not (prefab and prefab:IsA("MeshPart")) then
		return false
	end
	local mesh = prefab:Clone()
	mesh.Name, mesh.Anchored = "GolemSculptMesh", true
	mesh.CanCollide, mesh.CanTouch, mesh.CanQuery, mesh.CastShadow = false, false, false, true
	mesh.Material, mesh.TextureID = Enum.Material.SmoothPlastic, AssetManifest.ArenaProps.TrimSheet
	mesh.CFrame = CFrame.new(center + Vector3.new(0, 0.15, 0))
	mesh.Parent = model
	local aura = Instance.new("PointLight")
	aura.Color, aura.Brightness, aura.Range, aura.Parent = UITheme.RunicCrystal, 1.8, 14, mesh
	return true
end

local function buildBillboard(adornee: Part, maxHealth: number): ()
	local board = Instance.new("BillboardGui")
	board.Name, board.Size = "GolemStatusBillboard", UDim2.fromOffset(124, 26)
	board.StudsOffset, board.AlwaysOnTop, board.MaxDistance = Vector3.new(0, 2.8, 0), false, 36
	board.Adornee, board.Parent = adornee, adornee
	local title = Instance.new("TextLabel")
	title.Name, title.BackgroundTransparency = "HpLabel", 1
	title.Size, title.Position = UDim2.fromScale(1, 0.54), UDim2.fromScale(0, 0)
	title.FontFace, title.TextScaled = UITheme.FontDisplay, true
	title.TextColor3, title.TextStrokeColor3 = UITheme.DivineGold, UITheme.BackgroundDeep
	title.TextStrokeTransparency = 0.25
	title.Text = string.format("ARCANE GOLEM · %d", maxHealth)
	title.Parent = board
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = 10, 6, title
	local track = Instance.new("Frame")
	track.Name, track.BorderSizePixel = "HpTrack", 0
	track.Position, track.Size = UDim2.fromScale(0.08, 0.58), UDim2.fromScale(0.84, 0.28)
	track.BackgroundColor3, track.Parent = UITheme.BackgroundDeep, board
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = UITheme.DivineGold, 1.2, track
	local fill = Instance.new("Frame")
	fill.Name, fill.BorderSizePixel = "HpFill", 0
	fill.Size, fill.BackgroundColor3, fill.Parent = UDim2.fromScale(1, 1), UITheme.HealthFill, track
end

function DummyRigBuilder.updateHealthDisplay(model: Model, health: number, maxHealth: number): ()
	local head = model:FindFirstChild("Head")
	local board = head and head:FindFirstChild("GolemStatusBillboard")
	if not board then
		return
	end
	local safeMax = math.max(1, maxHealth)
	local safeHp = math.clamp(math.floor(health + 0.5), 0, math.floor(safeMax + 0.5))
	local label = board:FindFirstChild("HpLabel")
	if label and label:IsA("TextLabel") then
		local titlePrefix = model:GetAttribute("GolemTitle")
		local prefix = typeof(titlePrefix) == "string" and titlePrefix or "ARCANE GOLEM"
		label.Text = string.format("%s · %d / %d", prefix, safeHp, math.floor(safeMax + 0.5))
	end
	local fill = board:FindFirstChild("HpFill", true)
	if fill and fill:IsA("Frame") then
		fill.Size = UDim2.fromScale(math.clamp(health / safeMax, 0, 1), 1)
	end
end

function DummyRigBuilder.build(center: Vector3, name: string, dummyId: string, maxHealth: number): Model
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("MageiaDummyId", dummyId)
	local hasMesh = attachBlenderGolem(model, center)
	local root = makePart("HumanoidRootPart", Vector3.new(3.0, 6.2, 2.4), UITheme.SurfacePanel, model)
	root.CFrame, root.Transparency = CFrame.new(center), hasMesh and 1 or 0
	local head = makePart("Head", Vector3.new(1.7, 1.75, 1.65), UITheme.SurfacePanel, model)
	head.CFrame, head.Transparency, head.CanCollide =
		CFrame.new(center + Vector3.new(0, 2.8, 0)), hasMesh and 1 or 0, false
	if not hasMesh then
		buildFallbackVisuals(model, center)
	end
	buildBillboard(head, maxHealth)
	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayName, humanoid.DisplayDistanceType = "Arcane Golem", Enum.HumanoidDisplayDistanceType.None
	humanoid.MaxHealth, humanoid.Health, humanoid.Parent = maxHealth, maxHealth, model
	model.PrimaryPart = root
	return model
end

return table.freeze(DummyRigBuilder)
