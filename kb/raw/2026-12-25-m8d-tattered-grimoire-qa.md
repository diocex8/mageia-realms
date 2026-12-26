---
tipo: raw
tema: [m8d, grimorio-rasgado, pestañas-elementos, open-cloud, qa-play-solo]
creado: 2026-12-25
---

# QA Cruda — M8D: Grimorio Arcano Rasgado/Deteriorado + Nombres de Elementos en Pestañas

- **Rama:** `feat/m8d-tattered-grimoire-and-element-tabs` (desde `main` `d68ddfb`)
- **Cloud Place:** `Mageia Realms Dev` (`placeId: 81626108076219`) -> **`version: 50`** (`TeamCreate`, `notesSaved: true`)

## 1. Nuevas Ilustraciones Rasgadas/Deterioradas (`2/2` Open Cloud `Approved`, `Active`, `isPublished: true`)

| Asset | Resolución | Archivo | Asset ID Open Cloud | Uso |
|---|---|---|---|---|
| `GrimoireOpenBook_Tattered` | `1024×680` RGBA | `assets_src/exports/ui/GrimoireOpenBook_HandDrawn.png` | `111406521133873` | Libro abierto con rasgaduras, bordes chamuscados, cuero agrietado y cintas deshilachadas |
| `GrimoireTurningLeaf_Tattered` | `512×680` RGBA | `assets_src/exports/ui/GrimoireTurningLeaf_HandDrawn.png` | `80855815984928` | Hoja rasgada suelta para transición entre capítulos |

- **Hoja de contacto verificada:** `assets_src/exports/ui/contact_sheet_m8c_handdrawn.png` (procesado con `--keep-wordmark` preservando `wordmark_grimoire_handdrawn.png` `97073772075228`, 0 halo verde).

## 2. Medidas Seguras Aplicadas

- Medición píxel: `left_paper_x_range = 0.098..0.482`, `right_paper_x_range = 0.509..0.886`, `paper_y_range = 0.047..0.837`.
- `LeftPage`: `Position = (0.112, 0.088)`, `Size = (0.354, 0.720)` · `RightPage` (`BranchPanel`): `Position = (0.534, 0.088)`, `Size = (0.354, 0.720)`.
- Pestañas superiores: flechas `<` / `>` compactadas (`w=0.042`), `7` pestañas de ancho `0.121` mostrando **`FIRE | WATER | WIND | LIGHTNING | ICE | MIST | STORM`** (desbloqueado en `SheenLight`, bloqueado en `TextMuted`).

## 3. Evidencia Play Solo QA (`assets_src/exports/qa_m8d_tattered_grimoire/`)

- `m8d_tattered_grimoire_fire.jpg` (`97,816 bytes`) — Página `I · TOME OF SOLAR ASH` sobre pergamino rasgado/deteriorado + 7 pestañas con nombres reales.
- `m8d_tattered_grimoire_lightning.jpg` (`99,143 bytes`) — Página `IV · TOME OF ASTRAL THUNDER` con tab más largo (`LIGHTNING`) nítido sin clipping y 5 iconos Lightning cuadrados `1:1`.
- **Consola Play Solo:** **`0` errores Lua y `0` warnings de `ContentId`**.
