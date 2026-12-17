--!strict
-- Registro único de assets externos. ForgeGUI solo aporta iconos PNG transparentes.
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
table.freeze(Assets.VFX)
table.freeze(Assets.Audio)
return table.freeze(Assets)
