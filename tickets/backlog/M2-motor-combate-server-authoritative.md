---
id: M2
titulo: "Motor de Combate Server-Authoritative: CombatService, HitboxService, StatusEffectService y Anti-Exploit"
estado: backlog
depende_de: ["M1"]
---

# M2 — Motor de Combate Server-Authoritative y Seguridad de RemoteEvents

## Entregables
- [ ] `src/Server/CombatService.luau` (validación `typeof`, anti-`NaN`, rate-limit, maná, cooldowns y replicación por `UnreliableRemoteEvent`).
- [ ] `src/Server/HitboxService.luau` (consultas espaciales con `OverlapParams` y `RaycastParams`).
- [ ] `src/Server/StatusEffectService.luau` (`Burn`, `Stun`, `Freeze`, `Knockback`).

## Criterio de Listo
- Sub-test 2 (Anti-Exploit) aprueba el 100% de pruebas con payloads corruptos (`NaN`, `math.huge`, spam, casteo durante `Stun`).
