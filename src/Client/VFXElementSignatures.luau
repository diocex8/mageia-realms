--!strict
-- Coreografías VFX distintivas estilo Opus/anime para los 7 elementos (100% únicas en mallas/UVs/slashes).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ElementVFXTextures = require(ReplicatedStorage.Shared.ElementVFXTextures)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXPool = require(script.Parent.VFXPool)
local VFXSlashAndBeam = require(script.Parent.VFXSlashAndBeam)

local VFXElementSignatures = {}
local EXP_OUT, S, N = Enum.EasingStyle.Exponential, NumberSequence.new, NumberSequenceKeypoint.new
VFXElementSignatures.CURVES = table.freeze({
	Core = S({ N(0, 0.3), N(0.18, 4.6), N(1, 0) }),
	Burst = S({ N(0, 0.4), N(0.14, 3.8), N(0.65, 2.6), N(1, 0) }),
	AlphaIn = S({ N(0, 0.85), N(0.08, 0), N(0.55, 0.28), N(1, 1) }),
	SquashImp = S({ N(0, 0.85), N(0.22, -0.35), N(1, 0) }),
	Sparks = S({ N(0, 0.45), N(0.15, 0.65), N(1, 0) }),
	SquashSpk = S({ N(0, 1.2), N(0.35, 0.45), N(1, -0.15) }),
	Smoke = S({ N(0, 0.7), N(0.35, 2.3), N(1, 3.4) }),
	AlphaSmk = S({ N(0, 0.9), N(0.15, 0.42), N(0.65, 0.68), N(1, 1) }),
	Charge = S({ N(0, 0.15), N(0.35, 0.85), N(1, 0) }),
})
local runTw = VFXSlashAndBeam.runTween
local activeTokens = 0

function VFXElementSignatures.getMeshes(elem: string): { string }
	return ElementVFXTextures.get(elem).Meshes
end
function VFXElementSignatures.isRing(k: string): boolean
	return string.find(k, "Ring") ~= nil or string.find(k, "Crown") ~= nil or string.find(k, "Vortex") ~= nil
end
function VFXElementSignatures.orientPart(p: BasePart, k: string, origin: Vector3, dir: Vector3): ()
	local isCyl = VFXElementSignatures.isRing(k) and p:IsA("Part") and p.Shape == Enum.PartType.Cylinder
	p.CFrame = isCyl and (CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))) or CFrame.lookAt(origin, origin + dir)
end

local function animatePart(meshKey: string, startCf: CFrame, endCf: CFrame, spec: { any }): ()
	if activeTokens < 0 then
		return
	end
	local part = VFXPool.acquireMesh(meshKey)
	VFXPool.applyScrollTexture(part, spec[1])
	part.Color, part.Transparency, part.Size, part.CFrame = spec[2], 0.08, spec[3], startCf
	local info = TweenInfo.new(spec[5], EXP_OUT, Enum.EasingDirection.Out)
	runTw(part, info, { Size = spec[4], CFrame = endCf, Transparency = 1 }).Completed:Once(function()
		VFXPool.releaseMesh(meshKey, part)
	end)
end

local function playFire(origin: Vector3, color: Color3): ()
	local flow = ElementVFXTextures.get("Fire").FlowUV
	for i = 0, 2 do
		local ang = math.rad(i * 120 + math.random(-15, 15))
		local base = origin + Vector3.new(math.cos(ang) * 4.5, -1.6, math.sin(ang) * 4.5)
		local startCf = CFrame.new(base) * CFrame.Angles(0, ang, 0)
		local endCf = CFrame.new(base + Vector3.new(0, 5.2, 0)) * CFrame.Angles(0, ang + math.rad(90), 0)
		animatePart(
			"FirePillarCrown",
			startCf,
			endCf,
			{ flow, color, Vector3.new(1.8, 0.8, 1.8), Vector3.new(3.6, 8.8, 3.6), 0.42 }
		)
	end
end

local function playWater(origin: Vector3, color: Color3): ()
	local flow, gBase = ElementVFXTextures.get("Water").FlowUV, origin - Vector3.new(0, 1.8, 0)
	animatePart(
		"WaterGeyserColumn",
		CFrame.new(gBase),
		CFrame.new(gBase + Vector3.new(0, 5.8, 0)) * CFrame.Angles(0, math.rad(140), 0),
		{ flow, color, Vector3.new(2.2, 1.2, 2.2), Vector3.new(5.8, 12.0, 5.8), 0.46 }
	)
	animatePart(
		"WaterVortexRing",
		CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90)),
		CFrame.new(origin + Vector3.new(0, 1.2, 0)) * CFrame.Angles(math.rad(-160), 0, math.rad(90)),
		{ flow, UITheme.SheenLight, Vector3.new(0.4, 3.0, 3.0), Vector3.new(0.3, 12.0, 12.0), 0.44 }
	)
end

local function playWindCuts(origin: Vector3, dir: Vector3, color: Color3, elem: string): ()
	local slashUri = ElementVFXTextures.get(elem).SlashUV
	local baseLook = CFrame.lookAt(origin, origin + dir)
	for i, tilt in { -35, 35, 0, 88 } do
		task.delay((i - 1) * 0.045, function()
			if activeTokens < 0 then
				return
			end
			local sCf = baseLook * CFrame.Angles(0, math.rad(-25 + i * 8), math.rad(tilt))
			local eCf = baseLook * CFrame.Angles(0, math.rad(55 + i * 8), math.rad(tilt))
			local tint = i % 2 == 0 and UITheme.SheenLight or color
			animatePart(
				"AnimeSlashCrescent",
				sCf,
				eCf,
				{ slashUri, tint, Vector3.new(3.8, 1.2, 3.4), Vector3.new(11.5, 2.0, 8.8), 0.28 }
			)
		end)
	end
end

local function playWind(origin: Vector3, dir: Vector3, color: Color3): ()
	playWindCuts(origin, dir, color, "Wind")
	animatePart(
		"WindTornadoRibbon",
		CFrame.new(origin - Vector3.new(0, 1.2, 0)),
		CFrame.new(origin + Vector3.new(0, 4.2, 0)) * CFrame.Angles(0, math.rad(220), 0),
		{
			ElementVFXTextures.get("Wind").FlowUV,
			color,
			Vector3.new(2.5, 1.6, 2.5),
			Vector3.new(8.5, 9.5, 8.5),
			0.46,
		}
	)
end

local function playLightning(origin: Vector3, color: Color3): ()
	VFXSlashAndBeam.spawnVerticalBolt(origin - Vector3.new(0, 1.2, 0), color, 55, "Lightning")
	animatePart("LightningImpactStar", CFrame.new(origin), CFrame.new(origin) * CFrame.Angles(0, math.rad(110), 0), {
		ElementVFXTextures.get("Lightning").FlowUV,
		UITheme.SheenLight,
		Vector3.new(2.4, 2.4, 2.4),
		Vector3.new(11.0, 4.2, 11.0),
		0.34,
	})
end

local function playIce(origin: Vector3, color: Color3): ()
	local flow, base = ElementVFXTextures.get("Ice").FlowUV, origin - Vector3.new(0, 1.8, 0)
	animatePart(
		"IceGlacierMonolith",
		CFrame.new(base),
		CFrame.new(base + Vector3.new(0, 4.0, 0)) * CFrame.Angles(0, math.rad(24), 0),
		{ flow, UITheme.SheenLight, Vector3.new(2.6, 1.4, 2.6), Vector3.new(6.8, 10.2, 6.8), 0.56 }
	)
	for i = 0, 4 do
		local ang = math.rad(i * 72)
		local pos = origin + Vector3.new(math.cos(ang) * 4.8, -1.8, math.sin(ang) * 4.8)
		local sCf = CFrame.new(pos) * CFrame.Angles(math.rad(18), ang, 0)
		local eCf = CFrame.new(pos + Vector3.new(0, 3.4, 0)) * CFrame.Angles(math.rad(26), ang, 0)
		animatePart(
			"IceShardCluster",
			sCf,
			eCf,
			{ flow, color, Vector3.new(1.4, 0.9, 1.4), Vector3.new(3.2, 7.6, 3.2), 0.50 }
		)
	end
end

local function playMist(origin: Vector3, color: Color3): ()
	local flow, base = ElementVFXTextures.get("Mist").FlowUV, origin - Vector3.new(0, 1.4, 0)
	animatePart(
		"MistEclipseShroud",
		CFrame.new(base),
		CFrame.new(base + Vector3.new(0, 3.6, 0)) * CFrame.Angles(0, math.rad(-120), 0),
		{ flow, color, Vector3.new(3.4, 1.8, 3.4), Vector3.new(11.8, 8.8, 11.8), 0.58 }
	)
	animatePart(
		"MistPhantomRing",
		CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90)),
		CFrame.new(origin + Vector3.new(0, 2.0, 0)) * CFrame.Angles(math.rad(140), 0, math.rad(90)),
		{ flow, UITheme.SheenLight, Vector3.new(0.5, 3.2, 3.2), Vector3.new(0.4, 12.6, 12.6), 0.52 }
	)
end

local function playStorm(origin: Vector3, dir: Vector3, color: Color3): ()
	VFXSlashAndBeam.spawnVerticalBolt(origin - Vector3.new(0, 1.2, 0), color, 62, "Storm")
	playWindCuts(origin, dir, UITheme.SheenLight, "Storm")
	animatePart(
		"StormCycloneFunnel",
		CFrame.new(origin - Vector3.new(0, 1.4, 0)),
		CFrame.new(origin + Vector3.new(0, 5.5, 0)) * CFrame.Angles(0, math.rad(260), 0),
		{
			ElementVFXTextures.get("Storm").FlowUV,
			color,
			Vector3.new(3.0, 2.2, 3.0),
			Vector3.new(11.0, 12.0, 11.0),
			0.50,
		}
	)
end

function VFXElementSignatures.play(element: string, origin: Vector3, dir: Vector3, color: Color3): ()
	activeTokens = math.max(0, activeTokens + 1)
	if element == "Fire" then
		playFire(origin, color)
	elseif element == "Water" then
		playWater(origin, color)
	elseif element == "Wind" then
		playWind(origin, dir, color)
	elseif element == "Lightning" then
		playLightning(origin, color)
	elseif element == "Ice" then
		playIce(origin, color)
	elseif element == "Mist" then
		playMist(origin, color)
	elseif element == "Storm" then
		playStorm(origin, dir, color)
	end
end

function VFXElementSignatures.smokeColor(element: string, primary: Color3): ColorSequence
	if element == "Fire" then
		return ColorSequence.new(UITheme.SurfaceElevated, UITheme.BackgroundDeep)
	elseif element == "Storm" then
		return ColorSequence.new(primary, UITheme.BackgroundDeep)
	end
	return ColorSequence.new(UITheme.SheenLight, primary)
end

function VFXElementSignatures.destroy(): ()
	activeTokens = -1
end

script.Destroying:Once(VFXElementSignatures.destroy)
return table.freeze(VFXElementSignatures)
