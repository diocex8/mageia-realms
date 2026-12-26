# QA Play Solo — M7 Fase 5 + Final Polish (`54/54` Iconos, Logo Corner Fix, VFX Opus/Anime y `ARCH-06..08`)

- **Fecha:** 2026-12-25
- **Rama:** `feat/m7-fase5-icons54-opus-vfx-arch` (base `main` `364f6d4`)
- **Place:** `Mageia Realms Dev` (`placeId: 81626108076219`) — guardado en nube **`v42`** (`Saved`, `TeamCreate`)
- **Capturas (`1280×720`):** `assets_src/exports/qa_m7_f5/`

## 1. Matriz de Pruebas Play Solo (`Mageia Realms Dev v42`)

| ID | Prueba | Resultado | Evidencia |
|---|---|---|---|
| **T1** | `LoadingScreen` logo esquina superior izquierda | **PASS** — `TitleWordmark` con `UIAspectRatioConstraint = 1`, `AnchorPoint = (0,0)`, `Position = (0.02, 0.03)`, `Size = (0.18, 0.24)`. Logo `MAGEIA REALMS` pegado limpiamente a la esquina superior izquierda, anillos astrolabio contrarrotantes, 2 nodos encendidos al `68%`, botón `SKIP` dorado nítido. | `f5_loading_logo_corner.jpg` |
| **T2** | Atlas 1 (`35/35` hechizos) + Atlas 2 (`19/19` emblemas/monedas) en HUD y Economy Dock | **PASS** — `ContentProvider:GetAssetFetchStatus` devolvió `Success` para `131014615762813` y `93131052646399`. Los 5 iconos de moneda (`ESS`, `BAS`, `INT`, `MST`, `ARC`), los 5 de hotbar (`Fire_1..5`) y `Element_Fire` (ForgeGUI) se renderizan nítidos, sin halos magenta y con simetría central en barras HP/Maná + Hotbar. | `f5_icons_hud_and_economy.jpg` |
| **T3** | Grimorio (`7` emblemas elementales + `3` ramas + kit de hechizos) | **PASS** — Los 7 sellos octogonales (`FIRE..STORM`), las 3 ramas (`OFFENSIVE`, `TACTICAL`, `KINETIC`) y los 5 iconos de `SPELL KIT PREVIEW` coinciden en estilo Hades/Magitec obsidiana + oro biselado. | `f5_icons_grimoire_and_forge.jpg` |
| **T4** | VFX Opus/Anime (`CoreEmitter` `ZOffset=2`, Dual-Core `Beam`, `7` setpieces elementales) | **PASS** — Pico capturado disparando `Lightning_5` (`Ultimate`, rayo vertical Dual-Core cielo→suelo + `LightningImpactStar`), `Ice_3` (`AoE`, 5 espiras `IceShardCluster`), `Wind_3` (`AoE`, 4 cortes `AnimeSlashCrescent` + `WindTornadoRibbon`) y `Fire_5` (`Ultimate`, ráfaga `CoreEmitter` blanca + `FlameBurst_4x4` + `GroundSlab_A/B/C`). **`0` errores Lua y `0` warnings de audio.** | `f5_opus_vfx_signatures.jpg` |

## 2. Auditoría de Iconos (`54/54` Cohesivos, `0` Fallback)

- **Empaquetado:** `python assets_src/blender/scripts/build_ui_sprite_atlases.py --from-forgegui` → `Loaded 54/54 icons ... 0 fallback`.
- **Atlas 1 (`ui_atlas_spells_1024.png`, `752,740 B`):** `rbxassetid://131014615762813` (`Mageia_UI_Atlas_Spells_54_F5`, `35/35` hechizos `Fire_1..Storm_5`).
- **Atlas 2 (`ui_atlas_emblems_economy_1024.png`, `461,130 B`):** `rbxassetid://93131052646399` (`Mageia_UI_Atlas_Emblems_54_F5`, `19/19` iconos: `7` elementos, `5` monedas/runas, `3` ramas, `4` rarezas).
- **Origen de PNGs en `assets_src/forgegui_icons/`:**

| Grupo | Cantidad | Origen |
|---|---|---|
| `Element_Fire.png` | `1` | **ForgeGUI MCP** (generado antes de agotar créditos `978/1600`) |
| `Fire_1..5`, `Water_1..4` | `9` | `image-generator` hoja `3×3` #1 (`#FF00FF` keyed) |
| `Water_5`, `Wind_1..5`, `Lightning_1..3` | `9` | `image-generator` hoja `3×3` #2 (`#FF00FF` keyed) |
| `Lightning_4..5`, `Ice_1..5`, `Mist_1..2` | `9` | `image-generator` hoja `3×3` #3 (`#FF00FF` keyed) |
| `Mist_3..5`, `Storm_1..5`, `Branch_Offensive` | `9` | `image-generator` hoja `3×3` #4 (`#FF00FF` keyed) |
| `Element_Water..Storm`, `Branch_Tactical`, `Branch_Kinetic`, `Rarity_Common` | `9` | `image-generator` hoja `3×3` #5 (`#FF00FF` keyed) |
| `Currency_Essences..Arcane`, `Rarity_Rare..Mythic` | `8` | `image-generator` hoja `3×3` #6 (`#FF00FF` keyed) |
| **Total** | **`54/54`** | **`0` placeholders / `0` fallback** |

## 3. Coreografías VFX Opus/Anime Implementadas (`VFXElementSignatures.luau` + `VFXPool.luau` + `VFXSlashAndBeam.luau`)

- **Jerarquía `ZOffset` (`VFXPool.luau`, `200` lín.):** `CoreEmitter` (`ZOffset=2`, `LightEmission=1`, `LightInfluence=0`, `Lifetime=0.08..0.16`, `Drag=8`) → `MainEmitter` (`ZOffset=1`) → `SparksEmitter` (`ZOffset=0.5`) → `SmokeEmitter` (`ZOffset=-1.5`).
- **Dual-Core Anime `Beam` (`VFXSlashAndBeam.luau`, `170` lín.):** núcleo blanco (`Width 1.1→0.6`, `TextureSpeed=10`, `ZOffset=0.2`) + funda elemental scrolling `EnergyFlow_UV` (`Width 3.2→1.8`, `TextureSpeed=6`, `ZOffset=-0.3`) + `spawnVerticalBolt(origin, color, height)`.
- **7 Setpieces Elementales (`VFXElementSignatures.luau`, `189` lín.):**
  - `Fire`: 3× `FirePillarCrown` orbitando.
  - `Water`: `WaterGeyserColumn` + `WaterVortexRing`.
  - `Wind`: 4× `AnimeSlashCrescent` escalonados + `WindTornadoRibbon`.
  - `Lightning`: Dual-Core vertical `Beam` (`55` studs) + `LightningImpactStar`.
  - `Ice`: 5× espiras inclinadas `IceShardCluster`.
  - `Mist`: `MistVeilRibbon` + domo de vapor luminoso.
  - `Storm`: Dual-Core vertical `Beam` (`62` studs) + cortes de viento + `StormCycloneFunnel`.

## 4. Guardrails `ARCH-06..08` & Consola Play Solo

- `auditor.py` + `main.py`: añadidos `ARCH-06` (`Looped=false`, `Impact` marker, `0` CFrame teleport), `ARCH-07` (`CombatStateMachine`, `InputBuffer`, `0` `.Touched`) y `ARCH-08` (`SoundGroup`, `RollOff` 3D, voice cap). Resultado: **`8/8 [PASS]`**.
- `tests/luau/m7_hud_symmetry.spec.luau`: **`center=0.500, medallion unclipped & clear, logo flush top-left OK`**.
- **Consola Play Solo:** `0` errores Lua, `0` warnings de audio. Solo avisos esperados en Studio offline (`DataStoreService: StudioAccessToApisNotAllowed`, `Player:Move` sin personaje en spawn) y 3 avisos benignos conocidos de CDN `do_not_fallback_to_baseline` en `108994304887768` (`BeamCore_UV`/`SpellTrail`, ya documentado en `M7 F3` — estado `Enum.AssetFetchStatus.Success` y rayo vertical visible en `f5_opus_vfx_signatures.jpg`).
