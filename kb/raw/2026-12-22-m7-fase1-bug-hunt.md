# Bug Hunt Live Play Solo — M7 Fase 1 (`2026-12-22`)

> Rama: `feat/m7-fase1-combate-datadriven-anim-fix` · Place: `Mageia Realms Dev` (`v33` guardada en Roblox) · Tests ejecutados vía Remotes reales (`AdminCommandRequest`, `SelectElementRequest`, `BasicAttackRequest`, `CastSpellRequest`, `BlockStateRequest`) y `user_mouse_input`/`user_keyboard_input`.

## Bugs Críticos Encontrados y Corregidos en Vivo

| # | Bug detectado en Play Solo | Causa raíz | Corrección aplicada |
|---|---|---|---|
| 1 | `MobilityController:54: attempt to call a nil value` | Refactor de `CharacterAnimationController` omitió `stopAction()` | Movidos `bindImpactMarker` y `freezeAnimator` a `AnimationTrackCache.luau` (`105` lín.); añadido `CharacterAnimationController.stopAction()` (`194` lín.) |
| 2 | `LobbyCameraController:152,164: stopLoop()` ausente (detectado por grep) | Mismo refactor omitió `stopLoop()` | Añadido `CharacterAnimationController.stopLoop()` (sin matar `blockTrack` ni resetear estado) |
| 3 | `BlockStateRequest` inexistente (`19` remotes en vez de `20`) y `totalDamage = 0` | `ServerScriptService.Server` (`Script` contenedor de Rojo, `3073` B) conservaba código M6.5, ejecutó primero, marcó `MageiaServerReady = true` y provocó `return` temprano en `Server.Init` (`3096` B) | Sincronizado `Server.Source = Server.Init.Source` (`3096` B) en `Edit` |
| 4 | `StarterPlayerScripts.Client` (`LocalScript` contenedor de Rojo, `7270` B) desactualizado | Mismo desfase de espejo que #3 (`CombatCameraController` ausente en bootstrap vivo) | Sincronizado `Client.Source = Client.Init.Source` (`6190` B) en `Edit` |

## Notas Técnicas (Fuera de Bloqueo de Fase 1)
- **VM aislada en `execute_luau`:** `require()` en `execute_luau` usa caché distinta al script vivo en Play Solo; toda verificación real debe dispararse vía Remotes y observar `ReplicateSpellVFX.OnClientEvent` / atributos del DataModel.
- **Flipbooks `4×4` Fase 3:** Siguen emitiéndose 2 warnings transitorios conocidos `ContentId` (`138296677020630`, `111836961189798`) que se resolverán en el overhaul VFX/Audio de **Fase 3**.
- **Observación UI (Fase 4):** El título `ARCANE SURGE · PICK 1 [Z / X / C]` abraza muy de cerca el borde superior de sus tarjetas `[Z]/[X]/[C]` (visible en `f1_slot4_guardbreak_noloop.jpg` / `f1_m1_element_unique.jpg`).
- **Observación Combat Feel (Fase 2):** `CombatStateMachine.canAct("M1")` exige `Idle` o `Dashing`; para combos M1 ultrarrápidos en Fase 2 conviene validar cancelación/buffer entre `M1ing` → siguiente `M1` sin pausa excesiva.

## Resultados Reales de Matriz Play Solo (Tests A–D)

### Test A — M1 Únicos por Elemento (4 golpes + finisher, `GetPartBoundsInBox`)
- `Fire`: `M1_Fire_1=8(Normal) | M1_Fire_2=10(Normal) | M1_Fire_3=12(Normal) | M1_Fire_4=18(Crit)` (**48**)
- `Wind`: `M1_Wind_1=6(Normal) | M1_Wind_2=8(Normal) | M1_Wind_3=10(Normal) | M1_Wind_4=15(Crit)` (**39**)
- `Water`: `M1_Water_1=7(Normal) | M1_Water_2=9(Normal) | M1_Water_3=11(Normal) | M1_Water_4=16(Crit)` (**43**)
- `Ice`: `M1_Ice_1=9(Normal) | M1_Ice_2=11(Normal) | M1_Ice_3=13(Normal) | M1_Ice_4=19(Crit)` (**52**)
- Captura: `assets_src/exports/qa_m7_f1/f1_m1_element_unique.jpg` (`1280×720`, re-capturada tras un primer frame blanco de transición).

### Test B — Slot 4 GuardBreak y `Looped == false`
- `Fire_4`: `MID[Action4, loop=false, len=1.15, pos=0.18]` → `POST[solo Core idle]` · `Fire_4=21.042(Normal)`
- `Wind_4`: `MID[Action4, loop=false, len=1.15, pos=0.18]` → `POST[solo Core idle]` · `Wind_4=25.2504(Reaction)` (Fire+Wind!)
- `Water_4`: `MID[Action4, loop=false, len=1.15, pos=0.17]` → `POST[solo Core idle]` · `Water_4=21.042(Normal)`
- Captura: `assets_src/exports/qa_m7_f1/f1_slot4_guardbreak_noloop.jpg` (`1280×720`).

### Test C — Block (`F`) / Perfect Parry / Guard-Break vs `ArcaneGuardDummy_2`
- Sosteniendo `F`: `Action3` (`BlockHold`, `loop=true`) activo, Slot 4 NO se dispara, **`visibleSlots = 5`** (regresión `#37` limpia).
- Escudo `MageiaGuardActive = true` (espera `2.25 s`):
  - M1 vs escudo → **`M1_Fire_1=2.4(Dot, react=BLOCKED)`** (30% exacto de 8) · `guardAfterM1 = true`.
  - Slot 4 vs escudo → **`GuardBreak_Fire` + `Fire_4=21.042(Crit, react=GUARD BREAK!)`** · **`guardAfterGB = false`**.
- Captura: `assets_src/exports/qa_m7_f1/f1_block_parry_break.jpg` (`1280×720`).

### Test D — Patrones Únicos + Edge Cases + Consola
- `Ice_1` (`Volley3`): `Travel | Travel | Travel | Impact | Impact | Impact` (3 proyectiles).
- `Wind_1` (`DoubleCrescent`): `Travel | Impact | Travel | Impact` (2 crecientes).
- `Water_3` (`VortexPull`): `Impact | Impact` (multi-pulso).
- Captura: `assets_src/exports/qa_m7_f1/f1_unique_moveset_pattern.jpg` (`1280×720`).
- Estrés: spam 7 elementos (M1 + Skills + Block), Shift-Lock (`shiftOk=true, camDrift=0`), fuzz `NaN`/`not_a_bool`/`NON_EXISTENT` en servidor, respawn forzado (`respawned=true, newHp=100, newMax=100`, `fsmBeforeRespawn="Idle"`).
- **Consola final:** **`0` errores Lua** de juego (solo aviso esperado `StudioAccessToApisNotAllowed` y 2 `ContentId` de Fase 3).
