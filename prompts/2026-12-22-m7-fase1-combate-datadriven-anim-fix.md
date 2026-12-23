<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) / Especialista en Combate PvP y Animación R15.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama activa: feat/m7-fase1-combate-datadriven-anim-fix
- Archivos fuente de verdad: PLANNING.md, docs/PLAN_M7_REFACTOR_COMBATE_MOVILIDAD_VFX.md, docs/COMBAT_STATE_MOVILIDAD_GUIDE.md, docs/VFX_ANIMATION_GUIDE.md §8, kb/wiki/errores-conocidos.md (#52..#55), src/Shared/Types.luau, src/Shared/SpellDefinitions.luau, src/Shared/ElementCatalogV1.luau, src/Shared/SpellCombatProfile.luau
- Instancias del DataModel involucradas: ReplicatedStorage (Shared, Remotes), ServerScriptService (Server), StarterPlayerScripts (Client), Workspace (DojoDummies, MageiaVFXPool)
</contexto>

<objetivo>
Completar la Fase 1 de M7: arquitectura Data-Driven con 7 Movesets Elementales únicos (4 golpes M1 + finisher + 5 roles diferenciados + F exclusivo Block/Perfect Parry), fix de animaciones (Looped = false, Action2/3/4, marker Impact + timeout), CombatStateMachine (8 estados), InputBuffer (0.15s), SpatialQuery sin .Touched, cámara/shift-lock pulido y verificación real en Lune, Python, Rojo y Studio Play Solo.
</objetivo>

<entregables>
1. Pure Lune (`src/Shared/`): `Logic/CombatStateMachine.luau`, `Logic/InputBuffer.luau`, `Logic/CombatRules.luau` (`resolveDefense`), `ElementRegistry.luau`, `MovesetConfig.luau`, actualización `Types.luau`, `ElementCatalogV1.luau`, `SpellDefinitions.luau`, `SpellCombatProfile.luau`.
2. Server (`src/Server/`): `CombatStateService.luau`, `SpellPatternExecutor.luau`, actualización `Init.server.luau`, `HitboxService.luau`, `CombatService.luau`, `SpellDeliveryService.luau`, `CombatImpactResolver.luau`, `CombatDepthService.luau`, `CombatDepthResolver.luau`, `DojoGuardDummy.luau`.
3. Client (`src/Client/`): `ClientCombatState.luau`, `CombatCameraController.luau`, actualización `AnimationPoseCurves.luau`, `CharacterAnimationController.luau`, `MouseAimResolver.luau`, `InputController.luau`, `CombatDepthController.luau`, `VFXController.luau`, `VFXMeshLayers.luau`, `ImpactJuiceController.luau`, `Init.client.luau`.
4. Tests Lune: `tests/luau/m7_moveset_parity.spec.luau`, `tests/luau/m7_state_machine.spec.luau`.
5. Capturas QA reales en `assets_src/exports/qa_m7_f1/`.
</entregables>

<restricciones>
- MUST: `--!strict` línea 1, <= 220 líneas/archivo, <= 30 líneas/función, <= 4 parámetros, nombres claros, limpieza `.Destroying`.
- MUST: 0 ediciones a `tests/test_*.py` (ADR-004).
- MUST: `ElementCatalogV1`, `ElementRegistry`, `MovesetConfig`, `CombatStateMachine`, `InputBuffer`, `CombatRules`, `CombatBalanceMath`, `SpellCombatProfile` 100% puros para Lune (sin `game:GetService` ni `script.Parent`).
- MUST: Validar `typeof()`, anti-`NaN`, magnitud y rate-limit en todo `OnServerEvent`; cero `.Touched` en combate; cero `root.CFrame =` teleport en dash.
- MUST: Forzar `Looped = false` en toda skill y M1 (whitelist solo `LobbyIdle`, `CombatIdle`, `CombatRun`, `BlockHold`).
- MUST NOT: Iniciar Fase 2 ni editar `tests/test_*.py`.
</restricciones>

<criterios_aceptacion>
1. `stylua --check src tests/luau`, `selene src`, `lune` (10/10 specs), `python main.py --check` (4/4), `--check-arch` (5/5), `--test` (99/99), `--check-rules` (23/23), `rojo build -o build.rbxlx` -> EXIT 0.
2. Play Solo Studio: 4 pruebas de borde (M1 por elemento, Slot 4 `Looped == false`, Block `F` / Perfect Parry / Guard-Break, spam/buffer/shift-lock/respawn) con 0 errores en consola y 4 capturas verificadas en `assets_src/exports/qa_m7_f1/`.
3. Merge `--no-ff` a `main` y `push origin main` con cierre documental y bitácora 051.
</criterios_aceptacion>
