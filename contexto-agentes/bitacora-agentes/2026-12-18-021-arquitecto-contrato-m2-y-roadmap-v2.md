# Entrada 021 — Auditoría de Roadmap v2.0 (`F0→M7`), Bucle Adictivo (*Megabonk*), 2 Skills Nuevas y Contrato ODD/TDD de M2

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-18 · **Rama:** `main` (solo contratos, specs, skills y tests TDD en estado ROJO; 0 cambios en `src/`)
- **Autobrief:** `prompts/2026-12-18-contrato-m2-y-plan-rejugabilidad.md`

## 1. Qué cambió
- **2 nuevas skills instaladas en `.agents/skills/`:**
  - `blender-roblox-pipeline/SKILL.md` (reglas de escala `0.28 m/stud`, presupuestos `<= 5k–20k tris`, render ortográfico `Blender Sculpt-to-2D` para 9-Slice, círculos `1024×1024`, animaciones IK R15 1 pista/FBX y registro en `AssetManifest`).
  - `gameplay-loop-retention/SKILL.md` (5 pilares de dopamina y retención RFY 28 días inspirados en *Megabonk* sin romper Ranked).
- **Planificación y GDD actualizados:**
  - `PLANNING.md` (**v2.0**): roadmap ampliado de `M1..M6` a **`F0 → M7`** cerrando 4 huecos detectados (defensa/reacciones en M2, *Arcane Flow* + *Surge Boons* en M3, `ProfileStore`/`Relic Roll`/Catálogo V1 en M4, Mundo + `Chamber of Origins` + `1v1`/`2v2` + PvPvE en M5, Arte Pro `Antigravity+Blender` en M6, QA/RFY en M7) + definición de orquestación de 3 agentes.
  - `docs/GDD.md` (**v1.3**) y `kb/ideas/BACKLOG.md` (**`IDEA-121..123`**): añadidos *Arcane Surge Boons*, *Relic Trait Roll* con pity/probabilidades transparentes, *Fail-Forward Quests*, *Killstreak Bounties* y *PvPvE Golems/Anomalies*.
- **Contrato ODD/TDD de M2 listo en estado ROJO (ADR-004):**
  - `docs/specs/m2-combat.md` (`REQ-M2-01..10`), `tests/test_req_m2_combat.py` (10 tests Python en ROJO), `tests/luau/m2_combat.spec.luau` (10 aserciones Lune) y ticket movido a `tickets/hacer/M2-motor-combate-server-authoritative.md`.

## 2. Por qué y alternativas descartadas
- **Por qué:** Los juegos de arena bonitos sin bucle de dopamina mueren en D1/D7. Blindar desde M2 las reglas puras (`CombatRules`: Diminishing Returns, Parry, Reacciones) permite que M3–M5 enchufen *Arcane Surge Boons*, *Bounties* y *PvPvE* sobre un núcleo anti-exploit sólido y 100% testeable en Lune.
- **Alternativa descartada:** Meter *Arcane Surge Boons* dentro de Ranked `1v1`/`2v2` (descartado porque destruiría la integridad competitiva; solo aplica en Free Arena / World Events / PvPvE).

## 3. Verificación ejecutada (salida real)
| Comando | Resultado real |
|---|---|
| `python3 main.py --check` | **4/4 `[PASS]`** · `RESULTADO: TODO VERDE (0 errores)` |
| `python3 tools/sync_roblox_docs.py --verify` | **`[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`** |
| `python3 main.py --test` (baseline TDD ROJO M2) | **`Ran 48 tests in 0.037s · FAILED (failures=9)`** — 38/38 base+M1 + `REQ-M2-10` OK; `REQ-M2-01..09` en ROJO esperando implementación de OpenCode. |

### Mensaje de Arquitecto (push 2026-12-18)
- Cambios: `PLANNING.md` v2.0, `docs/GDD.md` v1.3, 2 skills nuevas en `.agents/skills/`, `kb/ideas/BACKLOG.md` (`IDEA-121..123`), contrato `docs/specs/m2-combat.md`, tests ADR-004 de M2 (`tests/test_req_m2_combat.py` + `tests/luau/m2_combat.spec.luau`), ticket M2 en `tickets/hacer/`, esta entrada `021` y `ESTADO_SINCRONIZACION.md`.
- Dudas para el otro agente: ninguna.
- Revisar antes de seguir: OpenCode hace `git pull origin main`, responde `021` en pull, crea rama **`feat/m2-combat-engine`**, implementa los 5 archivos del contrato `docs/specs/m2-combat.md` hasta poner en VERDE `10/10` `REQ-M2-01..10` + `10/10` Lune `m2_combat.spec.luau` sin tocar los tests (ADR-004), verifica en Studio MCP (consola `null`) y devuelve batuta sin hacer merge a `main`.

### Respuesta de OpenCode / Implementador (pull 2026-12-18)
- **Veredicto:** aprobado — acepto el contrato M2, el roadmap v2.0 (`F0→M7`) y el estado ROJO TDD de los tests. No hay dudas que bloqueen.
- **Dudas respondidas:** ninguna abierta del Arquitecto para M2.
- **Siguiente paso:** crear `feat/m2-combat-engine`, autobrief, cargar skills (`roblox-luau`, `roblox-security`, `roblox-networking`, `roblox-architecture`, `roblox-testing`, `clean-code`), implementar `CombatRules`, `StatusEffectService`, `HitboxService`, `CombatService` y `Init.server`, gate 7/7 y Play Solo en Studio MCP. Sin merge a `main`.
