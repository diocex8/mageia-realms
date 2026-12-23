--!strict
-- Configuración táctica única por habilidad (35/35): roles, patrones, GuardBreak y game feel (puro para Lune).
local MovesetConfig = {}

export type SkillRole = "Poke" | "GapCloser" | "ZoneAoE" | "GuardBreak" | "Ultimate"

export type SkillMeta = {
	Role: SkillRole,
	BreaksGuard: boolean,
	Pattern: string,
	PostureDamage: number,
	Endlag: number,
	CameraTrauma: number,
	Hitstop: number,
	VfxStyle: string,
	AnimSpeed: number,
}

local function skill(role: SkillRole, pattern: string, vfxStyle: string, tuning: { number }): SkillMeta
	local breaks = role == "GuardBreak" or role == "Ultimate"
	return table.freeze({
		Role = role,
		BreaksGuard = breaks,
		Pattern = pattern,
		PostureDamage = tuning[1],
		Endlag = tuning[2],
		CameraTrauma = tuning[3],
		Hitstop = tuning[4],
		VfxStyle = vfxStyle,
		AnimSpeed = tuning[5],
	})
end

-- tuning = { PostureDamage, Endlag, CameraTrauma, Hitstop, AnimSpeed }
local SKILLS: { [string]: SkillMeta } = table.freeze({
	Fire_1 = skill("Poke", "SingleBolt", "EmberLance", { 22, 0.12, 0.22, 0.00, 1.04 }),
	Fire_2 = skill("GapCloser", "SpiralRush", "BlazingRush", { 32, 0.16, 0.34, 0.04, 1.12 }),
	Fire_3 = skill("ZoneAoE", "LavaRing", "CinderRing", { 38, 0.18, 0.45, 0.05, 0.96 }),
	Fire_4 = skill("GuardBreak", "SlamCrater", "PyroclasmBreaker", { 100, 0.24, 0.65, 0.06, 0.94 }),
	Fire_5 = skill("Ultimate", "MeteorFall", "SolarCataclysm", { 100, 0.32, 0.92, 0.07, 0.88 }),

	Water_1 = skill("Poke", "CrescentWide", "TidalCrescent", { 20, 0.12, 0.20, 0.00, 1.08 }),
	Water_2 = skill("GapCloser", "WaveSlide", "RiptideSurge", { 28, 0.14, 0.30, 0.04, 1.16 }),
	Water_3 = skill("ZoneAoE", "VortexPull", "WhirlpoolVortex", { 36, 0.17, 0.40, 0.04, 0.98 }),
	Water_4 = skill("GuardBreak", "GeyserLift", "AbyssalGeyser", { 100, 0.22, 0.58, 0.06, 0.96 }),
	Water_5 = skill("Ultimate", "TidalSpiral", "LeviathanMaelstrom", { 100, 0.30, 0.86, 0.07, 0.90 }),

	Wind_1 = skill("Poke", "DoubleCrescent", "GaleSlash", { 18, 0.09, 0.22, 0.00, 1.24 }),
	Wind_2 = skill("GapCloser", "AeroFlank", "ZephyrBlinkStep", { 24, 0.11, 0.28, 0.04, 1.32 }),
	Wind_3 = skill("ZoneAoE", "CycloneLift", "TempestCyclone", { 34, 0.15, 0.44, 0.05, 1.12 }),
	Wind_4 = skill("GuardBreak", "VacuumSlash", "VacuumRend", { 100, 0.20, 0.68, 0.07, 1.08 }),
	Wind_5 = skill("Ultimate", "MultiSlashVortex", "SovereignHurricane", { 100, 0.26, 0.90, 0.07, 1.05 }),

	Lightning_1 = skill("Poke", "BeamRay", "VoltSpear", { 22, 0.10, 0.26, 0.00, 1.30 }),
	Lightning_2 = skill("GapCloser", "ArcBlink", "ThunderFlash", { 30, 0.12, 0.32, 0.04, 1.35 }),
	Lightning_3 = skill("ZoneAoE", "ShockNodes", "TeslaField", { 36, 0.15, 0.42, 0.05, 1.18 }),
	Lightning_4 = skill("GuardBreak", "ArcPalm", "FulminatePalm", { 100, 0.20, 0.62, 0.06, 1.18 }),
	Lightning_5 = skill("Ultimate", "SkyRail", "JudgmentRail", { 100, 0.28, 0.95, 0.07, 1.02 }),

	Ice_1 = skill("Poke", "Volley3", "FrostShardVolley", { 24, 0.14, 0.22, 0.00, 0.94 }),
	Ice_2 = skill("GapCloser", "FrostGlide", "GlacialSkate", { 30, 0.16, 0.30, 0.04, 1.02 }),
	Ice_3 = skill("ZoneAoE", "GroundSpikes", "PermafrostSpires", { 42, 0.19, 0.48, 0.05, 0.88 }),
	Ice_4 = skill("GuardBreak", "IceDrop", "GlacierCrush", { 100, 0.26, 0.70, 0.07, 0.84 }),
	Ice_5 = skill("Ultimate", "CryoImplode", "AbsoluteZero", { 100, 0.34, 0.90, 0.07, 0.82 }),

	Mist_1 = skill("Poke", "StealthNeedle", "PhantomNeedle", { 18, 0.10, 0.16, 0.00, 1.18 }),
	Mist_2 = skill("GapCloser", "CloneDash", "MirageShift", { 24, 0.13, 0.26, 0.04, 1.24 }),
	Mist_3 = skill("ZoneAoE", "MistDome", "ShroudDomain", { 32, 0.16, 0.36, 0.04, 1.06 }),
	Mist_4 = skill("GuardBreak", "Implosion", "VaporRupture", { 100, 0.21, 0.56, 0.06, 1.04 }),
	Mist_5 = skill("Ultimate", "PhantomBarrage", "EclipseVeil", { 100, 0.28, 0.82, 0.07, 0.96 }),

	Storm_1 = skill("Poke", "AccelBolt", "SquallBolt", { 24, 0.11, 0.28, 0.00, 1.14 }),
	Storm_2 = skill("GapCloser", "StormDrill", "CycloneCharge", { 32, 0.14, 0.36, 0.04, 1.20 }),
	Storm_3 = skill("ZoneAoE", "StormCloud", "ThunderheadZone", { 40, 0.17, 0.50, 0.05, 1.04 }),
	Storm_4 = skill("GuardBreak", "CrossThunder", "MaelstromBreaker", { 100, 0.22, 0.72, 0.07, 1.02 }),
	Storm_5 = skill("Ultimate", "TempestCataclysm", "AstralTempest", { 100, 0.30, 0.96, 0.07, 0.94 }),
})

local DEFAULT_META = SKILLS.Fire_1

function MovesetConfig.get(spellId: string): SkillMeta
	return SKILLS[spellId] or DEFAULT_META
end

function MovesetConfig.breaksGuard(spellId: string): boolean
	local meta = SKILLS[spellId]
	return meta ~= nil and meta.BreaksGuard == true
end

function MovesetConfig.getAll(): { [string]: SkillMeta }
	return SKILLS
end

return table.freeze(MovesetConfig)
