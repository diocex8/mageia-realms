--!strict
-- Pruebas unitarias en Lune de OwnerAdminRules: autorización estricta y whitelist de comandos.
local OwnerAdminRules = require("../../src/Shared/Logic/OwnerAdminRules")

local function assertEq(actual: any, expected: any, label: string): ()
	assert(actual == expected, string.format("%s: expected %s got %s", label, tostring(expected), tostring(actual)))
end

-- 1. Autorización: Studio permitido, Owner ID permitido, CreatorId permitido, terceros bloqueados.
assertEq(OwnerAdminRules.isAuthorized(0, 0, true), true, "Studio always authorized")
assertEq(OwnerAdminRules.isAuthorized(11951841447, 0, false), true, "Hardcoded owner authorized in live")
assertEq(OwnerAdminRules.isAuthorized(555123, 555123, false), true, "Place creator authorized in live")
assertEq(OwnerAdminRules.isAuthorized(999999, 555123, false), false, "Random player rejected")
assertEq(OwnerAdminRules.isAuthorized(-1, 555123, false), false, "Negative userId rejected")
assertEq(OwnerAdminRules.isAuthorized(0 / 0, 555123, false), false, "NaN userId rejected")
assertEq(OwnerAdminRules.isAuthorized("11951841447", 555123, false), false, "String userId rejected")

-- 2. Validación de comandos y elementos
local okUnlock = OwnerAdminRules.validateCommand("UnlockAllElements", nil)
assertEq(okUnlock, true, "UnlockAllElements valid")
local okEquip = OwnerAdminRules.validateCommand("EquipElement", "Storm")
assertEq(okEquip, true, "EquipElement Storm valid")
local badEquip = OwnerAdminRules.validateCommand("EquipElement", "FakeElement")
assertEq(badEquip, false, "EquipElement invalid element rejected")
local badAction = OwnerAdminRules.validateCommand("DropDatabase", nil)
assertEq(badAction, false, "Unknown action rejected")

-- 3. Escalado paso a paso de rangos de Maestría (1 -> 10 -> 20 -> 35 -> 50 -> reset 1)
assertEq(OwnerAdminRules.nextMasteryRankXp(1), 900, "Step 1 -> Lv.10")
assertEq(OwnerAdminRules.nextMasteryRankXp(10), 1900, "Step 10 -> Lv.20")
assertEq(OwnerAdminRules.nextMasteryRankXp(20), 3400, "Step 20 -> Lv.35")
assertEq(OwnerAdminRules.nextMasteryRankXp(35), 4900, "Step 35 -> Lv.50")
assertEq(OwnerAdminRules.nextMasteryRankXp(50), 0, "Step 50 wraps to Lv.1")

print("[PASS] m65_owner_admin.spec.luau (16/16 assertions)")
