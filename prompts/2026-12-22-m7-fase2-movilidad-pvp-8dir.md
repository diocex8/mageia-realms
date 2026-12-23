# Autobrief — M7 Fase 2: Movilidad PvP Táctica (8-Dir `LinearVelocity`, Stamina, Dash-Attack, Endlag & R15 Clips)

<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) / Technical Animator Blender 3.6 LTS.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama activa: `feat/m7-fase2-movilidad-pvp-8dir` (base: `main` tras merge M7 Fase 1 `2cc7ce2` / `Mageia Realms Dev v33`)
- Fuentes de verdad: `PLANNING.md`, `docs/PLAN_M7_REFACTOR_COMBATE_MOVILIDAD_VFX.md`, `docs/COMBAT_STATE_MOVILIDAD_GUIDE.md`, `kb/wiki/errores-conocidos.md` (`#49`, `#54`, `#56`)
- Instancias del DataModel: `ReplicatedStorage.Shared.Logic`, `ServerScriptService.Server`, `StarterPlayer.StarterPlayerScripts.Client`, `Workspace` (colisiones Arena)
</contexto>

<objetivo>
Implementar movilidad PvP táctica de 8 direcciones basada en `LinearVelocity` (`ForceLimitMode.PerAxis`, curva `Exponential/Out`, cero teletransporte `CFrame`), gestión de Stamina (`0..100`), cooldowns independientes (`Front`/`Side`/`Back`/`Air`/`Evasive`/`Slide`), ventana de **Dash-Attack**, `Slide-Jump`, encadenado fluido `M1 -> M1`, y **8 nuevos clips R15** (`M1_4`, `Dash_Left`, `Dash_Right`, `Dash_Back`, `DashAttack`, `BlockHold`, `ParryDeflect`, `GuardBreakStun`) verificados con `verify_fk()` y en Play Solo vivo.
</objetivo>

<entregables>
1. `src/Shared/Logic/MobilityRules.luau` (`<= 190` lín., puro Lune) + ajuste `M1 -> M1` en `src/Shared/Logic/CombatStateMachine.luau`.
2. `src/Server/ServerDashPhysics.luau` (`<= 85` lín.) + integración en `src/Server/SpellPatternExecutor.luau`.
3. `src/Client/MobilityPhysics.luau` (`<= 130` lín.) + refactor de `src/Client/MobilityController.luau` (`<= 220` lín.).
4. Integración `Dash` buffer + `DashAttack` en `ClientCombatState.luau`, `InputController.luau`, `CombatDepthController.luau`, `CombatDepthService.luau`, `CombatDepthResolver.luau`.
5. 8 clips R15 en `assets_src/blender/scripts/retarget_mixamo_to_r15.py` + subida Open Cloud/`AssetService:CreateAssetAsync` + registro en `AssetManifest.luau`, `AnimationPoseCurves.luau`, `AnimationTrackCache.luau`.
6. `tests/luau/m7_mobility.spec.luau` + capturas Play Solo `assets_src/exports/qa_m7_f2/` (`f2_front_dash_attack.jpg`, `f2_side_dash_evasive.jpg`, `f2_wall_collision_check.jpg`).
</entregables>

<restricciones>
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, limpieza `.Destroying`.
- MUST: `0` teletransportes `root.CFrame =` ni `TweenService` sobre `CFrame` en dashes; solo `LinearVelocity` respetando gravedad `Y` y colisiones.
- MUST: `0` cambios en `tests/test_*.py` (`ADR-004`).
- MUST: Al espejar en Studio MCP, sincronizar también los contenedores padre `Server` y `Client` (`Error #56`).
</restricciones>

<criterios_aceptacion>
1. `stylua --check`, `selene src`, `--check` (`4/4`), `--check-arch` (`5/5`), `--test` (`99/99`), `--check-rules` (`23/23`), `lune` (`11/11`), `rojo build` -> EXIT 0.
2. Play Solo Tests E–H en verde (`0` errores Lua de juego) + 3 capturas reales `1280×720` verificadas con `read_file`.
3. `save_place` en Roblox + cierre documental (`kb/raw`, `kb/output`, bitácora `052`, `ESTADO_SINCRONIZACION.md`, `PLANNING.md`) + merge `--no-ff` a `main` y push.
</criterios_aceptacion>
