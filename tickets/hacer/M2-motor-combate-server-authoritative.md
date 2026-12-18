---
id: M2
titulo: "Motor de Combate Server-Authoritative: CombatRules, StatusEffectService, HitboxService y CombatService"
estado: hacer
depende_de: ["M1"]
spec: "docs/specs/m2-combat.md"
tests_aceptacion:
  - "tests/test_req_m2_combat.py"
  - "tests/luau/m2_combat.spec.luau"
---

# M2 — Motor de Combate Server-Authoritative, Defensa y Reacciones Base

> **Contrato completo:** `docs/specs/m2-combat.md` (`REQ-M2-01` .. `REQ-M2-10`).
> **Política ADR-004:** Prohibido modificar o suavizar `tests/test_req_m2_combat.py` o `tests/luau/m2_combat.spec.luau`.
> **Responsable de código:** OpenCode (100% de `src/` en rama `feat/m2-combat-engine`).

## Entregables
- [x] `src/Shared/Logic/CombatRules.luau` (puro en Lune: `canCast`, `computeManaRegen`, `computeDiminishingReturn`, `resolveParry`, `resolveReaction`, `table.freeze`) — corregido en `022`.
- [x] `src/Server/StatusEffectService.luau` (`Burn`, `Stun`, `Freeze`, `Knockback`, DR persistente vía `CombatRules`, `burnToken` aislado, limpieza en `PlayerRemoving` y `.Destroying`) — corregido en `022`.
- [x] `src/Server/HitboxService.luau` (`OverlapParams` + `RaycastParams`, exclusión de caster por `IsDescendantOf`, validación de rango finito y objetivos vivos) — corregido en `022`.
- [x] `src/Server/CombatService.luau` (remotos diferidos en `init()` sin deadlock, validación autoritativa, maná/regen, cooldowns, parry perfecto con inmunidad a estados, `KnockbackForce`, reacciones, `CombatStateSync:FireClient`, `ReplicateSpellVFX:FireAllClients`, 0 VFX/Tween en servidor, limpieza) — corregido en `022`.
- [x] `src/Server/Init.server.luau` (crea remotos sin 2-arg `Instance.new`, conecta `CombatService.init()` y `SpellRequestService.connect(CombatService.handleCastRequest)`) — corregido en `022`.

## Criterio de Listo (Gate Completo — pendiente verificación local en PC)
1. `stylua --check src` → 0 diffs.
2. `selene src` → 0 errors / 0 warnings.
3. `lune run tests/luau/m1_scale.spec.luau` (8/8) + `lune run tests/luau/m2_combat.spec.luau` (10/10).
4. `python main.py --check` → 4/4 PASS (Sub-test 2 Anti-Exploit 100% verde).
5. `python main.py --test` → 48/48 OK (38 base+M1 + 10 `REQ-M2-01..10`).
6. `rojo build default.project.json -o build.rbxlx` → exit 0 + Play Solo en Studio MCP consola `null`.
