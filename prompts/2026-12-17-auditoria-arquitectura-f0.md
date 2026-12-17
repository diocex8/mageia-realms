# Autobrief — Auditoría Integral de Arquitectura, Documentación y Gate de Calidad (Post-F0)

```xml
<rol>
Arquitecto de Proyecto y Orquestador de Agentes de Mageia Realms (Roblox Studio/Luau --!strict, Rojo, Studio MCP, ODD, TDD y seguridad Server-Authoritative).
</rol>

<contexto>
- Tarea/origen: Petición directa del Dueño — análisis completo del proyecto (documentación, código base F0, auditor, tests y configuraciones) para detectar fallas, huecos y reglas faltantes antes de iniciar M1, y establecer el flujo de tests de requerimientos por feature.
- Archivos leídos: AGENTS.md, PLANNING.md, HANDOFF.md, README.md, package.json, default.project.json, rokit.toml, selene.toml, .luaurc, .github/workflows/ci.yml, auditor.py, main.py, tests/test_subtests_roblox.py, tools/sync_roblox_docs.py, docs/UI_UX_GUIDE.md, docs/METHODOLOGIES.md, docs/ART_DIRECTION.md, docs/WORKFLOW.md, docs/TESTING.md, docs/ROLES.md, docs/adr/ADR-001..003, kb/README.md, kb/wiki/INDEX.md, kb/wiki/errores-conocidos.md, kb/wiki/arquitectura-roblox-datamodel.md, kb/wiki/sistema-ui-ux-antigenerico.md, kb/wiki/reglas-prompting.md, kb/wiki/metodologias-adoptadas.md, kb/ideas/BACKLOG.md, kb/referencias/blender.md, kb/output/2026-12-17-sesion-f0-cierre.md, tickets/README.md, tickets/done/F0, tickets/hacer/M1, tickets/backlog/M2..M6, contexto-agentes/bitacora-agentes/PROTOCOLO.md, ESTADO_SINCRONIZACION.md, 002, 005, src/Shared/*.luau, src/Server/*.luau, src/Client/Init.client.luau.
- Rama actual: entorno workspace sin directorio `.git` (verificado con `git branch --show-current`).
- Estado del gate antes de empezar: verde nominal (4/4 PASS, 13/13 OK, 36 guías OK), pero con falsos negativos críticos por auditar.
</contexto>

<objetivo>
Entregar una auditoría completa con evidencia archivo:línea de todas las fallas, huecos arquitectónicos y contradicciones documentales de F0, formalizar el Gate de Aceptación por Requerimientos de Feature (ADR-004), definir el plan de remediación F0.5 antes de M1 y entregar el primer prompt de delegación listo para el Implementador.
</objetivo>

<entregables>
1. `prompts/2026-12-17-auditoria-arquitectura-f0.md` — este autobrief completo con salida real del gate.
2. `kb/raw/2026-12-17-auditoria-arquitectura-f0.md` — informe crudo de auditoría por severidad con evidencia `archivo:línea`.
3. `docs/adr/ADR-004-feature-acceptance-gate-y-blindaje-auditor.md` — decisión formal sobre tests de requerimientos por feature y política de rehacer ante incumplimiento.
4. `contexto-agentes/bitacora-agentes/2026-12-17-006-arquitecto-auditoria-integral-f0.md` y actualización de `ESTADO_SINCRONIZACION.md`.
5. Plan de fase `F0.5` + prompt de delegación al Implementador bajo las 10 leyes de Claude (sin modificar código de `src/` ni `auditor.py` todavía).
</entregables>

<restricciones>
- MUST: Cada hallazgo debe citar ruta y línea exacta verificada en disco; cero suposiciones ni APIs inventadas.
- MUST: Separar decisión arquitectónica (este turno) de implementación en código (`src/`, `auditor.py`, `tests/`).
- MUST: Definir criterios de aceptación observables por cada requerimiento y establecer política estricta de rechazo/rehacer.
- MUST NOT: Elegir dirección de arte, estilo visual, nombres de elementos ni diseño del mapa sin la guía del Dueño.
- MUST NOT: Modificar archivos `.luau` o `auditor.py` directamente salvo petición explícita del Dueño.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: "CRÍTICA — `src/Client/Init.client.luau:19,27` instancia `Frame` y lo castea a `GuiButton`; `UIAnimator.luau:40` conecta `MouseButton1Down`, lo que crashea en runtime en Roblox Studio."
- ANTI-PATRÓN: "El código base se ve bien pero habría que mejorar algunas cosas de seguridad y pruebas más adelante."
</ejemplo_contraste>

<criterios_aceptacion>
1. `python3 main.py --check` ejecutado con salida real pegada.
2. `python3 main.py --test` ejecutado con salida real pegada.
3. `python3 tools/sync_roblox_docs.py --verify` ejecutado con salida real pegada.
4. Todos los artefactos documentales creados y coherentes con `AGENTS.md §8–§9`.
</criterios_aceptacion>

<incertidumbre>
1. Dirección visual y diseño del mapa siguen pendientes de la idea del Dueño (no se decide nada estético aquí).
2. El entorno actual no contiene `.git`; las ediciones documentales quedan listas para comitear/sincronizar en el repo local del Dueño.
3. Rokit/Rojo/Selene/Lune aún no están instalados; el plan contempla tanto tests Python inmediatos como preparación de lógica pura Luau para Lune.
</incertidumbre>

<resultado_real>
- `python3 main.py --check` → 4/4 `[PASS]`, `RESULTADO: TODO VERDE (0 errores)` (exit 0)
- `python3 main.py --test` → `Ran 13 tests in 0.009s — OK` (exit 0)
- `python3 tools/sync_roblox_docs.py --verify` → `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` (exit 0)
- `git branch --show-current` → `fatal: not a git repository (or any of the parent directories): .git` (exit 128)
</resultado_real>
```
