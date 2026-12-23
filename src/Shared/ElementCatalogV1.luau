--!strict
-- Catálogo V1 puro para Lune: 25 hechizos únicos ([1]Poke/[2]GapCloser/[3]ZoneAoE/[4]GuardBreak/[5]Ultimate).
local ElementCatalogV1 = {}

type KitRow = { any }

local function buildSpell(element: string, slot: number, raw: string)
	local f = string.split(raw, "|")
	local statusKind = f[10]
	local status: any = nil
	if statusKind ~= "" then
		status = { Kind = statusKind, Duration = tonumber(f[11]), Power = tonumber(f[12]) }
	end
	local delivery = f[7]
	return {
		Id = element .. "_" .. tostring(slot),
		Element = element,
		Slot = slot,
		Name = f[1],
		ManaCost = tonumber(f[2]),
		Cooldown = tonumber(f[3]),
		Damage = tonumber(f[4]),
		Windup = tonumber(f[5]),
		Range = tonumber(f[6]),
		Delivery = delivery,
		HitboxRadius = tonumber(f[8]),
		ProjectileSpeed = tonumber(f[9]),
		StatusEffect = status,
		KnockbackForce = tonumber(f[13]),
		Interruptible = f[14] == "1",
		BreaksGuard = (delivery == "GuardBreak" or delivery == "Ultimate"),
		Role = f[15],
		Pattern = f[16],
	}
end

-- Formato: Name|Mana|CD|Dmg|Windup|Range|Delivery|Radius|Speed|Status|Dur|Pow|KB|Int|Role|Pattern
local KITS: { [string]: { string } } = {
	Water = {
		"Tidal Crescent|12|1.15|17|0.14|122|Projectile|2.6|118|Wet|4|2|0|1|Poke|CrescentWide",
		"Riptide Surge|17|5.6|15|0.11|24|Dash|3.5|120|Wet|3|2|12|1|GapCloser|WaveSlide",
		"Whirlpool Vortex|24|6.4|28|0.34|92|AoE|9.0|0|Wet|5|4|-18|0|ZoneAoE|VortexPull",
		"Abyssal Geyser|20|8.8|21|0.24|64|GuardBreak|6.5|0|Wet|4|3|26|0|GuardBreak|GeyserLift",
		"Leviathan Maelstrom|46|28|67|0.78|140|Ultimate|13.0|60|Wet|6|6|40|0|Ultimate|TidalSpiral",
	},
	Wind = {
		"Gale Slash|12|1.2|18|0.11|132|Projectile|1.8|158||||0|1|Poke|DoubleCrescent",
		"Zephyr Blink-Step|15|5.0|14|0.08|28|Dash|3.2|155||||10|1|GapCloser|AeroFlank",
		"Tempest Cyclone|25|6.5|29|0.30|104|AoE|7.5|0|Stun|0.35|1|16|0|ZoneAoE|CycloneLift",
		"Vacuum Rend|20|8.5|21|0.22|72|GuardBreak|8.0|0||||24|0|GuardBreak|VacuumSlash",
		"Sovereign Hurricane|50|29|70|0.70|150|Ultimate|14.0|0|Stun|1.0|1|30|0|Ultimate|MultiSlashVortex",
	},
	Ice = {
		"Frost Shard Volley|13|1.25|18|0.18|120|Projectile|1.6|122|Freeze|1.4|2|0|1|Poke|Volley3",
		"Glacial Skate|17|5.8|16|0.13|25|Dash|3.4|118|Freeze|1.0|1|12|1|GapCloser|FrostGlide",
		"Permafrost Spires|25|6.4|30|0.38|90|AoE|9.0|0|Freeze|2.0|4|18|0|ZoneAoE|GroundSpikes",
		"Glacier Crush|21|9.0|22|0.28|62|GuardBreak|7.0|0|Freeze|1.4|3|22|0|GuardBreak|IceDrop",
		"Absolute Zero|47|27|67|0.84|138|Ultimate|13.0|55|Freeze|3.8|6|42|0|Ultimate|CryoImplode",
	},
	Mist = {
		"Phantom Needle|11|1.1|16|0.12|118|Projectile|1.4|145|Wet|5|2|0|1|Poke|StealthNeedle",
		"Mirage Shift|15|5.4|14|0.09|26|Dash|3.2|135||||8|1|GapCloser|CloneDash",
		"Shroud Domain|23|6.2|28|0.34|88|AoE|9.5|0|Wet|6|3|12|0|ZoneAoE|MistDome",
		"Vapor Rupture|20|8.8|20|0.23|66|GuardBreak|6.8|0|Wet|4|3|18|0|GuardBreak|Implosion",
		"Eclipse Veil|44|28|68|0.78|136|Ultimate|12.0|50|Wet|7|5|32|0|Ultimate|PhantomBarrage",
	},
	Storm = {
		"Squall Bolt|13|1.3|19|0.12|160|Projectile|1.4|135|Stun|0.22|1|0|1|Poke|AccelBolt",
		"Cyclone Charge|17|5.6|16|0.10|27|Dash|3.5|155|Stun|0.20|1|16|1|GapCloser|StormDrill",
		"Thunderhead Zone|27|6.4|30|0.32|108|AoE|8.5|0|Stun|0.45|1|14|0|ZoneAoE|StormCloud",
		"Maelstrom Breaker|22|9.0|22|0.24|70|GuardBreak|7.5|0|Stun|0.55|1|28|0|GuardBreak|CrossThunder",
		"Astral Tempest|52|30|72|0.74|155|Ultimate|14.5|0|Stun|1.2|1|36|0|Ultimate|TempestCataclysm",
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
	local sep = string.find(spellId, "_") :: number
	local element = string.sub(spellId, 1, sep - 1)
	local slot = tonumber(string.sub(spellId, sep + 1)) :: number
	ElementCatalogV1[spellId] = buildSpell(element, slot, KITS[element][slot])
end

return table.freeze(ElementCatalogV1)
