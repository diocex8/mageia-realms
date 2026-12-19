---
id: M2
titulo: "Motor de Combate Server-Authoritative: CombatRules, StatusEffectService, HitboxService y CombatService"
estado: en_progreso
depende_de: ["M1"]
spec: "docs/specs/m2-combat.md"
tests_aceptacion:
  - "tests/test_req_m2_combat.py"
  - "tests/luau/m2_combat.spec.luau"
reabierto_en: "2026-12-19 (faltan hitboxes NPC/Dummy, viaje real de proyectiles/dash y bonos de Maestría/Relic/Surge)"
---

# M2 — Motor de Combate Server-Authoritative, Defensa y Reacciones Base — `EN PROGRESO`

> **Contrato completo:** `docs/specs/m2-combat.md` (`REQ-M2-01` .. `REQ-M2-10`).
> **Política ADR-004:** `tests/test_req_m2_combat.py` y `tests/luau/m2_combat.spec.luau` intactos al 100%.
> **Estado 2026-12-19:** Base autoritativa y tests `REQ-M2-01..10` verdes, reabierta hasta conectar combate real contra NPCs/Dummies, física de Dash/Proyectiles y modificadores reales de progresión.

## Entregables Base (Completados)
- [x] `src/Shared/Logic/CombatRules.luau` (puro en Lune: `canCast`, `computeManaRegen`, `computeDiminishingReturn`, `resolveParry`, `resolveReaction`, `table.freeze`).
- [x] `src/Server/StatusEffectService.luau` (`Burn`, `Stun`, `Freeze`, `Knockback`, DR persistente vía `CombatRules`, `burnToken` aislado, limpieza en `PlayerRemoving` y `.Destroying`).
- [x] `src/Server/HitboxService.luau` (`OverlapParams` + `RaycastParams`, exclusión de caster por `IsDescendantOf`, validación de rango finito y objetivos vivos).
- [x] `src/Server/CombatService.luau` + `CombatImpactResolver.luau`: validación autoritativa, maná/regen `5 Hz`, `serverNow`, cooldowns, parry perfecto, `KnockbackForce`, bloqueo en estado muerto y reset en respawn (`CharacterAdded`).
- [x] `src/Server/Init.server.luau`: creación de remotos y arranque determinista.

## Pendientes Reales para Cierre Definitivo (Reapertura 2026-12-19)
- [ ] **Hitboxes contra NPCs / Training Dummies (`HitboxService` + `CombatService`):** detectar y dañar cualquier modelo vivo con `Humanoid` (Dummies, Golems, World Bosses), no solo `Players`.
- [ ] **Trayectoria real de `Projectile` (fase `"Travel"`) y física real de `Dash`:** los proyectiles avanzan en pasos de raycast reales emitiendo `"Travel"`/`"Impact"` en el punto de colisión; los hechizos `Delivery == "Dash"` impulsan físicamente al personaje con límite anti-exploit.
- [ ] **Aplicar bonos reales de progresión en `CombatService`:** consumir rama de Maestría (`Offensive/Tactical/Kinetic` `<= ±10%`), `Relic Trait` equipado y `Arcane Surge Boons` activos (en Free Arena, bloqueados en Ranked).
- [ ] **Autoridad real de `SelectElementRequest` en servidor:** validar `profile.UnlockedElements`, persistir elemento equipado y rechazar casteo de hechizos de elementos no desbloqueados.

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + combate jugable contra Dummy físico y 2 jugadores en Play Solo/Multi-Client, `python main.py --check` (`4/4 PASS`), `python main.py --test`, `lune`, `selene`, `stylua --check`, `rojo build`.
