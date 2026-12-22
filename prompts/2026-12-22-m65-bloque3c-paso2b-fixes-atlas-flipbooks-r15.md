# Autobrief ODD/TDD — M6.5 Bloque 3C · Paso 2B (Fixes Visuales `#48` + UI Sprite Atlas 50 Iconos → `23/23 PASS` + 8 Flipbooks `4×4` + Clips R15 Mixamo)

```xml
<rol>
Technical Artist Roblox (Blender 3.6 LTS + Open Cloud + Studio MCP + Image Pipeline) & Implementador Luau (--!strict).
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama obligatoria: git checkout -b feat/m65-bloque3c-paso2b-fixes-atlas-flipbooks-r15
- Paso 2A (`047`, `525f674`) APROBADO + Style Lock (`assets_src/exports/style_lock_v3/{Fire_1,Element_Fire,Currency_Essences}.png`) APROBADO (`10/10`, *Hades* × *Genshin*).
- Bugs visuales detectados por el Dueño y el Arquitecto en `047` (ver `kb/wiki/errores-conocidos.md` Error `#48`) que se corrigen PRIMERO en este paso:
  1. **Z-Fighting crítico en el círculo de la Arena (`generate_paso2a_arena_pack.py:355-364` + `Baseplate`):** al mover la cámara se superponen/parpadean el `Baseplate` original con la plataforma circular y los anillos coplanares de `arena_central_altar` (`top = 0.75` en dos anillos sobre el disco `0.67`).
  2. **Solape `ZIndex` Lobby vs Modales + `ADMIN [F8]` en Lobby:** `LobbyMenuView` (`ZIndex 8–10`) queda encima del backdrop de `ModalKit` (`ZIndex 9`) y tapa parcialmente modales abiertos desde el Lobby; `OwnerAdminToggle` (`ADMIN [F8]`) flota sobre el Main Menu.
  3. **Arcos periféricos (`arena_arch_gateway.fbx`) con piedras flotando separadas:** los 7 *voussoirs* dejan huecos vacíos entre sí.
  4. **Barras rojas y texto amontonado de los Gólems ensuciando el Main Menu (`p2a_main_menu_inworld.jpg`).**
  5. **Lajas de `VFXGroundFracture` quemadas a blanco-amarillo** (`FlashLight.Brightness = 6.0` + falta de Flipbooks `4×4` en `AssetManifest.VFX`).
  6. **Logo `MAGEIA REALMS` algo oscuro sobre el scrim del Lobby.**
- Clips Mixamo reales ya colocados por el Dueño en `assets_src/mixamo/`:
  * `Fighting Idle.fbx`, `Bouncing Fight Idle.fbx`, `Standing Idle.fbx`, `Standing Idle To Fight Idle.fbx`, `Fight Idle To Standing Idle.fbx`
  * `Sprint.fbx`, `Standing Dodge Forward.fbx`
  * `Punching.fbx`, `Hook Punch.fbx`, `Uppercut.fbx`
  * `Standing 1H Magic Attack 01.fbx`, `Standing 2H Magic Area Attack 01.fbx`, `Standing 2H Magic Attack 04.fbx`
  * **`Magic Spell Pack.zip` (3.2 MB)** — **DESCOMPRIMIR en `assets_src/mixamo/magic_spell_pack/`** e inspeccionar todos los `.fbx` internos para rescatar `Guard` (ej. *Block / Shield / Defensive*), `AirStep` (salto mágico), `Evasive` (esquive atrás/lateral) y `Slide`/variantes de casteo.
</contexto>

<objetivo>
(1) Erradicar los 6 bugs visuales de Paso 2A (`0` Z-fighting, `0` solapes de UI, arcos sólidos, lajas con tono piedra real), (2) producir y empaquetar los 50 iconos reales bajo el Style Lock aprobado en UI Sprite Atlases `1024×1024` (eliminando el 100% de rombos y llevando `python main.py --check-rules` a **`23/23 PASS (100%)`**), (3) generar y subir **8 Flipbooks `4×4` reales (`1024×1024`)** para `AssetManifest.VFX` y (4) auditar, descomprimir, retargetear y publicar los **clips R15 reales de Mixamo** (`AssetManifest.Animations` completo 11/11 + poses de Lobby/transición, cerrando Error `#43`).
</objetivo>

<entregables>
1. Fixes Visuales Obligatorios de Paso 2A (`Error #48`):
   - **Cero Z-Fighting en la Arena (`generate_paso2a_arena_pack.py` + `Mageia Realms Dev`):**
     * Bajar/ocultar el `Baseplate` original de Roblox (`Position.Y = -12`, `Transparency = 1`, `CanCollide = false`, `CanQuery = false`) para que solo exista la plataforma circular `ArenaFloor` como suelo único caminable.
     * En `build_central_altar`: garantizar separación vertical `>= 0.14 studs` entre toda cara horizontal (ej. plato base `top=0.45`, anillo oro `top=0.60`, disco interno `top=0.76`, anillo cian `top=0.92`, anillo interior oro `top=1.08`) sin caras coplanares.
     * En `LobbyCameraController.luau`: posicionar `LobbyAvatarCircle` mediante `Workspace:Raycast(Vector3.new(0, 8, 0), Vector3.new(0, -16, 0))` a `+0.16 studs` sobre la superficie real del altar (cero Z-fighting).
   - **Arcos sólidos (`build_arena_arch` en Blender):** reemplazar los 7 rectángulos separados por una bóveda curva continua (o dovelas con solape geométrico real), re-exportar `arena_arch_gateway.fbx`, subir a Open Cloud y actualizar los 4 arcos en `Workspace/ArenaGeometry`.
   - **Jerarquía `ZIndex` UI y limpieza del Main Menu (`LobbyMenuView.luau`, `ModalKit.luau`, `OwnerAdminModal.luau`, `DummyRigBuilder.luau`):**
     * Escalonamiento estricto: `LobbyMenuView` raíz en `ZIndex = 4` (hijos `<= 5`), `ModalKit` backdrop en `ZIndex = 15`, modales en `ZIndex = 20`. Cuando se abra cualquier modal (`GRIMOIRE`/`ALTAR`/`SHOP`/`KEYS`) desde el Lobby, ocultar `LeftRail` (`Visible = false`) y volver a mostrarlo al cerrarse el modal.
     * Ocultar `OwnerAdminToggle` (`ADMIN [F8]`) mientras `LobbyMenuView.isOpen()` sea `true`.
     * En `LobbyCameraController`: ocultar los `BillboardGui` de `Workspace/DojoDummies` mientras el Lobby esté abierto y reactivarlos al entrar a la Arena; en `DummyRigBuilder.luau` dar tamaño limpio al `BillboardGui` (`UDim2.fromOffset(180, 42)`, `MaxDistance = 42`, `MaxTextSize = 13`) para que el texto jamás se apelmace.
     * Añadir un halo radial dorado muy sutil (`ImageTransparency = 0.72`, detrás del `TitleWordmark`) en `LobbyMenuView` para dar protagonismo al logo `MAGEIA REALMS`.
   - **Lajas de `VFXGroundFracture` realistas (no quemadas):** reducir `FlashLight.Brightness` de impacto a `<= 2.2`, asignar `Reflectance = 0` y tintar `slab.Color = floorPart.Color:Lerp(Color3.new(0, 0, 0), 0.18)` para que las lajas se lean como piedra oscura con relieve.

2. Lote Completo de Iconos Style Lock en **UI Sprite Atlases `1024×1024`** (`--check-rules 23/23 PASS` + Cero Rombos):
   - Usando exactamente el mismo estilo visual aprobado de `assets_src/exports/style_lock_v3/{Fire_1,Element_Fire,Currency_Essences}.png` (subagente `image-generator` + chroma-key despill Pillow) generar y empaquetar con **`8 px` de padding transparente por celda (`128×128` celdas en atlas `1024×1024`)**:
     a) **Atlas 1 — `ui_atlas_spells_1024.png`** (`35` iconos únicos de los 35 hechizos: `5 × 7` elementos: `Fire`, `Water`, `Wind`, `Lightning`, `Ice`, `Mist`, `Storm`).
     b) **Atlas 2 — `ui_atlas_emblems_economy_1024.png`**: **7 blasones elementales** (estilo `Element_Fire.png`), **5 iconos de economía** (`Essences` + `Basic/Intermediate/Master/Arcane Runes` con progresión visual de `docs/ART_DIRECTION.md §7.2`), **3 emblemas de rama** (`Offensive`, `Tactical`, `Kinetic`) y **4 sellos de rareza** (`Common/Rare/Epic/Mythic`).
   - Subir ambos atlas vía Open Cloud y registrar sus `{ uri, rectOffset, rectSize }` reales en `AssetManifest.Icons` (`35/35`), `AssetManifest.EconomyIcons` (`5/5`), blasones elementales y ramas.
   - **Fin absoluto a los rombos:** actualizar `MagitecKit.createCrestBadge`, `HotbarSlot`, `EconomyDockView`, `GrimoireModal`, `GrimoireBodyView`, `FusionAltarModal` y `RuneForgeModal` para consumir el atlas real vía `MagitecKit.applySpriteAtlas` (`0` cuadrados vacíos y `0` rombos en toda la UI).
   - **Personalización elemental del Hotbar (`1..5`):** al equipar cada elemento (`Fire/Water/Wind/Lightning/Ice/Mist/Storm`), `HotbarSlot` muestra su icono único del atlas + borde/resplandor + badge `[1..5]` teñido con la paleta elemental + blasón elemental real en el Medallón izquierdo.

3. **8 Flipbooks `4×4` Reales (`1024×1024` RGBA) para VFX (`AssetManifest.VFX`):**
   - Generar/renderizar 8 sprite sheets `Grid4x4` limpios (`FlameBurst_4x4`, `SmokePuff_4x4`, `LightningArc_4x4`, `WaterSplash_4x4`, `WindSlash_4x4`, `IceShatter_4x4`, `MistCloud_4x4`, `ArcaneImpact_4x4`), subirlos a Open Cloud y enlazarlos en `AssetManifest.VFX` y `VFXMeshLayers.luau` (eliminando el disco plano amarillo de impacto).

4. **Clips R15 Reales (Mixamo → Blender 3.6 LTS → Roblox Animation, cerrando Error `#43`):**
   - **Paso 4.1 (Descomprimir e inventariar `Magic Spell Pack.zip`):** extraer `assets_src/mixamo/Magic Spell Pack.zip` a `assets_src/mixamo/magic_spell_pack/`, listar todos los `.fbx` en la bitácora indicando cuáles se usan y cuáles se archivan en `assets_src/mixamo/unused/` (sin borrar nada).
   - **Paso 4.2 (Mapeo creativo obligatorio a `AssetManifest.Animations` + transiciones Lobby/Combate):**
     * `M1_1` ← `Punching.fbx`
     * `M1_2` ← `Hook Punch.fbx`
     * `M1_3` ← `Uppercut.fbx`
     * `Cast_Light` ← `Standing 1H Magic Attack 01.fbx` (o mejor 1H del pack)
     * `Cast_Heavy` ← `Standing 2H Magic Area Attack 01.fbx`
     * `Ultimate` ← `Standing 2H Magic Attack 04.fbx` (o el hechizo más dramático del `Magic Spell Pack`)
     * `Dash` ← `Standing Dodge Forward.fbx` (limpiar desplazamiento en root Z para que Roblox controle la velocidad)
     * `Guard` ← buscar primero `Block / Shield / Defensive` dentro de `Magic Spell Pack.zip`; si no trae ninguno, **adaptación creativa**: congelar/loopea la fase defensiva de brazos cruzados/elevados en guardia de `Fighting Idle.fbx` (elevando ambos antebrazos al pecho/rostro + ligera inclinación de torso en Blender) para un escudo mágico arcano limpio.
     * `AirStep`, `Evasive`, `Slide` ← buscar equivalentes dentro de `Magic Spell Pack.zip` (salto, esquive atrás/lateral, deslizamiento/agachado); si falta alguno, adaptar el frame más limpio del pack o keyframear R15 en Blender.
     * **Bonus de Inmersión AAA (aprovechando los clips extra del Dueño):**
       - `LobbyIdle` ← `Standing Idle.fbx` (pose serena del mago en el Main Menu).
       - `EnterCombat` ← `Standing Idle To Fight Idle.fbx` (reproducir justo al pulsar `PLAY` durante el *Camera Fly-In* de `0.60 s` — transición de consola AAA).
       - `ExitCombat` ← `Fight Idle To Standing Idle.fbx` (al volver al Lobby o salir de combate tras 6 s sin atacar).
       - `CombatIdle` ← `Fighting Idle.fbx` (descartar `Bouncing Fight Idle.fbx` si resulta demasiado "boxeador", o reservarlo para combo melee; documentar decisión en bitácora).
       - `CombatRun` ← `Sprint.fbx` (verificar `In Place` / quitar root Z).
   - **Paso 4.3 (Retarget R15 + Seguridad de `CastPoint`):** retargetear al rig R15 (1 acción por `.fbx`, root motion limpiado, curvas con peso real), exportar a `assets_src/exports/animations/`, publicar en Roblox, registrar en `AssetManifest.Animations` y asegurar en `CharacterAnimationController.luau` que si un clip real no tiene evento `KeyframeMarker "CastPoint"`, dispare un fallback temporizado `task.delay(windows[1], onCastPoint)` (guardado con bandera `fired` para disparar una sola vez) para que ningún hechizo quede sin lanzarse.
</entregables>

<restricciones>
- MUST: 0 cambios en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza en `.Destroying`.
- MUST: Respetar `ADR-001` y Errores `#44` (`Enum.ParticleFlipbookLayout/Mode`), `#45` (`clearAnchor`), `#46` (Studio no minimizado en capturas), `#47` (escala FBX `1/0.28`), `#48` (0 Z-fighting + capas `ZIndex`).
- MUST NOT: Dejar ningún rombo placeholder (`createCrestBadge` sin sprite) ni cajita vacía en EconomyDock, Hotbar o Grimorio.
</restricciones>

<criterios_aceptacion>
1. `python main.py --check` -> `4/4 [PASS]`
2. `python main.py --check-arch` -> `5/5 [PASS]`
3. `python main.py --test` -> `99/99 OK`
4. `python main.py --check-rules` -> **`23/23 PASS (100.0%)`** (`INICIO 7/7`, `MEDIO 10/10`, `FINAL 6/6`).
5. `python main.py --check-assets` -> subida masiva verificada (`Icons 35/35`, `EconomyIcons 5/5`, `VFX >= 8`, `Animations >= 8/11`).
6. `stylua --check`, `selene src/`, `lune run tests/luau/*.spec.luau`, `rojo build` -> EXIT 0.
7. En `assets_src/exports/qa_bloque3c_p2b/`, **4 capturas reales con escena 3D (`1280x720`)**:
   - `p2b_main_menu_clean.jpg` (Main Menu sin `ADMIN [F8]`, sin barras de Gólems atrás, logo brillante, arcos sólidos, 0 Z-fighting).
   - `p2b_grimoire_no_diamonds.jpg` (Grimorio abierto con `LeftRail` oculto, 7 blasones reales + 3 emblemas de rama + 0 rombos).
   - `p2b_hud_hotbar_icons.jpg` (HUD con los 5 iconos de hechizos reales + blasón en Medallón + 5 iconos de monedas en Top-Right).
   - `p2b_combat_flipbook_r15.jpg` (Combate con Flipbook `4×4` real, lajas piedra oscura sin quemar, pose R15 real y 0 Z-fighting en el altar).
</criterios_aceptacion>
```
