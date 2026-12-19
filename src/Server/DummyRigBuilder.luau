--!strict
-- Constructor estilizado del Gólem Arcano de entrenamiento (100% tokens UITheme, cero Color3/Tween en servidor).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local DummyRigBuilder = {}

local function makePart(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color = name, size, color
	part.Anchored, part.CanCollide = true, true
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local function makeDecor(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local part = makePart(name, size, color, parent)
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	return part
end

local function buildPedestal(model: Model, center: Vector3): ()
	local base = makePart("PedestalBase", Vector3.new(5.4, 0.65, 5.4), UITheme.BackgroundDeep, model)
	base.Material, base.CFrame = Enum.Material.Slate, CFrame.new(center + Vector3.new(0, -3.55, 0))
	local step = makePart("PedestalStep", Vector3.new(4.1, 0.55, 4.1), UITheme.SurfacePanel, model)
	step.Material, step.CFrame = Enum.Material.Slate, CFrame.new(center + Vector3.new(0, -2.95, 0))
	local ring = makeDecor("RunicRing", Vector3.new(0.18, 4.5, 4.5), UITheme.RunicCrystal, model)
	ring.Shape, ring.Material = Enum.PartType.Cylinder, Enum.Material.Neon
	ring.CFrame = CFrame.new(center + Vector3.new(0, -2.62, 0)) * CFrame.Angles(0, 0, math.rad(90))
	local pillar = makePart("SupportColumn", Vector3.new(1.3, 1.5, 1.1), UITheme.BackgroundDeep, model)
	pillar.CFrame = CFrame.new(center + Vector3.new(0, -2.05, 0))
end

local function buildArmorAndArms(model: Model, center: Vector3): ()
	local belt = makeDecor("WaistTrim", Vector3.new(2.5, 0.32, 1.65), UITheme.DivineGold, model)
	belt.CFrame = CFrame.new(center + Vector3.new(0, -1.15, 0))
	local trim = makeDecor("ChestTrim", Vector3.new(2.65, 0.36, 1.7), UITheme.DivineGold, model)
	trim.CFrame = CFrame.new(center + Vector3.new(0, 1.35, 0))
	local core = makeDecor("ChestCore", Vector3.new(1.05, 1.05, 0.45), UITheme.RunicCrystal, model)
	core.Material, core.CFrame =
		Enum.Material.Neon, CFrame.new(center + Vector3.new(0, 0.35, 0.82)) * CFrame.Angles(0, 0, math.rad(45))
	local leftPauldron = makeDecor("LeftPauldron", Vector3.new(1.15, 1.05, 1.55), UITheme.DivineGoldDark, model)
	leftPauldron.CFrame = CFrame.new(center + Vector3.new(-1.8, 1.25, 0)) * CFrame.Angles(0, 0, math.rad(16))
	local rightPauldron = makeDecor("RightPauldron", Vector3.new(1.35, 1.2, 1.65), UITheme.DivineGold, model)
	rightPauldron.CFrame = CFrame.new(center + Vector3.new(1.85, 1.35, 0)) * CFrame.Angles(0, 0, math.rad(-14))
	local leftArm = makePart("LeftArm", Vector3.new(0.85, 2.3, 0.95), UITheme.SurfaceElevated, model)
	leftArm.CFrame = CFrame.new(center + Vector3.new(-1.95, 0.0, 0.35)) * CFrame.Angles(math.rad(-22), 0, math.rad(12))
	local rightArm = makePart("RightArm", Vector3.new(0.95, 2.4, 1.0), UITheme.SurfaceElevated, model)
	rightArm.CFrame = CFrame.new(center + Vector3.new(2.0, -0.05, 0.55))
		* CFrame.Angles(math.rad(-38), 0, math.rad(-10))
end

local function buildHeadAndCrown(model: Model, center: Vector3): Part
	local head = makePart("Head", Vector3.new(1.7, 1.75, 1.65), UITheme.SurfacePanel, model)
	head.CFrame = CFrame.new(center + Vector3.new(0, 2.65, 0))
	local visor = makeDecor("Visor", Vector3.new(1.35, 0.28, 0.25), UITheme.RunicCrystal, model)
	visor.Material, visor.CFrame = Enum.Material.Neon, CFrame.new(center + Vector3.new(0, 2.75, 0.78))
	local crown = makeDecor("RunicCrown", Vector3.new(0.16, 2.35, 2.35), UITheme.DivineGold, model)
	crown.Shape, crown.Material = Enum.PartType.Cylinder, Enum.Material.Neon
	crown.CFrame = CFrame.new(center + Vector3.new(0, 3.95, 0)) * CFrame.Angles(0, 0, math.rad(90))
	return head
end

local function buildBillboard(adornee: Part, maxHealth: number): ()
	local board = Instance.new("BillboardGui")
	board.Name, board.Size = "GolemStatusBillboard", UDim2.fromScale(7.0, 1.6)
	board.StudsOffset, board.AlwaysOnTop, board.MaxDistance = Vector3.new(0, 2.8, 0), true, 100
	board.Adornee, board.Parent = adornee, adornee
	local title = Instance.new("TextLabel")
	title.Name, title.BackgroundTransparency = "HpLabel", 1
	title.Size, title.Position = UDim2.fromScale(1, 0.52), UDim2.fromScale(0, 0)
	title.FontFace, title.TextScaled = UITheme.FontDisplay, true
	title.TextColor3, title.TextStrokeColor3 = UITheme.DivineGold, UITheme.BackgroundDeep
	title.TextStrokeTransparency = 0.35
	title.Text = string.format("ARCANE GOLEM · %d / %d", maxHealth, maxHealth)
	title.Parent = board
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
	local root = makePart("HumanoidRootPart", Vector3.new(2.4, 3.0, 1.55), UITheme.SurfacePanel, model)
	root.CFrame = CFrame.new(center)
	buildPedestal(model, center)
	buildArmorAndArms(model, center)
	local head = buildHeadAndCrown(model, center)
	buildBillboard(head, maxHealth)
	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayName, humanoid.DisplayDistanceType = "Arcane Golem", Enum.HumanoidDisplayDistanceType.None
	humanoid.MaxHealth, humanoid.Health, humanoid.Parent = maxHealth, maxHealth, model
	model.PrimaryPart = root
	return model
end

return table.freeze(DummyRigBuilder)
