# Entregable de Sesión — M7 Fase 3 (5 Hotfixes + `BlockHold` + VFX Procedurales + SFX `< 6.5 kHz`)

- **Fecha:** 2026-12-22 / cierre QA 2026-12-25
- **Place guardado:** `Mageia Realms Dev` (`placeId: 81626108076219`) — **v39**
- **Rama mergeada:** `feat/m7-fase3-hotfixes-vfx-sfx-overhaul` → `main` (`origin/main`)

## Resumen de Cambios
1. **5 Hotfixes críticos + 2 fixes descubiertos en QA en vivo:**
   - **Lobby lock:** `src/Client/LobbyAvatarLock.luau` + `LobbyCameraController.luau` + guard en `MobilityController.luau` (`0.0000 studs` de desplazamiento con `WASD`/`Space`).
   - **Cooldowns y `GodMode`:** `SpellRequestService.luau` (`1e6 -> 1e9`), `CombatService.luau` (`refillManaOnly` + `CombatCastHelper.luau`), `OwnerAdminService.luau` (`refillPlayerVitals(player, true)` en `stepGodMode` **y** corregido también en `ToggleGodMode` durante QA), `InputController.luau` (cooldown optimista + `Cancel`), `HotbarSlot.luau` (alto contraste `DivineGold`).
   - **Cambio de elemento:** `GrimoireModal.luau` (`elseif` → `if` independiente para `payload.equipped`).
   - **`BlockHold` defensivo + escudo elemental:** nuevo clip R15 `BlockHold.fbx` (`94936465660729`, `Action3`, `loop=true`), `src/Client/BlockShieldVFX.luau` (hex + anillos contrarrotantes + pulso Perfect Parry), `InputDefenseController.luau`, `CharacterAnimationController.luau`, `CombatDefenseHelper.luau`, `CombatStateService.luau`.
   - **Preload limpio:** `src/Client/VFXMetaResolver.luau` ahora usa `Grid4x4` solo en keys `*_4x4` e `ImageLabel` en texturas UV/trail.
2. **VFX Procedurales (`7VQpF5ERE0M`) + Blender `< 3,000` tris + Partículas 3 Capas Elementales:**
   - 12 texturas `assetType="Image"` (`8` flipbooks `4×4` + `4` UV tileable `512×512`) y 3 mallas Blender (`BlockShieldHex` 30 tris, `AnimeSlashCrescent` 224 tris, `ShockwaveDome` 384 tris). Auditoría `21/21` FBX `< 3k` tris.
   - `VFXPool.luau`, `VFXSlashAndBeam.luau`, `VFXMeshLayers.luau` (`220/220` lín.): capas `Main`/`Sparks`/`Smoke` diferenciadas por los 7 elementos (`MistCloud_4x4` tintado para `Water`/`Ice`/`Wind`/`Mist`), `BeamRay`, `ShockwaveDome`, `VFXGroundFracture` e `ImpactFrame` monocromático.
3. **Audio Layered `< 6.5 kHz`:**
   - 38 `.wav` regenerados en `assets_src/audio/` (LP Butterworth 4.º orden `6.5 kHz`); **13** primarios subidos y cableados; **25** secundarios conservan IDs Approved previos.
   - `AudioController.luau`: `SoundGroup` (`SFX_Combat`/`SFX_UI`), límite de voces (`8`/`4`) con robo de voz más antigua, atenuación 3D (`12..140`) y pitch `[0.92, 1.08]`.

## Evidencia Visual (`assets_src/exports/qa_m7_f3/`, `1280×720`)
- `f3_lobby_locked.jpg` — Lobby bloqueado sin desplazamiento.
- `f3_block_elemental_shield.jpg` — Guardia alta `BlockHold` + escudo hexagonal Ice con anillos rúnicos.
- `f3_m1_and_cooldowns.jpg` — Slash M1 + `FlameBurst_4x4` + cooldown `23.9s` en `Slot5` + daño real al Golem.
- `f3_spell_vfx_peak.jpg` — `Lightning_1` (`BeamRay` + `LightningArc_4x4` + `SmokePuff_4x4`).
- `f3_guardbreak_aftermath.jpg` — `Fire_4` `GuardBreak` (`FlameBurst_4x4` + `ShockwaveDome` + `VFXGroundFracture`).

## Detalle completo
Ver `kb/raw/2026-12-22-m7-fase3-hotfixes-vfx-sfx-qa.md` y bitácora `053`.
