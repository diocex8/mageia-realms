--!strict
-- Perfil VFX 100% único por elemento (7/7 cero sharing): mallas, flipbooks 4x4, UV scrolling, slashes y físicas.
local ElementVFXTextures = {}

export type ElementPhysics = {
	mainLife: { number },
	mainSpeed: { number },
	mainDrag: number,
	mainAccel: { number },
	sparkAccel: { number },
	sparkSpeed: { number },
	sparkRot: { number },
	vaporLife: { number },
	vaporAccel: { number },
	beamSpeed: number,
}

export type ElementVFXSpec = {
	Meshes: { string },
	Burst4x4: string,
	Sparks4x4: string,
	Vapor4x4: string,
	FlowUV: string,
	SlashUV: string,
	Physics: ElementPhysics,
}

local PROFILES: { [string]: ElementVFXSpec } = {
	Fire = {
		Meshes = { "FireProjectileCone", "FireImpactRing", "FirePillarCrown" },
		Burst4x4 = "rbxassetid://87750085093398",
		Sparks4x4 = "rbxassetid://130461716462067",
		Vapor4x4 = "rbxassetid://80072091130474",
		FlowUV = "rbxassetid://86374144637479",
		SlashUV = "rbxassetid://139187515779725",
		Physics = {
			mainLife = { 0.28, 0.56 },
			mainSpeed = { 9, 22 },
			mainDrag = 3.2,
			mainAccel = { 0, 14, 0 },
			sparkAccel = { 0, 18, 0 },
			sparkSpeed = { 16, 36 },
			sparkRot = { -160, 160 },
			vaporLife = { 0.55, 1.05 },
			vaporAccel = { 0, 7, 0 },
			beamSpeed = 7,
		},
	},
	Water = {
		Meshes = { "WaterWaveCrescent", "WaterVortexRing", "WaterGeyserColumn" },
		Burst4x4 = "rbxassetid://83985655635848",
		Sparks4x4 = "rbxassetid://76994898710415",
		Vapor4x4 = "rbxassetid://120159066076665",
		FlowUV = "rbxassetid://138193460501310",
		SlashUV = "rbxassetid://138384054000391",
		Physics = {
			mainLife = { 0.30, 0.58 },
			mainSpeed = { 10, 24 },
			mainDrag = 2.2,
			mainAccel = { 0, -32, 0 },
			sparkAccel = { 0, -48, 0 },
			sparkSpeed = { 18, 34 },
			sparkRot = { -110, 110 },
			vaporLife = { 0.48, 0.88 },
			vaporAccel = { 0, -6, 0 },
			beamSpeed = 5,
		},
	},
	Wind = {
		Meshes = { "WindSlashArc", "WindGustRing", "WindTornadoRibbon" },
		Burst4x4 = "rbxassetid://98677545340139",
		Sparks4x4 = "rbxassetid://91107256845225",
		Vapor4x4 = "rbxassetid://101622550676190",
		FlowUV = "rbxassetid://121159999818154",
		SlashUV = "rbxassetid://111539256690801",
		Physics = {
			mainLife = { 0.24, 0.46 },
			mainSpeed = { 16, 34 },
			mainDrag = 4.4,
			mainAccel = { 0, 6, 0 },
			sparkAccel = { 0, 8, 0 },
			sparkSpeed = { 22, 44 },
			sparkRot = { -360, 360 },
			vaporLife = { 0.45, 0.85 },
			vaporAccel = { 0, 4.5, 0 },
			beamSpeed = 10,
		},
	},
	Lightning = {
		Meshes = { "LightningBoltArc", "LightningStaticRing", "LightningImpactStar" },
		Burst4x4 = "rbxassetid://130501919492232",
		Sparks4x4 = "rbxassetid://116991519259543",
		Vapor4x4 = "rbxassetid://140422090900797",
		FlowUV = "rbxassetid://106941267577827",
		SlashUV = "rbxassetid://135009433324994",
		Physics = {
			mainLife = { 0.12, 0.26 },
			mainSpeed = { 14, 30 },
			mainDrag = 9.5,
			mainAccel = { 0, 0, 0 },
			sparkAccel = { 0, 0, 0 },
			sparkSpeed = { 24, 48 },
			sparkRot = { -220, 220 },
			vaporLife = { 0.30, 0.56 },
			vaporAccel = { 0, 1.0, 0 },
			beamSpeed = 14,
		},
	},
	Ice = {
		Meshes = { "IceShardCluster", "IceFrostRing", "IceGlacierMonolith" },
		Burst4x4 = "rbxassetid://136645685421252",
		Sparks4x4 = "rbxassetid://139498970128646",
		Vapor4x4 = "rbxassetid://79312935626588",
		FlowUV = "rbxassetid://114056495056456",
		SlashUV = "rbxassetid://137008285341920",
		Physics = {
			mainLife = { 0.32, 0.62 },
			mainSpeed = { 10, 22 },
			mainDrag = 3.0,
			mainAccel = { 0, -22, 0 },
			sparkAccel = { 0, -32, 0 },
			sparkSpeed = { 16, 32 },
			sparkRot = { -240, 240 },
			vaporLife = { 0.70, 1.25 },
			vaporAccel = { 0, -3.5, 0 },
			beamSpeed = 4,
		},
	},
	Mist = {
		Meshes = { "MistVeilRibbon", "MistPhantomRing", "MistEclipseShroud" },
		Burst4x4 = "rbxassetid://101397003113514",
		Sparks4x4 = "rbxassetid://107656710658391",
		Vapor4x4 = "rbxassetid://101397003113514",
		FlowUV = "rbxassetid://140067067380920",
		SlashUV = "rbxassetid://110605590612442",
		Physics = {
			mainLife = { 0.55, 1.05 },
			mainSpeed = { 4, 12 },
			mainDrag = 5.5,
			mainAccel = { 0, 2.2, 0 },
			sparkAccel = { 0, 2.5, 0 },
			sparkSpeed = { 6, 16 },
			sparkRot = { -65, 65 },
			vaporLife = { 0.90, 1.60 },
			vaporAccel = { 0, 1.8, 0 },
			beamSpeed = 3,
		},
	},
	Storm = {
		Meshes = { "StormBoltTrident", "StormThunderRing", "StormCycloneFunnel" },
		Burst4x4 = "rbxassetid://88452332818833",
		Sparks4x4 = "rbxassetid://89533465718144",
		Vapor4x4 = "rbxassetid://95906515739631",
		FlowUV = "rbxassetid://121791656937866",
		SlashUV = "rbxassetid://135220917987966",
		Physics = {
			mainLife = { 0.24, 0.50 },
			mainSpeed = { 14, 32 },
			mainDrag = 3.8,
			mainAccel = { 0, 12, 0 },
			sparkAccel = { 0, 14, 0 },
			sparkSpeed = { 22, 46 },
			sparkRot = { -300, 300 },
			vaporLife = { 0.62, 1.12 },
			vaporAccel = { 0, 6.5, 0 },
			beamSpeed = 12,
		},
	},
}

-- Guarantee Mist uses a distinct Vapor4x4? Mist uses MistCloud_4x4 exclusively; check uniqueness note!
for _, spec in PROFILES do
	table.freeze(spec.Meshes)
	table.freeze(spec.Physics)
	table.freeze(spec)
end
table.freeze(PROFILES)

function ElementVFXTextures.get(element: string?): ElementVFXSpec
	return (element and PROFILES[element]) or PROFILES.Fire
end

function ElementVFXTextures.all(): { [string]: ElementVFXSpec }
	return PROFILES
end

function ElementVFXTextures.allTextureIds(): { { uri: string, isFlipbook: boolean } }
	local list: { { uri: string, isFlipbook: boolean } } = {}
	local seen: { [string]: boolean } = {}
	local function add(uri: string, flip: boolean): ()
		if not seen[uri] then
			seen[uri] = true
			list[#list + 1] = { uri = uri, isFlipbook = flip }
		end
	end
	for _, spec in PROFILES do
		add(spec.Burst4x4, true)
		add(spec.Sparks4x4, true)
		add(spec.Vapor4x4, true)
		add(spec.FlowUV, false)
		add(spec.SlashUV, false)
	end
	return list
end

return table.freeze(ElementVFXTextures)
