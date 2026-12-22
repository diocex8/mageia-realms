# Autobrief ODD/TDD — M6.5 Bloque 3C · Paso 2A (Arena 3D Blender + Main Menu Cinematográfico In-World + Subida Logo + Micro-Fixes HUD + Style Lock 1 Muestra)

```xml
<rol>
Technical Artist Roblox (Blender 3.6 LTS + Studio MCP + Open Cloud + ForgeGUI) & Implementador Luau (--!strict).
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama obligatoria: git checkout -b feat/m65-bloque3c-paso2a-arena3d-menu-stylelock
- Paso 1 (`046`) APROBADO (`--check 4/4`, `--check-arch 5/5`, `--test 99/99`, `--check-rules 21/23`).
- Diagnóstico visual real de las capturas de `046` y `preview_bloque3b_lobby.png`:
  1. El Main Menu actual (`LobbyMenuView.luau`) tapa el mundo 3D con un fondo gris plano (`BackgroundTransparency = 0.18`), muestra un carrusel `< >` tipo presentación con un rombo feo (`createCrestBadge`) en el centro y texto plano `MAGEIA REALMS` porque `assets_src/exports/branding/wordmark_mageia_realms_transparent.png` aún no está subido a Open Cloud.
  2. La Arena sigue siendo un Baseplate gris plano y los Dummies siguen siendo cubos; `VFXGroundFracture` usa `Part` rectangulares en vez de lajas irregulares esculpidas.
  3. En el HUD (`bloque3c_paso1_impact.jpg`): `2.6s` se encima sobre `"Arcane Meteor"` en cooldown, `QUESTS` aparece duplicado en Top-Right (ya está en Top-Left), y `HEALTH`/`MANA` tienen contraste bajo.
  4. Las 3 capturas de `046` salieron con fondo 3D blanco vacío; en este paso TODA captura QA debe mostrar el viewport 3D real con la Arena, el avatar y la UI juntos.
- Regla anti-"Lost in the Middle": este Paso 2A NO produce aún los 46 iconos masivos ni los clips R15 (eso va en Paso 2B). En ForgeGUI se produce **SOLO 1 muestra maestra Style Lock** para aprobación visual del Dueño.
</contexto>

<objetivo>
Dar el salto visual real de prototipo a juego AA de Roblox: (1) construir la Arena 3D + Gólem 3D + Cristal de Maná + lajas orgánicas de cráter en Blender 3.6 LTS con Trim Sheet, (2) reemplazar el Main Menu gris por un Menú Cinematográfico In-World (patrón Voxel Element Arena × Deepwoken × Arcane Odyssey) con el Logo Oficial subido a Open Cloud, (3) pulir 4 detalles de UX en el HUD y (4) generar 1 muestra maestra Style Lock en ForgeGUI para aprobación del Dueño antes del lote masivo de Paso 2B.
</objetivo>

<entregables>
1. Branding Oficial en Open Cloud (`src/Shared/AssetManifest.luau`):
   - Subir `assets_src/exports/branding/wordmark_mageia_realms_transparent.png` vía Open Cloud y registrar su `rbxassetid://` real en `AssetManifest.Wordmarks.Title` (verificando que `LobbyMenuView` y `LoadingScreen` muestren el logo esculpido real, nunca texto plano).

2. Paquete 3D Real en Blender 3.6 LTS (`assets_src/blender/` -> `.fbx` -> `Mageia Realms Dev` + `ReplicatedStorage/Assets/VFX`):
   - Compartir 1 **Trim Sheet / Color Palette Atlas `1024×1024`** (`docs/VFX_ANIMATION_GUIDE.md §6`) para los props de Arena:
     a) **Arcane Dojo / Continental Arena (`Workspace/ArenaGeometry`):** plataforma circular de piedra tallada con anillos concéntricos grabados + borde elevado + **8 pilares rúnicos estilizados** con remates dorados/cristalinos + altar central + arcos periféricos (reemplazando el Baseplate vacío, con `Atmosphere` + `Haze` suave estilo `kb/raw/2026-12-21-video-pew-suelo-fracturado-vfx.md`).
     b) **Gólem Arcano low-poly estilizado** (torso tallado en piedra obsidiana, hombreras flotantes doradas, núcleo cristalino brillante) para `DummyRigBuilder.luau` (adiós bloques amarillos/negros).
     c) **Cristal de Maná facetado** con aro flotante para `ArenaDropSpawner.luau` (color azul/cian `ManaGlow`).
     d) **2–3 prefabs de Lajas Irregulares de Cráter** (`GroundSlab_A`, `GroundSlab_B`, `GroundSlab_C` generados con *Cell Fracture* / polígonos irregulares con bisel en Blender) cargados en `ReplicatedStorage/Assets/VFX` y consumidos por `VFXPool.acquireGroundSlab()` para que `VFXGroundFracture` levante lajas orgánicas reales heredando el material del piso (en vez de cubos `Part`).

3. Main Menu Cinematográfico In-World (`src/Client/UI/LobbyMenuView.luau` + nuevo `src/Client/LobbyCameraController.luau` <= 120L):
   - **Cero fondo gris opaco y cero carrusel `< >` con rombos (`createCrestBadge` ELIMINADO del Lobby).**
   - **Escena 3D Viva (`CameraType = Enum.CameraType.Scriptable`):** apuntar la cámara a un punto panorámico de la nueva Arena 3D (`Workspace/ArenaGeometry/LobbyCameraAnchor`) mostrando el santuario, pilares iluminados y el **avatar del jugador en el plano derecho (regla de tercios `X ≈ 65%`)** con círculo mágico girando bajo sus pies.
   - **Mouse Parallax Sway (`RunService.RenderStepped`):** inclinación suave `±1.5°` siguiendo la posición del cursor + `DepthOfFieldEffect` cinematográfico sutil (`InFocusRadius = 26`, `FarIntensity = 0.28`, desactivado al entrar a combate).
   - **Layout Editorial Left-Aligned Vertical Rail (`X = 0.04..0.34`):**
     * Gradiente lateral izquierdo (`BackgroundColor3 = UITheme.BackgroundDeep`, `UIGradient` con `Transparency` `0.18 → 0.55 → 1.0` hacia la derecha) para dejar el **65% derecho completamente libre mostrando el mundo 3D**.
     * Arriba: **Logo oficial esculpido `MAGEIA REALMS`** (`AssetManifest.Wordmarks.Title`).
     * Centro-Izquierda: columna vertical limpia de 4 acciones con barra/indicador dorado animado al hover (`PLAY`, `GRIMOIRE`, `FUSION ALTAR`, `RUNE FORGE`) + `KEYBINDS` discreto al pie + micro-subtítulo de 1 línea sobre el botón activo.
     * **Transición `PLAY`:** slide-out suave de la columna (`0.28 s` `Quint/In`) + **Camera Fly-In Tween (`0.60 s` `Cubic/Out`)** hacia el avatar antes de devolver `CameraType = Custom`.

4. Micro-Fixes de Intuición y Pulido HUD (`HotbarSlot.luau`, `EconomyDockView.luau`, `ResourceBar.luau`, `CombatHudSync.luau`):
   - `HotbarSlot.luau`: ocultar completamente `SpellName` (`Visible = false`) durante cooldown activo para que `2.6s` jamás se encime sobre el nombre del hechizo; añadir `ReadyFlash` breve + leve pop de escala (`1.0 → 1.07 → 1.0`) al terminar cooldown; exponer `HotbarSlot.setAffordable(group, affordable: boolean)` para atenuar ligeramente las ranuras sin maná suficiente en tiempo real (`CombatHudSync.luau`).
   - `EconomyDockView.luau`: quitar el botón duplicado `QUESTS` del rail Top-Right (ya existe la tarjeta `QUESTS` en Top-Left), dejando 4 botones limpios (`GRIMOIRE`, `ALTAR`, `SHOP`, `KEYS`) con mejor respiración.
   - `ResourceBar.luau`: reforzar legibilidad de etiquetas `HEALTH`/`MANA` (`TextStrokeTransparency = 0.25` oscuro o mini-placa obsidiana de alto contraste, preservando simetría `1.0`).

5. PARADA STYLE LOCK EN FORGEGUI (SOLO 1 MUESTRA MAESTRA — NO GENERAR LOTE MASIVO AÚN):
   - Leer `docs/AI_CONCEPT_PROMPT_PROTOCOL.md §1–§3` antes de llamar a ForgeGUI.
   - Ejecutar `library_search` en ForgeGUI y generar **SOLO 3 piezas maestras (`512×512` PNG transparentes, 0 texto, 0 marco cuadrado, 0 rombos)**:
     1. Icono de hechizo maestro: **`Fire_1` (`Fireball`)** — bola de fuego rúnica esculpida estilo *Hades* con cola de brasas doradas.
     2. Blasón elemental maestro: **`Element_Fire`** — cresta de llama forjada en obsidiana y oro celestial (fin al rombo recoloreado).
     3. Moneda maestra: **`Currency_Essences`** — cristal prismático luminoso con halo dorado fino.
   - Guardar las 3 muestras en `assets_src/exports/style_lock_v3/` para que el Dueño las apruebe visualmente antes de disparar el lote completo de 50 iconos en **Paso 2B**.
</entregables>

<restricciones>
- MUST: 0 cambios en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, <= 220 líneas, funciones <= 30 líneas, <= 4 parámetros, limpieza en `.Destroying`.
- MUST: Respetar `ADR-001` (scripts en `src/*.luau`; Blender + Studio MCP para geometría 3D/prefabs/capturas) y Errores `#44` (`Enum.ParticleFlipbookLayout/Mode`) y `#45` (`clearAnchor` desacoplado).
- MUST NOT: Generar aún los 35 iconos ni los 7 blasones sin aprobación previa del Dueño sobre `assets_src/exports/style_lock_v3/`.
- MUST NOT: Entregar capturas QA con fondo blanco vacío (el mundo 3D de la Arena + avatar deben verse claramente en las capturas).
</restricciones>

<criterios_aceptacion>
1. `python main.py --check` -> `4/4 [PASS]`
2. `python main.py --check-arch` -> `5/5 [PASS]`
3. `python main.py --test` -> `99/99 OK`
4. `python main.py --check-rules` -> `>= 21/23 PASS` (mantiene 100% de Paso 1 en verde).
5. `stylua --check`, `selene src/`, `lune run tests/luau/*.spec.luau`, `rojo build` -> EXIT 0.
6. `assets_src/exports/qa_bloque3c_p2a/` con **4 capturas reales con mundo 3D visible (`1280x720`)**:
   - `p2a_main_menu_inworld.jpg` (Logo oficial esculpido + rail vertical izquierdo + Arena 3D + avatar en vivo a la derecha, 0 rombos, 0 fondo gris).
   - `p2a_arena_golem_crystal.jpg` (Arena circular 3D + pilares + Gólem 3D + Cristal de Maná azul + HUD limpio sin `QUESTS` duplicado).
   - `p2a_combat_fracture_slabs.jpg` (Impacto con lajas orgánicas Blender heredando material del suelo + cooldown limpio sin texto encimado).
   - Las 3 muestras Style Lock guardadas en `assets_src/exports/style_lock_v3/` listas para el OK del Dueño.
</criterios_aceptacion>
```
