# Autobrief ODD/TDD — M6.5 Bloque 3C (Pivot de Calidad Real: Separación Código vs. Arte, Fixes `#38/#39/#41/#42/#43`)

```xml
<rol>
Arquitecto de Sistemas Roblox / Implementador Luau (--!strict) + Technical Artist Pipeline (Blender 3.6 LTS + Open Cloud + Studio MCP).
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama obligatoria: git checkout -b feat/m65-bloque3c-pivot-arte-real-vfx-cohesion
- Auditoría previa (2026-12-21): 044 y 045 pasaron 100% de gates técnicos (4/4 --check, 5/5 --check-arch, 93/93 --test, 8/8 Lune), pero la auditoría del video real del Dueño y las capturas preview_bloque3b_*.png expusieron el antipatrón raíz:
  1. AssetManifest.luau sigue en 29/124 assets reales (23.4%: solo 11/11 UI + 18/18 VFXMeshes; 0/35 iconos, 0/11 animaciones R15, 0/2 flipbooks VFX, 0/38 sonidos).
  2. Error #41: ArenaDropSpawner.luau:29 pinta el MANA ORB de ROJO (UITheme.HealthFill) y su BillboardGui usa Scale (4.6, 1.0) tapando media pantalla.
  3. Error #42: Top-Left (SAFEZONE/IN COMBAT) pisado por el menú nativo de Roblox en 1280x720, clipping en Top-Right (ESS/BAS/INT/MST/ARC), doble apilado procedural debajo de OctagonMedallion (aspecto de engranaje), stroke borroso en etiquetas pequeñas HEALTH/MANA, y 16 copias del mismo rombo recoloreado en Grimorio/Lobby.
  4. Error #43: Curvas procedurales de 3 juntas en Luau no reemplazan clips R15 reales ni la locomoción CombatIdle/CombatRun.
  5. Errores #38 y #39 abiertos: proyectil visual desincronizado (36 studs fijos sin castId ni pool) + partículas default sin Flipbook 4x4 + SpellDeliveryService aplicando daño en frame 0 ignorando Windup/Interruptible.
  6. Arena vacía (Baseplate plano gris-azul + Sky default sin texturas + Dummies de cubos).
- Regla de oro nueva: NUNCA pedirle a Luau/PIL que dibuje arte 3D/2D/animación complejo. Luau solo hace lógica, sincronización y Game Feel; Blender 3.6 LTS, hojas Flipbook 4x4, iconos vectoriales/silueta limpios y clips R15 keyframeados hacen el arte.
</contexto>

<objetivo>
Ejecutar Bloque 3C en 2 pistas ordenadas (primero Pista 1 de Código/Fixes/Game Feel en rama y gate 100% verde; luego Pista 2 de Assets Reales en Blender/Open Cloud/R15) para eliminar todos los defectos visibles del video del Dueño antes de cerrar M6.5.
</objetivo>

<entregables>
## PISTA 1 — Código, Fixes Críticos y Game Feel (Luau --!strict)
1. Fix Error #41 (`src/Server/ArenaDropSpawner.luau`):
   - Mapear `"ManaCrystal"` a `UITheme.ManaGlow` (azul cristalino) — NUNCA `UITheme.HealthFill`.
   - Cambiar `BillboardGui.Size` a `UDim2.fromOffset(112, 24)` con `MaxDistance = 28`, `StudsOffset = Vector3.new(0, 2.2, 0)` y `AlwaysOnTop = false` para que jamás tape la pantalla.
2. Fix Error #42 en HUD (`MagitecKit.luau`, `ResourceBar.luau`, `ArenaContextBar.luau`, `EconomyDockView.luau`, `OwnerAdminModal.luau`):
   - En `MagitecKit.createMedallionFrame`: si `hasAsset(AssetManifest.UI.OctagonMedallion)` es verdadero, NO dibujar las puntas procedurales (`buildMedallionCore`) detrás del sprite (elimina el doble engranaje).
   - En `ResourceBar.luau`: quitar `UIStroke` grueso de las etiquetas pequeñas `HEALTH`/`MANA` (usar texto nítido con sombra suave o `Thickness = 0.8` y `TextStrokeTransparency = 0.7`).
   - En `ArenaContextBar.luau`: bajar el bloque Top-Left por debajo del TopBar real de Roblox (`Y = 0.11` con `ScreenGui.IgnoreGuiInset = false`, o verificar `AbsolutePosition.Y >= 64` sobre viewport `1280x720`) para que el menú nativo NUNCA pise `SAFEZONE`/`IN COMBAT`. Envolver `QUESTS` en tarjeta compacta con barra de progreso y jerarquía clara.
   - En `EconomyDockView.luau`: ampliar ancho mínimo o reducir padding/fuente máxima (`UITextSizeConstraint`) para `0` clipping en `ESS / BAS / INT / MST / ARC` a `1280x720`.
   - En `OwnerAdminModal.luau`: mover el launcher `ADMIN [F8]` a una esquina discreta (p. ej. Bottom-Right `0.985, 0.96` compacto) para limpiar el Top-Left.
3. Fix Error #39 (`src/Server/SpellDeliveryService.luau` + `src/Shared/SpellCombatProfile.luau`):
   - Respetar `Windup` en servidor (`task.delay(windup, ...)`) antes de consultar `hitbox.queryModels` y aplicar daño en hechizos `AoE`/`Shield`/`Ultimate`.
   - Si `Interruptible == true` y el caster muere o recibe `Stun` durante `Windup`, cancelar el impacto y emitir evento de interrupción. Emitir fase `"Release"` en el instante exacto del impacto para sincronizar VFX/Audio/Animación.
4. Fix Error #38 (`src/Client/VFXController.luau`, `src/Client/VFXMeshLayers.luau`, nuevo `src/Client/VFXPool.luau` <= 140 líneas):
   - Replicar `castId`, `speed`, `maxRange` en `"Travel"`. Cancelar y reciclar el proyectil visual exactamente al recibir `"Impact"` con ese `castId`.
   - Implementar `MageiaVFXPool` reutilizando partes/emisores sin `:Clone()`/`:Destroy()` por casteo.
   - Soporte nativo de `ParticleEmitter.FlipbookLayout = Enum.FlipbookLayout.Grid4x4`, `FlipbookMode = Enum.FlipbookMode.OneShot` y capa de contraste oscuro (`SmokePuff` con `LightEmission = 0.15`, `ZOffset = -1`) junto al núcleo brillante.
5. Game Feel Juice (`src/Client/ImpactJuiceController.luau`):
   - FOV kick dinámico (`70 -> 78 -> 70`) en casteos pesados (`Slot 2/5`) y Dash.
   - Camera shake amortiguado (spring/decay exponencial) en impacto real.
   - Hitstop local (`0.05 s` congelando velocidad de `AnimationTrack` con `Track:AdjustSpeed(0)` + `Highlight` blanco de 1 frame sobre el objetivo impactado).

## PISTA 2 — Assets Reales (Blender 3.6 LTS + Open Cloud + R15)
6. Escenario + Props 3D en Blender (`assets_src/blender/` -> `.fbx` -> `Mageia Realms Dev`):
   - Arena circular low-poly estilizada (suelo de losas de piedra radiales + anillo exterior + 8 pilares rúnicos + altar central) reemplazando el Baseplate vacío en `Workspace/ArenaGeometry`.
   - Gólem Arcano low-poly estilizado (torso tallado, hombreras flotantes, núcleo cristalino) reemplazando los cubos de `DummyRigBuilder`.
   - Cristal de Maná facetado con aros flotantes para `ArenaDropSpawner`.
7. Flipbooks `4x4` reales (`1024x1024` alpha) + Logo Wordmark oficial + Iconografía con **ForgeGUI (Style Lock)**:
   - **Logo Oficial retocado por Arquitecto:** subir `assets_src/exports/branding/wordmark_mageia_realms_transparent.png` vía Open Cloud y registrar su `rbxassetid://` en `AssetManifest.Wordmarks.Title` (ya conectado en `LobbyMenuView.luau` y `LoadingScreen.luau`). El icono cuadrado de la experiencia Roblox queda listo en `assets_src/exports/branding/game_icon_mageia_realms_512.png`.
   - **Protocolo obligatorio de prompts visuales:** leer y cumplir `docs/AI_CONCEPT_PROMPT_PROTOCOL.md` y `assets_src/VERSION_INDEX.md` (PROHIBIDO generar plantillas/mockups con Python PIL, PROHIBIDO repetir rombos `◆` o usar logo de texto plano).
   - Flipbooks VFX (Blender/render limpio): `FlameBurst_4x4`, `SmokePuff_4x4`, `LightningArc_4x4`, `WaterSplash_4x4`, `WindSlash_4x4`, `IceShatter_4x4`, `MistCloud_4x4`, `ArcaneImpact_4x4` -> subir vía Open Cloud y enlazar en `AssetManifest.VFX`.
   - **ForgeGUI (solo iconos `512x512` PNG transparentes, CERO pantallas completas ni barras):**
     1. Ejecutar primero `library_search` en ForgeGUI.
     2. Generar **1 icono maestro** (`Fire_1` / `Fireball`, estilo *Hades*, silueta arcana limpia, fondo transparente, 0 texto, 0 marco cuadrado quemado) y esperar aprobación visual del Dueño (*Style Lock*).
     3. Con el *Style Lock* aprobado, generar: **7 blasones elementales** (Medallón + Grimorio, fin al rombo recoloreado), **primer lote de iconos de hechizos** (`Fire_1..5` + base `Water/Wind/Lightning`), **5 iconos de economía** (`Essences` + `4 Tiered Runes`) y **3 emblemas de rama** (`Offensive/Tactical/Kinetic`) -> subir a Roblox y enlazar en `AssetManifest.Icons` / `AssetManifest.EconomyIcons`.
8. Clips R15 Reales en Blender (`AssetManifest.Animations` — Error #43):
   - Sobre un rig estándar **Roblox R15 (15 huesos: `HumanoidRootPart`, `LowerTorso`, `UpperTorso`, `Head`, `Left/RightUpperArm`, `LowerArm`, `Hand`, `UpperLeg`, `LowerLeg`, `Foot`)** en Blender 3.6 LTS:
     - **Ruta A (Calidad AA recomendada):** retargetear/recortar clips de combate gratuitos de Mixamo (`.fbx`) al rig R15 en Blender (limpiando root motion y dejando 1 acción por `.fbx`).
     - **Ruta B (Fallback autónomo Blender MCP):** autoría por keyframes (`bpy`) con curvas Bézier en los 15 huesos (cadera + rodillas + torsión torso + brazos + cabeza) respetando los 4 principios: Anticipación (crouch/carga) → Overshoot (impacto rápido) → Hold (`0.10 s`) → Recuperación suave.
   - Exportar `.fbx` (1 clip por archivo: `CombatIdle`, `CombatRun`, `M1_1..3`, `Cast_Light`, `Cast_Heavy`, `Dash`, `Guard`, `Ultimate`), importar a Roblox Studio Animation Editor, publicar como `Animation` y registrar los `rbxassetid://` en `AssetManifest.Animations`.
</entregables>

<restricciones>
- MUST: 0 modificaciones a tests existentes en `tests/test_*.py` (`ADR-004`). Solo añadir nuevos specs Lune si aplica (`tests/luau/`).
- MUST: Todo módulo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza en `.Destroying`.
- MUST: Mantener `19/19` remotos en `ReplicatedStorage/Remotes` (`AdminRemotes` aislado).
- MUST: Respetar `ADR-001` (scripts en `src/*.luau`; Studio MCP solo para escena/prefabs/QA).
- MUST: Aplicar el estándar de Atlases (`docs/VFX_ANIMATION_GUIDE.md §6` y `docs/AI_CONCEPT_PROMPT_PROTOCOL.md §6`): Flipbooks `4x4` (`1024x1024`) para VFX, UI Sprite Atlas `1024x1024` con padding `6-8 px` (`ImageRectOffset`/`ImageRectSize`) para lotes de iconos pequeños/medianos, Trim Sheet compartido en Blender para la Arena, y PNG individual solo para 9-Slice o hero assets `>= 512 px`.
- MUST: Aplicar el ciclo cerrado de VFX (patrón Flare/MCP, `docs/VFX_ANIMATION_GUIDE.md §5`): dirigir cada hechizo como Escena/Timeline (`Anticipation -> Travel -> Peak+Hitstop -> Aftermath`) y auto-corregir capturando 3 frames reales (`Windup`, `Impact`, `Aftermath`) en Play Solo antes de entregar.
- MUST NOT: Volver a usar `ModalKit.addDiamond` ni un único rombo/engranaje genérico recoloreado para los 7 elementos.
- MUST NOT: Usar partículas stock default de Roblox, `Neon` sólido en todas las mallas VFX ni `BillboardGui` con `UDim2.fromScale` sin límite en drops.
</restricciones>

<criterios_aceptacion>
1. `python main.py --check` -> `4/4 [PASS]`
2. `python main.py --check-arch` -> `5/5 [PASS]`
3. `python main.py --test` -> `93/93 OK`
4. `python main.py --check-assets` -> subida real verificada (`VFX` Flipbooks >= 8/8, `Icons` >= 20/35 o Atlas empaquetado registrado, `Animations` >= 6/11)
5. `stylua --check`, `selene src/`, `lune run tests/luau/*.spec.luau`, `rojo build` -> EXIT 0.
6. Play Solo real (`tools/qa_play_solo_matrix.lua`) a `1280x720` con capturas multiframe (`Windup`, `Peak/Impact`, `Aftermath`) sobre la Arena 3D real mostrando: `0` solape Top-Left con menú Roblox, `0` clipping Top-Right, `MANA ORB` azul y compacto, proyectil cancelado al impactar + Flipbook 4x4, Hitstop + FOV kick, y Arena 3D + Gólem 3D visibles.
</criterios_aceptacion>
```
