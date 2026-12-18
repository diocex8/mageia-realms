# Autobrief — Auditoría Visual/Técnica del Piloto UI Blender (023) + Skills + Cierre Local M2

```xml
<rol>
Arquitecto / Orquestador Técnico y Director de Auditoría Visual de MAGEIA REALMS. Audita entregas de Antigravity Pro + Blender 3.6 LTS bajo ODD, ADR-001/ADR-002/ADR-004 y `docs/ART_DIRECTION.md` v1.1.
</rol>

<contexto>
- Proyecto: Mageia Realms (Dark Arcane Fantasy 80% × Ancient Celestial Magitec 20%).
- Entrega auditada: Bitácora `023` (`assets_src/exports/*.png`, `assets_src/blender/ui/*.blend`, `assets_src/blender/scripts/*.py`, 11 nuevas skills en `.agents/skills/`).
- Feedback directo del Dueño: le gusta la base esculpida, pero detecta que el HUD y la tipografía aún se sienten muy AI, cuestiona si las 11 skills son realmente necesarias, percibe que nos estamos pegando demasiado a las referencias (especialmente la pantalla de carga) y pide un prompt listo para que Antigravity ejecute la verificación local de M2 pendiente.
</contexto>

<objetivo>
Emitir veredicto honesto y crítico (`aprobado con cambios`) con evidencia pixel-por-pixel y visual de los 5 PNGs, auditar las 11 skills nuevas, evolucionar la Pantalla de Carga en `docs/ART_DIRECTION.md` y `kb/ideas/BACKLOG.md` hacia una identidad 100% propia, cerrar el pull en bitácora `023` + `ESTADO_SINCRONIZACION.md`, y entregar el prompt-contrato para Antigravity (verificación local M2 + pulido piloto UI v1.1 + limpieza `.blend1`/skills).
</objetivo>

<entregables>
1. Respuesta pull en `contexto-agentes/bitacora-agentes/2026-12-18-023-antigravity-piloto-ui-blender-y-skills.md` resolviendo las 2 dudas (`Resuelta por: Arquitecto en 023`).
2. `ESTADO_SINCRONIZACION.md`, `.gitignore` (`*.blend1`/`*.blend2`), `docs/ART_DIRECTION.md` (v1.2: 9-Slice limpio + divider separado + Loading Screen original) y `kb/ideas/BACKLOG.md` (`IDEA-124`).
3. Prompt-contrato ejecutable para Antigravity Pro cubriendo el gate local pendiente de M2 (`stylua`, `selene`, `lune`, `rojo build`, Studio MCP) y los ajustes v1.1 de `assets_src/`.
</entregables>

<restricciones>
- MUST: 0 modificaciones en `src/` ni `tests/` (ADR-001 / ADR-004).
- MUST: Inspección real de los 5 PNGs y auditoría matemática de RGBA, `#FFFFFF` puro y `SliceCenter`.
- MUST: Ejecutar `python3 main.py --check`, `python3 main.py --test` y `python3 tools/sync_roblox_docs.py --verify` tras los cambios documentales.
</restricciones>

<criterios_aceptacion>
1. `python3 main.py --check` → 4/4 `[PASS]`.
2. `python3 main.py --test` → `Ran 48 tests` · `OK`.
3. `python3 tools/sync_roblox_docs.py --verify` → 36 guías OK.
4. Respuesta de pull en `023` con veredicto y 2 dudas resueltas + prompt de Antigravity completo.
</criterios_aceptacion>

<incertidumbre>
- El contenedor de AI Studio no expone `.git` (sincronización por snapshot), por lo que la verificación de `git diff --stat` se valida indirectamente mediante integridad del gate (`4/4 PASS`, `48/48 OK`) y se incluye la comprobación `git status` en el prompt local de Antigravity.
</incertidumbre>
```
