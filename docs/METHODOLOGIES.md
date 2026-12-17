# Metodologías Adoptadas en `Mageia Realms`

> Todas son obligatorias para cualquier IA que trabaje aquí. Orden de prioridad: **proceso → artefacto → código**.

| Método | Estado | Dónde vive | Para qué sirve aquí |
|---|---|---|---|
| **Prompt Engineering (Claude/Anthropic)** | ✅ Operativo | `AGENTS.md §8`, `kb/wiki/reglas-prompting.md`, `.agents/skills/prompt-craft`, `prompts/` | 10 leyes + plantilla maestra; cada tarea empieza con un autobrief verificable |
| **ODD — Output-Driven Development** | ✅ Adoptado | `AGENTS.md §8.6`, `docs/adr/ADR-003` | Contrato antes que código; artefactos y responsabilidad sobre el output; trazabilidad de decisiones |
| **TDD (Rojo → Verde → Refactor)** | ✅ Operativo | `AGENTS.md §4`, `tests/` | Prueba primero; el gate demuestra que la regla puede fallar antes de existir |
| **ADR (Architecture Decision Records)** | ✅ Adoptado | `docs/adr/` | Cada decisión de arquitectura lleva autor, fecha, alternativas y consecuencias |
| **Given / When / Then (BDD-lite)** | ✅ Adoptado | `tickets/`, `docs/TESTING.md` | Criterios de aceptación observables, no adjetivos |
| **Vertical Slice** | ✅ Adoptado | `PLANNING.md` fase `M3` | 2 elementos completos antes de escalar contenido |
| **Kanban (backlog → hacer → done)** | ✅ Operativo | `tickets/` | Una fase por ticket, sin saltar dependencias |
| **Definition of Done** | ✅ Operativo | `AGENTS.md §9` | Gate + documentación + bitácora; si falta, no está terminado |
| **Reference-First / Moodboard** | ✅ Adoptado para arte | `docs/UI_UX_GUIDE.md §1`, `docs/ART_DIRECTION.md` | 3–5 referencias reales → gramática → tokens; sustituye prompts genéricos de UI |
| **Playtest-driven loop** | ✅ Adoptado | `docs/TESTING.md`, fase `M6` | Construir → probar en Studio → medir → ajustar |
| **MoSCoW implícito** | ✅ En uso | `kb/ideas/BACKLOG.md` (`impacto`/`esfuerzo`) | Priorizar ideas por impacto y costo antes de promoverlas |
| **Observability ligera** | 🟡 Diferida | `kb/ideas/BACKLOG.md` IDEA-116 | Telemetría de combate para LiveOps; **no** confundir con ODD |

## Nota sobre la sigla ODD
Existen tres acepciones: **Output-Driven Development** (la adoptada), *Observability-Driven Development* y *Outcome-Driven Development* (además del protocolo *Overview-Design-Details* de modelado). En este repositorio, **ODD = Output-Driven Development**, definido por Yi Fu en 2026 (DOI `10.5281/zenodo.18207648`): «definir el output primero, tratar cada tarea como un problema de completar espacios en blanco y no como un ensayo abierto».

## Límite honesto del ODD
El propio paper excluye la **exploración creativa**, lo subjetivo y el diseño estético. Por eso:
- Código, contratos, gates, seguridad y documentación → **ODD + TDD**.
- Arte, estilo, UI visual y dirección del juego → **brainstorming + Reference-First**, con el resultado convertido en tokens (artefactos ODD) una vez decidido.

## Cadena operativa de una tarea
```text
Leer contexto → Autobrief (ODD + Claude) → Skills de proceso → Contrato/Tipos
→ TDD rojo → Implementación mínima → Gate → Cierre documental → Merge en rama
```
