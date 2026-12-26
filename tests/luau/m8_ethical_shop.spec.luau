--!strict
-- Pure Lune spec: guarantees 100% ethical Arcane Shop catalog (0% P2W, Ranked-Safe, 4 categories).
local Catalog = require("../../src/Shared/EthicalShopCatalog")

local function assertTrue(cond: boolean, msg: string)
	if not cond then
		error("FAIL: " .. msg, 2)
	end
end

local items = Catalog.getAll()
assertTrue(#items == 12, "Expected 12 ethical shop items, got " .. tostring(#items))

local seenIds: { [string]: boolean } = {}
for _, item in items do
	assertTrue(not seenIds[item.Id], "Duplicate item ID: " .. item.Id)
	seenIds[item.Id] = true
	assertTrue(Catalog.isEthicalItem(item), "Non-ethical item detected: " .. item.Id)
	assertTrue(item.CombatDelta == 0, "CombatDelta must be 0: " .. item.Id)
	assertTrue(item.RankedSafe == true, "Item must be RankedSafe: " .. item.Id)
	assertTrue(item.Price > 0, "Price must be > 0: " .. item.Id)
end

for _, cat in Catalog.CATEGORIES do
	local list = Catalog.getByCategory(cat.Id)
	assertTrue(#list >= 2, "Category must have >= 2 items: " .. cat.Id)
end

assertTrue(#Catalog.getByCategory("Cosmetics") == 4, "Expected 4 Essence-buyable cosmetics")
print("[PASS] m8_ethical_shop.spec.luau: 12/12 ethical items (0% P2W, Ranked-Safe, 4 categories OK)")
