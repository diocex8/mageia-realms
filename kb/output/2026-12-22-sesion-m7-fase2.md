# Entregable de Sesión — M7 Fase 2: Movilidad PvP 8-Dir `LinearVelocity` + 8 Clips R15 (`2026-12-22`)

## Resumen
Completada, verificada en Play Solo vivo (`Mageia Realms Dev v34`) y mergeada a `origin/main` la **Fase 2 del Refactor M7** (`feat/m7-fase2-movilidad-pvp-8dir`), sin iniciar todavía Fase 3.

## Entregables Implementados (`0` cambios en `tests/test_*.py`)
- **Reglas puras (`src/Shared/`):**
  - `src/Shared/Logic/MobilityRules.luau` (`208` lín.): `resolve8DirComponents`/`resolve8Dir` (8 direcciones + anti-`NaN`), curva `Exponential/Out`, `Stamina` (`0..100`, regen `24/s` tras `0.75s`), cooldowns independientes (`Front`/`Side`/`Back`/`Air`/`Evasive`/`Slide`), ventana `DashAttack`.
  - `src/Shared/Logic/CombatStateMachine.luau` (`162` lín.): encadenado fluido `M1 -> M1` en los últimos `0.08 s`.
  - `src/Shared/AssetManifest.luau` (`212` lín.): 8 nuevos clips R15 reales (**24 total**).
- **Servidor (`src/Server/`):**
  - `src/Server/ServerDashPhysics.luau` (`104` lín.): `LinearVelocity` `PerAxis` XZ con curva `Exponential/Out` (`0` teletransporte `CFrame`).
  - `src/Server/SpellPatternExecutor.luau` (`219` lín.): usa `ServerDashPhysics.apply`.
  - `src/Server/CombatDepthService.luau` (`187` lín.) y `CombatDepthResolver.luau` (`150` lín.): validan `isDashAttack: boolean?` (`+2` dmg, `+2.5` studs alcance).
- **Cliente (`src/Client/`):**
  - `src/Client/MobilityPhysics.luau` (`179` lín.) y `src/Client/MobilityInputHelper.luau` (`30` lín.).
  - `src/Client/MobilityController.luau` (`211` lín.): Stamina, 8-dir, `Slide-Jump`, `AirStep` (1 carga), delegación `Q` en `Stun` a `Evasive`.
  - `ClientCombatState.luau`, `InputController.luau`, `CombatDepthController.luau`, `Init.client.luau`, `AnimationPoseCurves.luau`, `AnimationTrackCache.luau`.
- **Blender 3.6 + Test Lune:**
  - `assets_src/blender/scripts/generate_m7_f2_r15_clips.py` (FK verificado).
  - `tests/luau/m7_mobility.spec.luau`.

## 8 Nuevos Clips R15 Subidos (`AssetService:CreateAssetAsync` · `8/8 Success`)
| Acción | AssetId | Prioridad | Loop | Marker `Impact` |
|---|---|---|---|---|
| `M1_4` | `rbxassetid://70965792816048` | `Action2` | `false` | `0.40 s` |
| `DashAttack` | `rbxassetid://109808205740610` | `Action2` | `false` | `0.22 s` |
| `Dash_Left` | `rbxassetid://105319004574393` | `Action3` | `false` | `0.08 s` |
| `Dash_Right` | `rbxassetid://116450942893354` | `Action3` | `false` | `0.08 s` |
| `Dash_Back` | `rbxassetid://83540439992613` | `Action3` | `false` | `0.08 s` |
| `BlockHold` | `rbxassetid://131600349169609` | `Action3` | `true` | — |
| `ParryDeflect` | `rbxassetid://99397602012524` | `Action3` | `false` | `0.10 s` |
| `GuardBreakStun` | `rbxassetid://82301057428761` | `Action4` | `false` | `0.12 s` |

## Capturas Reales Play Solo (`assets_src/exports/qa_m7_f2/`, `1280×720`)
- `assets_src/exports/qa_m7_f2/f2_front_dash_attack.jpg` (`IN COMBAT`, Golems, `MANA ORB`, HUD limpio)
- `assets_src/exports/qa_m7_f2/f2_side_dash_evasive.jpg` (Side-Dash con estela cian; anotado quad blanco para Fase 3)
- `assets_src/exports/qa_m7_f2/f2_wall_collision_check.jpg` (Jugador bloqueado ante `RunicPillar_06`, `clippedThrough=false`)

## Próximo Paso
**Detenido a la espera de confirmación del Dueño para iniciar M7 Fase 3** (Overhaul VFX 3 fases estilo `-RYr9ZNJPGM` + fix quad blanco + Blender `<3,000 tris` + Layered SFX cálido `<7 kHz` + `SoundGroup`/voice cap).
