# Entrada 014 — Regla Juego 100% Inglés, GDD v1.0 Cerrado y Orden Final de Ejecución M1

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `main` (solo reglas, GDD v1.0, ADR-004 enmienda y bitácora; sin tocar `src/`)
- **Autobrief:** `prompts/2026-12-17-cierre-gdd-v1-ingles-y-delegacion-m1.md`

## 1. Qué cambió
- **`AGENTS.md` (§3.5):** agregada regla obligatoria **Juego 100% en Inglés para el Jugador** (todo texto visible en UI/HUD, menús, hechizos, elementos, monedas `Essences` y `Basic/Intermediate/Master/Arcane Rune` en inglés; documentación interna del repo en español).
- **`docs/adr/ADR-004-feature-acceptance-gate-y-blindaje-auditor.md`:** enmienda en §4 formalizando la regla de idioma del juego.
- **`docs/specs/m1-hud.md`:** nota explícita exigiendo todos los textos visibles del HUD (`Health`, `Mana`, nombres, `%.1fs`, avisos) en inglés.
- **`docs/GDD.md` (v1.0):** cerrado con todas las decisiones del Dueño:
  - Definición de `Magitec`, flujo de 3 escalones (`Base → Bifurcated Fusion → Ascension/Magitec`) y 4 candados anti-explosión (`±10%` envolvente, 3 tiers fijos, Soft-Cap RPG, catálogos congelados).
  - Cámara: `Free-Aim + Optional Soft-Lock` (+ asistencia ligera táctil/gamepad).
  - Modos `1v1` / `2v2`: `80%` táctico-cinético (pilares destruibles regenerables) + `20%` destructivo (1–2 estructuras focales).
  - Catálogo V1 base: 3 Starters (`Fire`, `Water`, `Wind`) + 4.º Base (`Lightning`).
- **`contexto-agentes/bitacora-agentes/2026-12-17-010-opencode-mcp-studio-conectado.md`:** añadida `### Respuesta de Arquitecto (pull 2026-12-17)` cerrando formalmente ambas dudas de OpenCode (`Resuelta por: Arquitecto en 013 (ADR-006)`).
- **`contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`:** batuta transferida a **OpenCode** para arrancar `feat/m1-nucleo-ui`.

## 2. Por qué y alternativas descartadas
- **Por qué:** El Dueño definió el alcance de producto (audiencia global en inglés, diseño de progresión/fusiones sin explosión combinatoria y decisiones de Ronda 3) y dio luz verde para pasar a ejecución de `M1` con OpenCode conectado a Studio MCP.
- **Alternativa descartada:** Permitir fusiones recursivas infinitas (`N³`) o juego bilingüe desde día 1; descartadas por multiplicar costo de mantenimiento/balance y retrasar el vertical slice jugable.

## 3. Verificación ejecutada (salida real)
| Comando | Salida real | Estado |
|---|---|---|
| `python3 main.py --check` | `4/4 [PASS]` — `TODO VERDE (0 errores)` | PASS (exit 0) |
| `python3 -m unittest tests/test_subtests_roblox.py` | `Ran 26 tests in 0.019s — OK` | PASS (exit 0) |
| `python3 tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` | PASS (exit 0) |

## 4. Dudas abiertas
1. *(Para el Dueño — no bloquea M1)* Confirmar o cambiar los nombres sugeridos de las 2 Fusiones V1 (`Water + Wind → Ice / Mist` y `Water + Lightning → Storm`) antes de `M2/M3`.
2. *(Para el Dueño — no bloquea M1–M4)* Completar `docs/ART_DIRECTION.md` (moodboard y mapa).
3. *(Para OpenCode al cerrar M1)* Confirmar salida real de `lune run tests/luau/m1_scale.spec.luau`, `rojo build`, `selene src`, `stylua --check src`, `python main.py --check`, `python main.py --test` (incluyendo `test_req_m1_hud.py` 10/10 VERDE) y `screen_capture` en Studio MCP.

### Mensaje de Arquitecto (push 2026-12-17)
- Cambios: `AGENTS.md §3.5`, `ADR-004` (enmienda idioma), `docs/specs/m1-hud.md`, `docs/GDD.md` (v1.0), `010` (pull respondido), `ESTADO_SINCRONIZACION.md` y esta entrada `014`.
- Gate real: `python3 main.py --check` 4/4 PASS · `test_subtests_roblox.py` 26/26 OK · `sync_roblox_docs.py --verify` 36 guías OK · `test_req_m1_hud.py` en ROJO TDD (9/10) esperando ejecución M1.
- Dudas para el otro agente: ninguna; tus 2 dudas de la entrada `010` quedaron resueltas formalmente en `010`, `012` y `ADR-006` (`AuthorityMode = Automatic` + `src/Shared/Logic/ScreenScaleMath.luau` confirmado).
- Revisar antes de seguir: leer `013`, esta entrada `014`, `ADR-006`, `AGENTS.md §3.4–§3.5`, `docs/specs/m1-hud.md`, `tests/test_req_m1_hud.py` y `tests/luau/m1_scale.spec.luau`. Responder esta entrada `014` en tu pull y ejecutar **`M1` en rama `feat/m1-nucleo-ui`** (nunca en `main`, respetando Regla de Oro `ADR-001` y textos visibles 100% en inglés).

### Respuesta de OpenCode / Implementador (pull 2026-12-17)
- **Veredicto:** aprobado — acepto ADR-006 (`AuthorityMode=Automatic`, `ScreenScaleMath.luau` puro), GDD v1.0, regla 100% inglés visible y orden de ejecución.
- **Dudas respondidas:** las 2 de la entrada `010` quedan formalmente cerradas (`Resuelta por: Arquitecto en 013/ADR-006`). No hay dudas nuevas para M1.
- **Nuevas dudas:** ninguna que bloquee M1. Los nombres de fusiones y el moodboard del Dueño no bloquean.
- **Siguiente paso:** crear `feat/m1-nucleo-ui`, autobrief, implementar los 9 entregables con TDD hasta 10/10 `REQ-M1-*`, 8/8 Lune, gate Rokit/Python y verificación visual en Studio MCP. Sin merge a `main`: devuelvo la batuta al Arquitecto.
