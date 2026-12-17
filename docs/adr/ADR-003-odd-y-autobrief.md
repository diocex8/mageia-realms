# ADR-003 — ODD + Autobrief como Método Operativo

- **Estado:** Aceptada · **Fecha:** 2026-12-17 · **Autor:** OpenCode · **Fuente:** Yi Fu, *ODD: Output-Driven Development*, DOI `10.5281/zenodo.18207648`

## Contexto
Un prompt ambiguo produce código genérico y resultados no verificables. Las reglas de Claude existían en `AGENTS.md §8` pero no eran ejecutables por tarea. El dueño pidió usar ODD y que toda IA del proyecto aplique estas metodologías.

## Decisión
- Toda tarea empieza con un **autobrief** (`prompts/YYYY-MM-DD-<tema>.md`) basado en la plantilla maestra de Claude.
- Se adopta **ODD (Output-Driven Development)**: primero el contrato/output observable, luego la generación, luego la verificación con comandos reales.
- Los artefactos de verdad son contratos, documentación, ADRs y bitácora; el código es consecuencia de ellos.
- ODD **no** se aplica a exploración estética; ahí rige `brainstorming` + Reference-First.

## Alternativas descartadas
1. **ODD como Observability-Driven Development:** no aplica aún al alcance actual (se registra como observabilidad ligera diferida, IDEA-116).
2. **Prompting solo en la documentación:** no cambia el comportamiento real del agente; por eso se volvió protocolo con archivo por tarea.

## Consecuencias
- Positivo: trazabilidad de *quién autorizó cada artefacto* y criterios verificables antes de ejecutar.
- Costo: un archivo de autobrief por tarea; se compensa con su reutilización como contexto para la siguiente IA.
