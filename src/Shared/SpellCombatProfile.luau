--!strict
-- Contrato unificado de fases de combate para los 35/35 hechizos V1 (ARCH-04, puro para Lune).

export type SpellPhaseProfile = {
	Anticipation: number,
	Active: number,
	Recovery: number,
	AnimationKey: string,
	Priority: string,
	UpperBodyOnly: boolean,
	Counterplay: string,
}

local function make(ant: number, act: number, rec: number, meta: { any }): SpellPhaseProfile
	return table.freeze({
		Anticipation = ant,
		Active = act,
		Recovery = rec,
		AnimationKey = meta[1],
		Priority = meta[2],
		UpperBodyOnly = meta[3],
		Counterplay = meta[4],
	})
end

-- [1] Poke (Action3), [2] GapCloser (Action3), [3] ZoneAoE (Action3), [4] GuardBreak (Action4), [5] Ultimate (Action4)
local POKE = { "Cast_Light", "Action3", true, "Parryable" }
local DASH = { "Dash", "Action3", false, "Dodgeable" }
local ZONE = { "Cast_Heavy", "Action3", false, "Dodgeable" }
local GBREAK = { "GuardBreak", "Action4", false, "Dodgeable" }
local ULT_INT = { "Ultimate", "Action4", false, "Interruptible" }
local ULT_DODGE = { "Ultimate", "Action4", false, "Dodgeable" }

local Profiles: { [string]: SpellPhaseProfile } = {
	Fire_1 = make(0.12, 0.18, 0.12, POKE),
	Fire_2 = make(0.08, 0.22, 0.16, DASH),
	Fire_3 = make(0.20, 0.24, 0.18, ZONE),
	Fire_4 = make(0.22, 0.24, 0.24, GBREAK),
	Fire_5 = make(0.32, 0.34, 0.32, ULT_INT),

	Lightning_1 = make(0.09, 0.15, 0.10, POKE),
	Lightning_2 = make(0.07, 0.18, 0.12, DASH),
	Lightning_3 = make(0.16, 0.22, 0.15, ZONE),
	Lightning_4 = make(0.18, 0.20, 0.20, GBREAK),
	Lightning_5 = make(0.28, 0.32, 0.28, ULT_DODGE),

	Water_1 = make(0.13, 0.19, 0.12, POKE),
	Water_2 = make(0.09, 0.21, 0.14, DASH),
	Water_3 = make(0.19, 0.25, 0.17, ZONE),
	Water_4 = make(0.22, 0.24, 0.22, GBREAK),
	Water_5 = make(0.34, 0.34, 0.30, ULT_INT),

	Wind_1 = make(0.09, 0.16, 0.09, POKE),
	Wind_2 = make(0.06, 0.18, 0.11, DASH),
	Wind_3 = make(0.15, 0.22, 0.15, ZONE),
	Wind_4 = make(0.18, 0.22, 0.20, GBREAK),
	Wind_5 = make(0.26, 0.32, 0.26, ULT_DODGE),

	Ice_1 = make(0.14, 0.18, 0.14, POKE),
	Ice_2 = make(0.10, 0.22, 0.16, DASH),
	Ice_3 = make(0.22, 0.26, 0.19, ZONE),
	Ice_4 = make(0.26, 0.26, 0.26, GBREAK),
	Ice_5 = make(0.36, 0.34, 0.34, ULT_INT),

	Mist_1 = make(0.10, 0.17, 0.10, POKE),
	Mist_2 = make(0.08, 0.20, 0.13, DASH),
	Mist_3 = make(0.18, 0.23, 0.16, ZONE),
	Mist_4 = make(0.20, 0.22, 0.21, GBREAK),
	Mist_5 = make(0.30, 0.34, 0.28, ULT_DODGE),

	Storm_1 = make(0.11, 0.18, 0.11, POKE),
	Storm_2 = make(0.08, 0.20, 0.14, DASH),
	Storm_3 = make(0.18, 0.24, 0.17, ZONE),
	Storm_4 = make(0.21, 0.23, 0.22, GBREAK),
	Storm_5 = make(0.34, 0.36, 0.30, ULT_INT),
}

local DEFAULT_PROFILE: SpellPhaseProfile = Profiles.Fire_1

local SpellCombatProfile = {}
for spellId, prof in Profiles do
	(SpellCombatProfile :: any)[spellId] = prof
end

function SpellCombatProfile.get(spellId: string): SpellPhaseProfile
	return Profiles[spellId] or DEFAULT_PROFILE
end

function SpellCombatProfile.totalDuration(spellId: string): number
	local p = SpellCombatProfile.get(spellId)
	return p.Anticipation + p.Active + p.Recovery
end

return table.freeze(SpellCombatProfile)
