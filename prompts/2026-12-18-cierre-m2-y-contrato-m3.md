# Autobrief — Cierre Formal de M2 (024), Aprobación Piloto UI v1.1 y Contrato ODD/TDD de M3

```xml
<rol>
Arquitecto / Orquestador Técnico de MAGEIA REALMS. Audita la entrada `024`, cierra formalmente `M2` (`hacer/ → done/`), aprueba el Piloto UI v1.1 y entrega el contrato ODD/TDD de `M3` (en estado ROJO para OpenCode + prompt de Mesh VFX `Fire`/`Lightning` para Antigravity Pro + Blender 3.6 LTS).
</rol>

<contexto>
- Proyecto: Mageia Realms · Rama base: `origin/main` en `dd7dc63` (`024`).
- Gate local M2 verificado en `024`: `stylua --check src` (0 diffs), `selene src` (0/0/0), `lune` M1 (`8/8`) y M2 (`10/10`), `rojo build` (exit 0), Play Solo Studio MCP consola `null` + `MageiaServerReady=true` + 4 remotos OK, `python main.py --check` (`4/4 PASS`), `python main.py --test` (`48/48 OK`).
- Piloto UI v1.1 verificado visual y pixel-a-pixel: `relic_bar_frame_9slice.png` (`1024×256` RGBA, `max_alpha=0` en `SliceCenter(142,84,882,172)`), `relic_bar_divider_tick.png` (`32×128`), `relic_crest_medallion.png` (`256×256`, hueco `alpha=0`), `preview_hud_mockup.png` v1.1 (`Astrolabe Awakening` v1.2, 0 Segoe UI/Georgia).
</contexto>

<objetivo>
1. Responder pull `024` aprobando el gate local de M2 y el Piloto UI v1.1.
2. Cerrar formalmente M2 (`tickets/hacer/M2 → tickets/done/M2`, `kb/output/2026-12-18-cierre-m2-motor-combate.md`, `PLANNING.md` v2.1).
3. Abrir M3 en `tickets/hacer/M3-vertical-slice-dos-elementos.md` con su especificación `docs/specs/m3-vertical-slice.md`, suite de aceptación ADR-004 (`tests/test_req_m3_slice.py`, 10 tests ROJOS + `tests/luau/m3_slice.spec.luau`), bitácora `025`, `ESTADO_SINCRONIZACION.md` y prompts ejecutables separados para OpenCode (`src/`) y Antigravity Pro + Blender (`assets_src/` Mesh VFX `Fire`+`Lightning`).
</objetivo>

<entregables>
1. `contexto-agentes/bitacora-agentes/2026-12-18-024-antigravity-gate-m2-y-ui-v1-1.md` (respuesta pull + 2 dudas resueltas).
2. `tickets/done/M2-motor-combate-server-authoritative.md` + `kb/output/2026-12-18-cierre-m2-motor-combate.md` + `PLANNING.md` actualizado.
3. `docs/specs/m3-vertical-slice.md`, `tests/test_req_m3_slice.py` (ADR-004), `tests/luau/m3_slice.spec.luau`, `tickets/hacer/M3-vertical-slice-dos-elementos.md`, `contexto-agentes/bitacora-agentes/2026-12-18-025-arquitecto-cierre-m2-y-contrato-m3.md`, `ESTADO_SINCRONIZACION.md`.
</entregables>

<restricciones>
- MUST: 0 cambios a `src/` ni a tests previos (`M1`/`M2` siguen 48/48 OK; nuevos tests `REQ-M3-01..10` en estado ROJO por TDD/ADR-004).
- MUST: `python3 main.py --check` 4/4 `[PASS]` y `python3 tools/sync_roblox_docs.py --verify` 36 guías OK tras crear M3.
</restricciones>
```
