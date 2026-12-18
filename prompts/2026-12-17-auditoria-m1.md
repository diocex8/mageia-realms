# Autobrief — Auditoría Estricta de M1 (`main` commit `95ef297`) y Endurecimiento `REQ-M1-11..12`

```xml
<rol>
Arquitecto de Proyecto y Auditor de Calidad Luau/UI-UX de MAGEIA REALMS (ODD, TDD estricto ADR-004, Regla de Oro ADR-001).
</rol>

<contexto>
- Origen: El Dueño autorizó el merge de `feat/m1-nucleo-ui` a `main` (`95ef297`) para que el Arquitecto pudiera auditarlo, y reportó que al inspeccionar el HUD en Studio se veía feo y superpuesto.
- Archivos leídos: `AGENTS.md`, `PLANNING.md`, `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md`, `docs/ART_DIRECTION.md` v1.0, `docs/specs/m1-hud.md`, `tests/test_req_m1_hud.py`, `tests/luau/m1_scale.spec.luau`, `default.project.json`, bitácora `015`, `ESTADO_SINCRONIZACION.md`, `kb/raw/2026-12-18-m1-hud-implementacion.md`, `kb/output/2026-12-18-sesion-m1-cierre.md`, `tickets/hacer/M1-nucleo-ui-theme-animator.md` y los 10 archivos Luau en `src/` (`ScreenScaleMath`, `ScreenScaler`, `ResourceBar`, `HotbarSlot`, `HUDView`, `Init.client`, `UITheme`, `UIAnimator`, `Init.server`, `SpellRequestService`).
- Hallazgos reales verificados por lectura de código y ejecución de `python3 main.py --check` / `--test`:
  - `REQ-M1-01..10` y `m1_scale.spec.luau` NO fueron alterados (cumple ADR-004) y pasan 36/36.
  - PERO existen 4 defectos CRÍTICOS/ALTOS reales (cajas blancas opacas de `CanvasGroup`, superposición matemática `Hotbar Y=[0.06..0.76]` vs `ManaBar Y=[0.74..0.84]`, `ResourceBar.update` roto por `FindFirstChild("Fill")` no recursivo, `HUDView.setElement` no cambia spells/paleta, `UIAnimator` dibuja `UIStroke` negro sobre `TextButton` invisible y `pulseReady`/`shakeRejected` no funcionan, además de antipatrón de escribir en `ReplicatedStorage` desde `Init.client.luau` y fuga en `ScreenScaler` al cambiar `CurrentCamera`).
</contexto>

<objetivo>
Emitir veredicto formal de **RECHAZADO** con evidencia `archivo:línea`, responder la duda de OpenCode sobre el doble bootstrap de Rojo (`Resuelta por: Arquitecto en 016`), blindar `docs/specs/m1-hud.md` + `tests/test_req_m1_hud.py` con `REQ-M1-11` y `REQ-M1-12` en ROJO TDD (sin tocar `REQ-M1-01..10`), registrar las 2 nuevas trampas en `kb/wiki/errores-conocidos.md`, cerrar bitácora `015` (pull) + `016` (push) + `ESTADO_SINCRONIZACION.md` + ticket M1, y entregar el prompt quirúrgico de corrección para OpenCode en la rama `fix/m1-hud-layout-y-funcional`.
</objetivo>

<entregables>
1. `docs/specs/m1-hud.md` — añadir `REQ-M1-11` (geometría sin superposición, `BackgroundTransparency = 1` en `CanvasGroup`, paleta Divina Obsidiana/Oro de `ART_DIRECTION.md §5`, `ResourceBar.update` funcional + `GhostFill`, `HUDView.setElement` real) y `REQ-M1-12` (`PlayerGui` guard local sin mutar `ReplicatedStorage`, reconexión `CurrentCamera` en `ScreenScaler`, `HotbarSlot` apuntando a `Surface` para animaciones + cuenta regresiva real + `HUDView` tipado).
2. `tests/test_req_m1_hud.py` — añadir `test_req_m1_11_*` y `test_req_m1_12_*` en ROJO TDD sin alterar `REQ-M1-01..10`.
3. `kb/wiki/errores-conocidos.md` — añadir Trampas #13 (`CanvasGroup` opaco blanco / recorte / `UIListLayout`) y #14 (`Init.*.luau` case-insensitive en Rojo/Windows y no mutar `ReplicatedStorage` desde cliente).
4. `contexto-agentes/bitacora-agentes/2026-12-18-015-opencode-m1-implementado.md` — añadir `### Respuesta de Arquitecto (pull 2026-12-17)`.
5. `contexto-agentes/bitacora-agentes/2026-12-18-016-arquitecto-auditoria-m1-rechazo-y-fix.md` + `ESTADO_SINCRONIZACION.md` + `tickets/hacer/M1-nucleo-ui-theme-animator.md` (se mantiene en `hacer/`, NO `done/`).
6. Prompt maestro de corrección para OpenCode en rama `fix/m1-hud-layout-y-funcional` (incluyendo verificación geométrica `AbsolutePosition`/`AbsoluteSize` de 0 superposición en Studio MCP).
</entregables>

<restricciones>
- MUST: No modificar código `src/*.luau` (el Arquitecto audita y escribe tests/contratos; OpenCode implementa).
- MUST: No tocar ni suavizar una sola aserción de `REQ-M1-01..10` ni `tests/luau/m1_scale.spec.luau`.
- MUST: Respetar ADR-001 (jamás pedir edición de scripts por MCP).
- MUST: Ejecutar y pegar salida real de `python3 main.py --check`, `python3 main.py --test` (mostrando `REQ-M1-01..10` PASS y `REQ-M1-11..12` FAIL en ROJO TDD) y `python3 tools/sync_roblox_docs.py --verify`.
</restricciones>

<criterios_aceptacion>
1. `python3 main.py --check` -> 4/4 PASS (exit 0).
2. `python3 -m unittest tests/test_subtests_roblox.py` -> 26/26 OK (exit 0).
3. `python3 -m unittest tests/test_req_m1_hud.py` -> `REQ-M1-01..10` OK y `REQ-M1-11..12` FAIL en ROJO TDD (demostrando que los nuevos tests atrapan los bugs reales actuales).
4. Bitácora `015` respondida (pull), `016` creada (push), `ESTADO_SINCRONIZACION.md` con batuta en OpenCode (`fix/m1-hud-layout-y-funcional`) y ticket M1 permanece en `tickets/hacer/`.
</criterios_aceptacion>

<incertidumbre>
1. No se cuenta con binarios `lune`/`selene`/`stylua`/`rojo` ni Studio MCP en este contenedor; la validación en vivo de `AbsolutePosition`/`AbsoluteSize` y `screen_capture` queda exigida como criterio de aceptación bloqueante en el prompt de OpenCode.
</incertidumbre>

<resultado_real>
- `python3 main.py --check` -> exit 0 · 4/4 `[PASS]` (`TODO VERDE (0 errores)`)
- `python3 -m unittest tests/test_subtests_roblox.py` -> exit 0 · `Ran 26 tests in 0.017s — OK`
- `python3 tools/sync_roblox_docs.py --verify` -> exit 0 · `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`
- `python3 -m unittest tests/test_req_m1_hud.py -v` -> `Ran 12 tests in 0.012s — FAILED (failures=2)`: `REQ-M1-01..10` OK (intactos, ADR-004), `REQ-M1-11` y `REQ-M1-12` FAIL en ROJO TDD atrapando los defectos reales de M1.
- Bitácora `015` respondida (pull), `016` creada (push), `ESTADO_SINCRONIZACION.md` con batuta en OpenCode (`fix/m1-hud-layout-y-funcional`) y ticket M1 permanece en `tickets/hacer/`.
</resultado_real>
```
