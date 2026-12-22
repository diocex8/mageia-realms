# Autobrief — M6.5 Bloque 3C · Paso 2A (Arena 3D Blender + Main Menu Cinematográfico In-World + Logo Open Cloud + Micro-Fixes HUD + Style Lock)

```xml
<rol>
Technical Artist Roblox (Blender 3.6 LTS + Studio MCP + Open Cloud + Image Generator) & Implementador Luau (--!strict) para MAGEIA REALMS.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative, ADR-001 / ADR-004 / ADR-005).
- Rama activa: `feat/m65-bloque3c-paso2a-arena3d-menu-stylelock` (creada desde `main` @ `2448ebf`).
- Archivos leídos: `AGENTS.md`, `ESTADO_SINCRONIZACION.md`, `bitacora 046` (aprobada), `docs/VFX_ANIMATION_GUIDE.md`, `docs/AI_CONCEPT_PROMPT_PROTOCOL.md`, `kb/raw/2026-12-21-video-pew-suelo-fracturado-vfx.md`, `prompts/2026-12-21-m65-bloque3c-paso2a-arena3d-menu-cinematico-stylelock.md`, `src/Shared/AssetManifest.luau`, `src/Client/UI/LobbyMenuView.luau`, `src/Client/UI/HotbarSlot.luau`, `src/Client/UI/EconomyDockView.luau`, `src/Client/UI/ResourceBar.luau`, `src/Client/CombatHudSync.luau`, `src/Client/Init.client.luau`, `src/Client/VFXPool.luau`, `src/Client/VFXGroundFracture.luau`, `src/Server/DummyRigBuilder.luau`, `src/Server/ArenaDropSpawner.luau`, `default.project.json`, `tests/luau/m65_interactions.spec.luau`, `tools/qa_play_solo_matrix.lua`.
- Instancias involucradas: `Workspace/ArenaGeometry` (plataforma circular, 8 pilares rúnicos, altar central, arcos periféricos, `LobbyCameraAnchor`), `ReplicatedStorage/Assets/VFX` (`GroundSlab_A/B/C`, `ArcaneGolem_Body/Pauldron/Core`, `ManaCrystal_Faceted`, `ManaCrystal_Ring`), `Lighting/Atmosphere` + `DepthOfFieldEffect`, `PlayerGui/MageiaRealmsHUD`.
</contexto>

<objetivo>
Entregar Paso 2A completo y verificado con capturas 3D reales: (1) Logo Oficial subido a Open Cloud y cableado en `AssetManifest.Wordmarks.Title`, (2) paquete 3D Blender 3.6 LTS con Trim Sheet 1024x1024 (Arena circular + 8 pilares + Gólem 3D + Cristal de Maná facetado + 3 lajas orgánicas de cráter `GroundSlab_A/B/C`) integrado en `Mageia Realms Dev` y código `src/`, (3) Main Menu Cinematográfico In-World (`LobbyMenuView` + `LobbyCameraController` <= 120L, sin fondo gris ni rombos), (4) 4 micro-fixes HUD (`HotbarSlot`, `EconomyDockView`, `ResourceBar`, `CombatHudSync`), y (5) 3 piezas maestras Style Lock en `assets_src/exports/style_lock_v3/` listas para el OK del Dueño.
</objetivo>

<entregables>
1. `src/Shared/AssetManifest.luau`: `Wordmarks.Title` real + entradas `ArenaProps` / `GroundSlab_A/B/C` / `ArcaneGolem` / `ManaCrystal` en `VFXMeshes` o tabla de props congelada.
2. `assets_src/blender/arena/` (`.blend` con `save_version = 0`, 0 `*.blend1`) + `assets_src/blender/scripts/generate_paso2a_arena_pack.py` + Trim Sheet `assets_src/exports/arena/arena_trim_sheet_1024.png` + `.fbx` exportados en `assets_src/exports/arena/` e importados a `Mageia Realms Dev` (`Workspace/ArenaGeometry` y `ReplicatedStorage/Assets/VFX`).
3. `src/Client/VFXPool.luau` + `src/Client/VFXGroundFracture.luau` usando `GroundSlab_A/B/C` (lajas orgánicas heredando material del piso).
4. `src/Server/DummyRigBuilder.luau` + `src/Server/ArenaDropSpawner.luau` consumiendo prefabs 3D del Gólem Arcano y Cristal de Maná (con fallback estilizado offline en `build.rbxlx`).
5. `src/Client/LobbyCameraController.luau` (<= 120L) + `src/Client/UI/LobbyMenuView.luau` (<= 220L) + `src/Client/Init.client.luau` (Main Menu Cinematográfico In-World con Mouse Parallax ±1.5°, DoF, círculo mágico bajo el avatar en tercio derecho y Camera Fly-In 0.60s al pulsar PLAY).
6. Micro-fixes HUD: `src/Client/UI/HotbarSlot.luau`, `src/Client/UI/EconomyDockView.luau`, `src/Client/UI/ResourceBar.luau`, `src/Client/CombatHudSync.luau`, `src/Client/UI/HUDView.luau` (si requiere puente `setSlotAffordable`) + `src/Client/InputController.luau`.
7. 3 muestras maestras Style Lock (`512x512` PNG RGBA transparente): `assets_src/exports/style_lock_v3/{Fire_1,Element_Fire,Currency_Essences}.png`.
8. 3 capturas QA con escena 3D real visible (`1280x720`): `assets_src/exports/qa_bloque3c_p2a/{p2a_main_menu_inworld,p2a_arena_golem_crystal,p2a_combat_fracture_slabs}.jpg`.
9. Bitácora `047` + actualización de `ESTADO_SINCRONIZACION.md` + `git merge --no-ff` a `main` + `git push origin main`.
</entregables>

<restricciones>
- MUST: 0 cambios en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza en `.Destroying`.
- MUST: Respetar `ADR-001`, Error `#44` (`Enum.ParticleFlipbookLayout/Mode`) y Error `#45` (`clearAnchor`).
- MUST: 0 `*.blend1` en el repositorio; usar Blender 3.6 LTS API (`Specular`/`Emission`).
- MUST NOT: Generar lote masivo de 50 iconos ni clips R15 en Paso 2A.
- MUST NOT: Entregar capturas QA con fondo blanco sin escena 3D visible.
</restricciones>

<incertidumbre>
- En este entorno no hay servidor MCP `ForgeGUI` instalado; se utilizará el subagente nativo `image-generator` (Nano Banana) siguiendo `docs/AI_CONCEPT_PROMPT_PROTOCOL.md §1–§3` + recorte alfa limpio en Pillow para las 3 muestras Style Lock, documentándolo explícitamente en bitácora `047`.
- En `tools/qa_play_solo_matrix.lua` se verifica el Dock en Arena; al quitar el botón duplicado `QUESTS` de `EconomyDockView` (pasando a 4 botones: `GRIMOIRE`, `ALTAR`, `SHOP`, `KEYS`), `QUESTS` sigue visible en `ArenaContextBar` Top-Left y `InteractionMatrixRules.computeHudRailVisibility` mantiene el contrato para `m65_interactions.spec.luau`.
</incertidumbre>

<criterios_aceptacion>
1. `python main.py --check` -> `4/4 [PASS]`, `--check-arch` -> `5/5 [PASS]`, `--test` -> `99/99 OK`, `--check-rules` -> `>= 21/23 PASS`.
2. `stylua --check src/ tests/luau/`, `selene src/`, `lune run tests/luau/*.spec.luau` (8/8), `rojo build default.project.json -o build.rbxlx` -> EXIT 0.
3. 3 capturas reales con mundo 3D visible (`1280x720`) en `assets_src/exports/qa_bloque3c_p2a/`.
4. 3 muestras Style Lock `512x512` RGBA limpias en `assets_src/exports/style_lock_v3/`.
</criterios_aceptacion>
```
