--!strict
-- Temática ancestral única por página del Libro Vivo Grimorio (I..VII, puro para Lune).
local GrimoireElementThemes = {}

GrimoireElementThemes.CoverTexture = "rbxassetid://137322217317140"
GrimoireElementThemes.ParchmentTexture = "rbxassetid://109367151891648"
GrimoireElementThemes.OpenBookTexture = "rbxassetid://105744620914573"
GrimoireElementThemes.TurningLeafTexture = "rbxassetid://122330775158903"
GrimoireElementThemes.ELEMENT_ORDER = table.freeze({ "Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm" })

export type PageTheme = {
	Element: string,
	PageNum: string,
	CodexTitle: string,
	SchoolTag: string,
	LoreQuote: string,
	AffinityTag: string,
	WatermarkKey: string,
}

local THEMES: { [string]: PageTheme } = {
	Fire = {
		Element = "Fire",
		PageNum = "I",
		CodexTitle = "TOME OF SOLAR ASH",
		SchoolTag = "PYROMANCY · IGNIS CODEX",
		LoreQuote = "Forged in volcanic hearth-fire; breaks guards with relentless ember cascades.",
		AffinityTag = "BURN",
		WatermarkKey = "Fire",
	},
	Water = {
		Element = "Water",
		PageNum = "II",
		CodexTitle = "TOME OF ABYSSAL TIDES",
		SchoolTag = "HYDROMANCY · MARE CODEX",
		LoreQuote = "Fluid tempo control that pulls rivals into crushing whirlpools and geysers.",
		AffinityTag = "SOAK",
		WatermarkKey = "Water",
	},
	Wind = {
		Element = "Wind",
		PageNum = "III",
		CodexTitle = "TOME OF SOVEREIGN GALES",
		SchoolTag = "AEROMANCY · VENTUS CODEX",
		LoreQuote = "Hyper-mobile aerial crescents and cyclone lifts built for whiff-punishing.",
		AffinityTag = "LIFT",
		WatermarkKey = "Wind",
	},
	Lightning = {
		Element = "Lightning",
		PageNum = "IV",
		CodexTitle = "TOME OF ASTRAL THUNDER",
		SchoolTag = "ELECTROMANCY · FULMEN CODEX",
		LoreQuote = "Instant hitscan spears and sky-rail finishers punishing greedy casts.",
		AffinityTag = "SHOCK",
		WatermarkKey = "Lightning",
	},
	Ice = {
		Element = "Ice",
		PageNum = "V",
		CodexTitle = "TOME OF PERMAFROST SPIRES",
		SchoolTag = "CRYOMANCY · GLACIES CODEX",
		LoreQuote = "Crystalline zone lockdown that shatters posture under glacial weight.",
		AffinityTag = "FROST",
		WatermarkKey = "Ice",
	},
	Mist = {
		Element = "Mist",
		PageNum = "VI",
		CodexTitle = "TOME OF ECLIPSE VEILS",
		SchoolTag = "UMBRAMANCY · NEBULA CODEX",
		LoreQuote = "Deceptive mirage dashes and shrouded implosions disrupting rival reads.",
		AffinityTag = "SHROUD",
		WatermarkKey = "Mist",
	},
	Storm = {
		Element = "Storm",
		PageNum = "VII",
		CodexTitle = "TOME OF CELESTIAL TEMPEST",
		SchoolTag = "CONVERGENCE · PROCELLA CODEX",
		LoreQuote = "Apex fusion of cyclone and thunderhead, commanding both sky and wind.",
		AffinityTag = "TEMPEST",
		WatermarkKey = "Storm",
	},
}

for _, t in THEMES do
	table.freeze(t)
end
table.freeze(THEMES)

function GrimoireElementThemes.get(element: string?): PageTheme
	return (element and THEMES[element]) or THEMES.Fire
end

function GrimoireElementThemes.indexOf(element: string): number
	for idx, name in GrimoireElementThemes.ELEMENT_ORDER do
		if name == element then
			return idx
		end
	end
	return 1
end

function GrimoireElementThemes.byIndex(idx: number): string
	local n = #GrimoireElementThemes.ELEMENT_ORDER
	local wrapped = ((idx - 1) % n) + 1
	return GrimoireElementThemes.ELEMENT_ORDER[wrapped]
end

function GrimoireElementThemes.all(): { [string]: PageTheme }
	return THEMES
end

return table.freeze(GrimoireElementThemes)
