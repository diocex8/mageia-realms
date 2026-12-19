# Autobrief — Cierre M4 (`029`) y Emisión Contrato ODD/TDD de M5

```xml
<rol>
Arquitecto / Orquestador Técnico de MAGEIA REALMS (ODD, ADR-004, ADR-005, revisión de código y gobierno).
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative, Roblox Studio + Rojo + Lune + Blender)
- Commit auditado en main: fae1a70 (merge --no-ff de feat/m4-combat-balance-hud, entrada 029)
- Archivos leídos:
  - contexto-agentes/bitacora-agentes/2026-12-18-029-antigravity-implementacion-m4-combat-hud.md
  - 12 módulos src/ de M4 (CombatBalanceMath, AssetManifest, CombatDepthService, TrainingDummyService, Init.server, RelicSkinDecorator, ResourceBar, HotbarSlot, LoadingScreen, DojoDebugOverlay, ImpactJuiceController, Init.client)
  - PLANNING.md, docs/GDD.md, docs/adr/ADR-005-input-ias-y-persistencia-profilestore.md, default.project.json
  - tickets/hacer/M4-combate-balance-y-hud-v1-1.md, tickets/backlog/M5-persistencia-economia-forge-y-quests.md
  - contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md
</contexto>

<objetivo>
1. Auditar y cerrar formalmente M4 src/ (entrada 029 → tickets/done/M4 + kb/output/cierre-m4).
2. Confirmar arranque del bloque 3D paralelo feat/m6-vfx-water-wind-blender (6 Mesh VFX Water + Wind).
3. Emitir el contrato ODD/TDD en estado ROJO (ADR-004) de M5: Persistencia híbrida ProfileStore/Session-Lock (ADR-005), Economía Dual (Essences + 4 Tiered Runes), Drops físicos en Arena (IDEA-008), Rune Forge 5→1 + Relic Trait Roll con probabilidades visibles y Pity Counter (IDEA-122 / Roblox Paid Random Items ToS), Fail-Forward Quests + Login Streaks y UI Dock/Modal en inglés.
</objetivo>

<entregables>
1. Respuesta formal de pull en contexto-agentes/bitacora-agentes/2026-12-18-029-antigravity-implementacion-m4-combat-hud.md
2. Movimiento tickets/hacer/M4 → tickets/done/M4 y entregable kb/output/2026-12-18-cierre-m4-combat-hud.md
3. docs/specs/m5-persistence-economy-forge.md (REQ-M5-01..10)
4. tests/test_req_m5_economy.py (inmutable ADR-004, REQ-M5-01..09 en ROJO TDD + REQ-M5-10 en VERDE)
5. tests/luau/m5_economy.spec.luau (10 aserciones ejecutables en Lune sobre ProfileSchema y EconomyForgeMath)
6. Movimiento tickets/backlog/M5 → tickets/hacer/M5
7. Actualización de PLANNING.md, ESTADO_SINCRONIZACION.md y entrada de bitácora 030
</entregables>

<restricciones>
- MUST: No tocar ni un solo archivo src/*.luau (el Arquitecto audita y especifica; los agentes implementan).
- MUST: No modificar ni suavizar tests existentes de M1..M4 (ADR-004).
- MUST: Cumplir AGENTS.md §5.5 (100% cobertura de ideas de M5 en GDD/BACKLOG/ADR-005) y §3.5 (100% inglés in-game).
- MUST: Verificar python3 main.py --check (4/4 PASS) y python3 main.py --test (78 tests: 69 OK / 9 FAIL esperados en ROJO TDD) tras el último archivo editado.
- MUST NOT: Afirmar resultados sin pegar la salida real observada.
</restricciones>

<criterios_aceptacion>
1. python3 main.py --check → 4/4 [PASS] (0 errores).
2. python3 main.py --test → 78 tests: 69 OK (68 M1..M4 + REQ-M5-10) y 9 FAIL esperados (REQ-M5-01..09).
3. tickets/done contiene F0..M4; tickets/hacer contiene M5; tickets/backlog contiene M6..M9.
4. Prompt listo para pegar en Antigravity/OpenCode para implementar feat/m5-persistence-economy-forge.
</criterios_aceptacion>

<incertidumbre>
- Subida de PNGs/FBXs a Roblox Creator Dashboard sigue siendo tarea opcional del Dueño (no bloquea M5).
- Confirmación de nombres finales de Fusiones V1 (Ice/Mist y Storm) queda diferida a antes de M6.
</incertidumbre>
```
