--!strict
-- Registro único de assets externos (iconos, UI esculpida v1.1, Mesh VFX M3 y SliceCenters).
local Assets = {
	Icons = {
		Fire_1 = "rbxassetid://0",
		Fire_2 = "rbxassetid://0",
		Fire_3 = "rbxassetid://0",
		Fire_4 = "rbxassetid://0",
		Fire_5 = "rbxassetid://0",
		Lightning_1 = "rbxassetid://0",
		Lightning_2 = "rbxassetid://0",
		Lightning_3 = "rbxassetid://0",
		Lightning_4 = "rbxassetid://0",
		Lightning_5 = "rbxassetid://0",
	},
	UI = {
		RelicBarFrame = "rbxassetid://0",
		RelicBarDividerTick = "rbxassetid://0",
		RelicCrestMedallion = "rbxassetid://0",
		RelicSlotFrame = "rbxassetid://0",
		AstrolabeRingOuter = "rbxassetid://0",
		AstrolabeRingInner = "rbxassetid://0",
	},
	VFXMeshes = {
		FireProjectileCone = "rbxassetid://0",
		FireImpactRing = "rbxassetid://0",
		FirePillarCrown = "rbxassetid://0",
		LightningBoltArc = "rbxassetid://0",
		LightningImpactStar = "rbxassetid://0",
		LightningStaticRing = "rbxassetid://0",
	},
	SliceCenters = {
		RelicBar = Rect.new(142, 84, 882, 172),
		RelicSlot = Rect.new(134, 134, 378, 378),
	},
	VFX = {
		ImpactRing = "rbxassetid://0",
		SpellTrail = "rbxassetid://0",
	},
	Audio = {
		InterfaceClick = "rbxassetid://0",
		InterfaceError = "rbxassetid://0",
	},
}

function Assets.iconFor(spellId: string): string
	return Assets.Icons[spellId] or "rbxassetid://0"
end

table.freeze(Assets.Icons)
table.freeze(Assets.UI)
table.freeze(Assets.VFXMeshes)
table.freeze(Assets.SliceCenters)
table.freeze(Assets.VFX)
table.freeze(Assets.Audio)
return table.freeze(Assets)
