--!strict
-- Capas VFX pooled (Error #38): Flipbook 4x4 + contraste Smoke, sin Neon plano, castId sync y suelo fracturado.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXGroundFracture = require(script.Parent.VFXGroundFracture)
local VFXPool = require(script.Parent.VFXPool)
local VFXRecipes = require(script.Parent.VFXRecipes)
local VFXMeshLayers = {}

export type LayerContext = { [string]: any }
type ActiveProj = { part: BasePart, meshKey: string, tween: Tween, active: boolean }
local MESH_MAP: { [string]: { string } } = {
	Fire = { "FireProjectileCone", "FireImpactRing", "FirePillarCrown" },
	Lightning = { "LightningBoltArc", "LightningStaticRing", "LightningImpactStar" },
	Water = { "WaterWaveCrescent", "WaterVortexRing", "WaterGeyserColumn" },
	Wind = { "WindSlashArc", "WindGustRing", "WindTornadoRibbon" },
	Ice = { "IceShardCluster", "IceFrostRing", "IceShardCluster" },
	Mist = { "MistVeilRibbon", "IceFrostRing", "MistVeilRibbon" },
	Storm = { "StormBoltTrident", "StormThunderRing", "StormCycloneFunnel" },
}
local FLIPBOOK_MAP: { [string]: string } = {
	Fire = "FlameBurst_4x4",
	Lightning = "LightningArc_4x4",
	Water = "WaterSplash_4x4",
	Wind = "WindSlash_4x4",
	Ice = "IceShatter_4x4",
	Mist = "MistCloud_4x4",
	Storm = "LightningArc_4x4",
}
local FALLBACK_FLIPBOOK = "rbxasset://textures/particles/sparkles_main.dds"
local activeTweens: { Tween }, activeProjectiles: { [string]: ActiveProj } = {}, {}

local function runTween(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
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
		or string.find(meshKey, "Vortex") ~= nil
end
local function orientPart(part: BasePart, meshKey: string, origin: Vector3, direction: Vector3): ()
	if isRingMesh(meshKey) and part:IsA("Part") and part.Shape == Enum.PartType.Cylinder then
		part.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
	else
		part.CFrame = CFrame.lookAt(origin, origin + direction)
	end
end
local function applyFlipbookTexture(emitter: ParticleEmitter, uri: any): ()
	local valid = typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0"
	emitter.Texture = valid and uri or FALLBACK_FLIPBOOK
	pcall(function()
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end)
end
local function configureMainEmitter(emitter: ParticleEmitter, ctx: LayerContext, count: number): ()
	local key = FLIPBOOK_MAP[ctx.element] or "ArcaneImpact_4x4"
	applyFlipbookTexture(emitter, (AssetManifest.VFX :: any)[key] or AssetManifest.VFX.ImpactRing)
	emitter.Lifetime, emitter.Speed = NumberRange.new(0.28, 0.56), NumberRange.new(8, 22)
	emitter.SpreadAngle, emitter.Orientation = Vector2.new(180, 180), Enum.ParticleOrientation.VelocityParallel
	emitter.Color = ColorSequence.new(ctx.primary, ctx.secondary)
	emitter.Size = NumberSequence.new(0.85, 0)
	emitter:Emit(UserInputService.TouchEnabled and math.max(4, math.floor(count * 0.6)) or count)
end
local function emitLayeredBurst(ctx: LayerContext, count: number): ()
	local node = VFXPool.acquireBurstNode()
	node.CFrame = CFrame.new(ctx.origin)
	local emitter, smoke, light =
		node:FindFirstChild("MainEmitter"), node:FindFirstChild("SmokeEmitter"), node:FindFirstChild("FlashLight")
	if emitter and emitter:IsA("ParticleEmitter") then
		configureMainEmitter(emitter, ctx, count)
	end
	if smoke and smoke:IsA("ParticleEmitter") then
		applyFlipbookTexture(smoke, AssetManifest.VFX.SmokePuff_4x4)
		smoke.Color = ColorSequence.new(UITheme.SurfacePanel, UITheme.BackgroundDeep)
		smoke.Size, smoke.Transparency = NumberSequence.new(1.1, 2.5), NumberSequence.new(0.45, 1)
		smoke:Emit(math.max(3, math.floor(count * 0.35)))
	end
	if light and light:IsA("PointLight") then
		light.Color, light.Brightness, light.Enabled = ctx.primary, 2.0, true
		runTween(light, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 })
	end
	task.delay(0.75, function()
		VFXPool.releaseBurstNode(node)
	end)
end
function VFXMeshLayers.cancelProjectile(castId: string?): ()
	if typeof(castId) ~= "string" then
		return
	end
	local entry = activeProjectiles[castId]
	if not entry or not entry.active then
		return
	end
	entry.active = false
	activeProjectiles[castId] = nil
	entry.tween:Cancel()
	VFXPool.releaseMesh(entry.meshKey, entry.part)
end
function VFXMeshLayers.attachMobilityTrail(root: BasePart, color: Color3, duration: number): ()
	local trail = VFXPool.ensureTrail(root, 1.2)
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, color), NumberSequence.new(0.15, 1)
	task.delay(math.clamp(duration, 0.12, 1.2) + 0.25, function()
		VFXPool.resetTrail(root)
	end)
end
local function renderEarly(ctx: LayerContext, keys: { string }): ()
	local isWindup = ctx.phase == "Windup"
	local meshKey = isWindup and keys[2] or keys[1]
	local mesh = VFXPool.acquireMesh(meshKey)
	mesh.Material, mesh.Color = Enum.Material.ForceField, isWindup and ctx.secondary or ctx.primary
	mesh.Size = isRingMesh(meshKey) and Vector3.new(0.24, 2.4, 2.4) or Vector3.new(1.8, 0.9, 3.4)
	mesh.Transparency = isWindup and 0.22 or 0.12
	orientPart(mesh, meshKey, ctx.origin, ctx.direction)
	emitLayeredBurst(ctx, isWindup and 10 or 14)
	local goalSize = isRingMesh(meshKey) and Vector3.new(0.16, 5.2, 5.2) or Vector3.new(4.4, 1.8, 5.6)
	local info = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	runTween(mesh, info, { Size = goalSize, Transparency = 1 }).Completed:Once(function()
		VFXPool.releaseMesh(meshKey, mesh)
	end)
end
local function finishProjectile(castId: string?, entry: ActiveProj): ()
	if not entry.active then
		return
	end
	entry.active = false
	if typeof(castId) == "string" and activeProjectiles[castId] == entry then
		activeProjectiles[castId] = nil
	end
	VFXPool.releaseMesh(entry.meshKey, entry.part)
end
local function renderTravel(ctx: LayerContext, meshKey: string): ()
	local speed = (typeof(ctx.speed) == "number" and ctx.speed > 10) and ctx.speed or 110
	local maxRange = (typeof(ctx.maxRange) == "number" and ctx.maxRange > 4) and ctx.maxRange or 120
	local proj = VFXPool.acquireMesh(meshKey)
	proj.Material, proj.Color, proj.Size, proj.Transparency =
		Enum.Material.ForceField, ctx.primary, Vector3.new(2.0, 2.0, 3.6), 0.12
	orientPart(proj, meshKey, ctx.origin, ctx.direction)
	local trail = VFXPool.ensureTrail(proj, 0.9)
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, ctx.secondary), NumberSequence.new(0.12, 1)
	emitLayeredBurst(ctx, 8)
	local endPos = ctx.origin + ctx.direction * maxRange
	local goalCf = CFrame.lookAt(endPos, endPos + ctx.direction) * CFrame.Angles(0, 0, math.rad(180))
	local info = TweenInfo.new(math.clamp(maxRange / speed, 0.12, 1.5), Enum.EasingStyle.Linear)
	local tween = runTween(proj, info, { CFrame = goalCf })
	local entry: ActiveProj = { part = proj, meshKey = meshKey, tween = tween, active = true }
	if typeof(ctx.castId) == "string" and #ctx.castId > 0 then
		VFXMeshLayers.cancelProjectile(ctx.castId)
		activeProjectiles[ctx.castId] = entry
	end
	tween.Completed:Once(function()
		finishProjectile(ctx.castId, entry)
	end)
end
local function renderImpact(ctx: LayerContext, keys: { string }): ()
	VFXMeshLayers.cancelProjectile(ctx.castId)
	local isHeavy = ctx.delivery == "AoE" or ctx.delivery == "Ultimate"
	local meshKey = isHeavy and keys[3] or keys[2]
	local ring = VFXPool.acquireMesh(meshKey)
	ring.Material, ring.Color, ring.Transparency = Enum.Material.ForceField, ctx.primary, 0.1
	ring.Size = isRingMesh(meshKey) and Vector3.new(0.45, 3.2, 3.2) or Vector3.new(2.6, 2.0, 2.6)
	orientPart(ring, meshKey, ctx.origin, ctx.direction)
	emitLayeredBurst(ctx, isHeavy and 28 or 22)
	if isHeavy or ctx.damage >= 25 then
		VFXGroundFracture.spawn(ctx.origin, isHeavy and 10 or 6)
	end
	local goalSize = isRingMesh(meshKey) and (isHeavy and Vector3.new(0.35, 13, 13) or Vector3.new(0.28, 8.5, 8.5))
		or (isHeavy and Vector3.new(11, 8.5, 11) or Vector3.new(7.5, 3.2, 7.5))
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	runTween(
		ring,
		info,
		{ Size = goalSize, CFrame = ring.CFrame * CFrame.Angles(0, math.rad(95), 0), Transparency = 1 }
	).Completed:Once(function()
		VFXPool.releaseMesh(meshKey, ring)
	end)
	VFXRecipes.spawnSemanticDamage(ctx.origin, ctx.damage, ctx.damageType or "Normal")
	if typeof(ctx.reaction) == "string" and #ctx.reaction > 0 then
		VFXRecipes.spawnReactionPopup(ctx.origin + Vector3.new(0, 2.2, 0), ctx.reaction, ctx.primary)
	end
end
function VFXMeshLayers.renderPhase(ctx: LayerContext): ()
	local keys = MESH_MAP[ctx.element] or MESH_MAP.Fire
	if ctx.phase == "Interrupted" then
		VFXMeshLayers.cancelProjectile(ctx.castId)
	elseif ctx.phase == "Windup" or ctx.phase == "Release" then
		renderEarly(ctx, keys)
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
	table.clear(activeProjectiles)
	VFXGroundFracture.destroy()
	VFXPool.destroy()
	VFXRecipes.destroy()
end
script.Destroying:Once(VFXMeshLayers.destroy)
return table.freeze(VFXMeshLayers)
