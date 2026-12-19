# Autobrief / Prompt para OpenCode — Paso 1 (`M6.5` / `M4` / `M3`): Pull, Validación Total + Play Solo y Subida de Assets (6 PNGs UI + 18 FBX VFX) a Roblox Creator Dashboard

```xml
<rol>
Ingeniero Senior Roblox (Luau --!strict, Rojo, Rokit, Selene, StyLua, Lune, Studio MCP y Roblox Open Cloud / Asset Manager) en Mageia Realms.
</rol>

<contexto>
- Proyecto: Mageia Realms (https://github.com/diocex8/mageia-realms)
- Tickets activos: `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md` y tickets reabiertos `tickets/hacer/M1..M6`
- Reglas obligatorias: `AGENTS.md` (3 Sub-tests, ADR-004 prohibido modificar `tests/`, `--!strict`, <= 220 líneas/archivo, <= 30 líneas/función), `kb/wiki/errores-conocidos.md` (Errores #1–#29)
- Cambios recién pusheados a `origin/main` que debes traer con `git pull origin main`:
  1. `Baseplate` 512x512 + `SpawnLocation` en `default.project.json`
  2. Fix definitivo de click-through en Shop (`RuneForgeModal` -> `ModalKit.createShell`) y esquinas (`ClickShield`)
  3. Fix de estado muerto + respawn limpio (`CombatService`, `CombatHudSync`, `InputController`, `Init.client`)
  4. Fix de barrido de cooldown deduplicado + `serverNow` + `SpellName` atenuado (`UIAnimator`, `HotbarSlot`, `HUDView`, `CombatHudSync`, `CombatService`)
  5. Reapertura de tickets M1..M6 y documentación actualizada (`IDEA-131..135`, `M6.5`)
- Assets YA exportados en disco listos para subir a Roblox Creator Dashboard:
  - 6 PNGs UI esculpidos v1.1 en `assets_src/exports/`:
    1. `relic_bar_frame_9slice.png` -> `AssetManifest.UI.RelicBarFrame`
    2. `relic_bar_divider_tick.png` -> `AssetManifest.UI.RelicBarDividerTick`
    3. `relic_crest_medallion.png` -> `AssetManifest.UI.RelicCrestMedallion`
    4. `relic_slot_frame.png` -> `AssetManifest.UI.RelicSlotFrame`
    5. `arcane_loading_ring_outer.png` -> `AssetManifest.UI.AstrolabeRingOuter`
    6. `arcane_loading_ring_inner.png` -> `AssetManifest.UI.AstrolabeRingInner`
  - 18 Mesh VFX `.fbx` en `assets_src/exports/vfx/`:
    - Fire: `fire_projectile_cone.fbx`, `fire_impact_ring.fbx`, `fire_pillar_crown.fbx`
    - Lightning: `lightning_bolt_arc.fbx`, `lightning_impact_star.fbx`, `lightning_static_ring.fbx`
    - Water: `water_wave_crescent.fbx`, `water_vortex_ring.fbx`, `water_geyser_column.fbx`
    - Wind: `wind_slash_arc.fbx`, `wind_tornado_ribbon.fbx`, `wind_gust_ring.fbx`
    - Ice: `ice_shard_cluster.fbx`, `ice_frost_ring.fbx` (añadir clave `IceFrostRing` a `AssetManifest.VFXMeshes`)
    - Mist: `mist_veil_ribbon.fbx`
    - Storm: `storm_cyclone_funnel.fbx`, `storm_bolt_trident.fbx` (añadir `StormBoltTrident`), `storm_thunder_ring.fbx` (añadir `StormThunderRing`)
</contexto>

<objetivo>
Ejecutar el Paso 1 de M6.5 en 3 sub-fases verificables:
1. Sincronizar `origin/main` (`git pull`) y pasar el gate completo local (StyLua, Selene, Lune 60/60, Python check/test 88/88 y `rojo build`).
2. Validar en Play Solo (Roblox Studio MCP) los 4 fixes críticos en vivo: aparición sobre Baseplate (sin caer al vacío), 0 click-through en Grimoire/Altar/Shop (incluyendo esquinas), estado muerto/respawn (vida 0% y maná congelado al morir, reset 100% + cooldowns limpios al reaparecer) y barrido de cooldown suave sin saltos en CDs cortos.
3. Subir los 6 PNGs UI v1.1 y los 18 `.fbx` VFX a Roblox Creator Dashboard (vía Roblox Open Cloud Assets API / `rbxcloud` / herramienta disponible o importación en Studio Asset Manager), registrar todos los `rbxassetid://...` reales en `src/Shared/AssetManifest.luau` (añadiendo las 3 claves extra de VFX sin romper ningún test de paridad) y verificar visualmente que las barras/ranuras 9-Slice carguen sin deformarse ni mostrar cajas blancas.
</objetivo>

<entregables>
1. Salida real en verde de toda la suite local (`stylua`, `selene`, `lune`, `python main.py --check`, `python main.py --test`, `rojo build`).
2. Verificación en Play Solo (Studio MCP) con consola `null` de Baseplate, Modales, Estado Muerto y Cooldown Sweep.
3. `src/Shared/AssetManifest.luau` actualizado con los 6 IDs reales de `UI` + los 18 IDs reales de `VFXMeshes` (`<= 220` líneas, `table.freeze` intacto) en rama `feat/m65-paso1-assets-y-verificacion` (o reportando exactamente qué credencial falta si Open Cloud requiere API Key del Dueño).
4. Actualización de checkboxes `[x]` correspondientes en `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`, `tickets/hacer/M1-nucleo-ui-theme-animator.md`, `tickets/hacer/M3-vertical-slice-dos-elementos.md` y `tickets/hacer/M4-combate-balance-y-hud-v1-1.md` + entrada en `contexto-agentes/bitacora-agentes/`.
</entregables>

<restricciones>
- MUST: Hacer `git pull origin main` primero y trabajar cambios de código en rama `feat/m65-paso1-assets-y-verificacion` (prohibido editar Luau directo en `main`).
- MUST: Respetar ADR-004 — PROHIBIDO modificar cualquier archivo dentro de `tests/`.
- MUST: Nunca inventar, adivinar ni poner IDs falsos de `rbxassetid://`. Si la subida automática a Roblox Creator Dashboard requiere `ROBLOX_OPEN_CLOUD_API_KEY`, `USER_ID`/`GROUP_ID` o login interactivo en Studio Asset Manager, DETENTE en ese punto, reporta exactamente qué ya quedó validado y pide al Dueño esa credencial o autorización para subirlo por Studio.
- MUST: Mantener `AssetManifest.luau` con `--!strict`, `<= 220` líneas y `table.freeze` en todas las subtablas y tabla raíz.
- MUST: Para los PNGs UI (Image/Decal), guardar el **Image Asset ID** usable por `ImageLabel.Image` (no el Decal ID si difiere); verificar en Play Solo que `RelicBarFrame`, `RelicBarDividerTick`, `RelicCrestMedallion` y `RelicSlotFrame` renderizan nítidos y sin cajas blancas.
- MUST NOT: Romper la paridad de `tests/test_req_m4_combat_hud.py` ni `tests/test_req_m6_catalog.py`.
</restricciones>

<criterios_aceptacion>
1. `stylua --check src/ tests/luau/` -> 0 diffs.
2. `selene src/` -> 0 errors, 0 warnings, 0 parse errors.
3. Lune specs `m1..m6` -> 60/60 `[PASS]`.
4. `python main.py --check` -> 4/4 `[PASS]` y `python main.py --test` -> 88/88 OK.
5. `rojo build default.project.json -o build.rbxlx` -> exit 0 + Play Solo Studio MCP consola `null`.
6. Reporte final en orden estricto: Qué cambió -> Qué se verificó en Studio -> Estado de subida de los 6 PNGs + 18 FBX (con tabla de IDs reales o bloqueante exacto de credenciales) -> Salida real del gate -> Dudas abiertas.
</criterios_aceptacion>
```
