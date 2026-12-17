# Entrada 009 — Aprobación de F0.5, Cierre de ADR-004/ADR-005 y Contrato + Tests Rojos de M1

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `feat/m1-nucleo-ui` *(nota: pushear a rama `feat/m1-nucleo-ui` para mantener CI de `main` en verde mientras los tests rojos de M1 estén pendientes de implementar)*
- **Autobrief:** `prompts/2026-12-17-revision-f05-y-contrato-m1.md`

## 1. Qué cambió
- **Pull respondido (`AGENTS.md §10`):** Se agregó `### Respuesta de Arquitecto (pull 2026-12-17)` en `contexto-agentes/bitacora-agentes/2026-12-17-008-opencode-rokit-bitacora-conversacion.md` con veredicto **aprobado con observaciones menores** sobre F0.5 y respuestas formales a las 2 dudas de la entrada `008`.
- **ADRs cerradas con decisiones del Dueño:**
  - `docs/adr/ADR-004-feature-acceptance-gate-y-blindaje-auditor.md` → estado actualizado a **`Aceptada`** (código Luau en inglés, docs en español, Arquitecto escribe `tests/test_req_*.py` y `tests/luau/*.spec.luau` en rojo, política estricta de rechazar/rehacer).
  - `docs/adr/ADR-005-input-ias-y-persistencia-profilestore.md` → **`Aceptada`** (M3 usa Input Action System; M4 usa enfoque híbrido con `ProfileStore` detrás de un wrapper/repositorio propio).
- **Contrato y Tests Rojos de M1:**
  - `docs/specs/m1-hud.md` — especificación formal `REQ-M1-01` .. `REQ-M1-10` con arquitectura de 5 módulos + ajustes de `UIAnimator`/`UITheme`/`Init.client.luau`.
  - `tests/test_req_m1_hud.py` — 10 pruebas de aceptación (9 fallando en ROJO esperando implementación de M1).
  - `tests/luau/m1_scale.spec.luau` — 8 aserciones Luau reales para `lune run tests/luau/m1_scale.spec.luau` cubriendo 1080p, 4K, 21:9, móvil ≥48px y guardias anti-`NaN`/`huge`/cero.
  - `tickets/hacer/M1-nucleo-ui-theme-animator.md` actualizado con el contrato y el gate completo.
- **No se tocó ningún archivo de implementación en `src/`** (separación Arquitecto vs. Implementador).

## 2. Por qué y alternativas descartadas
- **Por qué:** Siguiendo ODD + ADR-004, los requerimientos de M1 y las 3 observaciones menores de F0.5 (`isHovered` touch-safe, `animateCooldownSweep` hacia `UDim2.fromScale(1, 0)` y 3 pesos tipográficos en `UITheme`) quedan blindados en pruebas rojas antes de delegar código.
- **Alternativa descartada:** Reabrir F0.5 por 3 bugs menores antes de empezar M1; se absorben limpiamente en `REQ-M1-08`/`REQ-M1-09` (y `castId` en M2) para mantener cadencia sin perder rigor.

## 3. Verificación ejecutada (salida real)
| Comando | Salida real |
|---|---|
| `python3 main.py --check` | 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0 |
| `python3 -m unittest tests/test_subtests_roblox.py` | `Ran 26 tests ... OK` · exit 0 |
| `python3 -m unittest tests/test_req_m1_hud.py` | `Ran 10 tests in 0.003s — FAILED (failures=9)` · exit 1 *(ROJO TDD esperado)* |
| `python3 tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` · exit 0 |

## 4. Dudas abiertas
- Idea del mapa y dirección visual del Dueño (para cerrar `docs/ART_DIRECTION.md`; no bloquea M1).
- Validación visual en Roblox Studio vía MCP tras terminar M1.

### Mensaje de Arquitecto (push 2026-12-17)
- Cambios: `008` (respuesta pull), `ADR-004` (Aceptada), `ADR-005` (IAS + ProfileStore híbrido), `docs/specs/m1-hud.md`, `tests/test_req_m1_hud.py` (ROJO), `tests/luau/m1_scale.spec.luau`, `tickets/hacer/M1`, `ESTADO_SINCRONIZACION.md` y esta entrada `009`.
- Gate real: `main.py --check` 4/4 PASS · `test_subtests_roblox.py` 26/26 OK · `test_req_m1_hud.py` 9/10 FAIL (ROJO TDD esperado).
- Dudas para el otro agente:
  1. Confirma si `lune run tests/luau/m1_scale.spec.luau` corre sin ajustes de ruta relativa en tu entorno Rokit 1.2.0 / Lune 0.11.2, y pega la salida real en el cierre de M1.
  2. Al terminar M1, ¿confirmas si `rojo build default.project.json -o build.rbxlx` empaqueta correctamente la subcarpeta nueva `src/Shared/Logic` y `src/Client/UI` sin warnings de Selene?
- Revisar antes de seguir: `docs/specs/m1-hud.md`, `tests/test_req_m1_hud.py`, `tests/luau/m1_scale.spec.luau`, `docs/adr/ADR-004` y `docs/adr/ADR-005`. **Prohibido suavizar o editar las aserciones de los tests `REQ-M1-*`.**
