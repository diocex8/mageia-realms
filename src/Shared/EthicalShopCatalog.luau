--!strict
-- Catálogo puro de la Tienda Ética (ARCANE SHOP): 12 ítems 0% P2W, Ranked-Safe (puro para Lune).
local EthicalShopCatalog = {}

export type ShopCategory = "Cosmetics" | "Passes" | "SeasonPass" | "Gifting"
export type ShopCurrency = "Essences" | "Robux"
export type ShopItem = {
	Id: string,
	Name: string,
	Category: ShopCategory,
	Rarity: "Common" | "Rare" | "Epic" | "Mythic",
	Currency: ShopCurrency,
	Price: number,
	IconKind: "Emblem" | "Branch" | "Rarity" | "Currency",
	IconKey: string,
	Description: string,
	CombatDelta: number,
	RankedSafe: boolean,
	GamePassId: number,
	Slot: string,
}

EthicalShopCatalog.CATEGORIES = table.freeze({
	{ Id = "Cosmetics", Label = "COSMETICS" },
	{ Id = "Passes", Label = "PASSES & QOL" },
	{ Id = "SeasonPass", Label = "SEASON PASS" },
	{ Id = "Gifting", Label = "GIFTING" },
})

local function mk(id: string, name: string, meta: { any }, desc: string): ShopItem
	return table.freeze({
		Id = id,
		Name = name,
		Category = meta[1],
		Rarity = meta[2],
		Currency = meta[3],
		Price = meta[4],
		IconKind = meta[5],
		IconKey = meta[6],
		Description = desc,
		CombatDelta = 0,
		RankedSafe = true,
		GamePassId = 0,
		Slot = meta[7],
	}) :: any
end

local ITEMS: { ShopItem } = {
	mk(
		"Aura_SolarHalo",
		"Solar Halo Aura",
		{ "Cosmetics", "Epic", "Essences", 650, "Emblem", "Fire", "Aura" },
		"Rotating golden crown aura forged from solar embers. Pure visual prestige."
	),
	mk(
		"Circle_CelestialAstrolabe",
		"Celestial Circle Skin",
		{ "Cosmetics", "Rare", "Essences", 500, "Branch", "Tactical", "Circle" },
		"Engraves star-chart runes onto your cast telegraph circles. 0% combat stat."
	),
	mk(
		"Finisher_AstralCollapse",
		"Astral Collapse Finisher",
		{ "Cosmetics", "Mythic", "Essences", 900, "Rarity", "MYTHIC", "Finisher" },
		"Dramatic supernova KO burst with chime echo. Cosmetic effect only."
	),
	mk(
		"Title_ArcaneSovereign",
		"Arcane Sovereign Title",
		{ "Cosmetics", "Rare", "Essences", 400, "Rarity", "RARE", "Title" },
		"Gilded nameplate crest visible in the Sanctuary and Duel lobbies."
	),
	mk(
		"Pass_ExtraPresets",
		"Build Presets (3→5)",
		{ "Passes", "Rare", "Robux", 199, "Branch", "Kinetic", "Pass" },
		"Unlocks 2 extra loadout preset slots inside your Living Grimoire."
	),
	mk(
		"Pass_VIP",
		"Sanctuary VIP",
		{ "Passes", "Mythic", "Robux", 399, "Rarity", "MYTHIC", "Pass" },
		"Exclusive VIP crown aura, nameplate crest and daily cosmetic chest."
	),
	mk(
		"Pass_DoubleEssences",
		"2x Essences (Arena)",
		{ "Passes", "Epic", "Robux", 299, "Currency", "Essences", "Pass" },
		"Doubles Essences drops in casual Arena. Disabled in Ranked ladders."
	),
	mk(
		"Pass_DojoHost",
		"Private Dojo Tools",
		{ "Passes", "Rare", "Robux", 149, "Branch", "Offensive", "Pass" },
		"Practice dummy toggles, frame meter & custom duel rules in private lobbies."
	),
	mk(
		"Season_AwakeningPremium",
		"Season I: Awakening",
		{ "SeasonPass", "Mythic", "Robux", 349, "Emblem", "Storm", "Season" },
		"100% cosmetic reward track: 25 tiers of auras, titles & circle skins."
	),
	mk(
		"Season_TierSkip",
		"Season Tier Bundle (+5)",
		{ "SeasonPass", "Epic", "Robux", 99, "Currency", "Arcane", "Season" },
		"Advances 5 cosmetic tiers immediately on the Awakening track."
	),
	mk(
		"Gift_VIPPass",
		"Gift Sanctuary VIP",
		{ "Gifting", "Mythic", "Robux", 399, "Rarity", "EPIC", "Gift" },
		"Send a permanent Sanctuary VIP crest & aura pass directly to a friend."
	),
	mk(
		"Gift_ExtraPresets",
		"Gift Preset Slots",
		{ "Gifting", "Rare", "Robux", 199, "Branch", "Tactical", "Gift" },
		"Share 2 extra Grimoire loadout preset slots with a guildmate."
	),
}

local BY_ID: { [string]: ShopItem } = {}
for _, item in ITEMS do
	BY_ID[item.Id] = item
end
table.freeze(ITEMS)
table.freeze(BY_ID)

function EthicalShopCatalog.getAll(): { ShopItem }
	return ITEMS
end
function EthicalShopCatalog.getItem(itemId: string?): ShopItem?
	return itemId and BY_ID[itemId] or nil
end
function EthicalShopCatalog.getByCategory(category: string): { ShopItem }
	local out: { ShopItem } = {}
	for _, item in ITEMS do
		if item.Category == category then
			out[#out + 1] = item
		end
	end
	return out
end
function EthicalShopCatalog.isEthicalItem(item: ShopItem?): boolean
	return item ~= nil and item.CombatDelta == 0 and item.RankedSafe == true and item.Price > 0
end

return table.freeze(EthicalShopCatalog)
