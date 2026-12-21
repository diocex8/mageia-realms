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

local LIGHT = { "Cast_Light", "Action2", true, "Parryable" }
local HEAVY = { "Cast_Heavy", "Action2", true, "Dodgeable" }
local DASH = { "Dash", "Action3", false, "Dodgeable" }
local GUARD = { "Guard", "Action3", true, "Blockable" }
local ULT_INT = { "Ultimate", "Action4", false, "Interruptible" }
local ULT_DODGE = { "Ultimate", "Action4", false, "Dodgeable" }

local Profiles: { [string]: SpellPhaseProfile } = {
	-- Fire (explosivo, ritmo medio-alto)
	Fire_1 = make(0.12, 0.18, 0.14, LIGHT),
	Fire_2 = make(0.18, 0.24, 0.18, HEAVY),
	Fire_3 = make(0.08, 0.20, 0.12, DASH),
	Fire_4 = make(0.10, 0.24, 0.14, GUARD),
	Fire_5 = make(0.32, 0.34, 0.26, ULT_INT),

	-- Lightning (rápido, telegráfico y cortante)
	Lightning_1 = make(0.10, 0.16, 0.12, LIGHT),
	Lightning_2 = make(0.16, 0.22, 0.16, HEAVY),
	Lightning_3 = make(0.07, 0.18, 0.12, DASH),
	Lightning_4 = make(0.10, 0.22, 0.14, GUARD),
	Lightning_5 = make(0.28, 0.32, 0.24, ULT_DODGE),

	-- Water (fluido, arco sostenido)
	Water_1 = make(0.13, 0.19, 0.14, LIGHT),
	Water_2 = make(0.19, 0.25, 0.18, HEAVY),
	Water_3 = make(0.09, 0.20, 0.13, DASH),
	Water_4 = make(0.11, 0.25, 0.14, GUARD),
	Water_5 = make(0.34, 0.34, 0.26, ULT_INT),

	-- Wind (ágil, baja anticipación y recuperación veloz)
	Wind_1 = make(0.10, 0.16, 0.11, LIGHT),
	Wind_2 = make(0.15, 0.22, 0.15, HEAVY),
	Wind_3 = make(0.07, 0.18, 0.11, DASH),
	Wind_4 = make(0.09, 0.22, 0.13, GUARD),
	Wind_5 = make(0.26, 0.32, 0.22, ULT_DODGE),

	-- Ice (preciso y pesado en impacto)
	Ice_1 = make(0.14, 0.18, 0.15, LIGHT),
	Ice_2 = make(0.20, 0.26, 0.18, HEAVY),
	Ice_3 = make(0.09, 0.20, 0.14, DASH),
	Ice_4 = make(0.12, 0.26, 0.15, GUARD),
	Ice_5 = make(0.36, 0.34, 0.28, ULT_INT),

	-- Mist (elusivo, fintas rápidas)
	Mist_1 = make(0.11, 0.17, 0.12, LIGHT),
	Mist_2 = make(0.17, 0.23, 0.16, HEAVY),
	Mist_3 = make(0.08, 0.20, 0.12, DASH),
	Mist_4 = make(0.10, 0.24, 0.14, GUARD),
	Mist_5 = make(0.30, 0.34, 0.24, ULT_DODGE),

	-- Storm (fusión ápex agresiva)
	Storm_1 = make(0.12, 0.18, 0.13, LIGHT),
	Storm_2 = make(0.18, 0.24, 0.17, HEAVY),
	Storm_3 = make(0.08, 0.20, 0.13, DASH),
	Storm_4 = make(0.11, 0.24, 0.15, GUARD),
	Storm_5 = make(0.34, 0.36, 0.26, ULT_INT),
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
