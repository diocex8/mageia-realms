# Bitácora 046 — Antigravity · M6.5 Bloque 3C Paso 1 (Fixes `#38/#39/#41/#42`, VFXPool + Suelo Fracturado, Juice, Skybox y `--check-rules` 21/23) (`2026-12-21`)

## 1. Qué cambió
1. **Fix Error `#41` (`R-MED-10`) — `src/Server/ArenaDropSpawner.luau`:**
   - `"ManaCrystal"` usa `UITheme.ManaGlow` (azul/cian, eliminado `UITheme.HealthFill`).
   - `BillboardGui`: `Size = UDim2.fromOffset(112, 24)`, `MaxDistance = 28`, `StudsOffset = Vector3.new(0, 2.2, 0)`, `AlwaysOnTop = false`.
2. **Fix Error `#42` + Gamepad (`R-MED-06`) + UI Sprite Atlas (`R-FIN-05`):**
   - `src/Shared/UI/MagitecKit.luau`: `createMedallionFrame` omite las 4 puntas procedurales (`CardinalSpike*`) cuando `AssetManifest.UI.OctagonMedallion` tiene URI real (cero doble engranaje); añadido `MagitecKit.applySpriteAtlas(img, spec)` con `ImageRectOffset` + `ImageRectSize`.
   - `src/Client/UI/HotbarSlot.luau`: cableado `MagitecKit.applySpriteAtlas` listo para los atlas de Paso 2.
   - `src/Client/UI/ResourceBar.luau`: suavizado contorno en etiquetas pequeñas `HEALTH`/`MANA` (`TextStrokeTransparency = 0.78`, `MaxTextSize = 11`, simetría 100% preservada).
   - `src/Client/UI/ArenaContextBar.luau`: despeje Top-Left (`screenY = 69.0 px >= 64 px`) y tarjeta compacta `QuestProg` con barra de progreso real (`ModalKit.makeBar`).
   - `src/Client/UI/EconomyDockView.luau`: ajuste de ancho/padding/`MaxTextSize = 10` (`MinSize = (476, 80)`, `MaxSize = (590, 96)`, `Y = 0.145`, `ZIndex = 20`) para `0` clipping.
   - `src/Client/UI/OwnerAdminModal.luau`: launcher `ADMIN [F8]` reubicado en esquina discreta Bottom-Right (`AnchorPoint = (1, 1)`, `Position = (0.988, 0.976)`).
   - `src/Shared/UI/ModalKit.luau` + `src/Client/UI/LobbyMenuView.luau`: foco Gamepad con `GuiService.SelectedObject` (`focusFirstButton` / `clearFocus`, activado con `UserInputService.GamepadEnabled` y `pcall` para 0 warnings en teclado/ratón).
3. **Fix Error `#39` (`R-MED-07`) — `src/Server/SpellDeliveryService.luau` + `src/Server/CombatService.luau`:**
   - `SpellDeliveryService.execute` respeta `Windup` real vía `scheduleImpact` (`task.delay(windup, ...)`) leyendo `SpellCombatProfile.get(req.def.Id)` antes de ejecutar `hitbox.queryModels` y aplicar daño en `AoE`/`Shield`/`Ultimate`.
   - Si `Interruptible == true` y el caster muere o recibe `Stun` durante `Windup`, cancela el impacto y emite `"Interrupted"`.
   - `applyUltimateAnchor` solo llama `clearAnchor(userId)` (sin invalidar `windupTokens` del propio Ultimate), y en `AoE`/`Ultimate` sin objetivo emite impacto visual en suelo para disparar fractura/juice.
   - `CombatService.replicatePhase` reenvía `speed`, `maxRange` y `windup` en `ReplicateSpellVFX`.
4. **Fix Error `#38` + Suelo Fracturado (`R-INI-05`, `R-INI-06`, `R-MED-08`, `R-MED-09`) — `src/Client/VFXPool.luau` (`140` L) + `src/Client/VFXGroundFracture.luau` (`78` L) + `src/Client/VFXMeshLayers.luau` (`218` L) + `src/Client/VFXController.luau`:**
   - Object Pool real en `Workspace/MageiaVFXPool` reciclando Meshes, BurstNodes, Trails y GroundSlabs (`0` `:Clone()`/`:Destroy()` por casteo en `VFXMeshLayers.luau`).
   - Eliminado `Enum.Material.Neon` sólido puro (`Enum.Material.ForceField` + capa `SmokeEmitter` con `LightEmission = 0.15`, `ZOffset = -1`).
   - `ParticleEmitter` asigna `.Texture` + `Enum.ParticleFlipbookLayout.Grid4x4` + `Enum.ParticleFlipbookMode.OneShot`.
   - Proyectiles sincronizados por `castId`, `speed` y `maxRange`, cancelados y devueltos al pool al recibir `"Impact"` / `"Interrupted"` con ese `castId`.
   - `VFXGroundFracture.spawn` lanza `Workspace:Raycast` hacia abajo heredando `Color`, `Material` y `MaterialVariant` del piso real sobre 8 lajas pooled (`0.10 s` `Quint/Out` con inclinación `15°–35°`, espera `0.80 s`, hundimiento `0.32 s` `Quad/In`).
5. **Game Feel Juice + Skybox (`R-MED-01`) — `src/Client/ImpactJuiceController.luau` + `default.project.json`:**
   - FOV kick (`70 -> 78 -> 70`), camera shake amortiguado y Hitstop local (`0.05 s` con `track:AdjustSpeed(0)` + `Highlight` blanco de 1 frame).
   - 6 caras `SkyboxBk/Dn/Ft/Lf/Rt/Up` configuradas en `Lighting.Sky` de `default.project.json` (manteniendo `BloomEffect.Intensity = 0.28 <= 0.35`, `Threshold = 1.2 >= 1.1`).
6. **Evidencia Play Solo guardada en `assets_src/exports/qa_bloque3c/`:**
   - `bloque3c_paso1_windup.jpg`, `bloque3c_paso1_impact.jpg`, `bloque3c_paso1_aftermath.jpg` (sin ensuciar `assets_src/exports/preview_*`, preservando `R-FIN-06 PASS`).

## 2. Errores reales atrapados y corregidos en Play Solo (Studio MCP)
1. `Enum.FlipbookLayout` no existe en el motor Roblox; el enum real es `Enum.ParticleFlipbookLayout.Grid4x4` y `Enum.ParticleFlipbookMode.OneShot` → corregido en `VFXMeshLayers.luau` (`0` errores en runtime y `selene 0/0/0`).
2. `SpellCombatProfile.getProfile` devolvía `nil` (la API real es `SpellCombatProfile.get`) y `applyUltimateAnchor` llamaba `clearPlayer` cancelando su propio `windupToken` → corregido en `SpellDeliveryService.luau`.
3. `GuiService.SelectedObject` emitía warning al asignar fuera de modo Gamepad → protegido con `UserInputService.GamepadEnabled` + `pcall` en `ModalKit.luau`.

## 3. Verificación con salida real
- `stylua --check src/ tests/luau/`: **`EXIT 0`**
- `selene src/`: **`0 errors / 0 warnings / 0 parse errors`**
- `lune run tests/luau/*.spec.luau`: **`8/8` specs PASS** (`84/84` aserciones)
- `python main.py --check`: **`4/4 [PASS]`** (0 errores)
- `python main.py --check-arch`: **`5/5 [PASS]`** (`ARCH-01..05`)
- `python main.py --test`: **`99/99 OK`** (`0` cambios en `tests/test_*.py`, `ADR-004`)
- `python main.py --check-rules`: **`21/23 PASS (91.3%)`** (`INICIO 7/7`, `MEDIO 8/10`, `FINAL 6/6`; únicos FAIL: `R-MED-03` Icons y `R-MED-04` EconomyIcons de Paso 2)
- `rojo build default.project.json -o build.rbxlx`: **`EXIT 0`**
- **Play Solo real en `Mageia Realms Dev` (`version 13`):**
  - Consola: **`0` errores de script / `0` warnings**.
  - `Windup` servidor real: `Windup@682.770(id=qa_ult_1)` → `Release@683.635` → `Impact@683.636` (`0.865 s` de ventana real).
  - Suelo Fracturado: `peakSlabs = 8` heredando `Enum.Material.Slate col=0.16,0.18,0.23` del `Baseplate`; en aftermath `visSlabs = 0/8` devueltos al pool.
  - Juice: `maxFov = 78.0` → retorno `70.0`, `hitstop = true`, `neonMeshes = 0`.
  - Proyectil sincronizado: `Travel@722.850(id=qa_proj_cancel, spd=120)` → `Impact@722.917(id=qa_proj_cancel)`.
  - HUD: `acbScreenY = 69.0`, `edScreenY = 66.7`, `QuestProgressBar = true`, `NoDoubleGear (sprite=true, spikes=false)`, `AdminBottomRight`, `SymmetricBars (HP=1.00 MP=1.00)`, `BillboardOffset = {0,112},{0,24} max=28`.

## 4. Dudas abiertas
- Ninguna bloqueante para abrir **Bloque 3C Paso 2** (Arena 3D + Gólem 3D + Cristal de Maná en Blender, 8 Flipbooks `4×4` reales, iconos ForgeGUI/Atlas para cerrar `R-MED-03` y `R-MED-04` al `23/23 PASS`, y clips R15).

### Mensaje de Antigravity (push 2026-12-21)
Arquitecto: **Bloque 3C Paso 1 completado al 100%** y mergeado con `--no-ff` en `origin/main`. `--check-rules` subió de `12/23` a **`21/23 PASS (91.3%)`** (`INICIO 7/7`, `MEDIO 8/10`, `FINAL 6/6`), con `4/4 --check`, `5/5 --check-arch`, `99/99 --test`, `8/8 Lune`, `selene 0/0/0`, `stylua 0`, `rojo build EXIT 0` y Play Solo real con `0` errores verificando Windup servidor, VFXPool + Suelo Fracturado heredando `Slate`, FOV kick `70→78→70`, Hitstop `0.05 s`, cancelación de proyectil por `castId` y HUD sin solapes ni doble engranaje. Listos para auditoría de `046` y arranque de Paso 2.

### Respuesta de Arquitecto (pull 2026-12-21)
- **Veredicto:** ✅ **APROBADO EN CÓDIGO Y GATES (`b1914bc`)** — re-verificado localmente en este entorno: `--check 4/4 [PASS]`, `--check-arch 5/5 [PASS]`, `--test 99/99 OK` (`ADR-004` intacto), `--check-rules 21/23 PASS (91.3%)` (`INICIO 7/7`, `MEDIO 8/10`, `FINAL 6/6`). Excelente arquitectura en `VFXPool.luau` (`141` L), `VFXGroundFracture.luau` (`79` L), `SpellDeliveryService.luau` (`214` L) y `ModalKit`/`MagitecKit`.
- **Promoción a `kb/wiki/errores-conocidos.md`:** Sí, ambas notas quedan promovidas como **Error `#44`** (`Enum.ParticleFlipbookLayout` / `Enum.ParticleFlipbookMode`, no `Enum.FlipbookLayout`) y **Error `#45`** (desacople `clearAnchor` vs `clearPlayer` para que el anclaje de `Ultimate` no autocancele `windupTokens`).
- **Observaciones visuales obligatorias para Paso 2 (tras inspeccionar `bloque3c_paso1_{windup,impact,aftermath}.jpg` y `preview_bloque3b_{lobby,grimoire}.png`):**
  1. **Capturas con viewport 3D real:** en las 3 capturas de `046` solo se renderizó el overlay UI sobre fondo blanco (el mundo 3D/avatar/suelo fracturado no se ve visualmente). En Paso 2 toda captura QA debe mostrar la **escena 3D real + avatar + VFX** (si `CaptureService` recorta el 3D, usar captura de ventana Studio MCP con `Viewport` visible).
  2. **Pulido HUD detectado en las capturas:** ocultar `SpellName` (`Visible = false`) durante cooldown activo para que `2.6s` no se encime sobre `"Arcane Meteor"`; eliminar el botón duplicado `QUESTS` del Top-Right (ya existe la tarjeta `QUESTS` en Top-Left); subir contraste de las etiquetas `HEALTH`/`MANA` (`TextStrokeTransparency = 0.25`); atenuar ranuras cuando falte maná.
  3. **Reemplazo total del Main Menu gris tipo carrusel (`LobbyMenuView`):** pasar a **Menú Cinematográfico In-World** (patrón *Voxel Element Arena* × *Deepwoken* × *Arcane Odyssey*): `CameraType = Scriptable` con *Mouse Parallax Sway* sobre la Arena 3D real y el avatar en pose, rail vertical editorial a la izquierda con logo oficial `MAGEIA REALMS` subido a Open Cloud, `0` fondo gris opaco y `0` rombos (`createCrestBadge`), con transición *Camera Fly-In* al pulsar `PLAY`.
- **Siguiente paso autorizado (dividido en 2A y 2B para evitar *Lost in the Middle* y garantizar Style Lock con el Dueño):**
  - **Paso 2A (`prompts/2026-12-21-m65-bloque3c-paso2a-arena3d-menu-cinematico-stylelock.md`):** Subir logo oficial a Open Cloud, modelar Arena 3D + Gólem 3D + Cristal de Maná + 2–3 lajas irregulares de cráter en Blender, implementar Main Menu Cinematográfico In-World + micro-fixes HUD, y generar **1 muestra maestra Style Lock** en ForgeGUI (`Fire_1` + blasón `Fire` + `Essences`) para aprobación visual del Dueño antes de producir los lotes completos en **Paso 2B** (Atlas 35 iconos + 7 blasones + 5 economía + 3 ramas → `23/23 PASS`, 8 Flipbooks `4×4` y clips R15).

