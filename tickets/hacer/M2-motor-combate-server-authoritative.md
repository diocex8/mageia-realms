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

## Pendientes Reales para Cierre Definitivo (Actualizado 2026-12-21)
- [x] **Hitboxes contra NPCs / Training Dummies (`HitboxService` + `CombatService`):** detecta y daña cualquier modelo vivo con `Humanoid` *(verificado en `039`/`041`)*.
- [x] **Trayectoria real de `Projectile` (fase `"Travel"`) y física real de `Dash`:** `SpellDeliveryService.luau` ejecuta raycast stepped y Dash anti-clipping *(verificado en `039`; sincronía visual cliente se cierra en Bloque 3B, Error `#38`)*.
- [x] **Aplicar bonos reales de progresión en `CombatService`:** `CombatProgressionBridge.computeCombatMultipliers` aplica Maestría (`<= ±10%`), `Relic Trait` y `Arcane Surge Boons` *(verificado en `041`)*.
- [x] **Autoridad real de `SelectElementRequest` en servidor:** `CombatProgressionBridge` valida `profile.UnlockedElements` y rechaza elementos bloqueados *(verificado en `041`)*.
- [ ] **Espera real de `Windup` + `Interruptible` en `SpellDeliveryService.execute` (`Error #39`):** diferir la consulta de hitbox `AoE`/`Shield`/`Ultimate` hasta el fin de `Windup` (cancelando si muere o recibe `Stun` siendo `Interruptible = true`) para sincronizar golpe, animación, VFX y ventana de `Parry`/`Dodge`.

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + combate jugable contra Dummy físico y 2 jugadores en Play Solo/Multi-Client, `python main.py --check` (`4/4 PASS`), `python main.py --check-arch` (`5/5 PASS`), `python main.py --test`, `lune`, `selene`, `stylua --check`, `rojo build`.
