--!strict
-- Capas VFX 4 fases no-lineales (Anticipación/Impacto/Disipación/Residuo): Flipbook 4x4, Squash, ColorSequence 3 paradas.
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local AssetManifest, UITheme =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.UITheme)
local VFXGroundFracture, VFXPool = require(script.Parent.VFXGroundFracture), require(script.Parent.VFXPool)
local VFXRecipes, VFXMeshLayers = require(script.Parent.VFXRecipes), {}
export type LayerContext = { [string]: any }
type ActiveProj = { part: BasePart, meshKey: string, tween: Tween, active: boolean }
local ELEMENT_FX: { [string]: { string } } = {
	Fire = { "FireProjectileCone", "FireImpactRing", "FirePillarCrown", "FlameBurst_4x4" },
	Lightning = { "LightningBoltArc", "LightningStaticRing", "LightningImpactStar", "LightningArc_4x4" },
	Water = { "WaterWaveCrescent", "WaterVortexRing", "WaterGeyserColumn", "WaterSplash_4x4" },
	Wind = { "WindSlashArc", "WindGustRing", "WindTornadoRibbon", "WindSlash_4x4" },
	Ice = { "IceShardCluster", "IceFrostRing", "IceShardCluster", "IceShatter_4x4" },
	Mist = { "MistVeilRibbon", "IceFrostRing", "MistVeilRibbon", "MistCloud_4x4" },
	Storm = { "StormBoltTrident", "StormThunderRing", "StormCycloneFunnel", "LightningArc_4x4" },
}
local N, EXP_OUT = NumberSequenceKeypoint.new, Enum.EasingStyle.Exponential
local SIZE_BURST = NumberSequence.new({ N(0, 0.4), N(0.14, 3.8), N(0.65, 2.6), N(1, 0) })
local ALPHA_FAST_IN = NumberSequence.new({ N(0, 0.85), N(0.08, 0), N(0.55, 0.28), N(1, 1) })
local SQUASH_IMPACT = NumberSequence.new({ N(0, 0.85), N(0.22, -0.35), N(1, 0) })
local SIZE_SPARKS = NumberSequence.new({ N(0, 0.45), N(0.15, 0.65), N(1, 0) })
local SQUASH_SPARKS = NumberSequence.new({ N(0, 1.2), N(0.35, 0.45), N(1, -0.15) })
local SIZE_SMOKE = NumberSequence.new({ N(0, 0.7), N(0.35, 2.3), N(1, 3.4) })
local ALPHA_SMOKE = NumberSequence.new({ N(0, 0.9), N(0.15, 0.42), N(0.65, 0.68), N(1, 1) })
local SIZE_CHARGE = NumberSequence.new({ N(0, 0.15), N(0.35, 0.85), N(1, 0) })
local activeTweens: { Tween }, activeProjectiles: { [string]: ActiveProj } = {}, {}

local function runTween(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tw = TweenService:Create(target, info, goal)
	activeTweens[#activeTweens + 1] = tw
	tw.Completed:Once(function()
		local i = table.find(activeTweens, tw)
		if i then
			table.remove(activeTweens, i)
		end
	end)
	tw:Play()
	return tw
end
local function emitScaled(n: number): number
	return UserInputService.TouchEnabled and math.max(3, math.floor(n * 0.6)) or n
end
local function isRing(k: string): boolean
	return string.find(k, "Ring") ~= nil or string.find(k, "Crown") ~= nil or string.find(k, "Vortex") ~= nil
end
local function orientPart(p: BasePart, k: string, origin: Vector3, dir: Vector3): ()
	local isCyl = isRing(k) and p:IsA("Part") and p.Shape == Enum.PartType.Cylinder
	p.CFrame = isCyl and (CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))) or CFrame.lookAt(origin, origin + dir)
end
local function elementColors(ctx: LayerContext): ColorSequence
	local K, pal = ColorSequenceKeypoint.new, UITheme.getElementPalette(ctx.element)
	return ColorSequence.new({ K(0, UITheme.SheenLight), K(0.30, ctx.primary), K(1, pal.DarkShade) })
end
local function setFlipbook(emitter: ParticleEmitter, uri: any): ()
	emitter.Texture = (typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0") and uri
		or AssetManifest.VFX.ArcaneImpact_4x4
	pcall(function()
		emitter.FlipbookLayout, emitter.FlipbookMode =
			Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	end)
end
local function emitBurstLayers(node: BasePart, ctx: LayerContext, count: number): ()
	local main, sparks, smoke =
		node:FindFirstChild("MainEmitter"), node:FindFirstChild("SparksEmitter"), node:FindFirstChild("SmokeEmitter")
	local seq = elementColors(ctx)
	if main and main:IsA("ParticleEmitter") then
		local fx = ELEMENT_FX[ctx.element] or ELEMENT_FX.Fire
		setFlipbook(main, (AssetManifest.VFX :: any)[fx[4] or "ArcaneImpact_4x4"])
		main.Lifetime, main.Speed = NumberRange.new(0.28, 0.56), NumberRange.new(8, 22)
		main.SpreadAngle, main.Orientation = Vector2.new(180, 180), Enum.ParticleOrientation.VelocityParallel
		main.Rotation, main.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-160, 160)
		main.Color, main.Size, main.Transparency, main.Squash = seq, SIZE_BURST, ALPHA_FAST_IN, SQUASH_IMPACT
		main:Emit(emitScaled(count))
	end
	if sparks and sparks:IsA("ParticleEmitter") then
		setFlipbook(sparks, AssetManifest.VFX.WindSlash_4x4)
		sparks.Color, sparks.Size = seq, SIZE_SPARKS
		sparks.Transparency, sparks.Squash = ALPHA_FAST_IN, SQUASH_SPARKS
		sparks:Emit(emitScaled(math.max(6, math.floor(count * 0.65))))
	end
	if smoke and smoke:IsA("ParticleEmitter") then
		setFlipbook(smoke, AssetManifest.VFX.SmokePuff_4x4)
		smoke.Color, smoke.Size = ColorSequence.new(UITheme.SurfaceElevated, UITheme.BackgroundDeep), SIZE_SMOKE
		smoke.Transparency, smoke.Rotation, smoke.RotSpeed =
			ALPHA_SMOKE, NumberRange.new(0, 360), NumberRange.new(-90, 90)
		smoke:Emit(emitScaled(math.max(3, math.floor(count * 0.35))))
	end
end
local function emitBurst(ctx: LayerContext, count: number, peakLight: number): ()
	local node = VFXPool.acquireBurstNode()
	node.CFrame = CFrame.new(ctx.origin)
	local charge, light = node:FindFirstChild("ChargeEmitter"), node:FindFirstChild("FlashLight")
	if ctx.phase == "Windup" and charge and charge:IsA("ParticleEmitter") then
		setFlipbook(charge, AssetManifest.VFX.ArcaneImpact_4x4)
		charge.Color, charge.Size, charge.Transparency = elementColors(ctx), SIZE_CHARGE, ALPHA_FAST_IN
		charge:Emit(emitScaled(count))
	else
		emitBurstLayers(node, ctx, count)
	end
	if light and light:IsA("PointLight") then
		light.Color, light.Brightness, light.Enabled = ctx.primary, peakLight, true
		runTween(light, TweenInfo.new(0.28, EXP_OUT, Enum.EasingDirection.Out), { Brightness = 0 })
	end
	task.delay(1.15, VFXPool.releaseBurstNode, node)
end
function VFXMeshLayers.cancelProjectile(castId: string?): ()
	local entry = typeof(castId) == "string" and activeProjectiles[castId] or nil
	if not entry or not entry.active then
		return
	end
	entry.active, activeProjectiles[castId :: string] = false, nil
	entry.tween:Cancel()
	VFXPool.releaseMesh(entry.meshKey, entry.part)
end
function VFXMeshLayers.attachMobilityTrail(root: BasePart, color: Color3, duration: number): ()
	local trail = VFXPool.ensureTrail(root, 1.2)
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, color), ALPHA_FAST_IN
	task.delay(math.clamp(duration, 0.12, 1.2) + 0.25, VFXPool.resetTrail, root)
end
local function renderEarly(ctx: LayerContext, keys: { string }): ()
	local isW, k = ctx.phase == "Windup", (ctx.phase == "Windup") and keys[2] or keys[1]
	local mesh = VFXPool.acquireMesh(k)
	mesh.Material, mesh.Color = Enum.Material.ForceField, isW and ctx.secondary or ctx.primary
	mesh.Size, mesh.Transparency =
		isRing(k) and Vector3.new(0.24, 2.4, 2.4) or Vector3.new(1.8, 0.9, 3.4), isW and 0.22 or 0.12
	orientPart(mesh, k, ctx.origin, ctx.direction)
	emitBurst(ctx, isW and 10 or 14, isW and 1.4 or 2.2)
	local goal = { Size = isRing(k) and Vector3.new(0.16, 5.2, 5.2) or Vector3.new(4.4, 1.8, 5.6), Transparency = 1 }
	runTween(mesh, TweenInfo.new(0.28, EXP_OUT, Enum.EasingDirection.Out), goal).Completed:Once(function()
		VFXPool.releaseMesh(k, mesh)
	end)
end
local function trackProjectile(castId: any, entry: ActiveProj): ()
	if typeof(castId) == "string" and #castId > 0 then
		VFXMeshLayers.cancelProjectile(castId)
		activeProjectiles[castId] = entry
	end
	entry.tween.Completed:Once(function()
		if not entry.active then
			return
		end
		entry.active = false
		if typeof(castId) == "string" and activeProjectiles[castId] == entry then
			activeProjectiles[castId] = nil
		end
		VFXPool.releaseMesh(entry.meshKey, entry.part)
	end)
end
local function renderTravel(ctx: LayerContext, k: string): ()
	local speed = (typeof(ctx.speed) == "number" and ctx.speed > 10) and ctx.speed or 110
	local maxRange = (typeof(ctx.maxRange) == "number" and ctx.maxRange > 4) and ctx.maxRange or 120
	local proj = VFXPool.acquireMesh(k)
	proj.Material, proj.Color, proj.Size, proj.Transparency =
		Enum.Material.ForceField, ctx.primary, Vector3.new(2, 2, 3.6), 0.12
	orientPart(proj, k, ctx.origin, ctx.direction)
	local trail = VFXPool.ensureTrail(proj, 0.9)
	trail.Color, trail.Transparency = elementColors(ctx), ALPHA_FAST_IN
	emitBurst(ctx, 8, 1.6)
	local endPos = ctx.origin + ctx.direction * maxRange
	local cf = CFrame.lookAt(endPos, endPos + ctx.direction) * CFrame.Angles(0, 0, math.rad(180))
	local info = TweenInfo.new(math.clamp(maxRange / speed, 0.12, 1.5), Enum.EasingStyle.Linear)
	local tw = runTween(proj, info, { CFrame = cf })
	trackProjectile(ctx.castId, { part = proj, meshKey = k, tween = tw, active = true })
end
local function renderImpact(ctx: LayerContext, keys: { string }): ()
	VFXMeshLayers.cancelProjectile(ctx.castId)
	local heavy = ctx.delivery == "AoE" or ctx.delivery == "Ultimate" or ctx.delivery == "GuardBreak"
	local k = heavy and keys[3] or keys[2]
	local ring = VFXPool.acquireMesh(k)
	ring.Material, ring.Color, ring.Transparency = Enum.Material.ForceField, ctx.primary, 0.1
	ring.Size = isRing(k) and Vector3.new(0.45, 3.2, 3.2) or Vector3.new(2.6, 2.0, 2.6)
	orientPart(ring, k, ctx.origin, ctx.direction)
	emitBurst(ctx, heavy and 28 or 20, heavy and 2.8 or 2.2)
	if heavy or ctx.damage >= 18 then
		VFXGroundFracture.spawn(ctx.origin, heavy and 10 or 6)
	end
	local s = isRing(k) and (heavy and Vector3.new(0.35, 13, 13) or Vector3.new(0.28, 8.5, 8.5))
		or (heavy and Vector3.new(11, 8.5, 11) or Vector3.new(7.5, 3.2, 7.5))
	local goal = { Size = s, CFrame = ring.CFrame * CFrame.Angles(0, math.rad(95), 0), Transparency = 1 }
	runTween(ring, TweenInfo.new(0.45, EXP_OUT, Enum.EasingDirection.Out), goal).Completed:Once(function()
		VFXPool.releaseMesh(k, ring)
	end)
	VFXRecipes.spawnSemanticDamage(ctx.origin, ctx.damage, ctx.damageType or "Normal")
	if typeof(ctx.reaction) == "string" and #ctx.reaction > 0 then
		VFXRecipes.spawnReactionPopup(ctx.origin + Vector3.new(0, 2.2, 0), ctx.reaction, ctx.primary)
	end
end
function VFXMeshLayers.renderPhase(ctx: LayerContext): ()
	local k = ELEMENT_FX[ctx.element] or ELEMENT_FX.Fire
	if ctx.phase == "Interrupted" then
		VFXMeshLayers.cancelProjectile(ctx.castId)
	elseif ctx.phase == "Windup" or ctx.phase == "Release" then
		renderEarly(ctx, k)
	elseif ctx.phase == "Travel" then
		renderTravel(ctx, k[1])
	elseif ctx.phase == "Impact" then
		renderImpact(ctx, k)
	end
end
function VFXMeshLayers.destroy(): ()
	for _, tw in activeTweens do
		tw:Cancel()
	end
	table.clear(activeTweens)
	table.clear(activeProjectiles)
	VFXGroundFracture.destroy()
	VFXPool.destroy()
	VFXRecipes.destroy()
end
script.Destroying:Once(VFXMeshLayers.destroy)
return table.freeze(VFXMeshLayers)
