--!strict
-- Capas VFX volumétricas 7-layer: prefabs MeshPart 1:1 (con fallback), Trails, partículas y daño flotante.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXMeshLayers = {}
export type LayerContext = {
	spellId: string,
	element: string,
	delivery: string,
	phase: string,
	origin: Vector3,
	direction: Vector3,
	primary: Color3,
	secondary: Color3,
	damage: number,
	folder: Folder,
}
local MESH_MAP: { [string]: { string } } = {
	Fire = { "FireProjectileCone", "FireImpactRing", "FirePillarCrown" },
	Lightning = { "LightningBoltArc", "LightningStaticRing", "LightningImpactStar" },
	Water = { "WaterWaveCrescent", "WaterVortexRing", "WaterGeyserColumn" },
	Wind = { "WindSlashArc", "WindGustRing", "WindTornadoRibbon" },
	Ice = { "IceShardCluster", "IceFrostRing", "IceShardCluster" },
	Mist = { "MistVeilRibbon", "IceFrostRing", "MistVeilRibbon" },
	Storm = { "StormBoltTrident", "StormThunderRing", "StormCycloneFunnel" },
}
local activeTweens: { Tween }, tempInstances: { Instance } = {}, {}

local function trackTemp(inst: Instance, life: number): ()
	tempInstances[#tempInstances + 1] = inst
	task.delay(life, function()
		local idx = table.find(tempInstances, inst)
		if idx then
			table.remove(tempInstances, idx)
		end
		if inst.Parent then
			inst:Destroy()
		end
	end)
end
local function tweenProp(target: Instance, info: TweenInfo, goal: { [string]: any }): ()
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
local function cloneMeshOrFallback(meshKey: string, size: Vector3, color: Color3, folder: Folder): BasePart
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local prefab = assets and assets:FindFirstChild("VFX") and assets.VFX:FindFirstChild(meshKey)
	local part: BasePart
	if prefab and prefab:IsA("MeshPart") then
		part = prefab:Clone()
	else
		part = Instance.new("Part")
		part.Name = "VFXLayer_" .. meshKey
	end
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Material, part.Color, part.Size, part.Parent = Enum.Material.Neon, color, size, folder
	return part
end
local function emitBurst(parent: BasePart, primary: Color3, secondary: Color3, count: number): ()
	local emitter = Instance.new("ParticleEmitter")
	emitter.LightEmission, emitter.Rate, emitter.Drag = 0.9, 0, 3.5
	emitter.Lifetime, emitter.Speed = NumberRange.new(0.18, 0.42), NumberRange.new(8, 22)
	emitter.SpreadAngle, emitter.Orientation = Vector2.new(180, 180), Enum.ParticleOrientation.VelocityParallel
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, UITheme.SheenLight),
		ColorSequenceKeypoint.new(0.4, primary),
		ColorSequenceKeypoint.new(1, secondary),
	})
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	emitter.Parent = parent
	emitter:Emit(UserInputService.TouchEnabled and math.max(4, math.floor(count * 0.6)) or count)
end
local function addFlashLight(parent: BasePart, color: Color3, brightness: number, life: number): ()
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Parent = color, brightness, 18, parent
	tweenProp(light, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 })
end
local function addTrailBetween(part: BasePart, color: Color3, offset: number): ()
	local attA, attB = Instance.new("Attachment"), Instance.new("Attachment")
	attA.Position, attB.Position = Vector3.new(0, offset, 0), Vector3.new(0, -offset, 0)
	attA.Parent, attB.Parent = part, part
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1, trail.Lifetime = attA, attB, 0.22
	trail.LightEmission, trail.FaceCamera = 1, true
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, color), NumberSequence.new(0.1, 1)
	trail.Parent = part
end
local function spawnDamageNumber(origin: Vector3, amount: number, color: Color3, folder: Folder): ()
	if amount <= 0 then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name, anchor.Anchored, anchor.Transparency = "DmgAnchor", true, 1
	anchor.CanCollide, anchor.CanTouch, anchor.CanQuery = false, false, false
	anchor.Size, anchor.Position, anchor.Parent = Vector3.one * 0.2, origin + Vector3.new(0, 2.2, 0), folder
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.AlwaysOnTop, gui.Adornee, gui.Parent = UDim2.fromScale(4.0, 1.2), true, anchor, anchor
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency, text.Size, text.FontFace, text.TextScaled =
		1, UDim2.fromScale(1, 1), UITheme.FontDisplay, true
	text.TextColor3, text.TextStrokeColor3 = color, UITheme.BackgroundDeep
	text.TextStrokeTransparency, text.Text, text.Parent = 0.2, string.format("-%d", math.floor(amount + 0.5)), gui
	tweenProp(
		anchor,
		TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = anchor.Position + Vector3.new(0, 3.2, 0) }
	)
	tweenProp(text, TweenInfo.new(0.55), { TextTransparency = 1, TextStrokeTransparency = 1 })
	trackTemp(anchor, 0.6)
end
function VFXMeshLayers.attachMobilityTrail(root: BasePart, color: Color3, duration: number): ()
	local attA, attB = Instance.new("Attachment"), Instance.new("Attachment")
	attA.Position, attB.Position = Vector3.new(0, 1.2, 0), Vector3.new(0, -1.6, 0)
	attA.Parent, attB.Parent = root, root
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1, trail.Lifetime = attA, attB, 0.26
	trail.LightEmission, trail.FaceCamera = 0.95, true
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, color), NumberSequence.new(0.15, 1)
	trail.Parent = root
	local life = math.clamp(duration, 0.12, 1.2) + 0.28
	trackTemp(trail, life)
	trackTemp(attA, life)
	trackTemp(attB, life)
end
local function renderEarly(ctx: LayerContext, keys: { string }, info: TweenInfo): ()
	local isWindup = ctx.phase == "Windup"
	local mesh = cloneMeshOrFallback(
		isWindup and keys[2] or keys[1],
		isWindup and Vector3.new(2.2, 0.25, 2.2) or Vector3.new(1.8, 0.7, 3.6),
		isWindup and ctx.secondary or ctx.primary,
		ctx.folder
	)
	mesh.CFrame = isWindup and CFrame.new(ctx.origin) or CFrame.lookAt(ctx.origin, ctx.origin + ctx.direction)
	mesh.Transparency = isWindup and 0.2 or 0.1
	emitBurst(mesh, ctx.primary, ctx.secondary, isWindup and 10 or 14)
	addFlashLight(mesh, isWindup and ctx.primary or ctx.secondary, isWindup and 2.5 or 3.0, 0.22)
	tweenProp(
		mesh,
		info,
		{ Size = isWindup and Vector3.new(4.8, 0.18, 4.8) or Vector3.new(4.6, 0.3, 6.2), Transparency = 1 }
	)
	trackTemp(mesh, 0.35)
end
local function renderLate(ctx: LayerContext, keys: { string }, info: TweenInfo): ()
	if ctx.phase == "Travel" then
		local proj = cloneMeshOrFallback(keys[1], Vector3.new(1.5, 1.5, 3.2), ctx.primary, ctx.folder)
		proj.CFrame = CFrame.lookAt(ctx.origin, ctx.origin + ctx.direction)
		addTrailBetween(proj, ctx.secondary, 0.9)
		addFlashLight(proj, ctx.primary, 3.5, 0.32)
		emitBurst(proj, ctx.primary, ctx.secondary, 8)
		tweenProp(
			proj,
			TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = ctx.origin + ctx.direction * 24, Transparency = 1 }
		)
		trackTemp(proj, 0.48)
		return
	end
	local isHeavy = ctx.delivery == "AoE" or ctx.delivery == "Ultimate"
	local ring =
		cloneMeshOrFallback(isHeavy and keys[3] or keys[2], Vector3.new(2.0, 1.2, 2.0), ctx.primary, ctx.folder)
	ring.CFrame, ring.Transparency = CFrame.new(ctx.origin), 0.1
	emitBurst(ring, ctx.primary, ctx.secondary, isHeavy and 28 or 24)
	addFlashLight(ring, ctx.secondary, isHeavy and 6.0 or 4.0, 0.28)
	tweenProp(ring, info, { Size = isHeavy and Vector3.new(12, 8, 12) or Vector3.new(7.5, 2.6, 7.5), Transparency = 1 })
	spawnDamageNumber(ctx.origin, ctx.damage, ctx.secondary, ctx.folder)
	trackTemp(ring, 0.55)
end
function VFXMeshLayers.renderPhase(ctx: LayerContext): ()
	local keys = MESH_MAP[ctx.element] or MESH_MAP.Fire
	local info = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	if ctx.phase == "Windup" or ctx.phase == "Release" then
		renderEarly(ctx, keys, info)
	elseif ctx.phase == "Travel" or ctx.phase == "Impact" then
		renderLate(ctx, keys, info)
	end
end
function VFXMeshLayers.destroy(): ()
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(activeTweens)
	for _, inst in tempInstances do
		if inst.Parent then
			inst:Destroy()
		end
	end
	table.clear(tempInstances)
end
script.Destroying:Once(VFXMeshLayers.destroy)
return table.freeze(VFXMeshLayers)
