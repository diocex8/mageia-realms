---
name: replay-learnings
description: "Surface past learnings and known errors from kb/wiki/errores-conocidos.md and kb/output/ before starting work, and record new learnings after every correction or mistake. Use when starting a task, fixing a bug, or when the user asks to remember patterns and never repeat mistakes."
---

# Replay Learnings (Integrado con `kb/wiki/errores-conocidos.md`)

## Flujo de Trabajo en STD Agent

1. **Antes de tocar código en cualquier ticket (`M0`–`M7`):**
   - Leer `kb/wiki/errores-conocidos.md` y `kb/wiki/INDEX.md`.
   - Identificar las reglas que aplican directamente a la tarea actual (ej. SQLite WAL + `contextlib.closing`, codificación `UTF-8`, puerto `3000` en Google AI Studio, filtro `WHERE cliente_id = ?` en SQL, funciones ≤ 25 líneas).
2. **Durante la ejecución:**
   - Si aparece cualquier error nuevo o corrección del dueño, invocar `error-memory-guard` y añadir el patrón a `kb/wiki/errores-conocidos.md` antes de cerrar el turno.
