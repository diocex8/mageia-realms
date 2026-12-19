--!strict
-- Esquema puro de perfil v1 (ADR-005): defaults, migración segura y validación de deltas.
local ProfileSchema = {}

ProfileSchema.SCHEMA_VERSION = 1

local DEFAULT_ESSENCES = 100
local DEFAULT_BASIC_RUNES = 100
local RUNE_TIERS = { "Basic", "Intermediate", "Master", "Arcane" }

export type RuneInventory = {
	Basic: number,
	Intermediate: number,
	Master: number,
	Arcane: number,
}

export type BuildPreset = {
	Name: string,
	Spells: { string },
}

export type PlayerProfile = {
	SchemaVersion: number,
	Essences: number,
	Runes: RuneInventory,
	UnlockedElements: { [string]: boolean },
	BuildPresets: { ActiveSlot: number, Slots: { BuildPreset } },
	Traits: { [string]: boolean },
	EquippedTrait: string,
	Auras: { [string]: boolean },
	EquippedAura: string,
	PityCounter: number,
	Mastery: { [string]: number },
	Quests: { Daily: { [string]: number }, Weekly: { [string]: number } },
	LoginStreak: { Days: number, LastClaimDay: number },
}

local function sanitizeNonNegInt(value: any, fallback: number): number
	if typeof(value) ~= "number" or value ~= value then
		return fallback
	end
	if value == math.huge or value == -math.huge then
		return fallback
	end
	if value < 0 then
		return 0
	end
	return math.floor(value)
end

local function sanitizeStringMap(raw: any): { [string]: boolean }
	local clean: { [string]: boolean } = {}
	if typeof(raw) ~= "table" then
		return clean
	end
	for key, flag in raw do
		if typeof(key) == "string" and flag == true then
			clean[key] = true
		end
	end
	return clean
end

local function sanitizeNumberMap(raw: any): { [string]: number }
	local clean: { [string]: number } = {}
	if typeof(raw) ~= "table" then
		return clean
	end
	for key, val in raw do
		if typeof(key) == "string" then
			clean[key] = sanitizeNonNegInt(val, 0)
		end
	end
	return clean
end

local function sanitizeRunes(raw: any): RuneInventory
	local source: { [string]: any } = {}
	if typeof(raw) == "table" then
		source = raw
	end
	return {
		Basic = sanitizeNonNegInt(source.Basic, DEFAULT_BASIC_RUNES),
		Intermediate = sanitizeNonNegInt(source.Intermediate, 0),
		Master = sanitizeNonNegInt(source.Master, 0),
		Arcane = sanitizeNonNegInt(source.Arcane, 0),
	}
end

local function defaultPresets(): { ActiveSlot: number, Slots: { BuildPreset } }
	local spells = { "Fire_1", "Fire_2", "Fire_3", "Fire_4", "Fire_5" }
	return { ActiveSlot = 1, Slots = { { Name = "Preset 1", Spells = spells } } }
end

local function sanitizePresets(raw: any): { ActiveSlot: number, Slots: { BuildPreset } }
	if typeof(raw) ~= "table" or typeof(raw.Slots) ~= "table" or #raw.Slots == 0 then
		return defaultPresets()
	end
	local slots: { BuildPreset } = {}
	for _, slot in raw.Slots do
		if typeof(slot) == "table" and typeof(slot.Name) == "string" and typeof(slot.Spells) == "table" then
			local spells: { string } = {}
			for _, spellId in slot.Spells do
				if typeof(spellId) == "string" then
					spells[#spells + 1] = spellId
				end
			end
			slots[#slots + 1] = { Name = slot.Name, Spells = spells }
		end
	end
	if #slots == 0 then
		return defaultPresets()
	end
	local active = sanitizeNonNegInt(raw.ActiveSlot, 1)
	active = math.clamp(active, 1, #slots)
	return { ActiveSlot = active, Slots = slots }
end

local function sanitizeString(value: any): string
	if typeof(value) == "string" then
		return value
	end
	return ""
end

local function sanitizeQuests(raw: any): { Daily: { [string]: number }, Weekly: { [string]: number } }
	if typeof(raw) ~= "table" then
		return { Daily = {}, Weekly = {} }
	end
	return {
		Daily = sanitizeNumberMap(raw.Daily),
		Weekly = sanitizeNumberMap(raw.Weekly),
	}
end

local function sanitizeLoginStreak(raw: any): { Days: number, LastClaimDay: number }
	if typeof(raw) ~= "table" then
		return { Days = 1, LastClaimDay = 0 }
	end
	return {
		Days = math.clamp(sanitizeNonNegInt(raw.Days, 1), 1, 7),
		LastClaimDay = sanitizeNonNegInt(raw.LastClaimDay, 0),
	}
end

function ProfileSchema.createDefault(): PlayerProfile
	return {
		SchemaVersion = ProfileSchema.SCHEMA_VERSION,
		Essences = DEFAULT_ESSENCES,
		Runes = { Basic = DEFAULT_BASIC_RUNES, Intermediate = 0, Master = 0, Arcane = 0 },
		UnlockedElements = { Fire = true },
		BuildPresets = defaultPresets(),
		Traits = {},
		EquippedTrait = "",
		Auras = {},
		EquippedAura = "",
		PityCounter = 0,
		Mastery = { Fire = 1 },
		Quests = { Daily = {}, Weekly = {} },
		LoginStreak = { Days = 1, LastClaimDay = 0 },
	}
end

function ProfileSchema.migrate(raw: any): PlayerProfile
	if typeof(raw) ~= "table" then
		return ProfileSchema.createDefault()
	end
	local unlocked = sanitizeStringMap(raw.UnlockedElements)
	unlocked.Fire = true
	local mastery = sanitizeNumberMap(raw.Mastery)
	if not mastery.Fire or mastery.Fire < 1 then
		mastery.Fire = 1
	end
	return {
		SchemaVersion = ProfileSchema.SCHEMA_VERSION,
		Essences = sanitizeNonNegInt(raw.Essences, DEFAULT_ESSENCES),
		Runes = sanitizeRunes(raw.Runes),
		UnlockedElements = unlocked,
		BuildPresets = sanitizePresets(raw.BuildPresets),
		Traits = sanitizeStringMap(raw.Traits),
		EquippedTrait = sanitizeString(raw.EquippedTrait),
		Auras = sanitizeStringMap(raw.Auras),
		EquippedAura = sanitizeString(raw.EquippedAura),
		PityCounter = sanitizeNonNegInt(raw.PityCounter, 0),
		Mastery = mastery,
		Quests = sanitizeQuests(raw.Quests),
		LoginStreak = sanitizeLoginStreak(raw.LoginStreak),
	}
end

function ProfileSchema.validateCurrencyDelta(current: number, delta: number): (boolean, number)
	if typeof(current) ~= "number" or typeof(delta) ~= "number" then
		return false, 0
	end
	if current ~= current or delta ~= delta then
		return false, 0
	end
	if current == math.huge or current == -math.huge or delta == math.huge or delta == -math.huge then
		return false, current
	end
	if current < 0 then
		return false, 0
	end
	local nextBalance = current + delta
	if nextBalance ~= nextBalance or nextBalance < 0 then
		return false, current
	end
	return true, nextBalance
end

table.freeze(RUNE_TIERS)
return table.freeze(ProfileSchema)
