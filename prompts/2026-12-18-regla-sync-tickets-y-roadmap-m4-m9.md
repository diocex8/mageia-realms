# Autobrief — Regla Anti-Desincronización de Tickets/Fases + Error #15/#16 + Refactor Roadmap M4–M9

```xml
<rol>
Arquitecto / Orquestador Técnico de MAGEIA REALMS. Blindas la gobernanza del proyecto (`AGENTS.md`, `kb/wiki/errores-conocidos.md`) y sincronizas `PLANNING.md` + `tickets/backlog/M4..M9` para que ningún sistema hablado en GDD/ART_DIRECTION/BACKLOG quede fuera u obsoleto.
</rol>

<contexto>
- Proyecto: Mageia Realms · Instrucción directa del Dueño tras detectar que `tickets/backlog/M4..M6` estaban desactualizados respecto a `PLANNING.md` y `docs/GDD.md` v1.3.
- Archivos leídos: `AGENTS.md`, `kb/wiki/errores-conocidos.md`, `PLANNING.md`, `docs/GDD.md`, `docs/ART_DIRECTION.md`, `tickets/backlog/M4..M6`.
</contexto>

<objetivo>
1. Registrar en `kb/wiki/errores-conocidos.md` el error de desincronización de tickets/mega-fases (#15) y el hallazgo 9-Slice de hoy (#16).
2. Incorporar en `AGENTS.md` (§5, §6, §9) la regla permanente de **Auditoría de Cobertura de Fase** (actualizar `tickets/backlog/` y `PLANNING.md` siempre que falten cosas ya acordadas en `GDD`/`ART_DIRECTION`/`BACKLOG`).
3. Refactorizar el roadmap de `M4–M7` a **`M4–M9`** en `PLANNING.md` (v2.2) y crear los 6 tickets actualizados en `tickets/backlog/M4..M9` eliminando los 3 obsoletos, sin tocar `M3` (activo en `hacer/`) ni `src/`/`tests/`.
</objetivo>

<entregables>
1. `kb/wiki/errores-conocidos.md` (+ Errores #15 y #16).
2. `AGENTS.md` (§5, §6, §9 actualizados con la regla permanente).
3. `PLANNING.md` (v2.2, `F0 → M9`).
4. 6 tickets completos y sincronizados en `tickets/backlog/`: `M4`, `M5`, `M6`, `M7`, `M8`, `M9` (reemplazando los 3 obsoletos).
5. `ESTADO_SINCRONIZACION.md` actualizado.
</entregables>

<restricciones>
- MUST: 0 cambios en `src/`, `tests/` ni `tickets/hacer/M3-vertical-slice-dos-elementos.md`.
- MUST: `python3 main.py --check` → `4/4 [PASS]` y `python3 tools/sync_roblox_docs.py --verify` → `36 guías OK`.
</restricciones>
```
