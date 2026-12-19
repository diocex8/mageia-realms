--!strict
-- Catálogo V1 puro para Lune: 25 hechizos nuevos (Water/Wind/Ice/Mist/Storm × 5 slots).
-- Módulo determinista: solo tablas y Luau estándar, integrable en Lune sin servicios del motor.
local ElementCatalogV1 = {}

type KitRow = { any }

-- Orden de cada fila: Nombre, Maná, Cooldown, Daño, Windup, Alcance, Delivery,
-- Radio, Velocidad, Estado, Duración, Poder, Knockback, Interrumpible.
local function buildSpell(element: string, slot: number, row: KitRow)
	local status: any = nil
	if typeof(row[10]) == "string" then
		status = { Kind = row[10], Duration = row[11], Power = row[12] }
	end
	return {
		Id = element .. "_" .. tostring(slot),
		Element = element,
		Slot = slot,
		Name = row[1],
		ManaCost = row[2],
		Cooldown = row[3],
		Damage = row[4],
		Windup = row[5],
		Range = row[6],
		Delivery = row[7],
		HitboxRadius = row[8],
		ProjectileSpeed = row[9],
		StatusEffect = status,
		KnockbackForce = row[13],
		Interruptible = row[14],
	}
end

local KITS: { [string]: { KitRow } } = {
	Water = {
		{ "Tidal Dart", 12, 1.1, 17, 0.16, 120, "Projectile", 1.5, 110, "Wet", 4, 2, 0, true },
		{ "Rising Tide", 24, 5.0, 30, 0.40, 92, "AoE", 7, 0, "Wet", 5, 4, 18, false },
		{ "Wave Step", 16, 7.0, 9, 0.12, 75, "Dash", 2, 95, nil, nil, nil, 0, true },
		{ "Ripple Ward", 18, 10, 15, 0.28, 62, "Shield", 4, 0, "Wet", 3, 2, 8, true },
		{ "Abyssal Surge", 46, 28, 66, 0.80, 140, "Ultimate", 11, 60, "Wet", 6, 6, 40, false },
	},
	Wind = {
		{ "Gale Slash", 14, 1.3, 19, 0.14, 128, "Projectile", 1.2, 150, nil, nil, nil, 0, true },
		{ "Cyclone Rend", 26, 5.5, 34, 0.36, 105, "AoE", 6, 0, "Stun", 0.3, 1, 10, false },
		{ "Zephyr Step", 15, 6.0, 7, 0.10, 85, "Dash", 2, 140, nil, nil, nil, 0, true },
		{ "Air Barrier", 19, 8.5, 13, 0.22, 70, "Shield", 5, 0, nil, nil, nil, 12, true },
		{ "Tempest Howl", 50, 29, 70, 0.72, 150, "Ultimate", 13, 0, "Stun", 1, 1, 28, false },
	},
	Ice = {
		{ "Frost Shard", 13, 1.2, 17, 0.20, 118, "Projectile", 1.4, 115, "Freeze", 1.5, 2, 0, true },
		{ "Glacial Nova", 25, 4.8, 31, 0.46, 88, "AoE", 8, 0, "Freeze", 2, 4, 20, false },
		{ "Frost Step", 17, 6.5, 9, 0.14, 78, "Dash", 2, 100, nil, nil, nil, 0, true },
		{ "Ice Bulwark", 20, 9.0, 14, 0.32, 60, "Shield", 4, 0, "Freeze", 1, 2, 10, true },
		{ "Absolute Zero", 47, 27, 67, 0.88, 138, "Ultimate", 12, 55, "Freeze", 4, 6, 42, false },
	},
	Mist = {
		{ "Mist Veil", 11, 1.15, 16, 0.18, 110, "Projectile", 1.6, 105, "Wet", 5, 2, 0, true },
		{ "Veil Burst", 23, 4.8, 30, 0.44, 86, "AoE", 7, 0, "Wet", 6, 3, 14, false },
		{ "Mist Drift", 15, 6.0, 8, 0.11, 80, "Dash", 2, 120, nil, nil, nil, 0, true },
		{ "Veil Guard", 21, 9.5, 15, 0.26, 64, "Shield", 5, 0, "Wet", 3, 2, 8, true },
		{ "Dream Shroud", 44, 28, 68, 0.82, 136, "Ultimate", 10, 50, "Wet", 7, 5, 30, false },
	},
	Storm = {
		{ "Storm Bolt", 13, 1.4, 20, 0.13, 160, "Projectile", 1.1, 200, "Stun", 0.2, 1, 0, true },
		{ "Thunder Field", 27, 5.2, 33, 0.35, 108, "AoE", 6, 0, "Stun", 0.5, 1, 12, false },
		{ "Storm Step", 16, 6.5, 8, 0.09, 150, "Dash", 2, 165, nil, nil, nil, 0, true },
		{ "Static Aegis", 22, 10, 16, 0.25, 68, "Shield", 5, 0, "Stun", 0.6, 1, 14, true },
		{ "Thundercataclysm", 52, 30, 72, 0.75, 155, "Ultimate", 14, 0, "Stun", 1.2, 1, 34, false },
	},
}

local SPELL_IDS = table.freeze({
	"Water_1",
	"Water_2",
	"Water_3",
	"Water_4",
	"Water_5",
	"Wind_1",
	"Wind_2",
	"Wind_3",
	"Wind_4",
	"Wind_5",
	"Ice_1",
	"Ice_2",
	"Ice_3",
	"Ice_4",
	"Ice_5",
	"Mist_1",
	"Mist_2",
	"Mist_3",
	"Mist_4",
	"Mist_5",
	"Storm_1",
	"Storm_2",
	"Storm_3",
	"Storm_4",
	"Storm_5",
})

for _, spellId in SPELL_IDS do
	local separator = string.find(spellId, "_") :: number
	local element = string.sub(spellId, 1, separator - 1)
	local slot = tonumber(string.sub(spellId, separator + 1)) :: number
	ElementCatalogV1[spellId] = buildSpell(element, slot, KITS[element][slot])
end

return table.freeze(ElementCatalogV1)
