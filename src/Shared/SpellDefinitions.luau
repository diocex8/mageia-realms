--!strict
-- Catálogo declarativo de hechizos. El servidor lee SIEMPRE desde aquí.

local Spells = {}

Spells.Fire_1 = {
	Slot = 1,
	ManaCost = 10,
	Cooldown = 1.2,
	Damage = 18,
	Windup = 0.18,
	Range = 120,
	Element = "Fire",
	Name = "Bola de Fuego",
}

Spells.Fire_2 = {
	Slot = 2,
	ManaCost = 22,
	Cooldown = 5.0,
	Damage = 32,
	Windup = 0.42,
	Range = 90,
	Element = "Fire",
	Name = "Explosión solar",
}

Spells.Fire_3 = {
	Slot = 3,
	ManaCost = 16,
	Cooldown = 6.5,
	Damage = 8,
	Windup = 0.12,
	Range = 70,
	Element = "Fire",
	Name = "Propulsión ígnea",
}

Spells.Fire_4 = {
	Slot = 4,
	ManaCost = 18,
	Cooldown = 9.0,
	Damage = 14,
	Windup = 0.30,
	Range = 60,
	Element = "Fire",
	Name = "Barrera de brasas",
}

Spells.Fire_5 = {
	Slot = 5,
	ManaCost = 45,
	Cooldown = 28.0,
	Damage = 68,
	Windup = 0.85,
	Range = 140,
	Element = "Fire",
	Name = "Meteoro arcano",
}

Spells.Lightning_1 = {
	Slot = 1,
	ManaCost = 11,
	Cooldown = 1.0,
	Damage = 16,
	Windup = 0.12,
	Range = 130,
	Element = "Lightning",
	Name = "Chispa eléctrica",
}

Spells.Lightning_2 = {
	Slot = 2,
	ManaCost = 24,
	Cooldown = 5.5,
	Damage = 30,
	Windup = 0.34,
	Range = 100,
	Element = "Lightning",
	Name = "Cadena de rayos",
}

Spells.Lightning_3 = {
	Slot = 3,
	ManaCost = 15,
	Cooldown = 7.0,
	Damage = 10,
	Windup = 0.10,
	Range = 85,
	Element = "Lightning",
	Name = "Salto relámpago",
}

Spells.Lightning_4 = {
	Slot = 4,
	ManaCost = 20,
	Cooldown = 10.0,
	Damage = 12,
	Windup = 0.24,
	Range = 65,
	Element = "Lightning",
	Name = "Estasis eléctrica",
}

Spells.Lightning_5 = {
	Slot = 5,
	ManaCost = 48,
	Cooldown = 30.0,
	Damage = 72,
	Windup = 0.70,
	Range = 150,
	Element = "Lightning",
	Name = "Tormenta definitiva",
}

return Spells
