---
tipo: raw
tema: [m8c, grimorio-dibujado-a-mano, logos, contraste, iconos, qa-play-solo]
creado: 2026-12-25
---

# QA Cruda — M8C: Libro Vivo Grimorio Dibujado a Mano + Contraste de Logos y Cuadre de Iconos

- **Rama:** `feat/m8c-handdrawn-grimoire-and-logo-contrast` (desde `main` `779dbea`)
- **Cloud Place:** `Mageia Realms Dev` (`placeId: 81626108076219`) -> **`version: 49`** (`TeamCreate`, `notesSaved: true`)

## 1. Nuevas Ilustraciones Dibujadas a Mano (`3/3` Open Cloud `Approved`, `Active`, `isPublished: true`)

| Asset | Resolución | Archivo | Asset ID Open Cloud | Uso |
|---|---|---|---|---|
| `GrimoireOpenBook_HandDrawn` | `1024×680` RGBA | `assets_src/exports/ui/GrimoireOpenBook_HandDrawn.png` | `105744620914573` | Fondo de libro real abierto en `GrimoireSpreadLeft.mountBookArtwork` |
| `GrimoireTurningLeaf_HandDrawn` | `512×680` RGBA | `assets_src/exports/ui/GrimoireTurningLeaf_HandDrawn.png` | `122330775158903` | Hoja animada cruzando el surco central `X=0.50` al cambiar de página |
| `Wordmark_ArcaneGrimoire_HandDrawn` | `1024×256` RGBA | `assets_src/exports/branding/wordmark_grimoire_handdrawn.png` | `97073772075228` | Nuevo `AssetManifest.Wordmarks.Grimoire` dorado luminoso con contorno sepia |

- **Hoja de contacto verificada:** `assets_src/exports/ui/contact_sheet_m8c_handdrawn.png` (auditada sobre `#0B0E15` y `#D2CABA`, 0 halo verde).

## 2. Medidas Exactas de las Hojas de Pergamino (`GrimoireOpenBook_HandDrawn.png`)

- Papel izquierdo completo: `X = 0.078 .. 0.477` · Papel derecho completo: `X = 0.521 .. 0.895` · Vertical: `Y = 0.050 .. 0.862`.
- Zona segura aplicada: `LeftPage` (`X = 0.102`, `W = 0.362`, `Y = 0.088`, `H = 0.742`) y `RightPage` (`X = 0.536`, `W = 0.362`, `Y = 0.088`, `H = 0.742`), dejando el surco/costura central (`0.464 .. 0.536`) completamente visible y libre.
- `GrimoireModal` usa `AspectRatio = 1.32` y `BookIllustration` `Size = (1, 0.875)` → relación `1.5086` vs `1024/680 = 1.5059` (`0.18%` de desviación).

## 3. Evidencia Play Solo QA (`assets_src/exports/qa_m8c_handdrawn_grimoire/`)

- `m8c_lobby_logo_clean.jpg` (`36,614 bytes`) — Logo `MAGEIA REALMS` 100% despejado del pill TopBar nativo de Roblox incluso a `840×460`.
- `m8c_grimoire_fire_book.jpg` (`104,622 bytes`) — Página `I · TOME OF SOLAR ASH` sobre libro dibujado a mano con hojas reales, surco central, cintas carmesí, `5` iconos cuadrados `1:1` alineados, `OFFENSIVE/TACTICAL/KINETIC`, pill `FIRE CODEX · 7 ELEMENTS` legible y nuevo `ARCANE GRIMOIRE` luminoso.
- `m8c_grimoire_ice_book.jpg` (`105,889 bytes`) — Página `V · TOME OF PERMAFROST SPIRES` con `5` iconos Ice cuadrados y marca de agua sutil de escarcha.
- `m8c_fusion_altar_logo.jpg` (`61,698 bytes`) — Wordmark `FUSION ALTAR` con halo dorado `HeaderBackGlow` (`alpha=0.56`) y `9` insignias de ecuación cuadradas `1:1`.
- **Consola Play Solo:** **`0` errores Lua y `0` warnings de `ContentId`**.
