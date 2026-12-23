--!strict
-- Registro Data-Driven de los 7 elementos: cadenas M1 únicas (4 golpes + finisher) y tempo (puro para Lune).
local ElementRegistry = {}

export type M1StepDef = {
	step: number,
	name: string,
	damage: number,
	range: number,
	width: number,
	windup: number,
	cooldown: number,
	knockback: number,
	verticalLift: number,
	statusKind: string?,
	statusDuration: number?,
	animKey: string,
	vfxStyle: string,
	isFinisher: boolean,
}

export type ElementTempo = {
	animSpeed: number,
	blendFade: number,
	feelTag: string,
	trailStyle: string,
}

local COMBO_WINDOW = 1.5
local ELEMENT_IDS = table.freeze({ "Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm" })

-- Orden compacto: name, dmg, range, width, windup, cd, kb, lift, animKey, vfxStyle, statusKind, statusDur
local function buildStep(step: number, row: { any }): M1StepDef
	return table.freeze({
		step = step,
		name = row[1],
		damage = row[2],
		range = row[3],
		width = row[4],
		windup = row[5],
		cooldown = row[6],
		knockback = row[7],
		verticalLift = row[8],
		animKey = row[9],
		vfxStyle = row[10],
		statusKind = row[11],
		statusDuration = row[12],
		isFinisher = step == 4,
	})
end

local function buildChain(rows: { { any } }): { M1StepDef }
	local out: { M1StepDef } = {}
	for index = 1, 4 do
		out[index] = buildStep(index, rows[index])
	end
	return table.freeze(out)
end

local M1_CHAINS: { [string]: { M1StepDef } } = table.freeze({
	Fire = buildChain({
		{ "Ember Sweep", 8, 10.0, 5.5, 0.08, 0.26, 4, 0, "M1_1", "FireSweep" },
		{ "Twin Scorch", 10, 10.5, 6.0, 0.08, 0.26, 6, 0, "M1_2", "FireCross" },
		{ "Rising Flame", 12, 11.0, 6.0, 0.09, 0.28, 8, 10, "M1_3", "FireUpper" },
		{ "Ignite Palm", 18, 12.0, 7.5, 0.11, 0.42, 22, 4, "M1_4", "FireBurstPalm", "Burn", 2.5 },
	}),
	Water = buildChain({
		{ "Aqua Whip", 7, 12.0, 6.0, 0.07, 0.24, 4, 0, "M1_1", "WaterWhip" },
		{ "Flowing Arc", 9, 12.5, 7.0, 0.08, 0.25, 6, 0, "M1_2", "WaterArc" },
		{ "Tidal Spin", 11, 11.5, 8.5, 0.09, 0.27, 10, 0, "M1_3", "WaterSpin" },
		{ "Undertow Surge", 16, 13.0, 8.0, 0.10, 0.38, 24, 4, "M1_4", "WaterWavePush", "Wet", 3.5 },
	}),
	Wind = buildChain({
		{ "Quick Cut", 6, 11.0, 5.5, 0.05, 0.19, 2, 0, "M1_1", "WindSlashFast" },
		{ "Cross Gust", 8, 11.5, 6.5, 0.05, 0.20, 4, 0, "M1_2", "WindCrossCut" },
		{ "Updraft Slash", 10, 11.5, 6.5, 0.06, 0.22, 6, 14, "M1_3", "WindUpdraft" },
		{ "Gale Juggle", 15, 13.0, 7.5, 0.08, 0.34, 16, 24, "M1_4", "WindGaleBurst" },
	}),
	Lightning = buildChain({
		{ "Spark Jab", 7, 10.5, 4.8, 0.05, 0.20, 2, 0, "M1_1", "SparkJab" },
		{ "Arc Flick", 9, 11.5, 5.5, 0.05, 0.21, 4, 0, "M1_2", "ArcFlick" },
		{ "Volt Cross", 11, 11.5, 6.0, 0.06, 0.23, 6, 0, "M1_3", "VoltCross" },
		{ "Static Snap", 16, 12.0, 6.5, 0.07, 0.36, 14, 0, "M1_4", "StaticSnap", "Stun", 0.25 },
	}),
	Ice = buildChain({
		{ "Frost Bash", 9, 10.5, 6.0, 0.10, 0.30, 6, 0, "M1_1", "FrostBash" },
		{ "Rime Cleave", 11, 11.0, 6.5, 0.10, 0.30, 8, 0, "M1_2", "RimeCleave" },
		{ "Icicle Thrust", 13, 13.5, 5.0, 0.11, 0.32, 10, 0, "M1_3", "IcicleThrust" },
		{ "Glacial Shatter", 19, 12.5, 7.5, 0.13, 0.46, 20, 4, "M1_4", "GlacialShatter", "Freeze", 0.8 },
	}),
	Mist = buildChain({
		{ "Veil Feint", 7, 11.0, 5.2, 0.06, 0.22, 3, 0, "M1_1", "MistFeint" },
		{ "Phantom Cut", 9, 12.0, 6.5, 0.06, 0.23, 5, 0, "M1_2", "MistPhantomCut" },
		{ "Mirage Spin", 10, 12.0, 7.5, 0.07, 0.25, 8, 0, "M1_3", "MistMirageSpin" },
		{ "Shroud Burst", 15, 12.5, 8.0, 0.09, 0.36, 18, 2, "M1_4", "MistShroudBurst", "Wet", 4.0 },
	}),
	Storm = buildChain({
		{ "Thunder Strike", 8, 11.0, 6.0, 0.07, 0.24, 5, 0, "M1_1", "StormThunder" },
		{ "Squall Sweep", 10, 12.0, 7.0, 0.07, 0.25, 8, 0, "M1_2", "StormSquall" },
		{ "Tempest Upper", 12, 12.0, 6.5, 0.08, 0.27, 10, 12, "M1_3", "StormUpper" },
		{ "Storm Crash", 19, 13.0, 8.0, 0.10, 0.40, 28, 8, "M1_4", "StormCrash", "Stun", 0.2 },
	}),
})

local TEMPOS: { [string]: ElementTempo } = table.freeze({
	Fire = table.freeze({ animSpeed = 1.00, blendFade = 0.10, feelTag = "HeavyAggressive", trailStyle = "EmberArc" }),
	Water = table.freeze({ animSpeed = 1.04, blendFade = 0.13, feelTag = "FluidContinuous", trailStyle = "WaveRibbon" }),
	Wind = table.freeze({ animSpeed = 1.22, blendFade = 0.07, feelTag = "RazorSwift", trailStyle = "GaleCrescent" }),
	Lightning = table.freeze({
		animSpeed = 1.28,
		blendFade = 0.06,
		feelTag = "SnapElectric",
		trailStyle = "VoltStreak",
	}),
	Ice = table.freeze({ animSpeed = 0.86, blendFade = 0.14, feelTag = "CrushingMethodic", trailStyle = "FrostEdge" }),
	Mist = table.freeze({ animSpeed = 1.12, blendFade = 0.09, feelTag = "ElusiveDeceptive", trailStyle = "VeilWisp" }),
	Storm = table.freeze({ animSpeed = 1.10, blendFade = 0.09, feelTag = "ApexTempest", trailStyle = "TempestSpark" }),
})

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and math.abs(value) < 1e9
end

function ElementRegistry.getElementIds(): { string }
	return ELEMENT_IDS
end

function ElementRegistry.getM1Chain(element: string): { M1StepDef }
	return M1_CHAINS[element] or M1_CHAINS.Fire
end

function ElementRegistry.getTempo(element: string): ElementTempo
	return TEMPOS[element] or TEMPOS.Fire
end

function ElementRegistry.resolveM1Step(
	element: string,
	prevStep: number,
	now: number,
	lastHitAt: number
): (number, M1StepDef)
	local chain = ElementRegistry.getM1Chain(element)
	if not isFinite(prevStep) or not isFinite(now) or not isFinite(lastHitAt) then
		return 1, chain[1]
	end
	local expired = lastHitAt <= 0 or (now - lastHitAt) > COMBO_WINDOW
	local nextStep = 1
	if not expired and prevStep >= 1 and prevStep < 4 then
		nextStep = math.floor(prevStep) + 1
	end
	return nextStep, chain[nextStep]
end

return table.freeze(ElementRegistry)
