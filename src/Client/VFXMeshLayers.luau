--!strict
-- Capas VFX volumétricas 7-layer: prefabs MeshPart 1:1 (fallback Ball/Cylinder), Trails y partículas >= 0.72 s.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXRecipes = require(script.Parent.VFXRecipes)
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
	damageType: string?,
	reaction: string?,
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
local function tweenProp(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(target, info, goal)
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local idx = table.find(activeTweens, tween)
		if idx then
			table.remove(activeTweens, idx)
		end
	end)
	tween:Play()
	return tween
end
local function isRingMesh(meshKey: string): boolean
	return string.find(meshKey, "Ring") ~= nil
		or string.find(meshKey, "Crown") ~= nil
		or string.find(meshKey, "Funnel") ~= nil
		or string.find(meshKey, "Vortex") ~= nil
end
local function cloneMeshOrFallback(meshKey: string, size: Vector3, color: Color3, folder: Folder): BasePart
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local prefab = assets and assets:FindFirstChild("VFX") and assets.VFX:FindFirstChild(meshKey)
	local part: BasePart
	if prefab and prefab:IsA("MeshPart") then
		part = prefab:Clone()
	else
		local fallback = Instance.new("Part")
		fallback.Name = "VFXLayer_" .. meshKey
		fallback.Shape = isRingMesh(meshKey) and Enum.PartType.Cylinder or Enum.PartType.Ball
		part = fallback
	end
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Material, part.Color, part.Size, part.Parent = Enum.Material.Neon, color, size, folder
	return part
end
local function emitBurst(parent: BasePart, primary: Color3, secondary: Color3, count: number): ()
	local emitter = Instance.new("ParticleEmitter")
	emitter.LightEmission, emitter.Rate, emitter.Drag = 0.9, 0, 3.5
	emitter.Lifetime, emitter.Speed = NumberRange.new(0.28, 0.58), NumberRange.new(8, 22)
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
	local tween =
		tweenProp(light, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 })
	tween.Completed:Once(function()
		if light.Parent then
			light.Enabled = false
		end
	end)
end
local function addTrailBetween(part: BasePart, color: Color3, offset: number): ()
	local attA, attB = Instance.new("Attachment"), Instance.new("Attachment")
	attA.Position, attB.Position = Vector3.new(0, offset, 0), Vector3.new(0, -offset, 0)
	attA.Parent, attB.Parent = part, part
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1, trail.Lifetime = attA, attB, 0.24
	trail.LightEmission, trail.FaceCamera = 1, true
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, color), NumberSequence.new(0.1, 1)
	trail.Parent = part
end
local function hideAfterVisual(part: BasePart, delaySeconds: number): ()
	task.delay(delaySeconds, function()
		if part.Parent then
			part.Transparency = 1
		end
	end)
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
local function orientPart(part: BasePart, meshKey: string, origin: Vector3, direction: Vector3): ()
	if isRingMesh(meshKey) and part:IsA("Part") and part.Shape == Enum.PartType.Cylinder then
		part.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
	else
		part.CFrame = CFrame.lookAt(origin, origin + direction)
	end
end
local function renderEarly(ctx: LayerContext, keys: { string }, info: TweenInfo): ()
	local isWindup = ctx.phase == "Windup"
	local meshKey = isWindup and keys[2] or keys[1]
	local startSize = isRingMesh(meshKey) and Vector3.new(0.24, 2.4, 2.4)
		or (isWindup and Vector3.new(2.2, 0.25, 2.2) or Vector3.new(1.8, 0.9, 3.4))
	local mesh = cloneMeshOrFallback(meshKey, startSize, isWindup and ctx.secondary or ctx.primary, ctx.folder)
	orientPart(mesh, meshKey, ctx.origin, ctx.direction)
	mesh.Transparency = isWindup and 0.2 or 0.1
	emitBurst(mesh, ctx.primary, ctx.secondary, isWindup and 10 or 14)
	addFlashLight(mesh, isWindup and ctx.primary or ctx.secondary, isWindup and 2.5 or 3.0, 0.22)
	local goalSize = isRingMesh(meshKey) and Vector3.new(0.16, 5.2, 5.2) or Vector3.new(4.4, 1.8, 5.6)
	tweenProp(mesh, info, { Size = goalSize, Transparency = 1 })
	hideAfterVisual(mesh, 0.28)
	trackTemp(mesh, 0.78)
end
local function renderTravel(ctx: LayerContext, key: string): ()
	local proj = cloneMeshOrFallback(key, Vector3.new(2.0, 2.0, 3.6), ctx.primary, ctx.folder)
	orientPart(proj, key, ctx.origin, ctx.direction)
	addTrailBetween(proj, ctx.secondary, 1.0)
	addFlashLight(proj, ctx.primary, 3.8, 0.52)
	emitBurst(proj, ctx.primary, ctx.secondary, 10)
	local endPos = ctx.origin + ctx.direction * 36
	local goalCFrame = CFrame.lookAt(endPos, endPos + ctx.direction) * CFrame.Angles(0, 0, math.rad(180))
	local info = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tweenProp(proj, info, { CFrame = goalCFrame, Transparency = 0.85 })
	hideAfterVisual(proj, 0.55)
	trackTemp(proj, 0.88)
end
local function renderImpact(ctx: LayerContext, keys: { string }): ()
	local isHeavy = ctx.delivery == "AoE" or ctx.delivery == "Ultimate"
	local meshKey = isHeavy and keys[3] or keys[2]
	local startSize = isRingMesh(meshKey) and Vector3.new(0.45, 3.2, 3.2) or Vector3.new(2.6, 2.0, 2.6)
	local ring = cloneMeshOrFallback(meshKey, startSize, ctx.primary, ctx.folder)
	orientPart(ring, meshKey, ctx.origin, ctx.direction)
	ring.Transparency = 0.08
	emitBurst(ring, ctx.primary, ctx.secondary, isHeavy and 28 or 24)
	addFlashLight(ring, ctx.secondary, isHeavy and 6.0 or 4.2, 0.48)
	local goalSize = isRingMesh(meshKey) and (isHeavy and Vector3.new(0.35, 13, 13) or Vector3.new(0.28, 8.5, 8.5))
		or (isHeavy and Vector3.new(11, 8.5, 11) or Vector3.new(7.5, 3.2, 7.5))
	local impactInfo = TweenInfo.new(0.58, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local spinGoal = ring.CFrame * CFrame.Angles(0, math.rad(95), 0)
	tweenProp(ring, impactInfo, { Size = goalSize, CFrame = spinGoal, Transparency = 0.88 })
	hideAfterVisual(ring, 0.58)
	VFXRecipes.spawnSemanticDamage(ctx.origin, ctx.damage, ctx.damageType or "Normal")
	if typeof(ctx.reaction) == "string" and #ctx.reaction > 0 then
		VFXRecipes.spawnReactionPopup(ctx.origin + Vector3.new(0, 2.2, 0), ctx.reaction, ctx.primary)
	end
	trackTemp(ring, 0.9)
end
function VFXMeshLayers.renderPhase(ctx: LayerContext): ()
	local keys = MESH_MAP[ctx.element] or MESH_MAP.Fire
	local info = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	if ctx.phase == "Windup" or ctx.phase == "Release" then
		renderEarly(ctx, keys, info)
	elseif ctx.phase == "Travel" then
		renderTravel(ctx, keys[1])
	elseif ctx.phase == "Impact" then
		renderImpact(ctx, keys)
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
	VFXRecipes.destroy()
end
script.Destroying:Once(VFXMeshLayers.destroy)
return table.freeze(VFXMeshLayers)
