# `2026-12-22-052` — Antigravity — M7 Fase 2: Movilidad PvP 8-Dir `LinearVelocity`, Stamina, Dash-Attack y 8 Clips R15

## 1. Qué cambió
- **Shared:** `MobilityRules.luau` (`208` lín.), `CombatStateMachine.luau` (chaining `M1 -> M1`), `AssetManifest.luau` (`+8` R15 clips → `24` total).
- **Server:** `ServerDashPhysics.luau` (`104` lín.), `SpellPatternExecutor.luau` (usa `LinearVelocity`, `0` teletransporte), `CombatDepthService.luau`, `CombatDepthResolver.luau` (`isDashAttack` validado, `+2` dmg / `+2.5` studs).
- **Client:** `MobilityPhysics.luau` (`179` lín.), `MobilityInputHelper.luau` (`30` lín.), `MobilityController.luau` (`211` lín.), `ClientCombatState.luau`, `InputController.luau`, `CombatDepthController.luau`, `Init.client.luau`, `AnimationPoseCurves.luau`, `AnimationTrackCache.luau`.
- **Blender 3.6 + QA:** `generate_m7_f2_r15_clips.py` (`8/8` `.fbx` + `verify_fk_m7_f2()` OK), `tests/luau/m7_mobility.spec.luau`, `assets_src/exports/qa_m7_f2/` (3 capturas `1280×720`), `Mageia Realms Dev v34`.

## 2. Por qué y decisiones
- `ForceLimitMode.PerAxis` (`MaxAxesForce = (1.2e5, 0, 1.2e5)`) mantiene gravedad natural en `Y` y colisiones sólidas sin atravesar pilares.
- `resolve8DirComponents(DirQuery)` mantiene `MobilityRules.luau` 100% puro para Lune (`<= 4` params, `0` hacks de globales) mientras `resolve8Dir` devuelve `Vector3` nativo en Studio.
- Subida `AssetService:CreateAssetAsync` con `KeyframeMarker` `"Impact"` + `"CastPoint"` embebidos.

## 3. Errores encontrados y corregidos
1. `MobilityController.luau` superó `220` líneas tras `stylua` → extraído `MobilityInputHelper.luau` (`30` lín.).
2. `Dash_Back` tenía signo `X` invertido (`z = -0.643`) en Blender FK → corregido a `+24/+16/-24` (`z = +0.643`).
3. `f2_wall_collision_check.jpg` capturó frame blanco DX11 → re-capturada limpia.
4. *(Anotado para Fase 3)* `f2_side_dash_evasive.jpg` reveló un quad de partícula blanco sólido durante el burst de dash.

## 4. Verificación con salida real
- `stylua --check src tests/luau` → `EXIT 0` · `selene src` → `0/0/0`
- `python main.py --check` → `4/4 [PASS]` · `--check-arch` → `5/5 [PASS]`
- `python main.py --test` → `99/99 OK` · `--check-rules` → `23/23 PASS (100.0%)`
- `lune run tests/luau/*.spec.luau` → **`11/11 PASS`** · `rojo build -o build.rbxlx` → `EXIT 0`
- **Play Solo Tests E–H:** curva `LinearVelocity` `PerAxis` `72.3 -> 41.4 -> 29.3 -> 23.7 -> 21.5`, `DashAttack M1_Fire_1 = 10`, `Back-Dash +8.9z`, `RunicPillar_06 clippedThrough = false`, `EVASIVE_BROKE_STUN`, respawn `HP=100/100`, **`0` errores Lua y `0` warnings `ContentId`**.

## 5. Dudas abiertas
1. Confirmar luz verde para iniciar **M7 Fase 3** (VFX 3 fases + fix quad blanco + Blender `<3,000 tris` + Layered SFX `<7 kHz` + `SoundGroup`/voice cap).

### Mensaje de Antigravity (push)
M7 Fase 2 completada, 8 clips R15 subidos (`8/8 Success`), `LinearVelocity` 8-dir `PerAxis` verificado en Play Solo (`0` errores Lua, `0` warnings `ContentId`), `Mageia Realms Dev v34` guardado y mergeado en `origin/main`. Quedo a la espera de luz verde para **M7 Fase 3**.
