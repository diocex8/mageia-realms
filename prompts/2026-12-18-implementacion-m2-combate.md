<rol>
Implementador Principal de MAGEIA REALMS (Luau --!strict, Rojo, Rokit, Studio MCP) para M2.
</rol>

<contexto>
- Pull main 4565ed9; bitácora 021 respondida en pull antes de tocar código; rama feat/m2-combat-engine creada.
- Contrato: docs/specs/m2-combat.md REQ-M2-01..10; tests/test_req_m2_combat.py y tests/luau/m2_combat.spec.luau en ROJO TDD (ADR-004, inmodificables).
- Skills aplicadas: roblox-luau, roblox-security, roblox-networking, roblox-architecture, roblox-testing, clean-code.
</contexto>

<objetivo>
Implementar el motor de combate Server-Authoritative hasta 10/10 REQ-M2, 10/10 Lune, gate 7/7 y Studio MCP consola null.
</objetivo>

<entregables>
CombatRules, StatusEffectService, HitboxService, CombatService, Init.server, bitácora 022 y prompt de auditoría.
</entregables>

<restricciones>
- MUST: rama feat/m2-combat-engine; ADR-001 (0 scripts por MCP) y ADR-004 (tests intactos); --!strict, <=220/<=30/<=4, 0 InvokeClient, 0 TweenService/ParticleEmitter en Server.
- MUST: 7 comandos del gate con salida real y Play Solo en Studio MCP.
- MUST NOT: merge a main; confiar en payload de cliente para daño/cooldown/hit.
</restricciones>

<ejemplo_contraste>
- REQUERIDO: CombatRules puro en Lune; OverlapParams/RaycastParams en servidor; FireClient/FireAllClients; limpieza PlayerRemoving/.Destroying.
- PROHIBIDO: TweenService/ParticleEmitter en src/Server, InvokeClient, targetHumanoid del cliente.
</ejemplo_contraste>

<criterios_aceptacion>
48/48 tests Python, 18/18 Lune, 7/7 gate, consola Studio null, 0 colisiones y bitácora 022; sin merge.
</criterios_aceptacion>

<incertidumbre>
Ninguna que bloquee M2.
</incertidumbre>

<resultado_real>
Pendiente de completar con salida real al cierre.
</resultado_real>
