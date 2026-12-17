# Entrada 003 — Metodologías Operativas: Autobrief (Claude) y ODD

- **Agente:** OpenCode · **Fecha:** 2026-12-17 · **Rama:** `main`
- **Autobrief de esta tarea:** `prompts/2026-12-17-metodologias-y-odd.md`

## 1. Resumen y Archivos Tocados
- `AGENTS.md §8.4–8.6`: **autobrief obligatorio por tarea**, "cómo trabajar" extraído de las reglas y **ODD (Output-Driven Development)** con límites.
- `prompts/_TEMPLATE.md` + primer autobrief real de esta tarea.
- `docs/METHODOLOGIES.md` (12 métodos con estado y dónde viven), `docs/adr/ADR-001..003`.
- `kb/wiki/metodologias-adoptadas.md` + `kb/wiki/INDEX.md`; `kb/ideas/BACKLOG.md` IDEA-116 (observabilidad ligera).
- `README.md` y `HANDOFF.md`: referencia a `prompts/` y `_TEMPLATE.md`.

## 2. Por Qué se Hizo Así (Decisiones y Trade-offs)
- El dueño preguntó si las reglas de Claude ya estaban añadidas: sí (`AGENTS.md §8`, skill `prompt-craft`, `kb/wiki/reglas-prompting.md`) pero **no eran ejecutables por tarea**. Se convirtieron en protocolo con archivo.
- "ODD" se investigó contra fuente primaria antes de documentarse: **Output-Driven Development** (Yi Fu, 2026, DOI `10.5281/zenodo.18207648`). Se descartó *Observability-Driven Development* (quedó como IDEA-116 diferida) y se advirtió sobre *Outcome-Driven Development* y *Overview-Design-Details*.
- El paper excluye la exploración creativa/estética: por eso el arte sigue en `brainstorming` + Reference-First y ODD gobierna contratos/código/documentación.

## 3. Escalabilidad y Riesgos Futuros
- Los autobriefs se acumulan como contexto reutilizable para la siguiente IA (reduce re-descubrimiento).
- Las ADRs evitan que otro agente revierta decisiones sin explicación.
- Riesgo: burocracia excesiva. Mitigación: el autobrief es una plantilla corta y una sola tarea por archivo.

## 4. Verificación Ejecutada
| Comando | Resultado |
|---|---|
| `python main.py --check` | 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0 |
| `python main.py --test` | `Ran 13 tests ... OK` · exit 0 |

## 5. Petición Explícita al Otro Agente
1. Leer `docs/METHODOLOGIES.md`, `AGENTS.md §8` y `prompts/_TEMPLATE.md` antes de cualquier tarea.
2. Escribir tu autobrief en `prompts/` antes de ejecutar; marcar `resultado_real` al cerrar.
3. Si tomas una decisión de arquitectura, crear una ADR nueva numerada (no editar las existentes).
4. No aplicar ODD a la dirección de arte; esperar la idea del mapa del dueño.

## 6. Sección Abierta: Revisión y Aprendizaje del Otro Agente
> Pendiente de revisión por el orquestador que continúe.
