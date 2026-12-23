--!strict
-- Catálogo declarativo de hechizos (35/35). El servidor lee SIEMPRE desde aquí.
local Types = require(script.Parent.Types)
local ElementCatalogV1 = require(script.Parent.ElementCatalogV1)

local Spells: { [string]: Types.SpellDef } = {}

-- Catálogo V1: 25 hechizos explícitos para auditoría estática de paridad (35/35).
Spells.Water_1 = ElementCatalogV1.Water_1
Spells.Water_2 = ElementCatalogV1.Water_2
Spells.Water_3 = ElementCatalogV1.Water_3
Spells.Water_4 = ElementCatalogV1.Water_4
Spells.Water_5 = ElementCatalogV1.Water_5
Spells.Wind_1 = ElementCatalogV1.Wind_1
Spells.Wind_2 = ElementCatalogV1.Wind_2
Spells.Wind_3 = ElementCatalogV1.Wind_3
Spells.Wind_4 = ElementCatalogV1.Wind_4
Spells.Wind_5 = ElementCatalogV1.Wind_5
Spells.Ice_1 = ElementCatalogV1.Ice_1
Spells.Ice_2 = ElementCatalogV1.Ice_2
Spells.Ice_3 = ElementCatalogV1.Ice_3
Spells.Ice_4 = ElementCatalogV1.Ice_4
Spells.Ice_5 = ElementCatalogV1.Ice_5
Spells.Mist_1 = ElementCatalogV1.Mist_1
Spells.Mist_2 = ElementCatalogV1.Mist_2
Spells.Mist_3 = ElementCatalogV1.Mist_3
Spells.Mist_4 = ElementCatalogV1.Mist_4
Spells.Mist_5 = ElementCatalogV1.Mist_5
Spells.Storm_1 = ElementCatalogV1.Storm_1
Spells.Storm_2 = ElementCatalogV1.Storm_2
Spells.Storm_3 = ElementCatalogV1.Storm_3
Spells.Storm_4 = ElementCatalogV1.Storm_4
Spells.Storm_5 = ElementCatalogV1.Storm_5

local function parseStatus(f: { string }): Types.StatusSpec?
	if f[10] == "" then
		return nil
	end
	return { Kind = f[10] :: Types.StatusKind, Duration = tonumber(f[11]) or 0, Power = tonumber(f[12]) or 0 }
end

local function buildCore(element: Types.ElementId, slot: number, raw: string): Types.SpellDef
	local f = string.split(raw, "|")
	local delivery = f[7] :: Types.DeliveryKind
	return {
		Id = element .. "_" .. tostring(slot),
		Element = element,
		Slot = slot,
		Name = f[1],
		ManaCost = tonumber(f[2]) or 0,
		Cooldown = tonumber(f[3]) or 0,
		Damage = tonumber(f[4]) or 0,
		Windup = tonumber(f[5]) or 0,
		Range = tonumber(f[6]) or 0,
		Delivery = delivery,
		HitboxRadius = tonumber(f[8]) or 0,
		ProjectileSpeed = tonumber(f[9]) or 0,
		StatusEffect = parseStatus(f),
		KnockbackForce = tonumber(f[13]) or 0,
		Interruptible = f[14] == "1",
		BreaksGuard = (delivery == "GuardBreak" or delivery == "Ultimate"),
		Role = f[15],
		Pattern = f[16],
	}
end

Spells.Fire_1 = buildCore("Fire", 1, "Ember Lance|10|1.2|18|0.14|122|Projectile|1.6|132|Burn|3|4|0|1|Poke|SingleBolt")
Spells.Fire_2 = buildCore("Fire", 2, "Blazing Rush|16|5.4|15|0.10|26|Dash|3.5|130|Burn|2.5|4|14|1|GapCloser|SpiralRush")
Spells.Fire_3 = buildCore("Fire", 3, "Cinder Ring|24|6.2|29|0.36|92|AoE|8.5|0|Burn|4|6|24|0|ZoneAoE|LavaRing")
Spells.Fire_4 =
	buildCore("Fire", 4, "Pyroclasm Breaker|20|8.6|21|0.24|64|GuardBreak|7.0|0|Burn|3|5|24|0|GuardBreak|SlamCrater")
Spells.Fire_5 =
	buildCore("Fire", 5, "Solar Cataclysm|45|28.0|68|0.80|140|Ultimate|13.0|60|Burn|5|8|45|0|Ultimate|MeteorFall")

Spells.Lightning_1 =
	buildCore("Lightning", 1, "Volt Spear|11|1.1|16|0.10|138|Projectile|1.4|180|Stun|0.25|1|0|1|Poke|BeamRay")
Spells.Lightning_2 =
	buildCore("Lightning", 2, "Thunder Flash|16|5.2|14|0.08|28|Dash|3.2|165|Stun|0.22|1|10|1|GapCloser|ArcBlink")
Spells.Lightning_3 =
	buildCore("Lightning", 3, "Tesla Field|24|6.2|28|0.30|100|AoE|8.0|0|Stun|0.4|1|12|0|ZoneAoE|ShockNodes")
Spells.Lightning_4 =
	buildCore("Lightning", 4, "Fulminate Palm|20|8.8|21|0.21|64|GuardBreak|6.5|0|Stun|0.55|1|20|0|GuardBreak|ArcPalm")
Spells.Lightning_5 =
	buildCore("Lightning", 5, "Judgment Rail|48|30.0|72|0.70|150|Ultimate|14.0|0|Stun|1.0|1|30|0|Ultimate|SkyRail")

return table.freeze(Spells)
