--!strict
-- Capas VFX 4 fases 100% únicas por elemento (Flipbook 4x4, FlowUV, physics propias, ColorSequence 3 paradas).
local RS, UIS = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local AssetManifest, Efx = require(RS.Shared.AssetManifest), require(RS.Shared.ElementVFXTextures)
local MovesetConfig, UITheme = require(RS.Shared.MovesetConfig), require(RS.Shared.UITheme)
local VFXGroundFracture, VFXPool = require(script.Parent.VFXGroundFracture), require(script.Parent.VFXPool)
local VFXRecipes, Sb, Sig =
	require(script.Parent.VFXRecipes),
	require(script.Parent.VFXSlashAndBeam),
	require(script.Parent.VFXElementSignatures)
local VFXMeshLayers, runTween, EXP_OUT = {}, Sb.runTween, Enum.EasingStyle.Exponential
local isRing, orientPart, C = Sig.isRing, Sig.orientPart, Sig.CURVES
export type LayerContext = { [string]: any }
type ActiveProj = { part: BasePart, meshKey: string, tween: Tween, active: boolean }
local activeProjectiles: { [string]: ActiveProj } = {}
local function emitScaled(n: number): number
	return UIS.TouchEnabled and math.max(3, math.floor(n * 0.6)) or n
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
local function toVec(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end
local function emitSecondary(node: BasePart, ctx: LayerContext, spec: Efx.ElementVFXSpec, n: number): ()
	local p, sp, sm = spec.Physics, node:FindFirstChild("SparksEmitter"), node:FindFirstChild("SmokeEmitter")
	if sp and sp:IsA("ParticleEmitter") then
		setFlipbook(sp, spec.Sparks4x4)
		sp.Acceleration, sp.Speed = toVec(p.sparkAccel), NumberRange.new(p.sparkSpeed[1], p.sparkSpeed[2])
		sp.RotSpeed, sp.Color, sp.Size = NumberRange.new(p.sparkRot[1], p.sparkRot[2]), elementColors(ctx), C.Sparks
		sp.Transparency, sp.Squash = C.AlphaIn, C.SquashSpk
		sp:Emit(emitScaled(math.max(6, math.floor(n * 0.65))))
	end
	if sm and sm:IsA("ParticleEmitter") then
		setFlipbook(sm, spec.Vapor4x4)
		sm.Lifetime, sm.Acceleration = NumberRange.new(p.vaporLife[1], p.vaporLife[2]), toVec(p.vaporAccel)
		sm.Color, sm.Size, sm.Transparency = Sig.smokeColor(ctx.element, ctx.primary), C.Smoke, C.AlphaSmk
		sm.Rotation, sm.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-90, 90)
		sm:Emit(emitScaled(math.max(3, math.floor(n * 0.35))))
	end
end
local function emitBurstLayers(node: BasePart, ctx: LayerContext, count: number): ()
	local core, main = node:FindFirstChild("CoreEmitter"), node:FindFirstChild("MainEmitter")
	local spec, seq = Efx.get(ctx.element), elementColors(ctx)
	local p = spec.Physics
	if core and core:IsA("ParticleEmitter") then
		setFlipbook(core, spec.Burst4x4)
		core.Color, core.Size, core.Transparency = ColorSequence.new(UITheme.SheenLight), C.Core, C.AlphaIn
		core:Emit(emitScaled(math.max(2, math.floor(count * 0.25))))
	end
	if main and main:IsA("ParticleEmitter") then
		setFlipbook(main, spec.Burst4x4)
		main.Lifetime, main.Drag = NumberRange.new(p.mainLife[1], p.mainLife[2]), p.mainDrag
		main.Speed, main.Acceleration = NumberRange.new(p.mainSpeed[1], p.mainSpeed[2]), toVec(p.mainAccel)
		main.SpreadAngle, main.Orientation = Vector2.new(180, 180), Enum.ParticleOrientation.VelocityParallel
		main.Rotation, main.RotSpeed = NumberRange.new(0, 360), NumberRange.new(p.sparkRot[1], p.sparkRot[2])
		main.Color, main.Size, main.Transparency, main.Squash = seq, C.Burst, C.AlphaIn, C.SquashImp
		main:Emit(emitScaled(count))
	end
	emitSecondary(node, ctx, spec, count)
end
local function emitBurst(ctx: LayerContext, count: number, peakLight: number): ()
	local node = VFXPool.acquireBurstNode()
	node.CFrame = CFrame.new(ctx.origin)
	local charge, light = node:FindFirstChild("ChargeEmitter"), node:FindFirstChild("FlashLight")
	if ctx.phase == "Windup" and charge and charge:IsA("ParticleEmitter") then
		setFlipbook(charge, Efx.get(ctx.element).Sparks4x4)
		charge.Color, charge.Size, charge.Transparency = elementColors(ctx), C.Charge, C.AlphaIn
		charge:Emit(emitScaled(count))
	else
		emitBurstLayers(node, ctx, count)
	end
	if light and light:IsA("PointLight") then
		light.Color, light.Brightness, light.Enabled = ctx.primary, peakLight, true
		runTween(light, TweenInfo.new(0.28, EXP_OUT, Enum.EasingDirection.Out), { Brightness = 0 })
	end
	task.delay(1.25, VFXPool.releaseBurstNode, node)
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
	trail.Color, trail.Transparency = ColorSequence.new(UITheme.SheenLight, color), C.AlphaIn
	task.delay(math.clamp(duration, 0.12, 1.2) + 0.25, VFXPool.resetTrail, root)
end
local function renderEarly(ctx: LayerContext, keys: { string }): ()
	local m1Step = tonumber(string.match(ctx.spellId or "", "^M1_%w+_(%d+)$"))
	if m1Step and ctx.phase == "Release" then
		Sb.renderM1Slash(ctx.origin, ctx.direction, m1Step, { color = ctx.primary, element = ctx.element })
		emitBurst(ctx, m1Step >= 4 and 22 or 14, m1Step >= 4 and 2.6 or 1.8)
		return
	end
	local isW, k = ctx.phase == "Windup", (ctx.phase == "Windup") and keys[2] or keys[1]
	local mesh = VFXPool.acquireMesh(k)
	VFXPool.applyScrollTexture(mesh, Efx.get(ctx.element).FlowUV)
	mesh.Color, mesh.Size, mesh.Transparency =
		isW and ctx.secondary or ctx.primary,
		isRing(k) and Vector3.new(0.26, 2.8, 2.8) or Vector3.new(2.2, 1.2, 3.8),
		isW and 0.16 or 0.08
	orientPart(mesh, k, ctx.origin, ctx.direction)
	emitBurst(ctx, isW and 12 or 16, isW and 1.8 or 2.4)
	local goal = { Size = isRing(k) and Vector3.new(0.18, 6.2, 6.2) or Vector3.new(5.2, 2.2, 6.4), Transparency = 1 }
	runTween(mesh, TweenInfo.new(0.30, EXP_OUT, Enum.EasingDirection.Out), goal).Completed:Once(function()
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
	local range = (typeof(ctx.maxRange) == "number" and ctx.maxRange > 4) and ctx.maxRange or 120
	if MovesetConfig.get(ctx.spellId or "").Pattern == "BeamRay" then
		Sb.spawnBeamRay(ctx.origin, ctx.direction, range, { color = ctx.primary, element = ctx.element })
		emitBurst(ctx, 14, 2.4)
		return
	end
	local speed = (typeof(ctx.speed) == "number" and ctx.speed > 10) and ctx.speed or 110
	local proj, spec = VFXPool.acquireMesh(k), Efx.get(ctx.element)
	VFXPool.applyScrollTexture(proj, spec.FlowUV)
	proj.Color, proj.Size, proj.Transparency = ctx.primary, Vector3.new(2.8, 2.8, 5.0), 0.08
	orientPart(proj, k, ctx.origin, ctx.direction)
	Sb.setTravelFlipbook(proj, spec.Burst4x4, elementColors(ctx))
	local trail = VFXPool.ensureTrail(proj, 1.15)
	trail.Color, trail.Transparency = elementColors(ctx), C.AlphaIn
	emitBurst(ctx, 10, 2.0)
	local endPos = ctx.origin + ctx.direction * range
	local cf = CFrame.lookAt(endPos, endPos + ctx.direction) * CFrame.Angles(0, 0, math.rad(180))
	local tw =
		runTween(proj, TweenInfo.new(math.clamp(range / speed, 0.12, 1.5), Enum.EasingStyle.Linear), { CFrame = cf })
	trackProjectile(ctx.castId, { part = proj, meshKey = k, tween = tw, active = true })
end
local function emitImpactText(ctx: LayerContext): ()
	VFXRecipes.spawnSemanticDamage(ctx.origin, ctx.damage, ctx.damageType or "Normal")
	if typeof(ctx.reaction) == "string" and #ctx.reaction > 0 then
		VFXRecipes.spawnReactionPopup(ctx.origin + Vector3.new(0, 2.2, 0), ctx.reaction, ctx.primary)
	end
end
local function renderImpact(ctx: LayerContext, keys: { string }): ()
	VFXMeshLayers.cancelProjectile(ctx.castId)
	local heavy = ctx.delivery == "AoE" or ctx.delivery == "Ultimate" or ctx.delivery == "GuardBreak"
	local k, ring = heavy and keys[3] or keys[2], VFXPool.acquireMesh(heavy and keys[3] or keys[2])
	VFXPool.applyScrollTexture(ring, Efx.get(ctx.element).FlowUV)
	ring.Color, ring.Transparency = ctx.primary, 0.06
	ring.Size = isRing(k) and Vector3.new(0.45, 3.6, 3.6) or Vector3.new(3.2, 2.6, 3.2)
	orientPart(ring, k, ctx.origin, ctx.direction)
	emitBurst(ctx, heavy and 28 or 20, heavy and 3.0 or 2.4)
	if heavy or ctx.damage >= 18 then
		Sig.play(ctx.element, ctx.origin, ctx.direction, ctx.primary)
		Sb.spawnDome(ctx.origin, ctx.primary, heavy and 13 or 8.5, { duration = 0.42, element = ctx.element })
		VFXGroundFracture.spawn(ctx.origin, heavy and 10 or 6)
	end
	if ctx.delivery == "GuardBreak" or ctx.delivery == "Ultimate" then
		Sb.triggerImpactFrame(0.036)
	end
	local s = isRing(k) and Vector3.new(0.32, heavy and 14 or 9.5, heavy and 14 or 9.5)
		or Vector3.new(heavy and 12 or 8.5, heavy and 9.5 or 3.6, heavy and 12 or 8.5)
	local goal = { Size = s, CFrame = ring.CFrame * CFrame.Angles(0, math.rad(95), 0), Transparency = 1 }
	runTween(ring, TweenInfo.new(0.45, EXP_OUT, Enum.EasingDirection.Out), goal).Completed:Once(function()
		VFXPool.releaseMesh(k, ring)
	end)
	emitImpactText(ctx)
end
function VFXMeshLayers.renderPhase(ctx: LayerContext): ()
	local k = Efx.get(ctx.element).Meshes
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
	table.clear(activeProjectiles)
	for _, mod in { Sig, VFXGroundFracture, Sb, VFXPool, VFXRecipes } do
		mod.destroy()
	end
end
script.Destroying:Once(VFXMeshLayers.destroy)
return table.freeze(VFXMeshLayers)
