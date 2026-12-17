---
tipo: wiki
estado: validada
tema: [metodologias, prompting, odd, tdd, adr, proceso]
fuente: "AGENTS.md §8, docs/METHODOLOGIES.md, ODD DOI 10.5281/zenodo.18207648, guía oficial de Claude/Anthropic"
creado: 2026-12-17
validado: 2026-12-17
---

# Metodologías Adoptadas (Lectura Obligatoria para Cualquier Agente)

> **Resumen en 1 línea:** Cómo se trabaja en `Mageia Realms`: un autobrief por tarea (Claude + ODD), TDD, ADRs, gate verificable y cierre documental; el arte se decide con brainstorming/Reference-First, no con ODD.

## Lo Esencial
1. **Todo trabajo empieza con un autobrief** guardado en `prompts/YYYY-MM-DD-<tema>.md` usando `prompts/_TEMPLATE.md`. Sin autobrief no hay ejecución (`AGENTS.md §8.4`).
2. **ODD = Output-Driven Development** (Yi Fu, 2026): `Intención → Contrato → IA genera → Verificación → Valor`. Artefactos y responsabilidad antes que código.
3. **ODD no aplica a estética**: el propio paper excluye exploración creativa. Para arte se usa brainstorming + Reference-First (`docs/UI_UX_GUIDE.md §1`).
4. **Cómo trabajar:** Leer → Autobrief → Skills de proceso → Contrato/Tipos → TDD rojo → Implementación → Gate → Cierre (bitácora, kb, tickets) → Merge en rama.
5. **Decisiones trazables:** `docs/adr/ADR-001` (Rojo vs. MCP), `ADR-002` (mecánica vs. piel), `ADR-003` (ODD + autobrief).

## Límites y Trampas
- No confundir ODD con *Observability-Driven Development*, *Outcome-Driven Development* ni el protocolo *Overview-Design-Details*.
- No afirmar "verde" sin la salida real de `python main.py --check` y `--test`.
- No saltarse el autobrief por considerar la tarea "simple": es justo donde aparece el output genérico.

## Fuente de la verdad
- `AGENTS.md §8` · `docs/METHODOLOGIES.md` · `docs/adr/` · `prompts/_TEMPLATE.md`
- Anthropic: `platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices`
- ODD: DOI `10.5281/zenodo.18207648`

## Relacionadas
- [[wiki/INDEX]] · [[wiki/reglas-prompting]] · [[wiki/sistema-ui-ux-antigenerico]]
