--!strict
-- Pure Lune spec: verifies 7/7 unique Living Grimoire element chapters & ancestral textures.
local Themes = require("../../src/Shared/GrimoireElementThemes")

local function assertTrue(cond: boolean, msg: string)
	if not cond then
		error("FAIL: " .. msg, 2)
	end
end

local function isRealUri(uri: string): boolean
	return type(uri) == "string" and string.sub(uri, 1, 13) == "rbxassetid://" and uri ~= "rbxassetid://0"
end

assertTrue(isRealUri(Themes.CoverTexture), "CoverTexture must be real rbxassetid")
assertTrue(isRealUri(Themes.ParchmentTexture), "ParchmentTexture must be real rbxassetid")
assertTrue(isRealUri(Themes.OpenBookTexture), "OpenBookTexture must be real rbxassetid")
assertTrue(isRealUri(Themes.TurningLeafTexture), "TurningLeafTexture must be real rbxassetid")
assertTrue(#Themes.ELEMENT_ORDER == 7, "Expected 7 element pages")

local seenNum, seenTitle, seenSchool, seenLore, seenAff = {}, {}, {}, {}, {}
for i, elem in Themes.ELEMENT_ORDER do
	local t = Themes.get(elem)
	assertTrue(t.Element == elem, "Element mismatch for " .. elem)
	assertTrue(Themes.indexOf(elem) == i, "indexOf mismatch for " .. elem)
	assertTrue(Themes.byIndex(i) == elem, "byIndex mismatch for " .. elem)
	assertTrue(not seenNum[t.PageNum], "Duplicate PageNum " .. t.PageNum)
	assertTrue(not seenTitle[t.CodexTitle], "Duplicate CodexTitle " .. t.CodexTitle)
	assertTrue(not seenSchool[t.SchoolTag], "Duplicate SchoolTag " .. t.SchoolTag)
	assertTrue(not seenLore[t.LoreQuote], "Duplicate LoreQuote " .. t.LoreQuote)
	assertTrue(not seenAff[t.AffinityTag], "Duplicate AffinityTag " .. t.AffinityTag)
	seenNum[t.PageNum], seenTitle[t.CodexTitle], seenSchool[t.SchoolTag] = true, true, true
	seenLore[t.LoreQuote], seenAff[t.AffinityTag] = true, true
end

assertTrue(Themes.byIndex(0) == "Storm", "Wrap-around prev from I should hit VII (Storm)")
assertTrue(Themes.byIndex(8) == "Fire", "Wrap-around next from VII should hit I (Fire)")
print("[PASS] m8_living_grimoire.spec.luau: 7/7 unique chapters I..VII + ancestral textures OK")
