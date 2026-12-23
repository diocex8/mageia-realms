--!strict
-- Contratos compartidos entre servidor y cliente. Toda tabla pública es exportada.
-- Naming convention: inglés (camelCase / PascalCase), comentarios en español.

export type ElementId = "Fire" | "Water" | "Wind" | "Lightning" | "Ice" | "Mist" | "Storm"
export type SpellSlot = number -- 1..5, validado en servidor
export type DeliveryKind = "Projectile" | "AoE" | "Dash" | "Shield" | "GuardBreak" | "Ultimate"
export type StatusKind = "Burn" | "Stun" | "Freeze" | "Knockback" | "Wet"
export type PhaseName = "Windup" | "Release" | "Travel" | "Impact" | "Interrupted"

export type StatusSpec = {
	Kind: StatusKind,
	Duration: number,
	Power: number,
}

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
	Delivery: DeliveryKind,
	HitboxRadius: number,
	ProjectileSpeed: number,
	StatusEffect: StatusSpec?,
	KnockbackForce: number,
	Interruptible: boolean,
	BreaksGuard: boolean?,
	Pattern: string?,
	Role: string?,
}

export type PlayerCombatState = {
	Mana: number,
	MaxMana: number,
	CooldownEnds: { [string]: number },
	Status: { [string]: number },
}

export type CastSpellRequest = {
	spellId: string,
	aimDirection: Vector3,
	clientTimestamp: number,
	castId: string,
}

export type SelectElementRequest = {
	elementId: ElementId,
}

export type CombatStateSnapshot = {
	mana: number,
	maxMana: number,
	cooldownEnds: { [string]: number },
	statuses: { [string]: number },
}

export type SpellVFXEvent = {
	castId: string,
	spellId: string,
	phase: PhaseName,
	origin: Vector3,
	aimDirection: Vector3,
}

return {}
