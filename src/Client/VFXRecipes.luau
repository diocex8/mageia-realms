--!strict
-- Recetas VFX reutilizables (Shockwave, Vortex, Aura, Telegraph Ultimate, Daño semántico y Reacciones).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local VFXRecipes = {}

local activeTweens: { Tween } = {}
local tempParts: { Instance } = {}

local function trackTemp(inst: Instance, life: number): ()
	tempParts[#tempParts + 1] = inst
	task.delay(life, function()
		local idx = table.find(tempParts, inst)
		if idx then
			table.remove(tempParts, idx)
		end
		if inst.Parent then
			inst:Destroy()
		end
	end)
end

local function runTween(target: Instance, info: TweenInfo, goal: { [string]: any }): ()
	local tween = TweenService:Create(target, info, goal)
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local idx = table.find(activeTweens, tween)
		if idx then
			table.remove(activeTweens, idx)
		end
	end)
	tween:Play()
end

local function ensureFolder(): Folder
	local existing = Workspace:FindFirstChild("MageiaVFXPool")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "MageiaVFXPool"
	folder.Parent = Workspace
	return folder
end

local function makeNeonPart(shape: Enum.PartType, name: string, color: Color3, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Anchored = true
	part.CastShadow = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.Parent = ensureFolder()
	return part
end

function VFXRecipes.spawnShockwaveRing(origin: Vector3, color: Color3, maxRadius: number): ()
	local diameter = math.max(3, maxRadius * 2)
	local ring = makeNeonPart(Enum.PartType.Cylinder, "ShockwaveRing", color, Vector3.new(0.24, 2.0, 2.0))
	ring.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
	ring.Transparency = 0.25
	local info = TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	runTween(ring, info, { Size = Vector3.new(0.14, diameter, diameter), Transparency = 1 })
	trackTemp(ring, 0.38)
end

function VFXRecipes.spawnVortexFunnel(origin: Vector3, color: Color3, height: number): ()
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for step = 1, 2 do
		local radius = 2.6 + step * 1.6
		local ring = makeNeonPart(Enum.PartType.Cylinder, "VortexRing", color, Vector3.new(0.22, radius, radius))
		local basePos = origin + Vector3.new(0, (step - 1) * 1.4, 0)
		ring.CFrame = CFrame.new(basePos) * CFrame.Angles(0, 0, math.rad(90))
		ring.Transparency = 0.28
		local goalPos = basePos + Vector3.new(0, math.max(4, height * 0.65), 0)
		runTween(
			ring,
			info,
			{ Position = goalPos, Size = Vector3.new(0.16, radius * 2.1, radius * 2.1), Transparency = 1 }
		)
		trackTemp(ring, 0.5)
	end
end

function VFXRecipes.spawnAuraPulse(origin: Vector3, color: Color3, radius: number): ()
	local sphere = makeNeonPart(Enum.PartType.Ball, "AuraPulse", color, Vector3.one * 1.6)
	sphere.Position = origin
	sphere.Transparency = 0.38
	local target = math.max(3, radius * 2)
	local info = TweenInfo.new(0.30, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	runTween(sphere, info, { Size = Vector3.one * target, Transparency = 1 })
	trackTemp(sphere, 0.35)
end

function VFXRecipes.spawnUltimateTelegraph(origin: Vector3, color: Color3, radius: number): ()
	local groundPos = origin - Vector3.new(0, 2.6, 0)
	local diameter = math.max(8, radius * 2)
	local outer =
		makeNeonPart(Enum.PartType.Cylinder, "UltimateTelegraphOuter", color, Vector3.new(0.12, diameter, diameter))
	outer.CFrame = CFrame.new(groundPos) * CFrame.Angles(0, 0, math.rad(90))
	outer.Transparency = 0.58
	local inner =
		makeNeonPart(Enum.PartType.Cylinder, "UltimateTelegraphCore", UITheme.SheenLight, Vector3.new(0.16, 1.5, 1.5))
	inner.CFrame = CFrame.new(groundPos + Vector3.new(0, 0.04, 0)) * CFrame.Angles(0, 0, math.rad(90))
	inner.Transparency = 0.35
	local info = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	runTween(inner, info, { Size = Vector3.new(0.14, diameter, diameter), Transparency = 0.9 })
	runTween(outer, info, { Transparency = 1 })
	trackTemp(outer, 0.48)
	trackTemp(inner, 0.48)
end

local function styleSemanticDamage(amount: number, kind: string): (string, Color3, number)
	local rounded = math.floor(math.abs(amount) + 0.5)
	if kind == "Crit" then
		return string.format("-%d!", rounded), UITheme.DivineGold, 1.45
	elseif kind == "Reaction" then
		return string.format("-%d*", rounded), UITheme.RunicCrystal, 1.5
	elseif kind == "Heal" then
		return string.format("+%d", rounded), UITheme.HealthFill, 1.25
	elseif kind == "Dot" then
		return string.format("-%d", rounded), UITheme.TextMuted, 0.95
	end
	return string.format("-%d", rounded), UITheme.TextPrimary, 1.15
end

local function buildPopupAnchor(pos: Vector3, size: UDim2): (Part, TextLabel)
	local anchor = makeNeonPart(Enum.PartType.Ball, "VfxPopupAnchor", UITheme.SheenLight, Vector3.one * 0.2)
	anchor.Transparency = 1
	anchor.Position = pos
	local board = Instance.new("BillboardGui")
	board.Size = size
	board.AlwaysOnTop = true
	board.Adornee = anchor
	board.Parent = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = UITheme.FontDisplay
	label.TextScaled = true
	label.TextStrokeColor3 = UITheme.BackgroundDeep
	label.TextStrokeTransparency = 0.15
	label.Parent = board
	return anchor, label
end

function VFXRecipes.spawnSemanticDamage(pos: Vector3, amount: number, kind: string): ()
	if amount <= 0 then
		return
	end
	local textValue, tint, scale = styleSemanticDamage(amount, kind)
	local anchor, label = buildPopupAnchor(pos + Vector3.new(0, 2.2, 0), UDim2.fromScale(4.0 * scale, 1.2 * scale))
	label.Text = textValue
	label.TextColor3 = tint
	if kind == "Dot" then
		label.FontFace = UITheme.FontBody
	end
	local info = TweenInfo.new(0.58, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	runTween(anchor, info, { Position = anchor.Position + Vector3.new(0, 3.4, 0) })
	runTween(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 })
	trackTemp(anchor, 0.64)
end

function VFXRecipes.spawnReactionPopup(pos: Vector3, reactionName: string, color: Color3): ()
	if #reactionName == 0 then
		return
	end
	local anchor, label = buildPopupAnchor(pos, UDim2.fromScale(6.6, 1.6))
	label.Text = string.upper(reactionName)
	label.TextColor3 = color
	local stroke = MagitecKit.applyTextStroke(label, UITheme.DivineGold, 1.4)
	local info = TweenInfo.new(0.85, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	runTween(anchor, info, { Position = anchor.Position + Vector3.new(0, 3.8, 0) })
	runTween(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 })
	runTween(stroke, info, { Transparency = 1 })
	trackTemp(anchor, 0.92)
end

function VFXRecipes.destroy(): ()
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(activeTweens)
	for _, inst in tempParts do
		if inst.Parent then
			inst:Destroy()
		end
	end
	table.clear(tempParts)
end

script.Destroying:Once(VFXRecipes.destroy)
return table.freeze(VFXRecipes)
