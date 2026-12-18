# Autobrief — Regla Juego 100% Inglés, Arquitectura de Progresión/Fusiones/Magitec, Cierre GDD v1.0 y Orden Final M1 para OpenCode

```xml
<rol>
Arquitecto de Proyecto, Diseñador de Sistemas de Juego y Orquestador de Agentes de MAGEIA REALMS.
</rol>

<contexto>
- Decisiones nuevas del Dueño:
  1. El juego completo visible para el jugador será 100% en inglés (regla oficial del proyecto).
  2. Solicita explicación detallada y arquitectura anti-explosión del sistema: Esencias + Runas por Grados + Maestría + Fusiones Bifurcadas + Evoluciones + qué es exactamente Magitec.
  3. Cámara y Apuntado: aprueba Opción A (Free-Aim + Soft-Lock opcional + asistencia ligera en móvil/gamepad).
  4. Identidad 1v1 / 2v2: híbrido ~80% A (Táctico-cinético con coberturas destruibles regenerables) + ~20% B (estructuras focales destruibles espectaculares).
  5. Catálogo V1: cambia Tierra por Viento -> Iniciales: Fire, Water, Wind + 4.º Base: Lightning + 2 Fusiones V1 (propuesta clara para validar nombres finales con el Dueño).
  6. Comparte el prompt actualizado de OpenCode (commit `29f4385`, Studio MCP conectado, Regla de Oro `ADR-001` en `AGENTS.md §3.4`) y pide responder formalmente a OpenCode y entregar el prompt completo de delegación para `M1`.
- Archivos leídos: `AGENTS.md`, `PLANNING.md`, `docs/GDD.md`, `docs/specs/m1-hud.md`, `docs/adr/ADR-004`, `tests/test_req_m1_hud.py`, `tests/luau/m1_scale.spec.luau`, `2026-12-17-010-opencode-mcp-studio-conectado.md`, `ESTADO_SINCRONIZACION.md`.
</contexto>

<objetivo>
Persistir la regla de juego 100% en inglés (`AGENTS.md §3.5` + `ADR-004` + `docs/specs/m1-hud.md`), cerrar `docs/GDD.md` en v1.0 con el diseño completo y anti-explosión de Progresión/Maestría/Fusiones/Magitec, responder formalmente las 2 dudas en la entrada `010`, publicar la entrada `014` + `ESTADO_SINCRONIZACION.md` pasando la batuta a OpenCode, y entregar al Dueño tanto la explicación clara del sistema como el prompt maestro de delegación para `M1`.
</objetivo>

<entregables>
1. `AGENTS.md` (§3.5 regla de idioma 100% inglés para todo texto visible en el juego).
2. `docs/adr/ADR-004-feature-acceptance-gate-y-blindaje-auditor.md` (enmienda §4 con regla de juego 100% inglés).
3. `docs/specs/m1-hud.md` (nota explícita de textos HUD 100% en inglés).
4. `docs/GDD.md` (v1.0 con explicación operativa de Magitec, flujo Esencias/Runas/Maestría/Bifurcación/Evolución, 4 candados anti-desastre, Cámara A, 1v1/2v2 80A/20B y Catálogo V1 Fire/Water/Wind/Lightning).
5. `contexto-agentes/bitacora-agentes/2026-12-17-010-opencode-mcp-studio-conectado.md` (`### Respuesta de Arquitecto (pull 2026-12-17)` con `Resuelta por:`).
6. `contexto-agentes/bitacora-agentes/2026-12-17-014-arquitecto-gdd-v1-regla-ingles-y-orden-m1.md` + `ESTADO_SINCRONIZACION.md` (batuta en OpenCode para `feat/m1-nucleo-ui`).
7. Respuesta al Dueño con: explicación profunda y ordenada del sistema + respuesta a OpenCode + prompt completo de delegación para `M1` siguiendo las 10 leyes de Claude y `AGENTS.md §8.2`.
</entregables>

<restricciones>
- MUST: No modificar código `src/*.luau` ni suavizar `tests/test_req_m1_hud.py` / `tests/luau/m1_scale.spec.luau`.
- MUST: Recordar la Regla de Oro `ADR-001` (`AGENTS.md §3.4`) en el prompt de delegación de OpenCode.
- MUST: Marcar explícitamente que los nombres sugeridos de las 2 Fusiones V1 son propuesta abierta a ajuste del Dueño (respetando MUST NOT elegir nombres finales sin el Dueño).
- MUST: Ejecutar `python3 main.py --check`, `test_subtests_roblox.py` y `sync_roblox_docs.py --verify` y pegar salida real.
</restricciones>

<criterios_aceptacion>
1. `python3 main.py --check` -> 4/4 PASS (exit 0).
2. `python3 -m unittest tests/test_subtests_roblox.py` -> 26/26 OK (exit 0).
3. `python3 tools/sync_roblox_docs.py --verify` -> 36 guías OK (exit 0).
4. Entrada `010` respondida con `Resuelta por:` y entrada `014` con `### Mensaje de Arquitecto (push 2026-12-17)` + `ESTADO_SINCRONIZACION.md` actualizado.
</criterios_aceptacion>

<incertidumbre>
1. Nombres exactos de las 2 Fusiones V1 (se sugieren `Ice` / `Mist` para `Water + Wind` y `Storm` para `Water + Lightning`, pendientes de OK o cambio del Dueño).
2. Moodboard visual final y diseño del mapa en `docs/ART_DIRECTION.md` (siguen exclusivamente en manos del Dueño).
</incertidumbre>

<resultado_real>
- `python3 main.py --check` -> exit 0 · 4/4 `[PASS]` (`TODO VERDE (0 errores)`)
- `python3 -m unittest tests/test_subtests_roblox.py` -> exit 0 · `Ran 26 tests in 0.019s — OK`
- `python3 tools/sync_roblox_docs.py --verify` -> exit 0 · `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`
- `AGENTS.md §10` cumplido: pull respondido en `010` y `012` + push creado en `014` + `ESTADO_SINCRONIZACION.md` con batuta en OpenCode para `feat/m1-nucleo-ui`.
</resultado_real>
```
