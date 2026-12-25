# Autobrief: Hotfix Pack (5 Bugs Reportados) + M7 Fase 3 (VFX `7VQpF5ERE0M` + Blender + Layered SFX `< 7 kHz`)

```xml
<rol>
Arquitecto de Gameplay Luau (--!strict) & Technical Artist Roblox (VFX procedurales, Blender 3.6 LTS, Audio Layered `< 7 kHz`, Open Cloud + Studio MCP).
</rol>

<contexto>
- Tarea/origen: Reporte de 5 bugs tras M7 Fase 2 + luz verde para M7 Fase 3 con técnica procedural `7VQpF5ERE0M` (Photocraft pattern) y referencia visual `-RYr9ZNJPGM`.
- Archivos leídos: InputController.luau, CombatDepthController.luau, Init.client.luau, CharacterAnimationController.luau, InputDefenseController.luau, InputCastHelper.luau, VFXController.luau, VFXMeshLayers.luau, VFXPool.luau, VFXRecipes.luau, VFXGroundFracture.luau, LobbyCameraController.luau, MobilityController.luau, AnimationTrackCache.luau, CombatService.luau, SpellDeliveryService.luau, SpellRequestService.luau, OwnerAdminService.luau, CombatStateService.luau, GrimoireModal.luau, HotbarSlot.luau, AudioController.luau, AssetManifest.luau, docs/VFX_M7_STANDARD.md, tools/audit_middle_rules.py.
- Rama actual: feat/m7-fase3-hotfixes-vfx-sfx-overhaul (desde main f26f082)
- Estado del gate antes de empezar: stylua clean · selene 0/0/0 · --check 4/4 · --check-arch 5/5 · --test 99/99 · --check-rules 23/23 · lune 11/11 · rojo build OK.
</contexto>

<objetivo>
Corregir los 5 bugs reportados (movimiento en Lobby, cooldowns ocultos/reseteados, cambio de elemento en GrimoireModal, BlockHold constante con pose defensiva real + escudo elemental persistente, mallas ForceField invisibles sin TextureID) y completar M7 Fase 3 (8 flipbooks 4x4 + 4 texturas UV-scrolling + 3 mallas Blender `< 3,000` tris + motor VFX 3 fases con Impact Frame + 38 SFX cálidos `< 7 kHz` con SoundGroup y voice cap).
</objetivo>

<entregables>
1. Docs: docs/VFX_M7_STANDARD.md (§9 técnica 7VQpF5ERE0M), kb/wiki/errores-conocidos.md (#57 y #58).
2. Hotfixes: LobbyCameraController.luau, MobilityController.luau, SpellRequestService.luau, CombatService.luau, OwnerAdminService.luau, InputController.luau, HotbarSlot.luau, GrimoireModal.luau, InputDefenseController.luau, CharacterAnimationController.luau, CombatStateService.luau, VFXController.luau.
3. Escudo y anim BlockHold: assets_src/blender/scripts/generate_m7_f3_block_and_clean_anims.py, src/Client/BlockShieldVFX.luau.
4. VFX procedural & Blender: assets_src/blender/scripts/generate_m7_f3_vfx_textures.py, generate_m7_f3_vfx_meshes.py, src/Client/VFXPool.luau, src/Client/VFXMeshLayers.luau (+ helper VFXSlashAndBeam.luau si aplica), src/Shared/AssetManifest.luau.
5. Audio cálido `< 7 kHz`: assets_src/blender/scripts/generate_sfx_pack_38.py (revisado), src/Client/AudioController.luau.
6. QA en vivo Play Solo: 5 capturas en assets_src/exports/qa_m7_f3/ inspeccionadas con read_file + place guardado Mageia Realms Dev v35.
</entregables>

<restricciones>
- MUST: 0 ediciones en tests/test_*.py (ADR-004).
- MUST: Todo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza `.Destroying`.
- MUST: Studio MCP sin pasar `studio_id`; sincronizar contenedores padre Rojo (`Server`/`Client`) al espejar (Error #56).
- MUST: Subir imágenes con `assetType = "Image"` (nunca `"Decal"`), verificar visualmente `contact_sheet_f3.png` antes de subir.
- MUST: Mantener `Enum.Material.ForceField` siempre acompañado de `TextureID` real (cero ForceField sin textura, cero Neon plano).
- MUST NOT: Iniciar M7 Fase 4 hasta recibir confirmación del usuario tras el reporte de M7 Fase 3.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: MeshPart `ForceField` con `TextureID = EnergyFlow_UV` / `AnimeSlash_UV` / `RunicShield_UV`, `TravelEmitter` activo en vuelo, Flipbook `4x4` con alfa radial suave (cero bordes cuadrados), `BlockHold` en guardia alta cruzada constante con escudo elemental persistente y flash de Perfect Parry.
- ANTI-PATRÓN: MeshPart `ForceField` sin `TextureID` (95% invisible), `BlockHold` retargeteado de clip de casteo, `else if` que salta `onEquipCallback`, o `GodMode` reseteando cooldowns cada 0.25s.
</ejemplo_contraste>

<criterios_aceptacion>
1. `stylua --check`, `selene src`, `--check` (4/4), `--check-arch` (5/5), `--test` (99/99), `--check-rules` (23/23), `lune` (11/11+), `rojo build` -> EXIT 0.
2. En Play Solo: Lobby bloquea movimiento (`0.00 studs` con WASD); `F` mantiene guardia defensiva constante + escudo elemental que cambia con el elemento equipado; cooldowns visibles en frame 0 y no borrados por God Mode; `0` errores Lua y `0` warnings `No asset content representation found`.
3. 5 capturas reales Play Solo inspeccionadas con `read_file` en `assets_src/exports/qa_m7_f3/`.
4. Merge `--no-ff` a `main` y push a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- Verificar límites de rate-limit o permisos en Open Cloud al subir 12 imágenes, 3 modelos FBX y 38 audios WAV (reportar si aparece 403/rate-limit).
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25) — Place guardado `Mageia Realms Dev v39` (`placeId: 81626108076219`).
- 5 hotfixes + 2 fixes extra de QA (`OwnerAdminService.ToggleGodMode` conservando cooldowns + `VFXMetaResolver.preloadFlipbooks` separando `*_4x4` e `ImageLabel`).
- 12 texturas `7VQpF5ERE0M` (`assetType="Image"`), 3 meshes Blender `<3k` tris (`21/21` `<3k`), `BlockHold` R15 (`94936465660729`), `BlockShieldVFX` elemental, capas 3-partículas por los 7 elementos en `VFXMeshLayers.luau` (`220/220` lín.), 13 SFX primarios cálidos `<6.5 kHz` subidos (38 WAV regenerados localmente) + `SoundGroup`/voice cap (`163/163` assets reales).
- 5 capturas Play Solo `1280×720` inspeccionadas con `read_file` en `assets_src/exports/qa_m7_f3/`. 0 errores Lua, 0 warnings de audio. Nota: 4 IDs emitieron warning benigno `do_not_fallback_to_baseline` en Studio pero renderizan correctamente.
- Ver `kb/raw/2026-12-22-m7-fase3-hotfixes-vfx-sfx-qa.md` y bitácora `053`.
</resultado_real>
```
