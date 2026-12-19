--!strict
-- Catálogo declarativo de hechizos. El servidor lee SIEMPRE desde aquí.
local Types = require(script.Parent.Types)
local ElementCatalogV1 = require(script.Parent.ElementCatalogV1)

local Spells: { [string]: Types.SpellDef } = {}

-- Catálogo V1: 25 hechizos puros inyectados antes de congelar (35 en 7 kits).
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

Spells.Fire_1 = {
	Id = "Fire_1",
	Element = "Fire",
	Slot = 1,
	Name = "Fireball",
	ManaCost = 10,
	Cooldown = 1.2,
	Damage = 18,
	Windup = 0.18,
	Range = 120,
	Delivery = "Projectile",
	HitboxRadius = 1.5,
	ProjectileSpeed = 120,
	StatusEffect = { Kind = "Burn", Duration = 3, Power = 4 },
	KnockbackForce = 0,
	Interruptible = true,
}

Spells.Fire_2 = {
	Id = "Fire_2",
	Element = "Fire",
	Slot = 2,
	Name = "Solar Burst",
	ManaCost = 22,
	Cooldown = 5.0,
	Damage = 32,
	Windup = 0.42,
	Range = 90,
	Delivery = "AoE",
	HitboxRadius = 8,
	ProjectileSpeed = 0,
	StatusEffect = { Kind = "Burn", Duration = 4, Power = 6 },
	KnockbackForce = 25,
	Interruptible = false,
}

Spells.Fire_3 = {
	Id = "Fire_3",
	Element = "Fire",
	Slot = 3,
	Name = "Ember Dash",
	ManaCost = 16,
	Cooldown = 6.5,
	Damage = 8,
	Windup = 0.12,
	Range = 70,
	Delivery = "Dash",
	HitboxRadius = 2,
	ProjectileSpeed = 90,
	KnockbackForce = 0,
	Interruptible = true,
}

Spells.Fire_4 = {
	Id = "Fire_4",
	Element = "Fire",
	Slot = 4,
	Name = "Ember Ward",
	ManaCost = 18,
	Cooldown = 9.0,
	Damage = 14,
	Windup = 0.30,
	Range = 60,
	Delivery = "Shield",
	HitboxRadius = 4,
	ProjectileSpeed = 0,
	StatusEffect = { Kind = "Burn", Duration = 2, Power = 3 },
	KnockbackForce = 10,
	Interruptible = true,
}

Spells.Fire_5 = {
	Id = "Fire_5",
	Element = "Fire",
	Slot = 5,
	Name = "Arcane Meteor",
	ManaCost = 45,
	Cooldown = 28.0,
	Damage = 68,
	Windup = 0.85,
	Range = 140,
	Delivery = "Ultimate",
	HitboxRadius = 12,
	ProjectileSpeed = 60,
	StatusEffect = { Kind = "Burn", Duration = 5, Power = 8 },
	KnockbackForce = 45,
	Interruptible = false,
}

Spells.Lightning_1 = {
	Id = "Lightning_1",
	Element = "Lightning",
	Slot = 1,
	Name = "Spark",
	ManaCost = 11,
	Cooldown = 1.0,
	Damage = 16,
	Windup = 0.12,
	Range = 130,
	Delivery = "Projectile",
	HitboxRadius = 1,
	ProjectileSpeed = 180,
	StatusEffect = { Kind = "Stun", Duration = 0.25, Power = 1 },
	KnockbackForce = 0,
	Interruptible = true,
}

Spells.Lightning_2 = {
	Id = "Lightning_2",
	Element = "Lightning",
	Slot = 2,
	Name = "Chain Lightning",
	ManaCost = 24,
	Cooldown = 5.5,
	Damage = 30,
	Windup = 0.34,
	Range = 100,
	Delivery = "AoE",
	HitboxRadius = 6,
	ProjectileSpeed = 0,
	StatusEffect = { Kind = "Stun", Duration = 0.4, Power = 1 },
	KnockbackForce = 8,
	Interruptible = false,
}

Spells.Lightning_3 = {
	Id = "Lightning_3",
	Element = "Lightning",
	Slot = 3,
	Name = "Bolt Step",
	ManaCost = 15,
	Cooldown = 7.0,
	Damage = 10,
	Windup = 0.10,
	Range = 85,
	Delivery = "Dash",
	HitboxRadius = 2,
	ProjectileSpeed = 140,
	KnockbackForce = 0,
	Interruptible = true,
}

Spells.Lightning_4 = {
	Id = "Lightning_4",
	Element = "Lightning",
	Slot = 4,
	Name = "Static Field",
	ManaCost = 20,
	Cooldown = 10.0,
	Damage = 12,
	Windup = 0.24,
	Range = 65,
	Delivery = "Shield",
	HitboxRadius = 5,
	ProjectileSpeed = 0,
	StatusEffect = { Kind = "Stun", Duration = 0.6, Power = 1 },
	KnockbackForce = 12,
	Interruptible = true,
}

Spells.Lightning_5 = {
	Id = "Lightning_5",
	Element = "Lightning",
	Slot = 5,
	Name = "Storm Verdict",
	ManaCost = 48,
	Cooldown = 30.0,
	Damage = 72,
	Windup = 0.70,
	Range = 150,
	Delivery = "Ultimate",
	HitboxRadius = 14,
	ProjectileSpeed = 0,
	StatusEffect = { Kind = "Stun", Duration = 1.0, Power = 1 },
	KnockbackForce = 30,
	Interruptible = false,
}

return table.freeze(Spells)
