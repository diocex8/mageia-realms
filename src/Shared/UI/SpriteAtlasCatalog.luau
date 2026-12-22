--!strict
-- Catálogo de coordenadas UI Sprite Atlas 1024x1024 (celdas 128x128 con padding 8px -> 112x112).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)

local SpriteAtlasCatalog = {}
export type AtlasSpec = { uri: string, rectOffset: Vector2, rectSize: Vector2 }

local CELL_STRIDE, CELL_PAD = 128, 8
local CELL_SIZE = Vector2.new(112, 112)
local ELEM_COL: { [string]: number } = {
	Fire = 0,
	Water = 1,
	Wind = 2,
	Lightning = 3,
	Ice = 4,
	Mist = 5,
	Storm = 6,
}
local ECON_COL: { [string]: number } = {
	Essences = 0,
	Basic = 1,
	Intermediate = 2,
	Master = 3,
	Arcane = 4,
}
local BRANCH_COL: { [string]: number } = {
	Offensive = 0,
	Tactical = 1,
	Kinetic = 2,
}
local RARITY_COL: { [string]: number } = {
	COMMON = 0,
	RARE = 1,
	EPIC = 2,
	MYTHIC = 3,
}

local function makeCell(uri: string, col: number, row: number): AtlasSpec
	return table.freeze({
		uri = uri,
		rectOffset = Vector2.new(col * CELL_STRIDE + CELL_PAD, row * CELL_STRIDE + CELL_PAD),
		rectSize = CELL_SIZE,
	})
end

function SpriteAtlasCatalog.spell(spellId: string): AtlasSpec?
	local elem, slotStr = string.match(spellId, "^(%a+)_(%d+)$")
	local col = elem and ELEM_COL[elem] or nil
	local slotNum = slotStr and tonumber(slotStr) or nil
	if col == nil or slotNum == nil or slotNum < 1 or slotNum > 5 then
		return nil
	end
	return makeCell(AssetManifest.iconFor(spellId), col, slotNum - 1)
end

function SpriteAtlasCatalog.emblem(elementId: string): AtlasSpec?
	local col = ELEM_COL[elementId]
	if col == nil then
		return nil
	end
	return makeCell(AssetManifest.EconomyIcons.Essences, col, 0)
end

function SpriteAtlasCatalog.economy(key: string): AtlasSpec?
	local col = ECON_COL[key]
	if col == nil then
		return nil
	end
	return makeCell((AssetManifest.EconomyIcons :: any)[key] or "rbxassetid://0", col, 1)
end

function SpriteAtlasCatalog.branch(branchId: string): AtlasSpec?
	local col = BRANCH_COL[branchId]
	if col == nil then
		return nil
	end
	return makeCell(AssetManifest.EconomyIcons.Essences, col, 2)
end

function SpriteAtlasCatalog.rarity(rarityKey: string): AtlasSpec?
	local col = RARITY_COL[string.upper(rarityKey)]
	if col == nil then
		return nil
	end
	return makeCell(AssetManifest.EconomyIcons.Essences, col, 3)
end

return table.freeze(SpriteAtlasCatalog)
