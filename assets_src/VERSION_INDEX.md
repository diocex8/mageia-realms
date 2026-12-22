# Índice de Versiones de Assets y Plantillas (`assets_src/`)

> **Regla de Orden (2026-12-21):** `assets_src/exports/` contiene **únicamente assets activos en producción (v3)**. Toda plantilla, mockup o captura anterior se conserva versionada en `assets_src/archive/` solo como histórico, **nunca** como referencia de diseño activa.

---

## 1. Producción Activa (`assets_src/exports/` — **v3**)

| Subcarpeta / Archivo | Estado | Uso en el juego |
|---|---|---|
| `branding/game_icon_mageia_realms_512.png` | ✅ Activo | Icono oficial `512×512` de la experiencia en Roblox Creator Hub (Obsidiana + Oro Celestial + Cristal Rúnico `#7EE8FA`). |
| `branding/wordmark_mageia_realms_transparent.png` | ✅ Activo (`rbxassetid://100214286295745`) | Logo transparente (`1024×880`) subido a Open Cloud y cableado en `AssetManifest.Wordmarks.Title` (`LobbyMenuView` + `LoadingScreen`). |
| `branding/lobby_logo_halo_256.png` | ✅ Activo (`rbxassetid://109256047837173`) | Halo radial dorado suave detrás del logo `MAGEIA REALMS` en `LobbyMenuView` (`AssetManifest.UI.LobbyLogoHalo`). |
| `branding/wordmark_mageia_realms_banner.png` | ✅ Activo | Versión panorámica `16:9` original del Dueño para Thumbnail / portada. |
| `branding/game_icon_mageia_realms_source.jpg` | ✅ Fuente | Master `1024×1024` retocado del icono oficial. |
| `atlases/ui_atlas_spells_1024.png` | ✅ Activo (`rbxassetid://129463690070999`) | UI Sprite Atlas `1024×1024` Style Lock con los **35 iconos de hechizos** (celda `128×128`, recorte `112×112` en `SpriteAtlasCatalog.luau`). |
| `atlases/ui_atlas_emblems_economy_1024.png` | ✅ Activo (`rbxassetid://112034677271961`) | UI Sprite Atlas `1024×1024` Style Lock con **7 blasones elementales + 5 iconos de economía + 3 emblemas de rama + 4 sellos de rareza** (`0` rombos en UI). |
| `atlases/atlas_manifest.json` | ✅ Metadata | Mapa de coordenadas `(x, y)` de los 54 sprites empaquetados en ambos atlases. |
| `flipbooks/*_4x4.png` (`8` sheets `1024×1024`) | ✅ Activo (`VFX 10/10`) | 8 Flipbooks `4×4` reales (`FlameBurst`, `SmokePuff`, `LightningArc`, `WaterSplash`, `WindSlash`, `IceShatter`, `MistCloud`, `ArcaneImpact`) conectados en `VFXMeshLayers.luau`. |
| `animations/*.fbx` (`16` clips) + `r15_keyframes.json` | ✅ Activo (`Animations 16/16`) | 16 animaciones Mixamo retargeteadas a Roblox R15 v2 (calibración T-pose → I-pose `±78° Z`, publicadas como `MageiaR15_v2_*` en `AssetManifest.Animations`). |
| `hud_endcap_left.png` / `hud_endcap_right.png` | ✅ Activo | End-Caps Compuesto 3 Partes (`ScaleType.Fit`) de las barras Health y Mana. |
| `hud_octagon_medallion.png` | ✅ Activo | Marco octogonal del medallón elemental (sin engranaje procedural duplicado). |
| `arcane_loading_ring_outer.png` / `inner.png` | ✅ Activo | Anillos giratorios del `LoadingScreen` (*Astrolabe Awakening*). |
| `hud_arcane_crest_emblem.png` / `hud_element_core_sigil.png` | ✅ Fallback | Sprites geométricos de respaldo cuando no aplica atlas. |
| `vfx/*.fbx` (`18` mallas) | ✅ Activo (`VFXMeshes 18/18`) | Prefabs 3D Blender insertados en `Mageia Realms Dev` (`ReplicatedStorage/Assets/VFX`). |
| `arena/*.fbx` (`9` mallas v2) + `arena/arena_trim_sheet_1024.png` | ✅ Activo (`ArenaProps 10/10`) | Paquete 3D v2 sin Z-fighting (`ArenaCentralAltar_v2_NoZFight` `124444498961559`, `ArenaArchGateway_v2_Solid` `118606989750149`, pilares, borde, Gólem 3D, Cristal de Maná, `GroundSlab_A/B/C`) integrado en `Mageia Realms Dev v20`. |
| `style_lock_v3/{Fire_1,Element_Fire,Currency_Essences}.png` | ✅ Aprobado (`10/10`) | 3 piezas maestras Style Lock (*Hades* × *Genshin*) usadas como referencia para los 2 Atlases `1024×1024`. |
| `qa_bloque3c_p2a/p2a_*.jpg` (`3` capturas) | ✅ Evidencia QA 2A | Capturas reales con mundo 3D visible de Paso 2A. |
| `qa_bloque3c_p2b/p2b_*.jpg` (`4` capturas) | ✅ Evidencia QA 2B | Capturas reales Play Solo de Paso 2B (`main_menu_clean`, `grimoire_no_diamonds`, `hud_hotbar_icons`, `combat_flipbook_r15`). |
| `branding/wordmark_{grimoire,fusion_altar,rune_forge}_transparent.png` (`1024×256` RGBA) | ✅ Activo (`Wordmarks 4/4`) | 3 Wordmarks generados con `forge-mcp:generation_image`, limpiados (despill verde) y publicados vía Open Cloud (`132112855585371`, `130315597882336`, `92020106806082`), cableados en `ModalHeaderTitle.luau`. |
| `assets_src/audio/*.wav` (`38` archivos `44.1 kHz` 16-bit) + `sfx_manifest.json` | ✅ Activo (`Audio 10/10` + `SpellPhases 28/28`) | 38 SFX sintetizados por capas (`generate_sfx_pack_38.py`) y publicados vía Open Cloud (`148/148` cobertura total). |
| `assets_src/forgegui_icons/README.md` | ✅ Hook listo | Carpeta drop-in para los 54 iconos finales de **ForgeGUI** empaquetables con `build_ui_sprite_atlases.py --from-forgegui`. |
| `qa_bloque3e/b3e_*.jpg` (`4` capturas `1280×720`) | ✅ Evidencia QA 3E | Capturas reales Play Solo `v27` (`b3e_hud_corners_clean`, `b3e_mouse_aim_cast`, `b3e_flipbook_vfx_visible`, `b3e_modal_wordmark`). |

---

## 2. Histórico Archivado (`assets_src/archive/` — **NO USAR COMO REFERENCIA ACTIVA**)

| Carpeta de Versión | Contenido | Por qué se archivó |
|---|---|---|
| `archive/v1_legacy_m1_m6/` | `ref_m5_ui_concepts.png`, `preview_m5_hud_dock.png`, `preview_m6_grimoire_fusion.png`, `preview_hud_mockup.png`, `relic_bar_frame_9slice.png`, `relic_bar_divider_tick.png`, `relic_crest_medallion.png`, `relic_slot_frame.png` + scripts PIL viejos. | Diseño descartado: usaba 9-Slice deformado, rombos `◆` repetidos, abreviaturas `B/I/M/A`, logo de texto plano y cajas desalineadas generadas con Python PIL. |
| `archive/v2_bloque3b_previews/` | `preview_bloque3b_{lobby,hud_arena,cast_active,grimoire}.png` + `preview_*_vfx*.png`. | Capturas históricas de QA de Bloque 3B (anteriores a los fixes `#41/#42/#43` de TopBar, medallón doble, rombos en Grimorio y arena 3D). |
| `archive/v2_ai_concepts/` | `combat_hud_dock_concept_*.jpg`, `fusion_altar_ui_concept_*.jpg`, `grimoire_mastery_ui_concept_*.jpg`. | Conceptos exploratorios iniciales movidos fuera de `src/assets/` para mantener limpio el árbol de Rojo. |

---

## 3. Regla para Nuevas Versiones
- Antes de crear un nuevo lote de conceptos/previews, archivar el lote anterior en `assets_src/archive/v<N>_<tema>/` y actualizar este índice.
- Todo prompt de mockup/concepto/icono debe cumplir obligatoriamente **`docs/AI_CONCEPT_PROMPT_PROTOCOL.md`**.
