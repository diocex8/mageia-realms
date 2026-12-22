--!strict
-- Registro único de assets externos (iconos, UI v1.1, Mesh VFX, Flipbooks 4x4, Arena 3D y Animaciones R15).
local function makePhaseMap()
	return table.freeze({
		Windup = "rbxassetid://0",
		Release = "rbxassetid://0",
		Travel = "rbxassetid://0",
		Impact = "rbxassetid://0",
	})
end

local Assets = {
	Icons = {
		Fire_1 = "rbxassetid://129463690070999",
		Fire_2 = "rbxassetid://129463690070999",
		Fire_3 = "rbxassetid://129463690070999",
		Fire_4 = "rbxassetid://129463690070999",
		Fire_5 = "rbxassetid://129463690070999",
		Lightning_1 = "rbxassetid://129463690070999",
		Lightning_2 = "rbxassetid://129463690070999",
		Lightning_3 = "rbxassetid://129463690070999",
		Lightning_4 = "rbxassetid://129463690070999",
		Lightning_5 = "rbxassetid://129463690070999",
		Water_1 = "rbxassetid://129463690070999",
		Water_2 = "rbxassetid://129463690070999",
		Water_3 = "rbxassetid://129463690070999",
		Water_4 = "rbxassetid://129463690070999",
		Water_5 = "rbxassetid://129463690070999",
		Wind_1 = "rbxassetid://129463690070999",
		Wind_2 = "rbxassetid://129463690070999",
		Wind_3 = "rbxassetid://129463690070999",
		Wind_4 = "rbxassetid://129463690070999",
		Wind_5 = "rbxassetid://129463690070999",
		Ice_1 = "rbxassetid://129463690070999",
		Ice_2 = "rbxassetid://129463690070999",
		Ice_3 = "rbxassetid://129463690070999",
		Ice_4 = "rbxassetid://129463690070999",
		Ice_5 = "rbxassetid://129463690070999",
		Mist_1 = "rbxassetid://129463690070999",
		Mist_2 = "rbxassetid://129463690070999",
		Mist_3 = "rbxassetid://129463690070999",
		Mist_4 = "rbxassetid://129463690070999",
		Mist_5 = "rbxassetid://129463690070999",
		Storm_1 = "rbxassetid://129463690070999",
		Storm_2 = "rbxassetid://129463690070999",
		Storm_3 = "rbxassetid://129463690070999",
		Storm_4 = "rbxassetid://129463690070999",
		Storm_5 = "rbxassetid://129463690070999",
	},
	UI = {
		RelicBarFrame = "rbxassetid://128682334475650",
		RelicBarDividerTick = "rbxassetid://125787560748351",
		RelicCrestMedallion = "rbxassetid://121634741868968",
		RelicSlotFrame = "rbxassetid://80198030375493",
		AstrolabeRingOuter = "rbxassetid://134149381011858",
		AstrolabeRingInner = "rbxassetid://130805647525490",
		EndCapLeft = "rbxassetid://133100524894585",
		EndCapRight = "rbxassetid://126114040026279",
		OctagonMedallion = "rbxassetid://127389751744130",
		ArcaneCrestEmblem = "rbxassetid://103775929677273",
		ElementCoreSigil = "rbxassetid://77533961763073",
		LobbyLogoHalo = "rbxassetid://109256047837173",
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
		ImpactRing = "rbxassetid://80667439618563",
		SpellTrail = "rbxassetid://101067299834296",
		FlameBurst_4x4 = "rbxassetid://99958413897560",
		SmokePuff_4x4 = "rbxassetid://122869870604951",
		LightningArc_4x4 = "rbxassetid://117892073850885",
		WaterSplash_4x4 = "rbxassetid://138296677020630",
		WindSlash_4x4 = "rbxassetid://101067299834296",
		IceShatter_4x4 = "rbxassetid://130712794110769",
		MistCloud_4x4 = "rbxassetid://87255222918962",
		ArcaneImpact_4x4 = "rbxassetid://80667439618563",
	},
	Audio = {
		InterfaceClick = "rbxassetid://0",
		InterfaceError = "rbxassetid://0",
		BookFlip = "rbxassetid://0",
		CurrencyGain = "rbxassetid://0",
		LevelUp = "rbxassetid://0",
		Hit1 = "rbxassetid://0",
		Hit2 = "rbxassetid://0",
		Hit3 = "rbxassetid://0",
		Parry = "rbxassetid://0",
		ReturnMenu = "rbxassetid://0",
	},
	SpellPhases = {
		Fire = makePhaseMap(),
		Lightning = makePhaseMap(),
		Water = makePhaseMap(),
		Wind = makePhaseMap(),
		Ice = makePhaseMap(),
		Mist = makePhaseMap(),
		Storm = makePhaseMap(),
	},
	EconomyIcons = {
		Essences = "rbxassetid://112034677271961",
		Basic = "rbxassetid://112034677271961",
		Intermediate = "rbxassetid://112034677271961",
		Master = "rbxassetid://112034677271961",
		Arcane = "rbxassetid://112034677271961",
	},
	Wordmarks = {
		Title = "rbxassetid://100214286295745",
		Grimoire = "rbxassetid://0",
		FusionAltar = "rbxassetid://0",
		RuneForge = "rbxassetid://0",
	},
	ArenaProps = {
		TrimSheet = "rbxassetid://81901513064728",
		PillarRunic = "rbxassetid://92837758419368",
		ArchGateway = "rbxassetid://118606989750149",
		CentralAltar = "rbxassetid://124444498961559",
		PlatformRim = "rbxassetid://91712102043264",
		ArcaneGolemBody = "rbxassetid://118033166406867",
		ManaCrystalFaceted = "rbxassetid://124488959624571",
		GroundSlab_A = "rbxassetid://123501591530826",
		GroundSlab_B = "rbxassetid://120638688685339",
		GroundSlab_C = "rbxassetid://100671916884987",
	},
	Animations = {
		M1_1 = "rbxassetid://112299469412467",
		M1_2 = "rbxassetid://133478379076256",
		M1_3 = "rbxassetid://83530491000940",
		Cast_Light = "rbxassetid://105856761211576",
		Cast_Heavy = "rbxassetid://112269342596578",
		Ultimate = "rbxassetid://112716893512385",
		Dash = "rbxassetid://127577087870114",
		AirStep = "rbxassetid://132287263410589",
		Slide = "rbxassetid://116956903495201",
		Guard = "rbxassetid://94941513108588",
		Evasive = "rbxassetid://90293364976621",
		LobbyIdle = "rbxassetid://119953519705908",
		CombatIdle = "rbxassetid://118824325606613",
		CombatRun = "rbxassetid://120307115565270",
		EnterCombat = "rbxassetid://125138043572481",
		ExitCombat = "rbxassetid://134978906971710",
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
table.freeze(Assets.SpellPhases)
table.freeze(Assets.EconomyIcons)
table.freeze(Assets.Wordmarks)
table.freeze(Assets.ArenaProps)
table.freeze(Assets.Animations)
return table.freeze(Assets)
