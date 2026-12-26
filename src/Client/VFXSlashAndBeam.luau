--!strict
-- Helpers VFX por elemento: cortes anime M1 (SlashUV único), Dual-Core Beam (FlowUV + beamSpeed) e Impact Frame.
local Lighting, ReplicatedStorage = game:GetService("Lighting"), game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local ElementVFXTextures = require(ReplicatedStorage.Shared.ElementVFXTextures)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXPool = require(script.Parent.VFXPool)

local VFXSlashAndBeam = {}
local EXP_OUT = Enum.EasingStyle.Exponential
local SLASH_TILTS = { -28, 30, -12, 0 }
local impactFrameToken = 0
local savedSat: number?, savedCon: number?, savedBri: number? = nil, nil, nil
local activeTweens: { Tween } = {}

export type SlashSpec = {
	origin: Vector3,
	dir: Vector3,
	color: Color3,
	rollDeg: number,
	scaleMult: number,
	slashUri: string,
	life: number?,
}
export type SlashStyle = { color: Color3, element: string? }
export type BeamStyle = { color: Color3, element: string? }
export type DomeOpts = { duration: number?, element: string? }

local function runTw(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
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
VFXSlashAndBeam.runTween = runTw

local function spawnOneSlash(spec: SlashSpec): ()
	local mesh = VFXPool.acquireMesh("AnimeSlashCrescent")
	VFXPool.applyScrollTexture(mesh, spec.slashUri)
	mesh.Color, mesh.Transparency = spec.color, 0.06
	local baseSize = Vector3.new(5.6, 1.35, 4.6) * spec.scaleMult
	mesh.Size = baseSize * 0.65
	local look = CFrame.lookAt(spec.origin, spec.origin + spec.dir)
	mesh.CFrame = look * CFrame.Angles(0, math.rad(-26), math.rad(spec.rollDeg))
	local endCf = look * CFrame.Angles(0, math.rad(42), math.rad(spec.rollDeg))
	local info = TweenInfo.new(spec.life or 0.24, EXP_OUT, Enum.EasingDirection.Out)
	runTw(mesh, info, { Size = baseSize * 1.35, CFrame = endCf, Transparency = 1 }).Completed:Once(function()
		VFXPool.releaseMesh("AnimeSlashCrescent", mesh)
	end)
end

local function makeSpec(origin: Vector3, dir: Vector3, tint: Color3, cfg: { any }): SlashSpec
	return {
		origin = origin,
		dir = dir,
		color = tint,
		rollDeg = cfg[1],
		scaleMult = cfg[2],
		slashUri = cfg[3],
		life = cfg[4],
	}
end

function VFXSlashAndBeam.renderM1Slash(origin: Vector3, dir: Vector3, step: number, style: SlashStyle): ()
	local elem = style.element or "Fire"
	local uri = ElementVFXTextures.get(elem).SlashUV
	local life = elem == "Mist" and 0.36 or (elem == "Lightning" and 0.16 or 0.24)
	local baseRoll = (SLASH_TILTS[step] or -20) + (elem == "Lightning" and 14 or 0)
	if step >= 4 then
		spawnOneSlash(makeSpec(origin, dir, style.color, { -24, 1.35, uri, life }))
		spawnOneSlash(makeSpec(origin, dir, UITheme.SheenLight, { 24, 1.20, uri, life }))
		VFXSlashAndBeam.spawnDome(origin, style.color, 8.5, { duration = 0.36, element = elem })
		return
	end
	spawnOneSlash(makeSpec(origin, dir, style.color, { baseRoll, 0.95 + step * 0.08, uri, life }))
	if elem == "Wind" or elem == "Storm" then
		task.delay(
			0.05,
			spawnOneSlash,
			makeSpec(origin, dir, UITheme.SheenLight, { -baseRoll, 0.85 + step * 0.06, uri, life * 0.9 })
		)
	end
end

function VFXSlashAndBeam.spawnDome(origin: Vector3, color: Color3, diameter: number, opts: DomeOpts?): ()
	local flowUri = ElementVFXTextures.get(opts and opts.element or "Fire").FlowUV
	local duration = (opts and opts.duration) or 0.42
	local dome = VFXPool.acquireMesh("ShockwaveDome")
	VFXPool.applyScrollTexture(dome, flowUri)
	dome.Color, dome.Transparency, dome.Size = color, 0.14, Vector3.new(2.2, 1.6, 2.2)
	dome.CFrame = CFrame.new(origin - Vector3.new(0, 1.8, 0))
	local goal = {
		Size = Vector3.new(diameter, diameter * 0.55, diameter),
		CFrame = dome.CFrame * CFrame.Angles(0, math.rad(65), 0),
		Transparency = 1,
	}
	runTw(dome, TweenInfo.new(duration, EXP_OUT, Enum.EasingDirection.Out), goal).Completed:Once(function()
		VFXPool.releaseMesh("ShockwaveDome", dome)
	end)
end

local function makeBeamLayer(part: Part, a0: Attachment, a1: Attachment, spec: { any }): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Texture = a0, a1, spec[1]
	beam.TextureSpeed, beam.TextureLength, beam.LightEmission = spec[2], 8, 1
	beam.FaceCamera, beam.Width0, beam.Width1, beam.ZOffset = true, spec[3], spec[4], spec[5]
	beam.Color, beam.Transparency, beam.Parent = spec[6], NumberSequence.new(0.04), part
	return beam
end

local function playBeamAnchor(origin: Vector3, lookAtPos: Vector3, endOffset: Vector3, style: BeamStyle): ()
	local eSpec = ElementVFXTextures.get(style.element or "Lightning")
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.Transparency = "VfxBeamAnchor", true, 1
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Size, part.CFrame, part.Parent = Vector3.one * 0.2, CFrame.lookAt(origin, lookAtPos), VFXPool.ensureFolder()
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position, a0.Parent, a1.Parent = Vector3.zero, endOffset, part, part
	local core = ColorSequence.new(UITheme.SheenLight)
	local sheath = ColorSequence.new(UITheme.SheenLight, style.color)
	local inner = makeBeamLayer(part, a0, a1, { AssetManifest.VFX.BeamCore_UV, 10, 1.1, 0.6, 0.2, core })
	local outer = makeBeamLayer(part, a0, a1, { eSpec.FlowUV, eSpec.Physics.beamSpeed, 3.2, 1.8, -0.3, sheath })
	local info = TweenInfo.new(0.24, EXP_OUT, Enum.EasingDirection.Out)
	runTw(inner, info, { Width0 = 0, Width1 = 0 })
	runTw(outer, info, { Width0 = 0, Width1 = 0 }).Completed:Once(function()
		part:Destroy()
	end)
end

function VFXSlashAndBeam.spawnBeamRay(origin: Vector3, dir: Vector3, maxRange: number, style: BeamStyle): ()
	playBeamAnchor(origin, origin + dir, Vector3.new(0, 0, -maxRange), style)
end

function VFXSlashAndBeam.spawnVerticalBolt(origin: Vector3, color: Color3, height: number, element: string?): ()
	local safeH = math.clamp(height, 15, 80)
	playBeamAnchor(origin + Vector3.new(0, safeH, 0), origin, Vector3.new(0, 0, -safeH), {
		color = color,
		element = element or "Lightning",
	})
end

function VFXSlashAndBeam.setTravelFlipbook(part: BasePart, uri: any, colorSeq: ColorSequence): ()
	local em = part:FindFirstChild("TravelEmitter")
	if not (em and em:IsA("ParticleEmitter")) then
		return
	end
	em.Texture = (typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0") and uri
		or AssetManifest.VFX.ArcaneImpact_4x4
	pcall(function()
		em.FlipbookLayout, em.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	end)
	em.Color, em.Rate = colorSeq, 28
end

function VFXSlashAndBeam.triggerImpactFrame(duration: number?): ()
	local cc = Lighting:FindFirstChild("ColorCorrection")
	if not (cc and cc:IsA("ColorCorrectionEffect")) then
		return
	end
	if impactFrameToken == 0 or savedSat == nil then
		savedSat, savedCon, savedBri = cc.Saturation, cc.Contrast, cc.Brightness
	end
	impactFrameToken += 1
	local myToken = impactFrameToken
	cc.Saturation, cc.Contrast, cc.Brightness = -0.95, 0.55, 0.14
	task.delay(math.clamp(duration or 0.036, 0.025, 0.055), function()
		if impactFrameToken == myToken and cc.Parent then
			cc.Saturation, cc.Contrast, cc.Brightness = savedSat or 0.12, savedCon or 0.08, savedBri or 0.02
			savedSat, savedCon, savedBri = nil, nil, nil
		end
	end)
end

function VFXSlashAndBeam.destroy(): ()
	for _, tw in activeTweens do
		tw:Cancel()
	end
	table.clear(activeTweens)
	local cc = Lighting:FindFirstChild("ColorCorrection")
	if cc and cc:IsA("ColorCorrectionEffect") and savedSat ~= nil then
		cc.Saturation, cc.Contrast, cc.Brightness = savedSat, savedCon or 0.08, savedBri or 0.02
		savedSat, savedCon, savedBri = nil, nil, nil
	end
end

script.Destroying:Once(VFXSlashAndBeam.destroy)
return table.freeze(VFXSlashAndBeam)
