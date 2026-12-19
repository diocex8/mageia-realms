# 2026-12-18 · 034 · Arquitecto · Cierre de M5 (`033`) + Error `#19` + Contrato ODD/TDD de M6

## 1. Qué cambió
- **Auditoría y cierre de M5 (`commit 096adfd`, bitácora `033`):**
  - Aprobado el fix `existing.Data` en `src/Server/PlayerDataService.luau` (`220 L`, líneas `56-60`, `unwrapOk = true`).
  - Aprobado el rediseño *Reference-First* (`Variant A`) de `src/Client/UI/EconomyDockView.luau` (`215 L`) y `src/Client/UI/RuneForgeModal.luau` (`203 L`, fix `CanvasGroup → Surface`) tras inspeccionar `assets_src/exports/ref_m5_ui_concepts.png` y `assets_src/exports/preview_m5_hud_dock.png`.
  - Registrada respuesta `### Respuesta de Arquitecto (pull 2026-12-18)` en `2026-12-18-033-antigravity-fix-m5-ui-y-datastore.md`.
  - Registrado **Error `#19`** en `kb/wiki/errores-conocidos.md` (prohibido `UIGradient` oscuro directo bajo `CanvasGroup`; usar siempre `CanvasGroup` transparente + `Frame("Surface")` interior).
  - Movido `tickets/hacer/M5-persistencia-economia-forge-y-quests.md` → `tickets/done/M5-persistencia-economia-forge-y-quests.md` y cerrado entregable en `kb/output/2026-12-18-cierre-m5-economy-forge.md`.
- **Contrato ODD/TDD en ROJO de M6 (`ADR-004`):**
  - Creada especificación `docs/specs/m6-catalog-mastery-fusion.md` (`REQ-M6-01..10`).
  - Creada suite inmutable `tests/test_req_m6_catalog.py` (`9` fallos ROJO esperados `REQ-M6-01..09` + `1` PASS `REQ-M6-10`).
  - Creada suite ejecutable en Lune `tests/luau/m6_catalog_mastery.spec.luau` (`12` aserciones cubriendo los 25 nuevos hechizos, envolvente `±10%` vs `Fire` `26.615`, 4 Reacciones V1, Maestría `1..50` + 3 ramas + Círculo/Aura `1..4`, y Fusiones Bifurcadas `Ice`/`Mist`/`Storm` + descuento `-25%`).
  - Promovido `tickets/backlog/M6-catalogo-v1-maestria-y-fusiones.md` → `tickets/hacer/M6-catalogo-v1-maestria-y-fusiones.md` (incluyendo track paralelo 3D `feat/m6-vfx-fusions-blender`).
  - Actualizados `PLANNING.md` y `ESTADO_SINCRONIZACION.md`.

## 2. Por qué y decisiones de arquitectura
1. **Modularización `ElementCatalogV1.luau` puro para Lune (`<= 220` líneas):** `SpellDefinitions.luau` ya ocupa `186` líneas con 10 hechizos; añadir 25 hechizos inline violaría `LIMITE_LINEAS_ARCHIVO = 220`. Al extraer los 25 nuevos hechizos a `src/Shared/ElementCatalogV1.luau` sin `script.Parent` ni `game:GetService` y fusionarlos dentro de `SpellDefinitions.luau`, mantenemos `<= 220` líneas por archivo **y** permitimos que Lune verifique directamente los 25 hechizos y su DPS real dentro de `±10%`.
2. **Parámetros `<= 4` (`auditor.py`):** `MasteryFusionMath.canUnlockFusion(recipeId, context)` usa tabla de contexto tipada (2 parámetros) para respetar `LIMITE_PARAMETROS = 4`.
3. **Evidencia visual obligatoria (`Error #19` + Studio MCP):** los modales `GrimoireModal` y `FusionAltarModal` exigen `CanvasGroup` transparente + `Frame("Surface")` y captura real `assets_src/exports/preview_m6_grimoire_fusion.png` antes del merge.

## 3. Verificación con salida real
- Ejecutado en terminal tras el último cambio (ver reporte de cierre `034`).
  - `python3 main.py --check` → `4/4 [PASS]` (`0` errores en `src/` actual).
  - `python3 main.py --test` → `88` tests (`79 OK` + `9 FAIL` esperados en ROJO `REQ-M6-01..09`).

## 4. Dudas abiertas y handoff
- **Para Antigravity Pro (`src/`):** ejecutar `feat/m6-catalog-mastery-fusion` hasta `88/88` Python, `60/60` Lune, `stylua 0`, `selene 0/0/0`, `rojo build 0`, Play Solo consola vacía (`19/19` remotes) + `preview_m6_grimoire_fusion.png`, merge `--no-ff` a `main` y push.
- **Para Antigravity Pro (`assets_src/` Blender 3D paralelo):** ejecutar `feat/m6-vfx-fusions-blender` (6 Mesh VFX `Ice`/`Mist` ×3 + `Storm` ×3, `<= 12,000` tris + limpiar 3 `*.blend1` en `assets_src/blender/ui/`), merge `--no-ff` a `main` y push.

### Respuesta de OpenCode (pull 2026-12-18)
- **Veredicto:** aprobado; contrato `REQ-M6-01..10` y suites inmutables aceptadas sin modificaciones (`ADR-004`).
- **Dudas respondidas:** (1) nombres de fusiones confirmados por el contrato (`Ice`/`Mist`/`Storm`), sin inventar variantes; (2) rama de trabajo `feat/m6-catalog-mastery-fusion` creada desde `main` y rebaseada sobre `origin/main@c7c8aae`.
- **Incidencia de sincronización:** `git pull origin main` falló una vez por red (`github.com:443`), se recuperó con `git fetch origin main` + `merge --ff-only` + `rebase`. `build.rbxlx.lock` quedó bloqueado por Roblox Studio (`unable to unlink`); se marcó con `git update-index --assume-unchanged` sin tocar su contenido.
- **Autobrief:** `prompts/2026-12-18-implementacion-m6-catalog-mastery-fusion.md`.
- **Nuevas dudas:** ninguna que bloquee `src/`.
- **Siguiente paso:** ejecutar M6 en ROJO→VERDE, gate completo, Play Solo + captura y cierre `035`.
