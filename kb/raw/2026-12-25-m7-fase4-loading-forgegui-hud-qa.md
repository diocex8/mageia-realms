# QA M7 Fase 4 — 38/38 Warm SFX + ForgeGUI Icons (Atlas 2) + LoadingScreen Rúnica + Simetría HUD

- **Fecha:** 2026-12-25
- **Rama:** `feat/m7-fase4-loading-forgegui-hud-audio`
- **Place guardado:** `Mageia Realms Dev` (`placeId: 81626108076219`) — **versión `41`** (`TeamCreate`)
- **Cobertura `AssetManifest.luau`:** **`163/163 (100.0%)`**

## 1. Telemetría Play Solo & Consola Limpia

| Verificación | Resultado real | Evidencia |
|---|---|---|
| **LoadingScreen rúnica** | **PASS** — `CanvasGroup` fade, 3 anillos contrarrotantes (`AstrolabeRingOuter` +14°/s, `AstrolabeRingInner` -24°/s, `AstrolabeGlyphRing` +36°/s), `CoreSigil` pulsante, 4 nodos cardinales, `TitleWordmark`, `%` real, `PreloadAsync` no bloqueante, failsafe `3.5s` (`ARCH-01`), solo `MagitecKit` (`ARCH-02`). Bug visual `SKIP` oscuro corregido con `SkipLabel` (`TextLabel` hijo en `DivineGold`). | `f4_loading_magic_circle.jpg` |
| **Simetría HUD + Medallón sin clip** | **PASS** — `Viewport=840x460` · `rootLeft=226.80`, `medLeft=238.66` (**`margin=11.86 px`**, `UNCLIPPED=true`) · `medRight=282.83`, `barsLeft=292.49` (**`gap=9.66 px`**, `NO_OVERLAP=true`) · `barsCenterX=420.00`, `hotbarCenterX=420.00` (**`delta=0.00 px`**, `SYMMETRY=true`). | `f4_hud_symmetry_fire.jpg`, `f4_hud_symmetry_ice.jpg` |
| **Grimorio + Atlas 2 ForgeGUI** | **PASS** — Wordmark `ARCANE GRIMOIRE`, cresta ForgeGUI `Element_Fire` nítida en barra lateral, cámara central y medallón HUD; 7 crestas + 3 ramas + 5 spells + 5 divisas sin bordes magenta ni recorte. | `f4_grimoire_forgegui_icons.jpg` |
| **Consola Play Solo** | **PASS** — **`0` errores Lua**, **`0` warnings de audio** (38/38 WAV cálidos `< 6.5 kHz`), **`0` warnings `ContentId`**. | `get_console_output` limpio |

## 2. Nuevos `AssetId` Audio Cálido `< 6.5 kHz` (`25` subidos en F4 -> **`38/38`** live)

| Clave | AssetId | Estado |
|---|---|---|
| `Audio.BookFlip` | `rbxassetid://131916855369848` | Activo |
| `Audio.CurrencyGain` | `rbxassetid://109413468090763` | Activo |
| `Audio.LevelUp` | `rbxassetid://90514240781774` | Activo |
| `Audio.ReturnMenu` | `rbxassetid://90926792931992` | Activo |
| `Fire.Windup` / `Release` / `Travel` | `131475886833605` / `86342810395783` / `79975359411836` | Activo |
| `Lightning.Windup` / `Release` / `Travel` | `110979545725983` / `134479324473519` / `124701251864411` | Activo |
| `Water.Windup` / `Release` / `Travel` | `72887574325856` / `109291127269482` / `129046072778154` | Activo |
| `Wind.Windup` / `Release` / `Travel` | `79664436544003` / `113610175170196` / `76424768077150` | Activo |
| `Ice.Windup` / `Release` / `Travel` | `138008432355360` / `98274122925491` / `102649287977862` | Activo |
| `Mist.Windup` / `Release` / `Travel` | `100895948970654` / `101456139356321` / `137143991817696` | Activo |
| `Storm.Windup` / `Release` / `Travel` | `82515697880548` / `105162716340160` / `72147801879462` | Activo |

## 3. Auditoría de 54 Iconos (`ForgeGUI` vs `Style-Lock Fallback`)

- **Atlas 1 (35 Hechizos):** `ui_atlas_spells_1024.png` — `rbxassetid://129463690070999` (`size = [112, 112]`).
- **Atlas 2 (19 Emblemas/Economía/Ramas/Rarezas):** `ui_atlas_emblems_economy_1024.png` — **`rbxassetid://107076179935750`** (subido en F4, `Approved`, contiene **`Element_Fire.png`** real de ForgeGUI).
- **Nota de créditos `forge-mcp`:** `Element_Fire` (`eb0fa8e6-fdff-4171-9315-5740fe0e5380`) completó con éxito (`1.47 MB`); las llamadas siguientes devolvieron `insufficient_credits` (`978` disponibles, `1600` requeridos, `https://forgegui.com/plans`). Se detuvieron de inmediato todas las llamadas pagas y se empaquetaron `1/54` ForgeGUI + `53/54` fallbacks Style-Lock.

| Grupo | Elemento / Skill | Origen | Atlas AssetId | `RectOffset` |
|---|---|---|---|---|
| Hechizos | `Fire_1`..`Fire_5` | Style-Lock fallback | `129463690070999` | `(8,8), (8,136), (8,264), (8,392), (8,520)` |
| Hechizos | `Water_1`..`Water_5` | Style-Lock fallback | `129463690070999` | `(136,8)..(136,520)` |
| Hechizos | `Wind_1`..`Wind_5` | Style-Lock fallback | `129463690070999` | `(264,8)..(264,520)` |
| Hechizos | `Lightning_1`..`Lightning_5` | Style-Lock fallback | `129463690070999` | `(392,8)..(392,520)` |
| Hechizos | `Ice_1`..`Ice_5` | Style-Lock fallback | `129463690070999` | `(520,8)..(520,520)` |
| Hechizos | `Mist_1`..`Mist_5` | Style-Lock fallback | `129463690070999` | `(648,8)..(648,520)` |
| Hechizos | `Storm_1`..`Storm_5` | Style-Lock fallback | `129463690070999` | `(776,8)..(776,520)` |
| Emblemas | **`Element_Fire`** | **ForgeGUI (`assets_src/forgegui_icons/Element_Fire.png`)** | **`107076179935750`** | **`(8, 8)`** |
| Emblemas | `Element_Water`..`Element_Storm` (6) | Style-Lock fallback | `107076179935750` | `(136,8), (264,8), (392,8), (520,8), (648,8), (776,8)` |
| Divisas | `Essences`, `Basic`, `Intermediate`, `Master`, `Arcane` (5) | Style-Lock fallback | `107076179935750` | `(8,136), (136,136), (264,136), (392,136), (520,136)` |
| Ramas | `Offensive`, `Tactical`, `Kinetic` (3) | Style-Lock fallback | `107076179935750` | `(8,264), (136,264), (264,264)` |
| Rarezas | `Common`, `Rare`, `Epic`, `Mythic` (4) | Style-Lock fallback | `107076179935750` | `(8,392), (136,392), (264,392), (392,392)` |
