# Autobrief — Auditoría Profunda y Corrección Directa de M2 (Excepción Única por Cuota Agotada de OpenCode)

```xml
<rol>
Arquitecto de Sistemas Roblox / Ingeniero Luau (--!strict) de MAGEIA REALMS. Excepcionalmente autorizado por el Dueño ("quiero que revises todos los cambios de este ultimo push de opencode, y los arregles tu a mano nada mas por esta vez") porque OpenCode agotó sus prompts diarios a mitad de M2. A partir de M3, OpenCode/Antigravity retoman el 100% de `src/`.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative) · Fase activa: M2 (`docs/specs/m2-combat.md`, `REQ-M2-01..10`).
- Archivos fuente de verdad leídos: `AGENTS.md`, `PLANNING.md` v2.0, `docs/specs/m2-combat.md`, `tests/test_req_m2_combat.py`, `tests/luau/m2_combat.spec.luau`, `src/Shared/Types.luau`, `src/Shared/SpellDefinitions.luau`, `src/Server/SpellRequestService.luau`, y los 5 archivos subidos incompletos por OpenCode (`CombatRules`, `StatusEffectService`, `HitboxService`, `CombatService`, `Init.server`).
- Instancias del DataModel involucradas: `ReplicatedStorage/Shared/Logic`, `ReplicatedStorage/Remotes`, `ServerScriptService/Server`, `Workspace`.
- Diagnóstico real encontrado en el push incompleto de OpenCode (7 bugs críticos/reales):
  1. **Deadlock fatal de arranque (`CombatService.luau:14-16` vs `Init.server.luau:13,28`):** `Init.server` hacía `require(CombatService)` ANTES de `initializeRemotes()`, y `CombatService` llamaba `remotes:WaitForChild("CombatStateSync")` al hacer `require` → cuelgue infinito del servidor en Play Solo.
  2. **Diminishing Returns roto (`StatusEffectService.luau:73-79`):** `state[kind] = { untilTime, token }` sobrescribía los campos `{ stacks, lastHit, immuneUntil }` escritos 4 líneas antes por `applyDiminishing`, permitiendo stun-lock infinito; además el `token` global por jugador cancelaba el DoT de `Burn` al aplicar cualquier `Stun`/`Knockback`.
  3. **Fallo real de `REQ-M2-09` (`CombatService.luau:130-163`):** `commitCast` superaba las 30 líneas (reportado como 56 líneas por el auditor AST), faltaba aplicar `KnockbackForce` y faltaba anular estados alterados cuando `resolveParry` devuelve `deflected = true`.
  4. **Violación de `<= 4` parámetros + hitbox impreciso (`HitboxService.luau:43-63`):** `queryArea` tenía 6 parámetros y `queryRay` tenía 5; `part.Parent == caster.Character` no filtraba accesorios (`IsDescendantOf`), y los AoE ignoraban la dirección de apuntado.
  5. **Warning Selene `parent_property` (`Init.server.luau:20,24`):** uso de `Instance.new("RemoteEvent", container)` en 2 argumentos.
  6. **Casos borde en `CombatRules.luau`:** `math.clamp(..., 0, maxMana)` lanza error si `maxMana <= 0`, y `resolveParry` / `canCast` no bloqueaban daños/costes negativos.
  7. **Tipado `--!strict` y anti-DoS (`CombatService.luau:124,141`):** acceso a `root.Position` sin `:IsA("BasePart")` y `castId` sin límite de longitud (`<= 64`).
</contexto>

<objetivo>
Corregir a mano los 7 bugs reales en los 5 archivos de M2 (`CombatRules.luau`, `StatusEffectService.luau`, `HitboxService.luau`, `CombatService.luau`, `Init.server.luau`) sin tocar ni suavizar ningún test (`ADR-004`), dejando el gate local al 100% en verde (`4/4 PASS`, `48/48 OK`, `<= 120` cols StyLua, `0` CRLF, `36` guías OK) y la bitácora `022` + `ESTADO_SINCRONIZACION.md` listos para validación rápida en Studio/Lune/Selene.
</objetivo>

<entregables>
1. `src/Shared/Logic/CombatRules.luau` (<= 220L, funciones <= 30L, <= 4 params, guardias `maxMana <= 0`, `damage < 0`, `manaCost < 0`).
2. `src/Server/StatusEffectService.luau` (DR persistente en `drStates` separado de `activeStates`, `burnToken` aislado, limpieza en `PlayerRemoving` y `.Destroying`).
3. `src/Server/HitboxService.luau` (<= 4 params con tabla tipada, `IsDescendantOf`, AoE proyectado en dirección de mira acotado por `Range`, `OverlapParams` + `RaycastParams`).
4. `src/Server/CombatService.luau` (remotos resueltos dentro de `init()` sin deadlock, `commitCast` partido <= 30L, `KnockbackForce`, anulación de estados en parry perfecto, `BasePart` strict, `#castId <= 64`, 0 VFX/Tween en servidor).
5. `src/Server/Init.server.luau` (sin `Instance.new` de 2 args para Selene 0 warnings, orden determinista `initializeRemotes()` → `CombatService.init()` → `SpellRequestService.connect`).
6. `contexto-agentes/bitacora-agentes/2026-12-18-022-arquitecto-fix-m2-combate.md` + `ESTADO_SINCRONIZACION.md` + `prompts/2026-12-18-implementacion-m2-combate.md` actualizado.
</entregables>

<restricciones>
- MUST: Iniciar todos los `.luau` con `--!strict`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros, `<= 120` columnas (StyLua) y LF (`0` CRLF).
- MUST: Cumplir `ADR-004` (0 cambios a `tests/test_req_m2_combat.py` ni `tests/luau/m2_combat.spec.luau`).
- MUST: Cumplir Sub-test 2 Anti-Exploit (0 `InvokeClient`, 0 `TweenService`/`ParticleEmitter` en `src/Server`, limpieza en `PlayerRemoving` y `.Destroying`).
- MUST NOT: Marcar el ticket `M2` como `done/` hasta verificar `selene`, `stylua`, `lune` (`m2_combat.spec.luau`), `rojo build` y Play Solo consola `null` en máquina local.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `CombatService.init()` resuelve `CombatStateSync` y `ReplicateSpellVFX` después de `initializeRemotes()`; `StatusEffectService` guarda `drStates[userId][kind]` separado de `activeStates[userId][kind]` para que el 1.º/2.º/3.º Stun reduzca realmente `100% → 50% → Inmune 4s`.
- ANTI-PATRÓN PROHIBIDO: `WaitForChild("CombatStateSync")` al hacer `require()` antes de crear los remotos (deadlock infinito) o sobrescribir la tabla de stacks DR con `{ untilTime, token }` en cada golpe.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python3 main.py --check` → 4/4 `[PASS]` (`TODO VERDE`).
2. `python3 main.py --test` → `Ran 48 tests` · `OK` (38 base+M1 + 10/10 `REQ-M2-01..10`).
3. `python3 tools/sync_roblox_docs.py --verify` → 36 guías OK.
4. Verificación estática de los 5 archivos: `<= 220` líneas, `<= 120` cols, `0` CRLF, `<= 4` params, `0` dos-argumentos `Instance.new`.
5. Reporte en orden: Qué cambió → Por qué → Salida real del gate → Qué falta confirmar en máquina local (`lune`/`selene`/`stylua`/`rojo`/Play Solo).
</criterios_aceptacion>

<incertidumbre>
1. Este contenedor no tiene binarios `lune`/`selene`/`stylua`/`rojo` ni Studio MCP; por tanto, aunque el código quedará calibrado al detalle contra `stylua.toml`, `selene.toml` y `m2_combat.spec.luau`, M2 permanecerá en `tickets/hacer/` hasta ejecutar esos comandos locales (vía Antigravity o OpenCode mañana) para moverlo a `done/`.
</incertidumbre>

<resultado_real>
- `python3 main.py --check` → 4/4 `[PASS]` (`RESULTADO: TODO VERDE (0 errores)`).
- `python3 main.py --test` → `Ran 48 tests in 0.042s` · `OK` (38 base+M1 + 10/10 `REQ-M2-01..10`, ADR-004 0 cambios a tests).
- `python3 tools/sync_roblox_docs.py --verify` → `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`.
- Métricas estáticas de los 5 archivos corregidos:
  - `src/Shared/Logic/CombatRules.luau`: 127L, max_col=111, CRLF=0, inst2=0.
  - `src/Server/StatusEffectService.luau`: 153L, max_col=117, CRLF=0, inst2=0.
  - `src/Server/HitboxService.luau`: 114L, max_col=110, CRLF=0, inst2=0.
  - `src/Server/CombatService.luau`: 208L, max_col=120, CRLF=0, inst2=0.
  - `src/Server/Init.server.luau`: 33L, max_col=87, CRLF=0, inst2=0.
- Pendiente en PC local antes de mover `tickets/hacer/M2` → `done/`: `stylua --check src`, `selene src`, `lune` (M1+M2), `rojo build` y Play Solo consola `null`.
</resultado_real>
```
