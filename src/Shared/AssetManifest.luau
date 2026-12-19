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
		Water_1 = "rbxassetid://0",
		Water_2 = "rbxassetid://0",
		Water_3 = "rbxassetid://0",
		Water_4 = "rbxassetid://0",
		Water_5 = "rbxassetid://0",
		Wind_1 = "rbxassetid://0",
		Wind_2 = "rbxassetid://0",
		Wind_3 = "rbxassetid://0",
		Wind_4 = "rbxassetid://0",
		Wind_5 = "rbxassetid://0",
		Ice_1 = "rbxassetid://0",
		Ice_2 = "rbxassetid://0",
		Ice_3 = "rbxassetid://0",
		Ice_4 = "rbxassetid://0",
		Ice_5 = "rbxassetid://0",
		Mist_1 = "rbxassetid://0",
		Mist_2 = "rbxassetid://0",
		Mist_3 = "rbxassetid://0",
		Mist_4 = "rbxassetid://0",
		Mist_5 = "rbxassetid://0",
		Storm_1 = "rbxassetid://0",
		Storm_2 = "rbxassetid://0",
		Storm_3 = "rbxassetid://0",
		Storm_4 = "rbxassetid://0",
		Storm_5 = "rbxassetid://0",
	},
	UI = {
		RelicBarFrame = "rbxassetid://128682334475650",
		RelicBarDividerTick = "rbxassetid://125787560748351",
		RelicCrestMedallion = "rbxassetid://121634741868968",
		RelicSlotFrame = "rbxassetid://80198030375493",
		AstrolabeRingOuter = "rbxassetid://134149381011858",
		AstrolabeRingInner = "rbxassetid://130805647525490",
	},
	VFXMeshes = {
		FireProjectileCone = "rbxassetid://101397643834513",
		FireImpactRing = "rbxassetid://123162290471274",
		FirePillarCrown = "rbxassetid://102157701246488",
		LightningBoltArc = "rbxassetid://129107836398561",
		LightningImpactStar = "rbxassetid://139235951063177",
		LightningStaticRing = "rbxassetid://84103688410863",
		WaterWaveCrescent = "rbxassetid://135522902165933",
		WaterVortexRing = "rbxassetid://92610508347864",
		WaterGeyserColumn = "rbxassetid://101761464350141",
		WindSlashArc = "rbxassetid://134325586488121",
		WindTornadoRibbon = "rbxassetid://92360086481358",
		WindGustRing = "rbxassetid://78991081747644",
		IceShardCluster = "rbxassetid://88423853273695",
		IceFrostRing = "rbxassetid://85215284428394",
		MistVeilRibbon = "rbxassetid://90559925897818",
		StormCycloneFunnel = "rbxassetid://102260108270628",
		StormBoltTrident = "rbxassetid://127038767385516",
		StormThunderRing = "rbxassetid://107729792154221",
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
	Animations = {
		M1_1 = "rbxassetid://0",
		M1_2 = "rbxassetid://0",
		M1_3 = "rbxassetid://0",
		Cast_Light = "rbxassetid://0",
		Cast_Heavy = "rbxassetid://0",
		Ultimate = "rbxassetid://0",
		Dash = "rbxassetid://0",
		AirStep = "rbxassetid://0",
		Slide = "rbxassetid://0",
		Guard = "rbxassetid://0",
		Evasive = "rbxassetid://0",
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
table.freeze(Assets.Animations)
return table.freeze(Assets)
