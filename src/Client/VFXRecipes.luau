--!strict
-- Recetas VFX de 4 fases (0 primitivas Neon planas): Astrolabios SurfaceGui, ForceField, daño y reacciones.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXRecipes = {}
local EXP_OUT = Enum.EasingStyle.Exponential
local activeTweens: { Tween }, tempParts: { Instance } = {}, {}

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
	folder.Name, folder.Parent = "MageiaVFXPool", Workspace
	return folder
end
local function makeFXPart(shape: Enum.PartType, name: string, color: Color3, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Anchored, part.CastShadow = name, shape, true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Material, part.Color, part.Size, part.Parent = Enum.Material.ForceField, color, size, ensureFolder()
	return part
end
local function sampleGroundY(origin: Vector3): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ensureFolder() }
	local hit = Workspace:Raycast(origin + Vector3.new(0, 4, 0), Vector3.new(0, -18, 0), params)
	return hit and (hit.Position.Y + 0.08) or (origin.Y - 2.6)
end
local function addRingImage(gui: SurfaceGui, name: string, uri: string, color: Color3): ImageLabel
	local img = Instance.new("ImageLabel")
	img.Name, img.BackgroundTransparency, img.ScaleType = name, 1, Enum.ScaleType.Fit
	img.AnchorPoint, img.Position, img.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	img.Image, img.ImageColor3, img.ImageTransparency, img.Parent = uri, color, 0.18, gui
	return img
end
local function createMagicCirclePlane(
	origin: Vector3,
	radius: number,
	color: Color3,
	life: number
): (Part, ImageLabel, ImageLabel)
	local diameter = math.max(3, radius * 2)
	local plane =
		makeFXPart(Enum.PartType.Block, "AstrolabePlane", color, Vector3.new(diameter * 0.4, 0.06, diameter * 0.4))
	plane.Transparency, plane.Position = 1, Vector3.new(origin.X, sampleGroundY(origin), origin.Z)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.LightInfluence, gui.AlwaysOnTop, gui.Parent = Enum.NormalId.Top, 0, false, plane
	gui.CanvasSize = Vector2.new(512, 512)
	local outer = addRingImage(gui, "OuterRing", AssetManifest.UI.AstrolabeRingOuter, color)
	local inner = addRingImage(gui, "InnerRing", AssetManifest.UI.AstrolabeRingInner, UITheme.SheenLight)
	inner.Size = UDim2.fromScale(0.72, 0.72)
	local grow = TweenInfo.new(life, EXP_OUT, Enum.EasingDirection.Out)
	runTween(plane, grow, { Size = Vector3.new(diameter, 0.06, diameter) })
	runTween(outer, grow, { Rotation = 140, ImageTransparency = 1 })
	runTween(inner, grow, { Rotation = -180, ImageTransparency = 1 })
	trackTemp(plane, life + 0.06)
	return plane, outer, inner
end
function VFXRecipes.spawnShockwaveRing(origin: Vector3, color: Color3, maxRadius: number): ()
	createMagicCirclePlane(origin, maxRadius, color, 0.42)
end
function VFXRecipes.spawnVortexFunnel(origin: Vector3, color: Color3, height: number): ()
	local info = TweenInfo.new(0.46, EXP_OUT, Enum.EasingDirection.Out)
	for step = 1, 2 do
		local diameter = 3.0 + step * 2.2
		local plane = makeFXPart(Enum.PartType.Block, "VortexSeal", color, Vector3.new(diameter, 0.06, diameter))
		plane.Transparency = 1
		local basePos = origin + Vector3.new(0, (step - 1) * 1.4, 0)
		plane.Position = basePos
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.LightInfluence, gui.CanvasSize, gui.Parent = Enum.NormalId.Top, 0, Vector2.new(512, 512), plane
		local ring = addRingImage(gui, "SpiralRing", AssetManifest.UI.AstrolabeRingInner, color)
		runTween(plane, info, { Position = basePos + Vector3.new(0, math.max(4, height * 0.65), 0) })
		runTween(ring, info, { Rotation = step == 1 and 220 or -220, ImageTransparency = 1 })
		trackTemp(plane, 0.52)
	end
end
function VFXRecipes.spawnAuraPulse(origin: Vector3, color: Color3, radius: number): ()
	local sphere = makeFXPart(Enum.PartType.Ball, "AuraPulse", color, Vector3.one * 1.6)
	sphere.Position, sphere.Transparency = origin, 0.45
	local target = math.max(3, radius * 2)
	runTween(
		sphere,
		TweenInfo.new(0.32, EXP_OUT, Enum.EasingDirection.Out),
		{ Size = Vector3.one * target, Transparency = 1 }
	)
	trackTemp(sphere, 0.38)
	createMagicCirclePlane(origin, radius * 0.9, color, 0.38)
end
function VFXRecipes.spawnUltimateTelegraph(origin: Vector3, color: Color3, radius: number): ()
	local _, outer, inner = createMagicCirclePlane(origin, radius, color, 0.68)
	outer.ImageTransparency, inner.ImageTransparency = 0.08, 0.05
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
	local anchor = makeFXPart(Enum.PartType.Ball, "VfxPopupAnchor", UITheme.SheenLight, Vector3.one * 0.2)
	anchor.Transparency, anchor.Position = 1, pos
	local board = Instance.new("BillboardGui")
	board.Size, board.AlwaysOnTop, board.Adornee, board.Parent = size, true, anchor, anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Size, label.FontFace, label.TextScaled =
		1, UDim2.fromScale(1, 1), UITheme.FontDisplay, true
	label.TextStrokeColor3, label.TextStrokeTransparency, label.Parent = UITheme.BackgroundDeep, 0.15, board
	return anchor, label
end
function VFXRecipes.spawnSemanticDamage(pos: Vector3, amount: number, kind: string): ()
	if amount <= 0 then
		return
	end
	local textValue, tint, scale = styleSemanticDamage(amount, kind)
	local anchor, label = buildPopupAnchor(pos + Vector3.new(0, 2.2, 0), UDim2.fromScale(4.0 * scale, 1.2 * scale))
	label.Text, label.TextColor3 = textValue, tint
	if kind == "Dot" then
		label.FontFace = UITheme.FontBody
	end
	local info = TweenInfo.new(0.58, EXP_OUT, Enum.EasingDirection.Out)
	runTween(anchor, info, { Position = anchor.Position + Vector3.new(0, 3.4, 0) })
	runTween(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 })
	trackTemp(anchor, 0.64)
end
function VFXRecipes.spawnReactionPopup(pos: Vector3, reactionName: string, color: Color3): ()
	if #reactionName == 0 then
		return
	end
	local anchor, label = buildPopupAnchor(pos, UDim2.fromScale(6.6, 1.6))
	label.Text, label.TextColor3 = string.upper(reactionName), color
	local stroke = MagitecKit.applyTextStroke(label, UITheme.DivineGold, 1.4)
	local info = TweenInfo.new(0.85, EXP_OUT, Enum.EasingDirection.Out)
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
