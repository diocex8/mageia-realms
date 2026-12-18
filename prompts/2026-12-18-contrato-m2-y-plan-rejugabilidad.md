# Autobrief — Auditoría de Gameplay/Planning, 2 Skills Nuevas y Contrato ODD/TDD de M2 (`021`)

```xml
<rol>
Arquitecto de Proyecto y Orquestador de Agentes de MAGEIA REALMS. Analizo huecos de rejugabilidad y del roadmap, creo las 2 skills faltantes (Blender + Retention), actualizo PLANNING v2.0 / GDD v1.3 y entrego el contrato ODD/TDD en ROJO de M2 para que OpenCode implemente el 100% del código en `feat/m2-combat-engine`.
</rol>

<contexto>
- M1 cerrado oficialmente en bitácora `020` (`tickets/done/M1-nucleo-ui-theme-animator.md`).
- El Dueño ya instaló Blender y cuenta con Antigravity Pro; pide: (1) recomendación de modelo y roles entre Orquestador / OpenCode / Antigravity Pro, (2) auditoría de skills, gameplay adictivo (estilo Megabonk) y fases del planning, (3) prompt listo para que OpenCode arranque M2.
</contexto>

<objetivo>
Actualizar el diseño de rejugabilidad y el roadmap (`M1..M7`), agregar `.agents/skills/blender-roblox-pipeline/SKILL.md` y `.agents/skills/gameplay-loop-retention/SKILL.md`, y crear el contrato verificable de M2 (`docs/specs/m2-combat.md`, `tests/test_req_m2_combat.py` en ROJO, `tests/luau/m2_combat.spec.luau`, ticket en `tickets/hacer/`, bitácora `021` y `ESTADO_SINCRONIZACION.md`).
</objetivo>

<entregables>
1. `.agents/skills/blender-roblox-pipeline/SKILL.md` y `.agents/skills/gameplay-loop-retention/SKILL.md`.
2. `PLANNING.md` (v2.0, roadmap `F0 → M7` + 3 agentes) y `docs/GDD.md` (v1.3, bucle adictivo *Megabonk* + RFY).
3. `kb/ideas/BACKLOG.md` (`IDEA-121..123`).
4. `docs/specs/m2-combat.md` (`REQ-M2-01..10`), `tests/test_req_m2_combat.py`, `tests/luau/m2_combat.spec.luau`, `tickets/hacer/M2-motor-combate-server-authoritative.md`.
5. Bitácora `021` + `ESTADO_SINCRONIZACION.md` + prompt listo para OpenCode.
</entregables>

<restricciones>
- MUST: Cero ediciones en `src/` (a partir de M2, OpenCode escribe el 100% de `src/`).
- MUST: `python3 main.py --check` debe seguir 4/4 PASS y `tests/test_req_m1_hud.py` + `tests/test_subtests_roblox.py` 38/38 OK, mientras los 10 tests nuevos de `tests/test_req_m2_combat.py` quedan en ROJO intencional (TDD / ADR-004).
</restricciones>

<criterios_aceptacion>
1. `python3 main.py --check` → 4/4 PASS.
2. `python3 tools/sync_roblox_docs.py --verify` → 36 guías OK.
3. `python3 main.py --test` → 38/38 base+M1 OK y tests M2 en ROJO por archivos aún no implementados por OpenCode.
</criterios_aceptacion>

<resultado_real>
- `python3 main.py --check` → 4/4 `[PASS]` · `RESULTADO: TODO VERDE (0 errores)`
- `python3 tools/sync_roblox_docs.py --verify` → `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`
- `python3 main.py --test` → `Ran 48 tests in 0.037s · FAILED (failures=9)` — **39/39** (38 base+M1 + `REQ-M2-10`) OK y **`REQ-M2-01..09` en ROJO TDD** listos para que OpenCode los ponga en `48/48 OK` en `feat/m2-combat-engine`.
- Creadas `.agents/skills/blender-roblox-pipeline/SKILL.md` y `.agents/skills/gameplay-loop-retention/SKILL.md`, actualizados `PLANNING.md` v2.0, `docs/GDD.md` v1.3, `kb/ideas/BACKLOG.md` (`IDEA-121..123`), `tickets/hacer/M2-motor-combate-server-authoritative.md`, bitácora `021` y `ESTADO_SINCRONIZACION.md`.
</resultado_real>
```
