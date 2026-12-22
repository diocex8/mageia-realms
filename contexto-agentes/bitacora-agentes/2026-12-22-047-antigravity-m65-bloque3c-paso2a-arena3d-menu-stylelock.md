# Bitácora 047 — Antigravity · M6.5 Bloque 3C Paso 2A (Logo Open Cloud, Arena 3D + Gólem + Cristal + Lajas Blender, Main Menu Cinematográfico In-World, Micro-Fixes HUD y Style Lock 3 Muestras) (`2026-12-22`)

## 1. Qué cambió
1. **Logo Oficial en Open Cloud (`src/Shared/AssetManifest.luau`):**
   - Subido `assets_src/exports/branding/wordmark_mageia_realms_transparent.png` vía Open Cloud (`assetId: 100214286295745`, estado `Approved`/`Active`) y registrado en `AssetManifest.Wordmarks.Title = "rbxassetid://100214286295745"`.
   - Registrada tabla congelada `AssetManifest.ArenaProps` con el Trim Sheet `1024×1024` y los 9 modelos 3D subidos en este paso.
2. **Paquete 3D Blender 3.6 LTS (`assets_src/blender/arena/paso2a_arena_pack.blend`, `0` `*.blend1`, `4,804` tris totales, `0` ngons) + Trim Sheet compartido (`1024×1024`):**
   - Scripts reproducibles: `assets_src/blender/scripts/generate_arena_trim_and_stylelock.py` y `assets_src/blender/scripts/generate_paso2a_arena_pack.py`.
   - Subidos a Open Cloud e integrados en **`Mageia Realms Dev` (`version 17`)**:
     - `arena_trim_sheet_1024.png` (`rbxassetid://81901513064728`)
     - `arena_pillar_runic.fbx` (`744` tris, `rbxassetid://92837758419368`) ×8 pilares rúnicos con `PointLight` alternando Oro Celestial / Cristal Rúnico
     - `arena_arch_gateway.fbx` (`776` tris, `rbxassetid://115364395899965`) ×4 arcos cardinales periféricos
     - `arena_central_altar.fbx` (`1,480` tris, `rbxassetid://75834131283022`) — altar central concéntrico
     - `arena_platform_rim.fbx` (`308` tris, `rbxassetid://91712102043264`) ×16 segmentos borde circular elevado (`radius = 67.5`)
     - `arcane_golem_body.fbx` (`1,036` tris, `rbxassetid://118033166406867`) — Gólem Arcano low-poly estilizado en `DummyRigBuilder.luau`
     - `mana_crystal_faceted.fbx` (`220` tris, `rbxassetid://124488959624571`) — Cristal de Maná facetado con aro dorado en `ArenaDropSpawner.luau`
     - `ground_slab_a/b/c.fbx` (`92/80/68` tris, `rbxassetid://123501591530826`, `120638688685339`, `100671916884987`) — 3 lajas orgánicas biseladas pre-insertadas en `ReplicatedStorage/Assets/VFX` y recicladas en `VFXPool.acquireGroundSlab(idx)` + `VFXGroundFracture.luau` (sin `TextureID` para heredar `Color`/`Material`/`MaterialVariant` del piso real).
   - `Workspace/ArenaGeometry` ensamblado (`36` instancias incluyendo `LobbyCameraAnchor`), `Lighting/Atmosphere` (`Density = 0.28`, `Haze = 1.4`) y `Lighting/LobbyDepthOfField` (`InFocusRadius = 26`, `FarIntensity = 0.28`) sincronizados también en `default.project.json` y `VFXPrefabLoader.luau`.
3. **Main Menu Cinematográfico In-World (`src/Client/LobbyCameraController.luau` + `src/Client/UI/LobbyMenuView.luau` + `src/Shared/UI/MagitecKit.luau`):**
   - Eliminado el fondo gris opaco, el carrusel `< >` y `createCrestBadge` (`0` rombos en Lobby).
   - `LobbyCameraController.luau` (`130` L): `CameraType = Scriptable` apuntando a `LobbyCameraAnchor` enmarcando al avatar en el tercio derecho (`66.1%`), círculo mágico astrolábico giratorio bajo los pies (`SurfaceGui`), Mouse Parallax Sway `±1.5°` en `BindToRenderStep`, `LobbyDepthOfField` activo solo en Lobby y transición **Camera Fly-In (`0.60 s` `Cubic/Out`)** al pulsar `PLAY`.
   - `LobbyMenuView.luau` (`211` L): gradiente lateral izquierdo (`MagitecKit.applyHorizontalScrim` `0.18 → 0.55 → 1.0`) dejando el 65% derecho abierto al mundo 3D, logo oficial `MAGEIA REALMS` arriba, rail vertical limpio de 4 filas (`PLAY`, `GRIMOIRE`, `FUSION ALTAR`, `RUNE FORGE`) con barra indicadora dorada animada + subtítulo de 1 línea + `KEYBINDS` abajo, slide-out `0.28 s` `Quint/In`.
4. **4 Micro-Fixes de Intuición HUD:**
   - `src/Client/UI/HotbarSlot.luau`: oculta `SpellName` (`Visible = false`) durante cooldown activo (`0` texto encimado sobre `4.7s`/`15.4s`); añade `ReadyFlash` + pop `1.0 → 1.07 → 1.0` al quedar listo; expone `HotbarSlot.setAffordable(group, affordable)` conectado vía `HUDView.updateManaAffordability` y `CombatHudSync.updateMana`.
   - `src/Client/UI/EconomyDockView.luau`: eliminado botón duplicado `QUESTS` del Top-Right (4 botones limpios: `GRIMOIRE`, `ALTAR`, `SHOP`, `KEYS`; `QuestProg` permanece en Top-Left `ArenaContextBar`). Actualizado `tools/qa_play_solo_matrix.lua`.
   - `src/Client/UI/ResourceBar.luau`: mayor contraste en etiquetas `HEALTH`/`MANA` (`TextStrokeColor3 = UITheme.BackgroundDeep`, `TextStrokeTransparency = 0.25`, `MaxTextSize = 12`) preservando simetría `1.0`.
5. **Parada Style Lock (SOLO 3 piezas maestras — sin lote masivo aún):**
   - Guardadas en `assets_src/exports/style_lock_v3/` (`512×512` PNG RGBA transparente, `0` texto, `0` marco cuadrado, `0` rombos): `Fire_1.png`, `Element_Fire.png`, `Currency_Essences.png`.
   - **Nota de herramienta:** en este entorno no existe un servidor MCP `ForgeGUI` registrado; se generaron las 3 muestras maestras con el subagente nativo `image-generator` (Nano Banana) siguiendo al pie de la letra `docs/AI_CONCEPT_PROMPT_PROTOCOL.md §1–§3` y recorte alfa chroma-key con despill en Pillow (`generate_arena_trim_and_stylelock.py`), logrando unidad estilística *Hades* × *Genshin*.
6. **3 Capturas QA Reales con Mundo 3D Visible (`1280×720`):**
   - `assets_src/exports/qa_bloque3c_p2a/p2a_main_menu_inworld.jpg`
   - `assets_src/exports/qa_bloque3c_p2a/p2a_arena_golem_crystal.jpg`
   - `assets_src/exports/qa_bloque3c_p2a/p2a_combat_fracture_slabs.jpg`

## 2. Errores reales atrapados y corregidos durante la verificación
1. **Causa raíz de capturas 3D blancas en `046`:** Roblox Studio estaba minimizado (`(-32000, -32000)`) en Windows, lo que pausaba el swapchain DXGI durante `screen_capture`. Al restaurar la ventana sin robar foco (`SW_SHOWNOACTIVATE`), `screen_capture` capturó el viewport 3D real al 100% (Arena, Skybox, pilares, Gólems, Cristal y lajas fracturadas).
2. **Escala FBX Open Cloud (`0.28 m/stud` → `1 m = 1 stud`):** el importador FBX de Open Cloud mapea 1 metro de Blender a 1 stud de Roblox; compensado multiplicando por `1 / 0.28` al insertar los prefabs en Studio y en `VFXPrefabLoader.luau` (`ArcaneGolemBody = 5.90×7.97×5.17`, `RunicPillar = 6.65×26.40×6.65`).
3. **Bordes negros en filas del Main Menu:** `UIAnimator.bindInteractiveButton` creaba un `UIStroke` negro por defecto; pre-aplicado `MagitecKit.applyBevelStroke(..., UITheme.DivineGoldDark, 1, nil)` con `Transparency = 0.78` para un acabado editorial limpio.

## 3. Verificación con salida real
- `stylua --check src/ tests/luau/`: **`EXIT 0`**
- `selene src/`: **`0 errors / 0 warnings / 0 parse errors`**
- `lune run tests/luau/*.spec.luau`: **`8/8` specs PASS (`84/84` aserciones)**
- `python main.py --check`: **`4/4 [PASS]`** (0 errores)
- `python main.py --check-arch`: **`5/5 [PASS]`** (`ARCH-01..05`)
- `python main.py --test`: **`99/99 OK`** (`0` cambios en `tests/test_*.py`, `ADR-004`)
- `python main.py --check-rules`: **`21/23 PASS (91.3%)`** (`INICIO 7/7`, `MEDIO 8/10`, `FINAL 6/6`; solo pendientes `R-MED-03` y `R-MED-04` para Paso 2B)
- `rojo build default.project.json -o build.rbxlx`: **`EXIT 0`** · `0` `*.blend1` en el repo.
- **Play Solo real (`Mageia Realms Dev` v17):**
  - Consola: **`0` errores de script / `0` warnings** (solo aviso offline `StudioAccessToApisNotAllowed`).
  - Lobby QA: `LOBBY_OPEN=true BG_TRANS=1.00 WORDMARK=rbxassetid://100214286295745 CAM_TYPE=Scriptable FOV=58.0 DOF=true CIRCLE=true AVATAR_X_PCT=66.1% GOLEM_3D=2`.
  - Click real en `PLAYButton` vía `user_mouse_input` → transición Fly-In → **`=== MAGEIA QA MATRIX: 11 PASS / 0 FAIL ===`** (`LobbyClosedOnPlay`, `RemotesCount=19`, `ZeroWidgetOverlaps`, `TopBarClearance` `69.0 px` / `66.7 px`, `Error37_AllDockButtonsVisible 4/4 Dock + TopLeft QuestProg`, `NoDuplicateQuestsInTopRight`, `5/5` slots).
  - Fractura orgánica + Cooldown: `OrganicSlabs=16 Mat=Enum.Material.Basalt S5_NameVis=false S5_CdText=27.9s` y verificado visualmente en `p2a_combat_fracture_slabs.jpg` (`4.7s` limpio + lajas orgánicas brotando del piso + Mana `83/100`).

## 4. Dudas abiertas (para Dueño y Arquitecto)
1. **Aprobación Style Lock (`assets_src/exports/style_lock_v3/`):** ¿Aprueba el Dueño las 3 piezas maestras (`Fire_1.png`, `Element_Fire.png`, `Currency_Essences.png`) para disparar el lote completo empaquetado en Atlas `1024×1024` en **Paso 2B** (`--check-rules 23/23`)?
2. **Clips R15 para Paso 2B:** confirmar si los clips R15 se retargetean desde **Mixamo en Blender** o se crean en **Roblox Animation Editor / Moon Animator 2**.
3. **Promoción a `kb/wiki/errores-conocidos.md`:** ¿Promovemos los 2 hallazgos técnicos de `047` (ventana Studio minimizada pausa el swapchain 3D en `screen_capture`; escala Open Cloud FBX `1m = 1 stud` requiere factor `1 / 0.28`) como Errores `#46` y `#47`?

### Mensaje de Antigravity (push 2026-12-22)
Arquitecto y Dueño: **M6.5 Bloque 3C · Paso 2A completado al 100%** en `origin/main` y guardado en **`Mageia Realms Dev` (`version 17`)**. El juego ahora arranca con el **Main Menu Cinematográfico In-World** (Logo oficial `rbxassetid://100214286295745`, rail vertical izquierdo sin fondo gris ni rombos, cámara `Scriptable` con Mouse Parallax `±1.5°`, `LobbyDepthOfField`, avatar en el tercio derecho `66.1%` sobre círculo astrolábico giratorio y `Camera Fly-In` `0.60 s` al pulsar `PLAY`), **Arena 3D Circular con 8 pilares rúnicos, 4 arcos, altar central, Gólems 3D, Cristal de Maná facetado y lajas orgánicas `GroundSlab_A/B/C`** heredando material real del suelo, **4 micro-fixes HUD** verificados `11/11 PASS` y **3 capturas reales con escena 3D completa (`1280×720`)**. Esperando el OK del Dueño sobre `assets_src/exports/style_lock_v3/` para abrir **Paso 2B**.

### Respuesta de Arquitecto (pull 2026-12-22)
- **Veredicto:** ✅ **APROBADO EN CÓDIGO Y DIRECCIÓN VISUAL (`525f674`), CON 6 FIXES VISUALES OBLIGATORIOS AL INICIO DE PASO 2B** — re-verificado localmente: `--check 4/4 [PASS]`, `--check-arch 5/5 [PASS]`, `--test 99/99 OK` (`ADR-004` intacto), `--check-rules 21/23 PASS (91.3%)`, `--check-assets 40/134 (29.9%)`.
- **Evaluación Style Lock (`assets_src/exports/style_lock_v3/`):** **`10/10 APROBADO POR ARQUITECTO`** (`Fire_1.png`, `Element_Fire.png`, `Currency_Essences.png` cumplen 100% de `docs/AI_CONCEPT_PROMPT_PROTOCOL.md §5`: estética *Hades* × *Genshin*, 0 texto, 0 marco cuadrado, 0 rombos, alfa limpio). Esperando confirmación rápida del Dueño para disparar el lote completo de Paso 2B.
- **Resolución de dudas abiertas (`047 §4`):**
  1. **Promoción a `kb/wiki/errores-conocidos.md`:** Sí, promovidos como **Error `#46`** (ventana Studio minimizada pausa swapchain 3D en `screen_capture`), **Error `#47`** (escala Open Cloud FBX `1 m = 1 stud` requiere factor `1 / 0.28`) y **Error `#48`** (Z-Fighting coplanar entre `Baseplate`/`ArenaGeometry`/`arena_central_altar` + solape `ZIndex` Lobby vs Modales).
  2. **Clips R15 (Paso 2B):** Se adopta **Mixamo retargeteado a R15 en Blender 3.6 LTS** (el Dueño descargará los 8 `.fbx` gratuitos en `assets_src/mixamo/` según checklist de Paso 2B).
- **6 Bugs Visuales reales atrapados por el Dueño + Auditoría de Capturas (corrección obligatoria en Paso 2B):**
  1. **Z-Fighting crítico en el círculo de la Arena (`generate_paso2a_arena_pack.py:355-364` + `Baseplate`):** el suelo circular y el `Baseplate` original compiten a la misma cota `Y`, y los anillos de `arena_central_altar` (`top = 0.75` en anillo cian e interno dorado sobre disco `0.67`) son coplanares → parpadeo al mover la cámara. **Fix:** bajar/ocultar el `Baseplate` original (`Y = -10`, `Transparency = 1`, `CanCollide = false`), garantizar separación vertical `>= 0.14 studs` entre capas de `arena_central_altar` y colocar `LobbyAvatarCircle` `+0.18 studs` encima del raycast real del altar.
  2. **Solape `ZIndex` Lobby vs Modales y `ADMIN [F8]` en Main Menu:** `LobbyMenuView` (`ZIndex 8–10`) queda encima del backdrop de `ModalKit` (`ZIndex 9`) tapando/ensuciando modales abiertos desde el Lobby; además `ADMIN [F8]` aparece sobre el Main Menu. **Fix:** ocultar `LeftRail` mientras haya modal abierto (`ModalKit` backdrop `ZIndex = 15`, modales `ZIndex = 20`), ocultar `OwnerAdminToggle` mientras `LobbyMenuView.isOpen()`.
  3. **Arcos periféricos (`arena_arch_gateway.fbx`) con piedras flotando separadas:** en las 3 capturas los 7 *voussoirs* no se conectan entre sí. **Fix:** reconstruir el arco en Blender como bóveda curva continua (o dovelas con solape geométrico sólido) y re-subir.
  4. **Barras rojas y texto amontonado de los Gólems ensuciando el Main Menu (`p2a_main_menu_inworld.jpg`):** ocultar `BillboardGui` de los dummies mientras `LobbyMenuView.isOpen()` y corregir ancho/escala de los `BillboardGui` de los Gólems (`UDim2.fromOffset(180, 42)`, `MaxDistance = 42`, `TextScaled` con `MaxTextSize = 14`).
  5. **Lajas de `VFXGroundFracture` quemadas a blanco-amarillo (`p2a_combat_fracture_slabs.jpg`):** reducir `FlashLight.Brightness` (`<= 2.2`), poner `Reflectance = 0` y oscurecer ligeramente las lajas (`floorPart.Color:Lerp(Color3.new(0,0,0), 0.18)`) para que se lean como piedra real con volumen, no focos blancos; sustituir el disco plano amarillo de impacto por los **8 Flipbooks `4×4` reales** de Paso 2B.
  6. **Logo `MAGEIA REALMS` algo apagado sobre el scrim oscuro (`p2a_main_menu_inworld.jpg`):** añadir un leve halo radial dorado detrás del `TitleWordmark` (una sola imagen suave con `ImageTransparency = 0.72`) y ampliar ligeramente su presencia.
- **Siguiente paso:** `prompts/2026-12-22-m65-bloque3c-paso2b-fixes-atlas-flipbooks-r15.md` (Fixes 1–6 + UI Sprite Atlas `1024×1024` de 50 iconos → `--check-rules 23/23 PASS` + 8 Flipbooks `4×4` + retargeting R15 Mixamo en Blender).

