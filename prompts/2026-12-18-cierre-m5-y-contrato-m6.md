# Autobrief — Cierre Formal de M5 (`033`) y Emisión del Contrato ODD/TDD de M6

```xml
<rol>
Arquitecto / Orquestador Técnico y Director de Auditoría Visual de MAGEIA REALMS (ODD, ADR-004, ADR-005, AGENTS.md §5.5).
</rol>

<contexto>
- Commit auditado en main: 096adfd (merge --no-ff de fix/m5-ui-dock-y-datastore, entrada 033)
- Capturas inspeccionadas visualmente: assets_src/exports/ref_m5_ui_concepts.png y assets_src/exports/preview_m5_hud_dock.png (captura real Play Solo Studio MCP)
- Archivos auditados línea por línea: PlayerDataService.luau, EconomyDockView.luau, RuneForgeModal.luau, SpellDefinitions.luau, Types.luau, CombatRules.luau, StatusEffectService.luau, UITheme.luau, ElementVFXProfile.luau, AssetManifest.luau, main.py
- Gate local reproducido: python3 main.py --check 4/4 [PASS] y python3 main.py --test 78/78 OK
</contexto>

<objetivo>
1. Aprobar y cerrar formalmente M5 (responder pull en 033, mover tickets/hacer/M5 → tickets/done/M5, crear kb/output/2026-12-18-cierre-m5-economy-forge.md, registrar Error #19 CanvasGroup+UIGradient en kb/wiki/errores-conocidos.md).
2. Emitir el contrato ODD/TDD completo de M6 en estado ROJO (docs/specs/m6-catalog-mastery-fusion.md, tests/test_req_m6_catalog.py, tests/luau/m6_catalog_mastery.spec.luau, mover tickets/backlog/M6 → tickets/hacer/M6, actualizar PLANNING.md, ESTADO_SINCRONIZACION.md y crear bitácora 034).
</objetivo>

<entregables>
1. Respuesta formal en contexto-agentes/bitacora-agentes/2026-12-18-033-antigravity-fix-m5-ui-y-datastore.md
2. Error #19 en kb/wiki/errores-conocidos.md
3. Movimiento tickets/hacer/M5 → tickets/done/M5 + kb/output/2026-12-18-cierre-m5-economy-forge.md
4. docs/specs/m6-catalog-mastery-fusion.md (REQ-M6-01..10)
5. tests/test_req_m6_catalog.py (inmutable ADR-004, REQ-M6-01..09 en ROJO + REQ-M6-10 en VERDE)
6. tests/luau/m6_catalog_mastery.spec.luau (12 aserciones ejecutables en Lune sobre 35 hechizos, ±10%, Reacciones V1, Maestría y Fusiones)
7. Movimiento tickets/backlog/M6 → tickets/hacer/M6 + PLANNING.md + ESTADO_SINCRONIZACION.md + bitácora 034
</entregables>

<restricciones>
- MUST: 0 ediciones a src/*.luau ni a tests existentes de M1..M5 (ADR-004).
- MUST: Garantizar que SpellDefinitions + ElementCatalogV1 respeten el techo de 220 líneas por archivo y la paridad exacta de auditor.py.
- MUST: Verificar python3 main.py --check (4/4 PASS) y python3 main.py --test (88 tests: 79 OK + 9 FAIL esperados en ROJO TDD M6) tras la edición final.
</restricciones>

<criterios_aceptacion>
1. python3 main.py --check → 4/4 [PASS] (0 errores).
2. python3 main.py --test → 88 tests: 79 OK (78 M1..M5 + REQ-M6-10) y 9 FAIL esperados (REQ-M6-01..09).
3. tickets/done contiene F0..M5; tickets/hacer contiene M6; tickets/backlog contiene M7..M9.
</criterios_aceptacion>
```
