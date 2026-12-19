# Autobrief · Fix Recarga de Maná Server-Authoritative + Animación Líquida de Recarga

<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (`--!strict`) / Diseñador UI-UX de MAGEIA REALMS.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Hallazgo Play Solo del dueño (2026-12-18): tras lanzar hechizos, la barra `MANA` quedaba congelada en `30%` sin recargarse visualmente ni mostrar animación ascendente al rellenarse.
- Causa raíz verificada:
  1. `src/Server/CombatService.luau` recalculaba `state.Mana` en `Heartbeat`, pero **nunca llamaba `syncState`** durante la regeneración (solo al castear).
  2. `src/Client/InputController.luau` no predecía la regeneración local entre ticks del servidor, bloqueando casteos cuando `currentMana` quedaba congelado abajo.
  3. `src/Client/UI/ResourceBar.luau` no distinguía animación ascendente (recarga con frente luminoso `RegenEdge` + brillo `Sheen` + `ManaGlow` + flash `pulseReady` al llegar a 100%) de drenaje (`GhostFill`).
- Archivos fuente de verdad: `AGENTS.md`, `src/Shared/Logic/CombatRules.luau`, `src/Shared/UITheme.luau`, `src/Shared/UIAnimator.luau`, `src/Server/CombatService.luau`, `src/Client/InputController.luau`, `src/Client/UI/ResourceBar.luau`.
</contexto>

<objetivo>
Conectar sincronización autoritativa de recarga de maná a 5 Hz (solo cuando cambia, 0 KB/s en reposo), predicción fluida a 60 FPS en el cliente y animación líquida luminosa de recarga (`RegenEdge` + `Sheen` + `ManaGlow` + pulso al 100%) en `ResourceBar`.
</objetivo>

<entregables>
1. `src/Server/CombatService.luau` (`<= 215` líneas): throttle de sync de maná a `0.20s` (5 Hz) solo para jugadores cuya maná cambió + envío de `manaRegen`.
2. `src/Client/InputController.luau` (`<= 212` líneas): `RunService.Heartbeat` predice recarga usando `CombatRules.computeManaRegen` y actualiza `HUDView.updateMana` suavemente (`0.08s` + 100%) con reconciliación autoritativa.
3. `src/Shared/UIAnimator.luau` (`<= 215` líneas): primitivos `animateBarRegen` y `clearBarRegen`.
4. `src/Client/UI/ResourceBar.luau` (`<= 205` líneas): frente luminoso `RegenEdge` (`UITheme.ManaGlow`), brillo ascendente `Sheen` y `UIAnimator.pulseReady(surface)` al completar 100%.
</entregables>

<restricciones>
- MUST: `--!strict`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros/función, `<= 118` columnas (StyLua-safe).
- MUST: Cero `Color3` o `Font` literales; consumir tokens de `UITheme` y tweens exclusivamente desde `UIAnimator`.
- MUST: Limpiar la nueva conexión `RunService.Heartbeat` en `InputController.destroy` / `.Destroying`.
- MUST NOT: Modificar ningún archivo en `tests/` (`ADR-004`) ni ejecutar tweens/partículas en el servidor.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: Servidor sincroniza solo cambios a 5 Hz; cliente predice con `CombatRules.computeManaRegen`; `ResourceBar` ilumina `RegenEdge` + `Sheen` en `ManaGlow` mientras sube y dispara `pulseReady` al 100%.
- ANTI-PATRÓN PROHIBIDO: `FireClient` en cada `Heartbeat` a 60 Hz saturando red, o barra que sube a saltos sin frente luminoso ni confirmación al 100%.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python3 main.py --check` devuelve `4/4 [PASS]` y `python3 main.py --test` devuelve `88/88 OK`.
2. En el PC del dueño: `stylua --check`, `selene 0/0/0`, Lune `60/60`, `rojo build` OK y Play Solo mostrando recarga fluida de `MANA` hasta `100%` con brillo ascendente y pulso final.
</criterios_aceptacion>

<incertidumbre>
Ninguna: `CombatRules.computeManaRegen`, `UITheme.ManaGlow`, `UITheme.ManaFill` y `UIAnimator.pulseReady` ya existen y están congelados en el repo.
</incertidumbre>
