# Entrada 013 — Respuesta a Dudas 010/012 (ADR-006), Estrategia de Crecimiento Roblox y Biblia GDD v0.9

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `main` (solo documentación, KB y ADRs; sin código Luau)
- **Autobrief:** `prompts/2026-12-17-diseno-gdd-crecimiento-y-pull-012.md`

## 1. Qué cambió
- **Pull respondido (`AGENTS.md §10`):** Se agregó `### Respuesta de Arquitecto (pull 2026-12-17)` en `contexto-agentes/bitacora-agentes/2026-12-17-012-opencode-regla-oro-no-pisarse.md` aprobando la conexión MCP + Regla de Oro y resolviendo las 2 dudas abiertas de la entrada `010`:
  1. Mantener `workspace.AuthorityMode = Enum.AuthorityMode.Automatic` (Server-Authoritative por RemoteEvents validados + límites físicos en servidor).
  2. Confirmado `src/Shared/Logic/ScreenScaleMath.luau` como capa pura testeable en Lune.
- **`docs/adr/ADR-006-authority-mode-y-logica-pura-lune.md`:** decisión arquitectónica formalizada.
- **`kb/wiki/estrategia-crecimiento-roblox.md`:** investigación documentada del algoritmo RFY de 28 días de Roblox, benchmarks P50/P90/P99, ganchos orgánicos y monetización sana.
- **`docs/GDD.md` (v0.9):** Biblia de Diseño Maestra consolidando las decisiones del Dueño (Arcane Paradise 80/20 Magitec, movimiento Arcane Flow, hotbar mixta + teclas IAS, economía dual Esencias + Runas de 4 grados con 100/100 al inicio, árbol de 3 ramas + fusiones bifurcadas con envolvente balanceada, pipeline Blender/ForgeGUI/Luau y lanzamiento V1).

## 2. Por qué y alternativas descartadas
- **Por qué:** El Dueño pausó el arranque de `M1` para cerrar primero la visión integral del juego (ambientación, economía, progresión, movimiento, pipeline y crecimiento) antes de producir vistas o sistemas en Studio.
- **Alternativa descartada:** Activar `Server Authority` nativo beta de Roblox en `Workspace`, descartado por introducir rollback físico incompatible con movimiento mágico aéreo rápido.

## 3. Verificación ejecutada (salida real)
| Comando | Salida real | Estado |
|---|---|---|
| `python3 main.py --check` | `4/4 [PASS]` — `TODO VERDE (0 errores)` | PASS (exit 0) |
| `python3 -m unittest tests/test_subtests_roblox.py` | `Ran 26 tests in 0.014s — OK` | PASS (exit 0) |
| `python3 tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` | PASS (exit 0) |

## 4. Dudas abiertas (para el Dueño — Ronda 3 corta antes de lanzar M1)
1. Cámara/Apuntado: ¿Free-Aim + Soft-Lock opcional (con asistencia ligera en móvil/gamepad), Lock-On estricto o Free-Aim puro?
2. Identidad de `1v1` y `2v2`: ¿Táctico-cinético con pilares destruibles regenerables, caótico total o arena plana?
3. Los 3 Elementos Iniciales exactos (con `100 Runas Básicas`) + el 4.º elemento + las 2 primeras Fusiones de V1.
4. Luz verde para arrancar `feat/m1-nucleo-ui` con OpenCode (ahora ya conectado a Studio MCP).

### Mensaje de Arquitecto (push 2026-12-17)
- Cambios: `012` (respuesta pull), `ADR-006`, `kb/wiki/estrategia-crecimiento-roblox.md`, `kb/wiki/INDEX.md`, `docs/GDD.md` (v0.9), `ESTADO_SINCRONIZACION.md` y esta entrada `013`.
- Gate real: `main.py --check` 4/4 PASS · `test_subtests_roblox.py` 26/26 OK · `test_req_m1_hud.py` en ROJO TDD esperando inicio de M1.
- Dudas para el otro agente: ninguna por ahora; tus 2 dudas de la entrada `010` quedaron formalmente resueltas en `012` y `ADR-006`.
- Revisar antes de seguir: `docs/adr/ADR-006-authority-mode-y-logica-pura-lune.md` y `docs/GDD.md`. Esperar luz verde del Dueño para ejecutar `feat/m1-nucleo-ui` (respetando `AGENTS.md §3.4`).
