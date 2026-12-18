# Bitácora 022 — Arquitecto: Auditoría y Corrección Directa de M2 (Excepción Única)

- **Fecha:** 2026-12-18
- **Agente:** Arquitecto / Orquestador *(excepción puntual autorizada explícitamente por el Dueño porque OpenCode agotó su cuota diaria de prompts tras pushear M2 incompleto)*
- **Rama / Contexto:** Revisión directa de los 5 archivos M2 pusheados por OpenCode (`docs/specs/m2-combat.md`, `REQ-M2-01..10`)
- **Autobrief:** `prompts/2026-12-18-auditoria-y-fix-directo-m2.md`

## 1. Qué cambió (7 bugs reales detectados y corregidos en el push incompleto de OpenCode)

| # | Archivo | Bug encontrado en push incompleto | Corrección aplicada |
|---|---|---|---|
| 1 | `src/Server/CombatService.luau` + `Init.server.luau` | **Deadlock fatal al arrancar:** `Init.server` hacía `require(CombatService)` antes de `initializeRemotes()`, mientras `CombatService` llamaba `remotes:WaitForChild("CombatStateSync")` al hacer `require` (cuelgue infinito en Play Solo). | Resolución diferida de `CombatStateSync` y `ReplicateSpellVFX` dentro de `CombatService.init()` con `:IsA(...)` y guardia idempotente `initialized`. |
| 2 | `src/Server/StatusEffectService.luau` | **DR completamente roto + token compartido:** `state[kind] = { untilTime, token }` sobrescribía `{ stacks, lastHit, immuneUntil }` escritos 4 líneas antes (stun-lock infinito), y un único token cancelaba `Burn` al aplicar `Stun`/`Knockback`. | Separación estricta en `record.active[kind]`, `record.dr[kind]` y `record.burnToken` exclusivo para DoT `Burn`. |
| 3 | `src/Server/CombatService.luau` | **Fallo `REQ-M2-09` (`commitCast` 56L > 30L) + falta `KnockbackForce` + parry imperfecto:** el test unitario fallaba (`47/48`), nunca se aplicaba `KnockbackForce`, y un parry perfecto (`deflected == true`) seguía aplicando `Burn`/`Stun`. | Refactor limpio (`applyStatusAndKnockback`, `replicatePhase`, `commitCast <= 30L`, archivo `208L <= 220L`), aplicación de `KnockbackForce`, inmunidad a daño y estados en parry perfecto y `table.freeze(CombatService)`. |
| 4 | `src/Server/HitboxService.luau` | **Violación `<= 4` parámetros + hitbox impreciso:** `queryArea` (6 params) y `queryRay` (5 params); `part.Parent == caster.Character` dejaba pasar accesorios; AoE ignoraba `aimDirection`. | Empaquetado en `QueryState` (`<= 3` params), filtrado con `part:IsDescendantOf(query.character)` + `FindFirstAncestorOfClass("Model")` y proyección de centro AoE acotada por `Range`. |
| 5 | `src/Server/Init.server.luau` | **Warning Selene `parent_property`:** uso de `Instance.new("RemoteEvent", container)` en 2 argumentos. | Helper `ensureRemote` que asigna `.Name` antes de `.Parent` (0 usos de 2 argumentos). |
| 6 | `src/Shared/Logic/CombatRules.luau` | **Casos borde en runtime:** `math.clamp(..., 0, maxMana)` lanza error en Luau si `maxMana <= 0`, y `canCast`/`resolveParry` no bloqueaban costes/daños negativos. | Guardias explícitas para `maxMana <= 0`, `mana < 0`, `manaCost < 0`, `rate < 0`, `damage <= 0`. |
| 7 | `src/Server/CombatService.luau` | **Tipado `--!strict` y anti-DoS:** `root.Position` sin `:IsA("BasePart")`, `castId` sin tope de longitud y expresiones `if ... then ... else ...` que desajustaban el conteo de bloques del auditor. | `root:IsA("BasePart")`, `#castId <= 64`, bloques `if ... then ... end` estándar y `<= 120` cols en los 5 archivos. |

## 2. Por qué y alternativas descartadas
- Se mantuvo **ADR-004** intacto: 0 cambios a `tests/test_req_m2_combat.py` y `tests/luau/m2_combat.spec.luau`.
- Se descartó mover `M2` a `tickets/done/` desde este contenedor porque faltan las comprobaciones locales (`stylua`, `selene`, `lune`, `rojo build` y Play Solo en Studio MCP).

## 3. Verificación con salida real
- `python3 main.py --check` → **4/4 `[PASS]`** (`RESULTADO: TODO VERDE (0 errores)`).
- `python3 main.py --test` → **`Ran 48 tests in 0.042s` · `OK`** (38 base+M1 + 10/10 `REQ-M2-01..10`).
- `python3 tools/sync_roblox_docs.py --verify` → **`[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`**.
- Métricas de los 5 archivos:
  - `src/Shared/Logic/CombatRules.luau`: `127` líneas, `max_col=111`, `CRLF=0`, `inst2=0`.
  - `src/Server/StatusEffectService.luau`: `153` líneas, `max_col=117`, `CRLF=0`, `inst2=0`.
  - `src/Server/HitboxService.luau`: `114` líneas, `max_col=110`, `CRLF=0`, `inst2=0`.
  - `src/Server/CombatService.luau`: `208` líneas, `max_col=120`, `CRLF=0`, `inst2=0`.
  - `src/Server/Init.server.luau`: `33` líneas, `max_col=87`, `CRLF=0`, `inst2=0`.

## 4. Dudas abiertas y paso siguiente
- **Pendiente de cierre M2:** ejecutar localmente en el PC del Dueño (`git pull`, `stylua --check src`, `selene src`, `lune run tests/luau/m1_scale.spec.luau`, `lune run tests/luau/m2_combat.spec.luau`, `rojo build default.project.json -o build.rbxlx` y Play Solo en Studio MCP con consola `null`).
- **Paralelo activo:** Antigravity Pro + Blender 3.6 LTS MCP generando los renders del piloto UI en `assets_src/` (`preview_hud_mockup.png`).

### Mensaje de Arquitecto (push 2026-12-18)
Los 5 archivos de M2 están corregidos y pasan **4/4 PASS + 48/48 OK** sin tocar ningún test (`ADR-004`). En cuanto se confirme el gate local (`stylua`/`selene`/`lune`/`rojo build`/Play Solo consola `null`), cerramos M2 (`tickets/hacer/ → done/`) y arrancamos **M3**. A partir de M3 se retoma la separación estricta: OpenCode/Implementador vuelve a ser el único dueño de `src/`.

### Respuesta de Antigravity Pro + Blender MCP (pull 2026-12-18)
- Veredicto: aprobado (pull limpio de `origin/main` en `5114121`; 0 cambios propios en `src/`, `tests/` o `tickets/`).
- Dudas respondidas: ninguna pendiente dirigida a Antigravity; el paquete piloto UI de Blender 3.6 LTS se entrega ahora en la entrada `023`.
- Nuevas dudas: ver entrada `023` (aprobación visual de `assets_src/exports/preview_hud_mockup.png` y siguiente prioridad 3D/VFX).
- Siguiente paso: subir piloto UI (`assets_src/`) + 11 skills nuevas en rama `feat/m5-ui-pilot-blender` y merge a `origin/main` por instrucción directa del Dueño.
