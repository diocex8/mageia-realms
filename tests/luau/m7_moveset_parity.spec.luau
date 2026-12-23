--!strict
-- Suite Lune de Paridad de los 7 Movesets Únicos M7 (`lune run tests/luau/m7_moveset_parity.spec.luau`).
local ElementRegistry = require("../../src/Shared/ElementRegistry")
local MovesetConfig = require("../../src/Shared/MovesetConfig")
local ElementCatalogV1 = require("../../src/Shared/ElementCatalogV1")
local SpellCombatProfile = require("../../src/Shared/SpellCombatProfile")
local MasteryFusionMath = require("../../src/Shared/Logic/MasteryFusionMath")
local CombatBalanceMath = require("../../src/Shared/Logic/CombatBalanceMath")

local FIRE_BASELINE_DPS = 26.87 -- Fire_1..5 con nuevos roles M7

-- 1. Todos los 7 elementos tienen exactamente 4 golpes M1 con finisher en el 4º
local elements = ElementRegistry.getElementIds()
assert(#elements == 7, "ElementRegistry debe declarar exactamente 7 elementos")

local seenM1Signatures: { [string]: string } = {}
local seenPatterns: { [string]: string } = {}
local expectedRoles = { "Poke", "GapCloser", "ZoneAoE", "GuardBreak", "Ultimate" }

for _, elem in elements do
	local chain = ElementRegistry.getM1Chain(elem)
	assert(#chain == 4, elem .. " debe tener exactamente 4 golpes M1")
	assert(chain[4].isFinisher == true, elem .. " M1_4 debe ser finisher")
	assert(chain[1].isFinisher == false and chain[2].isFinisher == false, elem .. " M1_1/2 no son finisher")

	-- Ningún par de elementos puede compartir la misma firma M1 (timing/alcance/daño/kb/vfxStyle)
	local parts: { string } = {}
	for step = 1, 4 do
		local hit = chain[step]
		parts[#parts + 1] = string.format(
			"%s:%d:%.1f:%.2f:%d:%d",
			hit.vfxStyle,
			hit.damage,
			hit.range,
			hit.cooldown,
			hit.knockback,
			hit.verticalLift
		)
	end
	local signature = table.concat(parts, "|")
	assert(
		seenM1Signatures[signature] == nil,
		elem .. " duplica firma M1 con " .. tostring(seenM1Signatures[signature])
	)
	seenM1Signatures[signature] = elem

	-- 2. Verificar roles [1]..[5], BreaksGuard en [4] y [5], y patrones únicos entre los 35 hechizos
	for slot = 1, 5 do
		local spellId = string.format("%s_%d", elem, slot)
		local meta = MovesetConfig.get(spellId)
		assert(meta.Role == expectedRoles[slot], spellId .. " rol inesperado: " .. tostring(meta.Role))
		if slot == 4 or slot == 5 then
			assert(meta.BreaksGuard == true and meta.PostureDamage >= 100, spellId .. " debe romper guardia")
		else
			assert(meta.BreaksGuard == false, spellId .. " no debe tener GuardBreak automático")
		end
		assert(seenPatterns[meta.Pattern] == nil, spellId .. " duplica patrón " .. meta.Pattern)
		seenPatterns[meta.Pattern] = spellId

		local prof = SpellCombatProfile.get(spellId)
		if slot == 4 then
			assert(
				prof.AnimationKey == "GuardBreak" and prof.Priority == "Action4",
				spellId .. " debe usar GuardBreak Action4"
			)
		elseif slot == 5 then
			assert(
				prof.AnimationKey == "Ultimate" and prof.Priority == "Action4",
				spellId .. " debe usar Ultimate Action4"
			)
		end
	end
end

-- 3. Balance ±10% real para todos los elementos V1 frente a Fire M7
for _, elem in { "Water", "Wind", "Ice", "Mist", "Storm" } do
	local kit = {}
	for slot = 1, 5 do
		table.insert(kit, ElementCatalogV1[string.format("%s_%d", elem, slot)])
	end
	local dps = MasteryFusionMath.computeKitSustainedDps(kit)
	assert(
		CombatBalanceMath.isWithinBalanceEnvelope(dps, FIRE_BASELINE_DPS, 0.10),
		string.format("Kit %s (DPS %.2f) fuera de ±10%% vs Fire (%.2f)", elem, dps, FIRE_BASELINE_DPS)
	)
end

-- 4. Progresión cíclica de M1 1->2->3->4->1 y reset tras pausa > 1.5s
local s1, d1 = ElementRegistry.resolveM1Step("Wind", 0, 10.0, 0.0)
local s2, d2 = ElementRegistry.resolveM1Step("Wind", s1, 10.25, 10.0)
local s3, _ = ElementRegistry.resolveM1Step("Wind", s2, 10.50, 10.25)
local s4, d4 = ElementRegistry.resolveM1Step("Wind", s3, 10.80, 10.50)
local s5, _ = ElementRegistry.resolveM1Step("Wind", s4, 11.20, 10.80)
local sReset, _ = ElementRegistry.resolveM1Step("Wind", 3, 14.0, 10.5)
assert(s1 == 1 and s2 == 2 and s3 == 3 and s4 == 4 and s5 == 1, "Cadena M1 debe ciclar 1->2->3->4->1")
assert(
	d4.isFinisher == true and d4.damage > d1.damage and d2.cooldown < 0.25,
	"Finisher Wind debe escalar y ser rápido"
)
assert(sReset == 1, "Pausa > 1.5s debe reiniciar M1 al golpe 1")

print("[PASS] m7_moveset_parity.spec.luau: 7/7 movesets únicos + M1 4-hits + DPS ±10% OK")
