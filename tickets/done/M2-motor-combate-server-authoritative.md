---
id: M2
titulo: "Motor de Combate Server-Authoritative: CombatRules, StatusEffectService, HitboxService y CombatService"
estado: done
depende_de: ["M1"]
spec: "docs/specs/m2-combat.md"
tests_aceptacion:
  - "tests/test_req_m2_combat.py"
  - "tests/luau/m2_combat.spec.luau"
cerrado_en: "2026-12-18 (bitácora 024 + 025)"
---

# M2 — Motor de Combate Server-Authoritative, Defensa y Reacciones Base (`DONE`)

> **Contrato completo:** `docs/specs/m2-combat.md` (`REQ-M2-01` .. `REQ-M2-10`).
> **Política ADR-004:** `tests/test_req_m2_combat.py` y `tests/luau/m2_combat.spec.luau` intactos al 100%.
> **Cierre oficial:** Aprobado por el Arquitecto tras verificación 6/6 + Play Solo Studio MCP en bitácora `024`.

## Entregables
- [x] `src/Shared/Logic/CombatRules.luau` (puro en Lune: `canCast`, `computeManaRegen`, `computeDiminishingReturn`, `resolveParry`, `resolveReaction`, `table.freeze`).
- [x] `src/Server/StatusEffectService.luau` (`Burn`, `Stun`, `Freeze`, `Knockback`, DR persistente vía `CombatRules`, `burnToken` aislado, limpieza en `PlayerRemoving` y `.Destroying`).
- [x] `src/Server/HitboxService.luau` (`OverlapParams` + `RaycastParams`, exclusión de caster por `IsDescendantOf`, validación de rango finito y objetivos vivos).
- [x] `src/Server/CombatService.luau` (remotos diferidos en `init()` sin deadlock, validación autoritativa, maná/regen, cooldowns, parry perfecto con inmunidad a estados, `KnockbackForce`, reacciones, `CombatStateSync:FireClient`, `ReplicateSpellVFX:FireAllClients`, 0 VFX/Tween en servidor, limpieza).
- [x] `src/Server/Init.server.luau` (crea remotos sin 2-arg `Instance.new`, conecta `CombatService.init()` y `SpellRequestService.connect(CombatService.handleCastRequest)`).

## Criterio de Listo (Gate Completo — 100% Verificado en `024`)
- [x] `stylua --check src` → `EXIT 0` (0 diffs).
- [x] `selene src` → `0 errors / 0 warnings / 0 parse errors`.
- [x] `lune run tests/luau/m1_scale.spec.luau` (`8/8`) + `lune run tests/luau/m2_combat.spec.luau` (`10/10`).
- [x] `python main.py --check` → `4/4 [PASS]` (Sub-test 2 Anti-Exploit 100% verde).
- [x] `python main.py --test` → `48/48 OK` (38 base+M1 + 10 `REQ-M2-01..10`).
- [x] `rojo build default.project.json -o build.rbxlx` → `EXIT 0` + Play Solo Studio MCP consola `null`, `MageiaServerReady = true`, 4 remotos verificados.
