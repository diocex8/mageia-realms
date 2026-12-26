--!strict
-- Helpers VFX de cortes anime M1, BeamRay (Lightning_1) e Impact Frame monocromático (GuardBreak/Ultimate).
local Lighting, ReplicatedStorage = game:GetService("Lighting"), game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXPool = require(script.Parent.VFXPool)

local VFXSlashAndBeam = {}

local EXP_OUT = Enum.EasingStyle.Exponential
local SLASH_TILTS = { -28, 30, -12, 0 }
local impactFrameToken = 0
local savedSat: number?, savedCon: number?, savedBri: number? = nil, nil, nil
local activeTweens: { Tween } = {}

export type SlashSpec = { origin: Vector3, dir: Vector3, color: Color3, rollDeg: number, scaleMult: number }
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
	VFXPool.applyScrollTexture(mesh, AssetManifest.VFX.AnimeSlash_UV)
	mesh.Color, mesh.Transparency = spec.color, 0.06
	local baseSize = Vector3.new(5.6, 1.35, 4.6) * spec.scaleMult
	mesh.Size = baseSize * 0.65
	local look = CFrame.lookAt(spec.origin, spec.origin + spec.dir)
	mesh.CFrame = look * CFrame.Angles(0, math.rad(-26), math.rad(spec.rollDeg))
	local endCf = look * CFrame.Angles(0, math.rad(42), math.rad(spec.rollDeg))
	local info = TweenInfo.new(0.24, EXP_OUT, Enum.EasingDirection.Out)
	runTw(mesh, info, { Size = baseSize * 1.35, CFrame = endCf, Transparency = 1 }).Completed:Once(function()
		VFXPool.releaseMesh("AnimeSlashCrescent", mesh)
	end)
end

function VFXSlashAndBeam.renderM1Slash(origin: Vector3, dir: Vector3, step: number, color: Color3): ()
	if step >= 4 then
		spawnOneSlash({ origin = origin, dir = dir, color = color, rollDeg = -24, scaleMult = 1.35 })
		spawnOneSlash({ origin = origin, dir = dir, color = UITheme.SheenLight, rollDeg = 24, scaleMult = 1.20 })
		VFXSlashAndBeam.spawnDome(origin, color, 8.5, 0.36)
		return
	end
	spawnOneSlash({
		origin = origin,
		dir = dir,
		color = color,
		rollDeg = SLASH_TILTS[step] or -20,
		scaleMult = 0.95 + step * 0.08,
	})
end

function VFXSlashAndBeam.spawnDome(origin: Vector3, color: Color3, diameter: number, duration: number): ()
	local dome = VFXPool.acquireMesh("ShockwaveDome")
	VFXPool.applyScrollTexture(dome, AssetManifest.VFX.EnergyFlow_UV)
	dome.Color, dome.Transparency = color, 0.14
	dome.Size = Vector3.new(2.2, 1.6, 2.2)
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
	beam.Color = spec[6]
	beam.Transparency = NumberSequence.new(0.04)
	beam.Parent = part
	return beam
end

local function attachDualBeam(part: Part, endOffset: Vector3, color: Color3): { Beam }
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position, a0.Parent, a1.Parent = Vector3.zero, endOffset, part, part
	local coreColor = ColorSequence.new(UITheme.SheenLight)
	local sheathColor = ColorSequence.new(UITheme.SheenLight, color)
	local inner = makeBeamLayer(part, a0, a1, { AssetManifest.VFX.BeamCore_UV, 10, 1.1, 0.6, 0.2, coreColor })
	local outer = makeBeamLayer(part, a0, a1, { AssetManifest.VFX.EnergyFlow_UV, 6, 3.2, 1.8, -0.3, sheathColor })
	return { inner, outer }
end

local function playBeamAnchor(origin: Vector3, lookAtPos: Vector3, endOffset: Vector3, color: Color3): ()
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.Transparency = "VfxBeamAnchor", true, 1
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Size, part.CFrame, part.Parent = Vector3.one * 0.2, CFrame.lookAt(origin, lookAtPos), VFXPool.ensureFolder()
	local beams = attachDualBeam(part, endOffset, color)
	local info = TweenInfo.new(0.24, EXP_OUT, Enum.EasingDirection.Out)
	runTw(beams[1], info, { Width0 = 0, Width1 = 0 })
	runTw(beams[2], info, { Width0 = 0, Width1 = 0 }).Completed:Once(function()
		part:Destroy()
	end)
end

function VFXSlashAndBeam.spawnBeamRay(origin: Vector3, dir: Vector3, maxRange: number, color: Color3): ()
	playBeamAnchor(origin, origin + dir, Vector3.new(0, 0, -maxRange), color)
end

function VFXSlashAndBeam.spawnVerticalBolt(origin: Vector3, color: Color3, height: number): ()
	local safeH = math.clamp(height, 15, 80)
	local top = origin + Vector3.new(0, safeH, 0)
	playBeamAnchor(top, origin, Vector3.new(0, 0, -safeH), color)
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
			cc.Saturation = savedSat or 0.12
			cc.Contrast = savedCon or 0.08
			cc.Brightness = savedBri or 0.02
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
