# Autobrief — M6.5 Bloque 3C · Paso 2B (6 Fixes Error #48 + 2 UI Sprite Atlases 1024x1024 + 8 Flipbooks 4x4 + Clips Mixamo R15)

```xml
<rol>
Technical Artist Roblox (Blender 3.6 LTS + Open Cloud + Studio MCP + Image Pipeline) & Implementador Luau (--!strict) para MAGEIA REALMS.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative, ADR-001 / ADR-004 / ADR-005).
- Rama activa: `feat/m65-bloque3c-paso2b-fixes-atlas-flipbooks-r15` (creada desde `main` @ `3c8487d`).
- Entradas previas leídas: `bitacora 047` (con respuesta Arquitecto), `kb/wiki/errores-conocidos.md` (`#1..#48`), `auditor.py`, `tools/audit_middle_rules.py`, `prompts/2026-12-22-m65-bloque3c-paso2b-fixes-atlas-flipbooks-r15.md`, `ModalKit.luau`, `OwnerAdminModal.luau`, `VFXMeshLayers.luau`, `CharacterAnimationController.luau`, `AnimationPoseCurves.luau`, `GrimoireModal.luau`, `GrimoireBodyView.luau`, `GrimoireRankStyle.luau`, `FusionAltarModal.luau`, `RuneForgeModal.luau`.
- Mixamo del Dueño disponible en `assets_src/mixamo/` (`12` clips raíz + `Magic Spell Pack.zip` descomprimido en `assets_src/mixamo/magic_spell_pack/`, `Bouncing Fight Idle.fbx` archivado en `assets_src/mixamo/unused/`).
</contexto>

<objetivo>
(1) Erradicar los 6 bugs visuales de Error #48 (0 Z-fighting en Arena/Altar/Círculo, arcos sólidos continuos, ZIndex estricto Lobby/Modales + ocultar LeftRail/ADMIN/Golem billboards en Lobby, halo dorado tras el Logo, lajas piedra oscura sin quemar), (2) producir y subir 2 UI Sprite Atlases `1024x1024` bajo Style Lock (54 iconos: 35 hechizos, 7 blasones, 5 divisas, 3 ramas, 4 rarezas) logrando `python main.py --check-rules` = `23/23 PASS (100%)` y 0 rombos, (3) generar y subir 8 Flipbooks `4x4` (`1024x1024` RGBA) para `AssetManifest.VFX` + `VFXMeshLayers`, y (4) retargetear/integrar los clips Mixamo R15 (11 acciones combate + `LobbyIdle`/`EnterCombat`/`ExitCombat`/`CombatIdle`/`CombatRun`) con fallback seguro de `CastPoint`.
</objetivo>

<entregables>
1. Fixes Error `#48` en Blender (`generate_paso2a_arena_pack.py`), `Mageia Realms Dev` (`Workspace/ArenaGeometry`, `Baseplate`) y Luau (`LobbyCameraController`, `LobbyMenuView`, `ModalKit`, `OwnerAdminModal`, `DummyRigBuilder`, `VFXGroundFracture`, `VFXMeshLayers`, `Init.client`).
2. `assets_src/exports/atlases/ui_atlas_spells_1024.png` (35 hechizos) y `assets_src/exports/atlases/ui_atlas_emblems_economy_1024.png` (7 blasones + 5 divisas + 3 ramas + 4 rarezas) subidos vía Open Cloud y cableados en `AssetManifest.luau`, `MagitecKit`, `HotbarSlot`, `EconomyDockView`, `GrimoireBodyView`, `GrimoireRankStyle`, `FusionAltarModal`, `RuneForgeModal` (0 rombos + personalización elemental del Hotbar).
3. 8 Flipbooks `4x4` (`1024x1024` RGBA) en `assets_src/exports/flipbooks/` subidos vía Open Cloud y cableados en `AssetManifest.VFX` + `VFXMeshLayers.luau`.
4. Clips R15 retargeteados desde Mixamo en `assets_src/exports/animations/` + integración real en `AssetManifest.Animations` y `CharacterAnimationController.luau` (incl. `LobbyIdle`, `EnterCombat`, `ExitCombat`, `CombatIdle`, `CombatRun` y fallback temporizado de `CastPoint`).
5. 4 capturas QA reales con escena 3D (`1280x720`) en `assets_src/exports/qa_bloque3c_p2b/`: `p2b_main_menu_clean.jpg`, `p2b_grimoire_no_diamonds.jpg`, `p2b_hud_hotbar_icons.jpg`, `p2b_combat_flipbook_r15.jpg`.
6. Bitácora `048` con análisis crítico honesto (qué mejoró, qué sigue siendo mejorable, limitaciones reales), actualización de `ESTADO_SINCRONIZACION.md`, `VERSION_INDEX.md`, `kb/output/` y merge `--no-ff` a `origin/main`.
</entregables>

<restricciones>
- MUST: 0 cambios en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza en `.Destroying`, 0 `Color3` literales fuera de `UITheme`/`ElementVFXProfile`.
- MUST: Mantener paridad `auditor.py` y `0` `*.blend1`.
- MUST: Respetar Errores `#44..#48`.
</restricciones>
```
