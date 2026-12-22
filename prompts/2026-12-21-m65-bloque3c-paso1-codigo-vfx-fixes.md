# Autobrief ODD/TDD — M6.5 Bloque 3C · Paso 1 (Código, Fixes `#38/#39/#41/#42`, VFX Pool + Suelo Fracturado + `--check-rules`)

```xml
<rol>
Implementador Senior Roblox Luau (--!strict) · Motor de Combate, VFX Pool y Cohesión HUD.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama obligatoria: git checkout -b feat/m65-bloque3c-paso1-codigo-vfx
- Ya completado por el Arquitecto (NO rehacer):
  * Barra de Maná simétrica 100% en src/Client/UI/ResourceBar.luau.
  * Logo oficial MAGEIA REALMS exportado en assets_src/exports/branding/ y cableado en LobbyMenuView.luau + LoadingScreen.luau.
  * Assets viejos archivados por versión en assets_src/archive/ con assets_src/VERSION_INDEX.md.
  * Nuevo gate anti-"Lost in the Middle": python main.py --check-rules (actualmente 12/23 PASS; el objetivo de este Paso 1 es cerrar los 9 fallos de código/config y dejarlo en 21/23 PASS; los últimos 2 —Icons y EconomyIcons— se cierran en Paso 2 con ForgeGUI + Blender).
- Alcance ESTRICTO de este Paso 1: SOLO código Luau, default.project.json y verificación QA en Studio. NO modelar aún la Arena 3D ni generar lotes de ForgeGUI (eso va en Paso 2 para evitar saturar el contexto).
</contexto>

<objetivo>
Corregir los 9 fallos de código/config detectados por `python main.py --check-rules` y por el video real del Dueño: Mana Orb, HUD sin solapes ni doble engranaje, Windup autoritativo en servidor, VFX Pool con Flipbooks + Suelo Fracturado con herencia de material del piso, Hitstop/FOV Juice, Skybox, soporte UI Sprite Atlas y foco Gamepad.
</objetivo>

<entregables>
1. Fix Error #41 (`src/Server/ArenaDropSpawner.luau`):
   - `"ManaCrystal"` debe usar `UITheme.ManaGlow` (azul/cian), jamás `UITheme.HealthFill`.
   - `BillboardGui.Size = UDim2.fromOffset(112, 24)`, `MaxDistance = 28`, `StudsOffset = Vector3.new(0, 2.2, 0)`, `AlwaysOnTop = false`.

2. Fix Error #42 en HUD (`MagitecKit.luau`, `ResourceBar.luau`, `ArenaContextBar.luau`, `EconomyDockView.luau`, `OwnerAdminModal.luau`, `ModalKit.luau`):
   - `MagitecKit.createMedallionFrame`: si `AssetManifest.UI.OctagonMedallion` tiene URI real, omitir las puntas procedurales detrás del sprite (adiós doble engranaje).
   - `ResourceBar.luau`: quitar `UIStroke` grueso en las etiquetas pequeñas `HEALTH`/`MANA` (dejar texto nítido con sombra suave).
   - `ArenaContextBar.luau`: bajar Top-Left bajo el menú nativo de Roblox (`AbsolutePosition.Y >= 64` en `1280x720`) y meter `QUESTS` en tarjeta compacta con barra de progreso.
   - `EconomyDockView.luau`: ajustar ancho/padding/`UITextSizeConstraint` para `0` clipping en `1280x720`.
   - `OwnerAdminModal.luau`: mover launcher `ADMIN [F8]` a esquina discreta Bottom-Right.
   - Soporte Gamepad (`ModalKit.luau` / `LobbyMenuView.luau` — regla `R-MED-06`): asignar `GuiService.SelectedObject` al primer botón interactivo al abrir cualquier modal o lobby y restaurarlo al cerrar.
   - Soporte UI Sprite Atlas (`MagitecKit.luau` / `HotbarSlot.luau` — regla `R-FIN-05`): helper limpio que acepte `{ uri, rectOffset, rectSize }` y aplique `ImageRectOffset` + `ImageRectSize` cuando exista atlas (dejando el código listo para Paso 2).

3. Fix Error #39 (`src/Server/SpellDeliveryService.luau` — regla `R-MED-07`):
   - Respetar `Windup` real con `task.delay(windup, ...)` antes de ejecutar `hitbox.queryModels` y aplicar daño en `AoE`/`Shield`/`Ultimate`.
   - Si `Interruptible == true` y el caster muere o entra en `Stun` durante `Windup`, cancelar el impacto y emitir evento de interrupción.

4. Fix Error #38 + Suelo Fracturado (`src/Client/VFXPool.luau` <= 140L + `src/Client/VFXMeshLayers.luau` + `src/Client/VFXController.luau` — reglas `R-INI-05`, `R-INI-06`, `R-MED-08`, `R-MED-09`):
   - Object Pool real en `Workspace/MageiaVFXPool` reciclando `BasePart`/`ParticleEmitter`/`Trail` (cero `:Clone()`/`:Destroy()` por casteo).
   - Eliminar `Enum.Material.Neon` sólido obligatorio en todas las mallas VFX (usar `ForceField` / textura + capa de contraste oscuro `Smoke` con `LightEmission <= 0.2`, `ZOffset = -1`).
   - Configurar `emitter.Texture` + `emitter.FlipbookLayout = Enum.FlipbookLayout.Grid4x4` + `FlipbookMode = Enum.FlipbookMode.OneShot` (fallback temporal limpio si el URI aún está vacío, pero siempre asignando ambas propiedades desde `AssetManifest`).
   - Sincronizar proyectiles por `castId`, `speed` y `maxRange` (eliminar `ctx.direction * 36` y `0.55 s` fijos) y detener/reciclar el proyectil al recibir `"Impact"` con ese `castId`.
   - **Suelo Fracturado con Herencia de Material (inspirado en `kb/raw/2026-12-21-video-pew-suelo-fracturado-vfx.md`):** en impactos `AoE`/`Heavy`/`Ultimate`, lanzar `Workspace:Raycast` hacia abajo para heredar `Color`, `Material` y `MaterialVariant` del piso real sobre un anillo de lajas del `VFXPool` que brota en `0.10 s` (`Quint/Out`, inclinación `15°–35°`) y tras `0.8 s` **se hunde suavemente bajo el piso** (`Quad/In`) antes de reciclarse.

5. Game Feel Juice + Iluminación (`src/Client/ImpactJuiceController.luau` + `default.project.json` — regla `R-MED-01`):
   - FOV kick (`70 -> 78 -> 70`), camera shake amortiguado y Hitstop local (`0.05 s` con `Track:AdjustSpeed(0)` + `Highlight` blanco de 1 frame al impactar).
   - Configurar las 6 caras `SkyboxBk/Dn/Ft/Lf/Rt/Up` en `Lighting.Sky` de `default.project.json` + `Atmosphere` suave (`BloomEffect.Intensity <= 0.35`, `Threshold >= 1.1`).
</entregables>

<restricciones>
- MUST: 0 cambios a tests existentes en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza en `.Destroying`.
- MUST: Respetar `ADR-001` (todo script vive en `src/*.luau`; Studio MCP solo para QA/capturas).
- MUST NOT: Usar `Enum.Material.Neon` sólido puro en todas las mallas VFX, `UDim2.fromScale` en BillboardGui de drops ni `:Clone()/:Destroy()` por casteo en `VFXMeshLayers.luau`.
</restricciones>

<criterios_aceptacion>
1. `python main.py --check` -> `4/4 [PASS]`
2. `python main.py --check-arch` -> `5/5 [PASS]`
3. `python main.py --test` -> `99/99 OK`
4. `python main.py --check-rules` -> mínimo `21/23 PASS` (INICIO 7/7, MEDIO >= 8/10, FINAL 6/6; solo permitidos FAIL en `R-MED-03` Icons y `R-MED-04` EconomyIcons que son de Paso 2).
5. `stylua --check`, `selene src/`, `lune run tests/luau/*.spec.luau`, `rojo build` -> EXIT 0.
6. Play Solo real (`1280x720`) vía Studio MCP con 3 capturas (`Windup`, `Impact`, `Aftermath`) verificando: `MANA ORB` azul compacto, `0` solape Top-Left, `0` clipping Top-Right, suelo fracturado heredando material del piso, Hitstop + FOV kick y proyectil cancelado al impactar.
</criterios_aceptacion>
```
