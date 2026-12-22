# Índice de Versiones de Assets y Plantillas (`assets_src/`)

> **Regla de Orden (2026-12-21):** `assets_src/exports/` contiene **únicamente assets activos en producción (v3)**. Toda plantilla, mockup o captura anterior se conserva versionada en `assets_src/archive/` solo como histórico, **nunca** como referencia de diseño activa.

---

## 1. Producción Activa (`assets_src/exports/` — **v3**)

| Subcarpeta / Archivo | Estado | Uso en el juego |
|---|---|---|
| `branding/game_icon_mageia_realms_512.png` | ✅ Activo | Icono oficial `512×512` de la experiencia en Roblox Creator Hub (Obsidiana + Oro Celestial + Cristal Rúnico `#7EE8FA`). |
| `branding/wordmark_mageia_realms_transparent.png` | ✅ Activo (`rbxassetid://100214286295745`) | Logo transparente (`1024×880`) subido a Open Cloud y cableado en `AssetManifest.Wordmarks.Title` (`LobbyMenuView` + `LoadingScreen`). |
| `branding/wordmark_mageia_realms_banner.png` | ✅ Activo | Versión panorámica `16:9` original del Dueño para Thumbnail / portada. |
| `branding/game_icon_mageia_realms_source.jpg` | ✅ Fuente | Master `1024×1024` retocado del icono oficial. |
| `hud_endcap_left.png` / `hud_endcap_right.png` | ✅ Activo | End-Caps Compuesto 3 Partes (`ScaleType.Fit`) de las barras Health y Mana. |
| `hud_octagon_medallion.png` | ✅ Activo | Marco octogonal del medallón elemental (en 3C ocultar `buildMedallionCore` detrás para evitar doble figura). |
| `arcane_loading_ring_outer.png` / `inner.png` | ✅ Activo | Anillos giratorios del `LoadingScreen` (*Astrolabe Awakening*). |
| `hud_arcane_crest_emblem.png` / `hud_element_core_sigil.png` | 🟡 Transicional | Sprites geométricos temporales — **reemplazar en Bloque 3C** por los 7 blasones elementales reales de ForgeGUI (Style Lock). |
| `vfx/*.fbx` (`18` mallas) | ✅ Activo | Prefabs 3D Blender insertados en `Mageia Realms Dev` (`ReplicatedStorage/Assets/VFX`). |
| `arena/*.fbx` (`9` mallas) + `arena/arena_trim_sheet_1024.png` | ✅ Activo (`rbxassetid://81901513064728`) | Paquete 3D Paso 2A (`ArenaPillarRunic`, `ArenaArchGateway`, `ArenaCentralAltar`, `ArenaPlatformRim`, `ArcaneGolemBody`, `ManaCrystalFaceted`, `GroundSlab_A/B/C`) integrado en `Mageia Realms Dev v17` (`Workspace/ArenaGeometry` + `ReplicatedStorage/Assets/VFX`). |
| `style_lock_v3/{Fire_1,Element_Fire,Currency_Essences}.png` | 🟡 En revisión Dueño | 3 piezas maestras Style Lock (`512×512` RGBA transparente, estilo *Hades* × *Genshin*) esperando OK del Dueño para Paso 2B. |
| `qa_bloque3c_p2a/p2a_*.jpg` (`3` capturas `1280×720`) | ✅ Evidencia QA | Capturas reales con mundo 3D visible de Paso 2A (`main_menu_inworld`, `arena_golem_crystal`, `combat_fracture_slabs`). |

---

## 2. Histórico Archivado (`assets_src/archive/` — **NO USAR COMO REFERENCIA ACTIVA**)

| Carpeta de Versión | Contenido | Por qué se archivó |
|---|---|---|
| `archive/v1_legacy_m1_m6/` | `ref_m5_ui_concepts.png`, `preview_m5_hud_dock.png`, `preview_m6_grimoire_fusion.png`, `preview_hud_mockup.png`, `relic_bar_frame_9slice.png`, `relic_bar_divider_tick.png`, `relic_crest_medallion.png`, `relic_slot_frame.png` + scripts PIL viejos (`generate_m5_ui_concepts.py`, `generate_hud_mockup.py`). | Diseño descartado: usaba 9-Slice deformado, rombos `◆` repetidos, abreviaturas `B/I/M/A`, logo de texto plano y cajas desalineadas generadas con Python PIL. |
| `archive/v2_bloque3b_previews/` | `preview_bloque3b_{lobby,hud_arena,cast_active,grimoire}.png` + `preview_*_vfx*.png`. | Capturas históricas de QA de Bloque 3B (anteriores a los fixes `#41/#42/#43` de TopBar, medallón doble, rombos en Grimorio y arena 3D). |
| `archive/v2_ai_concepts/` | `combat_hud_dock_concept_*.jpg`, `fusion_altar_ui_concept_*.jpg`, `grimoire_mastery_ui_concept_*.jpg`. | Conceptos exploratorios iniciales movidos fuera de `src/assets/` para mantener limpio el árbol de Rojo. |

---

## 3. Regla para Nuevas Versiones
- Antes de crear un nuevo lote de conceptos/previews (ej. `v3_bloque3c_qa/`), archivar el lote anterior en `assets_src/archive/v<N>_<tema>/` y actualizar este índice.
- Todo prompt de mockup/concepto/icono debe cumplir obligatoriamente **`docs/AI_CONCEPT_PROMPT_PROTOCOL.md`**.
