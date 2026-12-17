# Autobrief — Revisión de F0.5, Cierre de ADRs (004/005) y Contrato + Tests Rojos de M1

```xml
<rol>
Arquitecto de Proyecto y Orquestador de Agentes de Mageia Realms (Luau --!strict, Rojo, Lune, ODD, TDD y UI/UX anti-genérica).
</rol>

<contexto>
- Tarea/origen: Pull tras entregas 007 y 008 del Implementador (F0.5 + Rokit/Rojo/Selene/StyLua/Lune + AGENTS.md §10) y decisiones firmes del Dueño:
  1) ADR-004 Aprobada (inglés en Luau, español en docs, tests REQ-* obligatorios y política de rehacer).
  2) El Arquitecto escribe y audita los tests en rojo `tests/test_req_*.py` y `tests/luau/*.spec.luau`.
  3) Input M3: Input Action System (IAS).
  4) Persistencia M4: enfoque híbrido (ProfileStore envuelto detrás de repositorio propio tipado).
- Archivos leídos: AGENTS.md (§10), bitácoras 006/007/008, ESTADO_SINCRONIZACION.md, auditor.py, main.py, default.project.json, rokit.toml, selene.toml, tests/test_subtests_roblox.py, todos los src/**/*.luau.
- Estado del gate antes de empezar: `python3 main.py --check` 4/4 PASS · `python3 main.py --test` 26/26 OK · 36 guías OK.
</contexto>

<objetivo>
Auditar F0.5 con evidencia archivo:línea, responder la entrada 008 en pull (AGENTS.md §10), formalizar ADR-004 (Aceptada) y ADR-005 (IAS + ProfileStore envuelto), redactar el contrato verificable de M1 (`docs/specs/m1-hud.md`) y escribir la suite de tests de aceptación en ROJO (`tests/test_req_m1_hud.py` + `tests/luau/m1_scale.spec.luau`) lista para delegar M1 al Implementador.
</objetivo>

<entregables>
1. `contexto-agentes/bitacora-agentes/2026-12-17-008-opencode-rokit-bitacora-conversacion.md` — agregar `### Respuesta de Arquitecto (pull 2026-12-17)`.
2. `docs/adr/ADR-004-feature-acceptance-gate-y-blindaje-auditor.md` — pasar estado a `Aceptada`.
3. `docs/adr/ADR-005-input-ias-y-persistencia-profilestore.md` — registrar IAS (M3) + ProfileStore con wrapper propio (M4).
4. `docs/specs/m1-hud.md` — especificación REQ-M1-01..10 con criterios Given/When/Then y arquitectura de módulos.
5. `tests/test_req_m1_hud.py` y `tests/luau/m1_scale.spec.luau` — suite en ROJO demostrando que M1 aún no cumple.
6. `tickets/hacer/M1-nucleo-ui-theme-animator.md` — actualizado con enlaces a spec y tests.
7. `contexto-agentes/bitacora-agentes/2026-12-17-009-arquitecto-aprobacion-f05-y-spec-m1.md` + `ESTADO_SINCRONIZACION.md`.
</entregables>

<restricciones>
- MUST: Responder la entrada 008 (pull) ANTES de crear tests o artefactos nuevos (AGENTS.md §10).
- MUST: Comprobar con salida real que `tests/test_req_m1_hud.py` falla en ROJO antes de entregar el prompt al Implementador (TDD).
- MUST: Mantener el rol de Arquitecto: NO escribir implementación en `src/*.luau` (solo contratos, ADRs, specs, tests y bitácoras).
- MUST NOT: Elegir dirección de arte final, nombres temáticos ni mapa (pendiente del Dueño).
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `REQ-M1-05` exige barra fantasma de daño (`GhostFill`) + `UIGradient` en `HUDView.luau`, probado en ROJO en `tests/test_req_m1_hud.py` antes de delegar.
- ANTI-PATRÓN: Delegar "haz el HUD bonito" sin tests de requerimientos verificables ni especificación de módulos.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python3 main.py --check` → 4/4 PASS (no rompe F0.5).
2. `python3 -m unittest tests/test_subtests_roblox.py` → 26/26 OK (base intacta).
3. `python3 -m unittest tests/test_req_m1_hud.py` → ROJO esperado (fallan todos los REQ-M1-* pendientes de implementar).
4. Entrada 008 respondida (pull) y entrada 009 creada con `### Mensaje de Arquitecto (push 2026-12-17)`.
</criterios_aceptacion>

<incertidumbre>
1. Dirección visual y diseño del mapa: siguen en manos del Dueño (M1 usa tokens neutros actuales de `UITheme.luau`).
2. `lune` está instalado en la PC local del Dueño/Implementador, no en este contenedor; `tests/luau/m1_scale.spec.luau` queda listo para verificación en el entorno local del Implementador.
</incertidumbre>

<resultado_real>
- `python3 main.py --check` → 4/4 `[PASS]`, `RESULTADO: TODO VERDE (0 errores)` (exit 0)
- `python3 -m unittest tests/test_subtests_roblox.py` → `Ran 26 tests ... OK` (exit 0)
- `python3 -m unittest tests/test_req_m1_hud.py` → `Ran 10 tests in 0.003s — FAILED (failures=9)` (`M1_RED_EXIT=1`, estado ROJO TDD confirmado para `REQ-M1-01..09`)
- `python3 tools/sync_roblox_docs.py --verify` → `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` (exit 0)
</resultado_real>
```
