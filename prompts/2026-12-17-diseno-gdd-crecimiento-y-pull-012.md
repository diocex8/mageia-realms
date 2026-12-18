# Autobrief — Respuesta Pull 012 (AuthorityMode + ScreenScaleMath), Estrategia de Crecimiento Roblox y Biblia GDD v0.9

```xml
<rol>
Arquitecto de Proyecto, Diseñador de Sistemas de Juego y Asesor de Crecimiento Roblox para Mageia Realms.
</rol>

<contexto>
- Tarea/origen:
  1) Pull tras entradas 010, 011 y 012 de OpenCode (Studio MCP conectado, Regla de Oro ADR-001 formalizada, 2 dudas abiertas: `AuthorityMode=Automatic` y `ScreenScaleMath.luau`).
  2) Conversación de diseño de producto con el Dueño: ambientación Arcane Paradise (80% fantasía arcana luminosa estilo Tate no Yuusha / islas elementales + 20% enclaves/elementos Magitec), economía de Esencias + Runas por grados (100/100 al inicio), maestría con bifurcación de fusiones, movimiento libre "Arcane Flow", pipeline Blender/ForgeGUI/Luau y estrategia de crecimiento/monetización en Roblox.
- Archivos leídos: entradas 009, 010, 011, 012, ESTADO_SINCRONIZACION.md, docs/adr/ADR-001, kb/docs/roblox/studio-mcp.md, investigación primaria de métricas Roblox RFY 28 días y benchmarks P50/P90/P99.
</contexto>

<objetivo>
Responder las 2 dudas de OpenCode en la entrada 012 (AGENTS.md §10), formalizar ADR-006, documentar la estrategia verificada de crecimiento/retención/monetización en `kb/wiki/estrategia-crecimiento-roblox.md`, consolidar todas las decisiones acordadas en `docs/GDD.md` (marcando explícitamente las 3 decisiones finales aún abiertas para el Dueño) y dejar entrada 013 + `ESTADO_SINCRONIZACION.md`.
</objetivo>

<entregables>
1. `contexto-agentes/bitacora-agentes/2026-12-17-012-opencode-regla-oro-no-pisarse.md` — añadir `### Respuesta de Arquitecto (pull 2026-12-17)`.
2. `docs/adr/ADR-006-authority-mode-y-logica-pura-lune.md` — decisión sobre `AuthorityMode=Automatic` vs Server Authority nativo y confirmación de `src/Shared/Logic/`.
3. `kb/wiki/estrategia-crecimiento-roblox.md` + enlace en `kb/wiki/INDEX.md` — métricas verificadas (D1/D7/D30, QPTR, 60 min cap, conversión, ARPPU, LiveOps y ganchos orgánicos).
4. `docs/GDD.md` — Biblia de Diseño v0.9 con economía (Esencias + Runas por 4 grados, 100/100 inicial), progresión/maestría/fusiones bifurcadas, movimiento Arcane Flow, pipeline técnico y monetización.
5. `contexto-agentes/bitacora-agentes/2026-12-17-013-arquitecto-gdd-crecimiento-y-respuestas-010.md` + `ESTADO_SINCRONIZACION.md`.
</entregables>

<restricciones>
- MUST: Responder la entrada 012 (pull) antes de cualquier otro artefacto (AGENTS.md §10).
- MUST: Citar cifras verificadas y distinguir claramente decisiones aprobadas por el Dueño de puntos aún abiertos (cámara lock-on, identidad 1v1/2v2, 3 elementos iniciales).
- MUST NOT: Modificar `src/*.luau`, `tests/*.py` ni bloquear M1; el código sigue delegado a OpenCode.
- MUST NOT: Elegir por cuenta propia los puntos pendientes del Dueño.
</restricciones>

<criterios_aceptacion>
1. `python3 main.py --check` → 4/4 PASS (exit 0).
2. `python3 -m unittest tests/test_subtests_roblox.py` → 26/26 OK (exit 0).
3. Entrada 012 respondida (pull) y entrada 013 creada con `### Mensaje de Arquitecto (push 2026-12-17)`.
</criterios_aceptacion>

<incertidumbre>
1. Cámara (Free-Aim + Soft-Lock opcional vs Lock-On estricto), estilo de 1v1/2v2 y los 3 elementos iniciales exactos quedan abiertos para confirmación del Dueño en la Ronda 3 corta.
2. Moodboard visual final (3–5 referencias concretas) pendiente para cerrar `docs/ART_DIRECTION.md`.
</incertidumbre>

<resultado_real>
- `python3 main.py --check` -> exit 0 · 4/4 `[PASS]` (`TODO VERDE (0 errores)`)
- `python3 -m unittest tests/test_subtests_roblox.py` -> exit 0 · `Ran 26 tests in 0.014s — OK`
- `python3 tools/sync_roblox_docs.py --verify` -> exit 0 · `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`
- `AGENTS.md §10` cumplido: pull respondido en `012` + push creado en `013` + `ESTADO_SINCRONIZACION.md` actualizado.
</resultado_real>
```
