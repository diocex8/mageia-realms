# QA M7 Fase 3 — Hotfix Pack (5 Bugs) + VFX Procedurales (`7VQpF5ERE0M`) + Layered SFX `< 6.5 kHz`

- **Fecha:** 2026-12-22 / cierre QA 2026-12-25
- **Rama:** `feat/m7-fase3-hotfixes-vfx-sfx-overhaul`
- **Place guardado:** `Mageia Realms Dev` (`placeId: 81626108076219`) — **versión `39`** (`TeamCreate`)
- **Cobertura `AssetManifest.luau`:** **`163/163 (100.0%)`**

## 1. Resultados de los 5 Tests en Vivo (Play Solo)

| Test | Objetivo | Resultado real | Evidencia |
|---|---|---|---|
| **T1** | Lock de avatar en Lobby (`WASD` / `Space`) | **PASS** — `Anchored=true`, `WalkSpeed=0.0`, `JumpPower=0.0`, `AutoRotate=false`; tras `W`/`D`/`Space` `displacement=0.0000 studs`. | `assets_src/exports/qa_m7_f3/f3_lobby_locked.jpg` |
| **T2** | `BlockHold` constante + Escudo elemental | **PASS** — Clip `BlockHold` (`94936465660729`, `Action3`, `loop=true`) activo sin reinicio; `Pooled_BlockShieldHex` + `BlockRingPlane` frente al avatar; cambio `Fire`→`Ice` actualiza tinte de `(1, 0.82, 0.47)` a `(0.90, 0.97, 1.00)`; soltar `F` apaga el track. | `assets_src/exports/qa_m7_f3/f3_block_elemental_shield.jpg` |
| **T3** | M1 elemental + Cooldowns + `GodMode` | **PASS (bug extra hallado y corregido)** — `OwnerAdminService.ToggleGodMode` llamaba `refillPlayerVitals(player)` sin `keepCooldowns=true` y reseteaba `S4` (`1.7s -> 0.00s`). Corregido a `refillPlayerVitals(player, true)` y re-verificado: `S4` pasó de `1.5s -> 0.8s` tras `650ms` con `GodMode ON`. `S5` mostró `23.9s` en `DivineGold` con sweep oscuro; daño real al Golem (`9932 / 10000`, `QUESTS 1/15 · 67/500 Dmg`). | `assets_src/exports/qa_m7_f3/f3_m1_and_cooldowns.jpg` |
| **T4** | VFX 3 Fases + `BeamRay` + `GuardBreak` | **PASS** — `M1_Fire` (`AnimeSlashCrescent` + `FlameBurst_4x4`), `Lightning_1` (`BeamRay` + `LightningArc_4x4`), `Ice_3` (`MistCloud_4x4` tintado), `Fire_4` (`ShockwaveDome` + `VFXGroundFracture` + `FlameBurst_4x4`). **0 errores Lua**. Nota: 4 IDs emitieron warning benigno de backend `do_not_fallback_to_baseline` en Studio (`83985655635848`, `136645685421252`, `130501919492232`, `108994304887768`), pero `ContentProvider:PreloadAsync` y el render real en viewport confirmaron carga y dibujo visible (ej. `LightningArc_4x4` en `f3_spell_vfx_peak.jpg`). | `f3_spell_vfx_peak.jpg`, `f3_guardbreak_aftermath.jpg` |
| **T5** | Audio `SoundGroup` + `PreloadAsync` | **PASS** — `SoundService.Master` contiene `SFX_Combat(0.90)`, `SFX_UI(0.80)`, `Ambience(0.55)`, `Music(0.50)`; `MageiaAudioPool` presente; `TerrainAudioAnchors=8`; `Hit1` `Sound` instance `PreloadAsync = Enum.AssetFetchStatus.Success`; **0 warnings de audio**. | Consola limpia de audio |

## 2. Hallazgo clave en `VFXMetaResolver.preloadFlipbooks()`
- Antes del fix, `VFXMetaResolver.preloadFlipbooks()` creaba `ParticleEmitter` con `FlipbookLayout = Grid4x4` para las **14** entradas de `AssetManifest.VFX` (incluyendo las 4 texturas UV `512×512` no-flipbook), disparando warnings para 12/12 assets.
- Tras separar `*_4x4` (`ParticleEmitter` + `Grid4x4`) de texturas UV/trail (`ImageLabel`), los warnings cayeron de `36` líneas (`12` assets) a `4` IDs benignos con renderizado verificado.

## 3. Auditoría de 21 Meshes VFX Blender (`< 3,000` tris, `has_uv = true`)
- **Existentes (18/18 `< 3k`):** `fire_impact_ring` (1008), `fire_pillar_crown` (1044), `fire_projectile_cone` (564), `ice_frost_ring` (672), `ice_shard_cluster` (348), `lightning_bolt_arc` (256), `lightning_impact_star` (576), `lightning_static_ring` (672), `mist_veil_ribbon` (744), `storm_bolt_trident` (316), `storm_cyclone_funnel` (764), `storm_thunder_ring` (656), `water_geyser_column` (1568), `water_vortex_ring` (1224), `water_wave_crescent` (882), `wind_gust_ring` (960), `wind_slash_arc` (456), `wind_tornado_ribbon` (940).
- **Nuevas (3/3 `< 3k`):** `block_shield_hex.fbx` (**30** tris), `anime_slash_crescent.fbx` (**224** tris), `shockwave_dome.fbx` (**384** tris).
- **Total sobre 3,000 tris:** `0`.

## 4. Tabla de Nuevos `AssetId` Subidos en M7 Fase 3

### Animación R15 (1)
| Clave | AssetId | Estado |
|---|---|---|
| `BlockHold` | `rbxassetid://94936465660729` | Activo y verificado en Play Solo (`Action3`, `loop=true`) |

### Texturas Procedurales VFX `7VQpF5ERE0M` (`assetType="Image"`, 12)
| Clave | AssetId | Tipo |
|---|---|---|
| `FlameBurst_4x4` | `rbxassetid://87750085093398` | Flipbook `1024×1024` `4×4` |
| `SmokePuff_4x4` | `rbxassetid://80072091130474` | Flipbook `1024×1024` `4×4` |
| `LightningArc_4x4` | `rbxassetid://130501919492232` | Flipbook `1024×1024` `4×4` |
| `WaterSplash_4x4` | `rbxassetid://83985655635848` | Flipbook `1024×1024` `4×4` |
| `WindSlash_4x4` | `rbxassetid://98677545340139` | Flipbook `1024×1024` `4×4` |
| `IceShatter_4x4` | `rbxassetid://136645685421252` | Flipbook `1024×1024` `4×4` |
| `MistCloud_4x4` | `rbxassetid://101397003113514` | Flipbook `1024×1024` `4×4` |
| `ArcaneImpact_4x4` (`ImpactRing`) | `rbxassetid://132169916397134` | Flipbook `1024×1024` `4×4` |
| `EnergyFlow_UV` | `rbxassetid://118650860967255` | UV Tileable `512×512` |
| `AnimeSlash_UV` | `rbxassetid://107407624982925` | UV Slash `512×512` |
| `BeamCore_UV` (`SpellTrail`) | `rbxassetid://108994304887768` | UV Beam/Trail `512×512` |
| `RunicShield_UV` | `rbxassetid://112676545701170` | UV Shield `512×512` |

### Modelos VFX Blender (`assetType="Model"`, 3)
| Clave | AssetId | Tris |
|---|---|---|
| `BlockShieldHex` | `rbxassetid://106068706669980` | `30` |
| `AnimeSlashCrescent` | `rbxassetid://101822862872352` | `224` |
| `ShockwaveDome` | `rbxassetid://107099651861387` | `384` |

### Audio Layered Cálido `< 6.5 kHz` (`assetType="Audio"`, 13 primarios subidos)
| Clave | AssetId |
|---|---|
| `InterfaceClick` | `rbxassetid://117340099093738` |
| `InterfaceError` | `rbxassetid://125388283096425` |
| `Hit1` | `rbxassetid://81164355471795` |
| `Hit2` | `rbxassetid://100708453783902` |
| `Hit3` | `rbxassetid://110638875107334` |
| `Parry` | `rbxassetid://139295015657924` |
| `Fire_Impact` | `rbxassetid://73288006220390` |
| `Lightning_Impact` | `rbxassetid://75358218620643` |
| `Water_Impact` | `rbxassetid://81506508622478` |
| `Wind_Impact` | `rbxassetid://86282098742340` |
| `Ice_Impact` | `rbxassetid://105651085966530` |
| `Mist_Impact` | `rbxassetid://124526991579855` |
| `Storm_Impact` | `rbxassetid://137650545990053` |

> **Nota honesta:** Los 38 archivos `.wav` en `assets_src/audio/` fueron regenerados con filtro paso-bajo Butterworth de 4.º orden a `6,500 Hz`, refuerzo cálido `95–420 Hz` y pico `-2.5 dBFS`. Los **13** SFX primarios (UI/Combate + 7 `Impact`) ya están subidos y conectados; los **25** WAV restantes (`Windup`/`Release`/`Travel` + 3 UI secundarios) quedaron regenerados localmente en disco conservando sus `AssetId` Approved previos en `AssetManifest.luau`.
