--!strict
-- Servicio autoritativo de Hotbar Mix-and-Match y 3 Build Presets (ADR-005, reutiliza SelectElementRequest).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local PlayerDataService = require(script.Parent.PlayerDataService)

local LoadoutPresetService = {}

local MAX_SLOTS = 5
local MAX_PRESETS = 3
local activeLoadouts: { [number]: { string } } = {}

local function buildDefaultKit(element: string): { string }
	local kit: { string } = {}
	for slot = 1, MAX_SLOTS do
		kit[slot] = element .. "_" .. tostring(slot)
	end
	return kit
end

local function isValidInt(value: any, minVal: number, maxVal: number): boolean
	if typeof(value) ~= "number" or value ~= value or math.floor(value) ~= value then
		return false
	end
	return value >= minVal and value <= maxVal
end

local function checkSpellUnlocked(profile: any, spellId: any): (boolean, string?)
	if typeof(spellId) ~= "string" then
		return false, nil
	end
	local def = SpellDefinitions[spellId]
	if not def then
		return false, nil
	end
	if profile.UnlockedElements[def.Element] ~= true then
		return false, def.Element
	end
	return true, nil
end

local function cloneArray(list: { string }): { string }
	local copy: { string } = {}
	for index = 1, #list do
		copy[index] = list[index]
	end
	return copy
end

function LoadoutPresetService.getActiveLoadout(player: Player): { string }
	local existing = activeLoadouts[player.UserId]
	if existing and #existing == MAX_SLOTS then
		return cloneArray(existing)
	end
	local profile = PlayerDataService.getProfile(player)
	if profile then
		local slot = profile.BuildPresets.Slots[profile.BuildPresets.ActiveSlot]
		if slot and typeof(slot.Spells) == "table" and #slot.Spells == MAX_SLOTS then
			activeLoadouts[player.UserId] = cloneArray(slot.Spells)
			return cloneArray(slot.Spells)
		end
	end
	local fallback = buildDefaultKit("Fire")
	activeLoadouts[player.UserId] = fallback
	return cloneArray(fallback)
end

function LoadoutPresetService.getActivePresetIndex(player: Player): number
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return 1
	end
	return math.clamp(profile.BuildPresets.ActiveSlot or 1, 1, MAX_PRESETS)
end

function LoadoutPresetService.setFullElement(player: Player, elementId: string): { string }
	local kit = buildDefaultKit(elementId)
	activeLoadouts[player.UserId] = cloneArray(kit)
	PlayerDataService.saveBuildPreset(player, LoadoutPresetService.getActivePresetIndex(player), kit)
	return kit
end

local function handleEquipSlot(player: Player, profile: any, payload: any): (boolean, string?)
	if not isValidInt(payload.slotIndex, 1, MAX_SLOTS) then
		return false, nil
	end
	local allowed, lockedElem = checkSpellUnlocked(profile, payload.spellId)
	if not allowed then
		return false, lockedElem
	end
	local loadout = LoadoutPresetService.getActiveLoadout(player)
	loadout[payload.slotIndex] = payload.spellId
	activeLoadouts[player.UserId] = loadout
	PlayerDataService.saveBuildPreset(player, LoadoutPresetService.getActivePresetIndex(player), loadout)
	return true, nil
end

local function handleSavePreset(player: Player, profile: any, payload: any): (boolean, string?)
	if not isValidInt(payload.presetIndex, 1, MAX_PRESETS) then
		return false, nil
	end
	local rawSpells = typeof(payload.spells) == "table" and payload.spells
		or LoadoutPresetService.getActiveLoadout(player)
	if #rawSpells ~= MAX_SLOTS then
		return false, nil
	end
	local clean: { string } = {}
	for index = 1, MAX_SLOTS do
		local allowed, lockedElem = checkSpellUnlocked(profile, rawSpells[index])
		if not allowed then
			return false, lockedElem
		end
		clean[index] = rawSpells[index]
	end
	local prevActive = LoadoutPresetService.getActivePresetIndex(player)
	local ok = PlayerDataService.saveBuildPreset(player, payload.presetIndex, clean)
	profile.BuildPresets.ActiveSlot = prevActive
	return ok, nil
end

local function handleLoadPreset(player: Player, profile: any, payload: any): (boolean, string?)
	if not isValidInt(payload.presetIndex, 1, MAX_PRESETS) then
		return false, nil
	end
	local slot = profile.BuildPresets.Slots[payload.presetIndex]
	local candidate = (slot and typeof(slot.Spells) == "table" and #slot.Spells == MAX_SLOTS) and slot.Spells
		or buildDefaultKit("Fire")
	for index = 1, MAX_SLOTS do
		local allowed, lockedElem = checkSpellUnlocked(profile, candidate[index])
		if not allowed then
			return false, lockedElem
		end
	end
	profile.BuildPresets.ActiveSlot = payload.presetIndex
	activeLoadouts[player.UserId] = cloneArray(candidate)
	return true, nil
end

function LoadoutPresetService.handleAction(player: Player, payload: any): (boolean, string?)
	local profile = PlayerDataService.getProfile(player)
	if not profile or typeof(payload) ~= "table" or typeof(payload.action) ~= "string" then
		return false, nil
	end
	if payload.action == "EquipSlot" then
		return handleEquipSlot(player, profile, payload)
	elseif payload.action == "SavePreset" then
		return handleSavePreset(player, profile, payload)
	elseif payload.action == "LoadPreset" then
		return handleLoadPreset(player, profile, payload)
	end
	return false, nil
end

function LoadoutPresetService.clearPlayer(userId: number): ()
	activeLoadouts[userId] = nil
end

script.Destroying:Once(function()
	table.clear(activeLoadouts)
end)

return table.freeze(LoadoutPresetService)
