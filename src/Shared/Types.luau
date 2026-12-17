--!strict
-- Contratos compartidos entre servidor y cliente. Toda tabla pública es exportada.

export type ElementId = "Fire" | "Lightning" | "Water"
export type SpellSlot = 1 | 2 | 3 | 4 | 5
export type StatusKind = "Burn" | "Stun" | "Freeze" | "Knockback"

export type SpellDef = {
	Id: string,
	Element: ElementId,
	Slot: SpellSlot,
	Name: string,
	ManaCost: number,
	Cooldown: number,
	Damage: number,
	Windup: number,
	Range: number,
}

export type PlayerCombatState = {
	Mana: number,
	MaxMana: number,
	CooldownEnds: { [string]: number },
	Status: { [string]: number },
}

export type SpellRequest = {
	spellId: string,
	aimDirection: Vector3,
	clientTimestamp: number,
}

export type PhaseName = "Windup" | "Release" | "Travel" | "Impact"

return {}
