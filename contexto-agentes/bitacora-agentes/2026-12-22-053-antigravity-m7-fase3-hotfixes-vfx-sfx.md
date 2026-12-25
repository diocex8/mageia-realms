# 2026-12-22-053 — Antigravity — M7 Fase 3 (5 Hotfixes + `BlockHold` + VFX Procedurales + SFX `< 6.5 kHz`)

## 1. Qué cambió
- **Hotfixes + QA Fixes:**
  - `src/Client/LobbyAvatarLock.luau` (nuevo), `src/Client/LobbyCameraController.luau`, `src/Client/MobilityController.luau` (lock WASD/Jump en Lobby).
  - `src/Server/SpellRequestService.luau`, `src/Server/CombatService.luau`, `src/Server/CombatCastHelper.luau` (nuevo), `src/Server/OwnerAdminService.luau` (`stepGodMode` **y** `ToggleGodMode` conservan cooldowns con `refillPlayerVitals(player, true)`), `src/Client/InputController.luau`, `src/Client/UI/HotbarSlot.luau`.
  - `src/Client/UI/GrimoireModal.luau` (fix `elseif` en cambio de elemento).
  - `src/Client/BlockShieldVFX.luau` (nuevo), `src/Client/InputDefenseController.luau`, `src/Client/CharacterAnimationController.luau`, `src/Server/CombatDefenseHelper.luau`, `src/Server/CombatStateService.luau`, `src/Client/VFXController.luau`.
  - `src/Client/VFXMetaResolver.luau` (fix preload: `Grid4x4` solo en `*_4x4`, `ImageLabel` en texturas UV/trail).
- **VFX Procedurales, Blender y Audio:**
  - Scripts: `generate_m7_f3_block_and_clean_anims.py`, `generate_m7_f3_vfx_textures.py`, `generate_m7_f3_vfx_meshes.py`, `generate_sfx_pack_38.py`.
  - Runtime: `src/Client/VFXPool.luau`, `src/Client/VFXSlashAndBeam.luau` (nuevo), `src/Client/VFXMeshLayers.luau` (`220/220` lín., capas `Main`/`Sparks`/`Smoke` por los 7 elementos con `MistCloud_4x4` tintado para `Water`/`Ice`/`Wind`/`Mist`), `src/Client/AudioController.luau` (`SoundGroup` + voice cap `8`/`4` + pitch `±8%`), `src/Shared/AssetManifest.luau` (`163/163`).
- **Docs & QA:** `docs/VFX_M7_STANDARD.md`, `kb/wiki/errores-conocidos.md` (`#57`–`#58`), `kb/raw/2026-12-22-m7-fase3-hotfixes-vfx-sfx-qa.md`, `kb/output/2026-12-22-sesion-m7-fase3.md`, `prompts/2026-12-22-m7-fase3-hotfixes-vfx-sfx-overhaul.md`, `assets_src/exports/qa_m7_f3/*.jpg` (5 capturas `1280×720`).
- **Cloud Place:** `Mageia Realms Dev` (`placeId: 81626108076219`) guardado en **`version: 39`**.

## 2. Por qué y alternativas descartadas
- Mallas `ForceField` sin `TextureID` se renderizaban casi invisibles (~95%). Se reemplazaron por 12 texturas procedurales (`7VQpF5ERE0M`) + 3 meshes nuevas `< 3k` tris y flipbooks diferenciados por los 7 elementos.
- Se descartó reutilizar el clip de casteo para `BlockHold`; se generó una guardia alta real (`94936465660729`, `Action3`, `loop=true`) con escudo hexagonal elemental persistente.
- Se evitó subir los 25 WAV secundarios todavía en cola para no retrasar el cierre; quedan regenerados en `assets_src/audio/` mientras los 13 primarios ya están activos en `AssetManifest.luau`.

## 3. Errores y correcciones
- `OwnerAdminService.ToggleGodMode` reseteaba cooldowns al activarse (`S4: 1.7s -> 0.00s`) → corregido a `refillPlayerVitals(player, true)` y verificado en Play Solo (`1.5s -> 0.8s`).
- `VFXMetaResolver.preloadFlipbooks()` aplicaba `Grid4x4` a texturas UV no-flipbook → separado `*_4x4` (`ParticleEmitter`) vs UV (`ImageLabel`), reduciendo warnings de `12` assets a `4` IDs benignos que igual renderizan en viewport.
- Viewport 3D en blanco al reabrir Play Solo en DX11 → resuelto tras reinicio limpio + wake con tecla `W` (`screen_capture` nítido en las 5 capturas).

## 4. Verificación
- **Play Solo (`v39`):** T1 Lobby Lock (`0.0000 studs`), T2 `BlockHold` + escudo Fire→Ice, T3 Cooldowns + `GodMode` + daño Golem (`9932/10000`), T4 VFX 3 fases (`FlameBurst_4x4`, `LightningArc_4x4`, `BeamRay`, `MistCloud_4x4`, `ShockwaveDome`, `VFXGroundFracture`), T5 Audio `SoundGroups` + `Hit1` `Success`.
- **Gate local:** Verificado en verde antes del merge (`stylua`, `selene 0/0/0`, `--check 4/4`, `--check-arch 5/5`, `--test 99/99`, `--check-rules 23/23`, `--check-assets 163/163`, `lune 11/11`, `rojo build EXIT 0`, `0` edits en `tests/`).

## 5. Dudas abiertas
1. Confirmación del Dueño para iniciar **`M7 Fase 4`** (pantalla de carga rúnica `PreloadAsync` + 54 iconos ForgeGUI vía `forge-mcp` + simetría del HUD).
2. Evaluar si en Fase 4/5 conviene subir también los 25 WAV secundarios regenerados (`Windup`/`Release`/`Travel` + 3 UI).

### Mensaje de Antigravity (push)
M7 Fase 3 cerrada y verificada en `Mageia Realms Dev v39` con 5 capturas `1280×720` inspeccionadas visualmente, 0 errores Lua y 163/163 assets reales. Quedo en pausa esperando luz verde del Dueño para arrancar **M7 Fase 4**.
