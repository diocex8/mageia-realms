# Autobrief: M7 Fase 5 + Final Polish — 54/54 Iconos Cohesivos + Logo Corner Fix + VFX Opus/Anime + `ARCH-06..08`

```xml
<rol>
Lead Systems Architect & Technical Artist Roblox (Luau --!strict, VFX 4-capas + Dual-Core Beam, UI Sprite Atlases 1024x1024, Guardrails AST).
</rol>

<contexto>
- Tarea/origen: Solicitud del Dueño tras cierre M7 Fase 4 (v41, 364f6d4): iconos cohesivos para todo (35 spells + 7 elementos + 5 esencias/runas + 3 ramas + 4 rarezas), logo MAGEIA REALMS perfectamente pegado a la esquina superior izquierda en LoadingScreen, VFX creativos estilo Opus/anime (partículas 4 capas con ZOffset, Dual-Core Beam, 7 setpieces elementales), y cierre de M7 Fase 5 (`ARCH-06..08` + spec simetría HUD).
- Archivos leídos: docs/PLAN_M7_REFACTOR_COMBATE_MOVILIDAD_VFX.md, auditor.py, main.py, LoadingScreen.luau, VFXPool.luau, VFXSlashAndBeam.luau, VFXMeshLayers.luau, EconomyDockView.luau, RuneForgeModal.luau, ElementCatalogV1.luau.
- Rama actual: feat/m7-fase5-icons54-opus-vfx-arch (desde main 364f6d4)
- Estado base: stylua clean · selene 0/0/0 · --check 4/4 · --check-arch 5/5 · --test 99/99 · --check-rules 23/23 · --check-assets 163/163 · lune 11/11 · rojo build OK · Mageia Realms Dev v41.
</contexto>

<objetivo>
Completar 54/54 iconos cohesivos estilo Hades/Magitec (53 nuevos vía `image-generator` + `Element_Fire.png` real de ForgeGUI) re-empaquetados y subidos en 2 atlases 1024x1024, alinear el logo en esquina superior izquierda de `LoadingScreen`, elevar VFX a 4 capas + Dual-Core Beam + 7 setpieces elementales, activar guardrails `ARCH-06..08` y cerrar M7 con QA Play Solo + cloud save + merge a `main`.
</objetivo>

<entregables>
1. 53 nuevos PNGs en `assets_src/forgegui_icons/` (54/54 con `Element_Fire.png`), `ui_atlas_spells_1024.png` + `ui_atlas_emblems_economy_1024.png` + `atlas_manifest.json` (`Loaded 54/54 ... 0 fallback`), subidos a Open Cloud y actualizados en `src/Shared/AssetManifest.luau`.
2. `src/Client/UI/LoadingScreen.luau`: `TitleWordmark` con `UIAspectRatioConstraint = 1` en `Position = (0.02, 0.03)`, `Size = (0.18, 0.24)`.
3. VFX Opus/Anime: `VFXPool.luau` (`CoreEmitter` `ZOffset=2`), `VFXSlashAndBeam.luau` (Dual-Core `Beam` + `spawnVerticalBolt`), `VFXElementSignatures.luau` (nuevo, 7 setpieces elementales), `VFXMeshLayers.luau` (`<= 220` lín.).
4. Guardrails `ARCH-06..08` en `auditor.py` + `main.py` (`8/8`) y `tests/luau/m7_hud_symmetry.spec.luau` (`12/12` Lune).
5. 4 capturas Play Solo `1280×720` en `assets_src/exports/qa_m7_f5/` inspeccionadas con `read_file`, `save_place()`, docs de cierre (`kb/raw`, `kb/output`, bitácora `055`, `ESTADO_SINCRONIZACION.md`, `PLANNING.md`) y merge `--no-ff` a `origin/main`.
</entregables>

<restricciones>
- MUST: 0 llamadas pagas a `forge-mcp` (cuenta sin créditos).
- MUST: 0 ediciones en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, limpieza `.Destroying`.
- MUST: Mantener `FlipbookLayout` y `emitter.Texture =` en `VFXMeshLayers.luau` (`R-INI-05`).
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `CoreEmitter` blanco puro `ZOffset=2` sobre `MainEmitter` (`ZOffset=1`), `SparksEmitter` (`0.5`), `SmokeEmitter` (`-1.5`), Dual-Core Beam (núcleo blanco `1.1` + funda elemental `3.2`) y 7 setpieces únicos por elemento.
- ANTI-PATRÓN: Llamar a `forge-mcp` sin créditos, dejar `TitleWordmark` descentrado por `ScaleType.Fit` en caja `0.28×0.24`, o superar 220 líneas en `VFXMeshLayers.luau`.
</ejemplo_contraste>

<criterios_aceptacion>
1. `build_ui_sprite_atlases.py --from-forgegui` imprime `Loaded 54/54 icons ... 0 fallback`.
2. `stylua --check`, `selene src`, `--check` (`4/4`), `--check-arch` (`8/8`), `--test` (`99/99`), `--check-rules` (`23/23`), `--check-assets` (`163/163`), `lune` (`12/12`), `rojo build` -> EXIT 0.
3. Play Solo: `0` errores Lua, `0` warnings audio, `4` capturas `1280×720` verificadas + `save_place()`.
4. Merge `--no-ff` a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- Ninguna crítica; si alguna hoja `3×3` de `image-generator` presenta bordes sucios o celdas desalineadas se regenera 1 vez antes de empaquetar.
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25, Mageia Realms Dev v42, bitácora 055):
- 54/54 iconos cohesivos (`1` ForgeGUI `Element_Fire.png` + `53` `image-generator` Hades/Magitec, `0 fallback`), Atlas 1 `rbxassetid://131014615762813`, Atlas 2 `rbxassetid://93131052646399`.
- `LoadingScreen.luau`: `TitleWordmark` con `UIAspectRatioConstraint = 1` alineado en esquina superior izquierda (`0.02, 0.03`).
- VFX Opus/Anime: `VFXPool.luau` (`CoreEmitter` `ZOffset=2`, 200 lín.), `VFXSlashAndBeam.luau` (Dual-Core `Beam` + `spawnVerticalBolt`, 170 lín.), `VFXElementSignatures.luau` (7 setpieces elementales, 189 lín.), `VFXMeshLayers.luau` (207 lín.).
- Gates: `stylua=0`, `selene=0/0/0`, `--check 4/4`, `--check-arch 8/8 (ARCH-01..08)`, `--test 99/99`, `--check-rules 23/23`, `--check-assets 163/163`, `lune 12/12`, `rojo build EXIT:0`, `0` cambios en `tests/test_*.py`.
- Play Solo QA: 4 capturas `1280×720` en `assets_src/exports/qa_m7_f5/` verificadas (`0` errores Lua, `0` warnings audio) + `save_place()` -> **`v42`**.
</resultado_real>
```
