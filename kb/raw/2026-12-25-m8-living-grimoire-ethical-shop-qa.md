---
tipo: raw
tema: [m8, grimorio-vivo, tienda-etica, blender, viewportframe, qa-play-solo]
creado: 2026-12-25
---

# QA Cruda — M8A/M8B: Libro Vivo Grimorio (3D Ancestral + 7 Páginas Temáticas) y Tienda Ética (`ARCANE SHOP`)

- **Rama:** `feat/m8-living-grimoire-and-ethical-shop` (desde `main` `a1bf0cb`)
- **Cloud Place:** `Mageia Realms Dev` (`placeId: 81626108076219`) -> **`version: 47`** (`TeamCreate`, `notesSaved: true`)
- **Studio MCP:** `c5b315d5-2c6c-42d2-896b-d814c0376cab`

## 1. Assets 3D Blender 3.6 LTS + Texturas Open Cloud (`5/5 Approved`)

| Asset | Tipo | Tris / Resolución | Asset ID Open Cloud | Destino Studio |
|---|---|---|---|---|
| `grimoire_cover_half.fbx` | `Model` / `MeshPart` | 94 tris (`has_uv=True`) | `119831384446923` (`meshId=107737127019883`) | `ReplicatedStorage.Assets.UI.GrimoireCoverHalf` |
| `grimoire_spine.fbx` | `Model` / `MeshPart` | 192 tris (`has_uv=True`) | `88432102329737` (`meshId=76966259646813`) | `ReplicatedStorage.Assets.UI.GrimoireSpine` |
| `grimoire_page_leaf.fbx` | `Model` / `MeshPart` | 168 tris (`has_uv=True`) | `122490686606452` (`meshId=108973324740011`) | `ReplicatedStorage.Assets.UI.GrimoirePageLeaf` |
| `GrimoireCover_Ancestral.png` | `Image` | `1024×1024` | `137322217317140` | `GrimoireElementThemes.CoverTexture` |
| `GrimoireParchment_Ancestral.png` | `Image` | `1024×1024` | `109367151891648` | `GrimoireElementThemes.ParchmentTexture` |

## 2. Libro Vivo Grimorio — 7 Páginas Temáticas (`I..VII`)

| Página | Elemento | Título del Códice | Escuela | Afinidad |
|---|---|---|---|---|
| `I` | `Fire` | `TOME OF SOLAR ASH` | `PYROMANCY · IGNIS CODEX` | `BURN` |
| `II` | `Water` | `TOME OF ABYSSAL TIDES` | `HYDROMANCY · MARE CODEX` | `SOAK` |
| `III` | `Wind` | `TOME OF SOVEREIGN GALES` | `AEROMANCY · VENTUS CODEX` | `LIFT` |
| `IV` | `Lightning` | `TOME OF ASTRAL THUNDER` | `ELECTROMANCY · FULMEN CODEX` | `SHOCK` |
| `V` | `Ice` | `TOME OF PERMAFROST SPIRES` | `CRYOMANCY · GLACIES CODEX` | `FROST` |
| `VI` | `Mist` | `TOME OF ECLIPSE VEILS` | `UMBRAMANCY · NEBULA CODEX` | `SHROUD` |
| `VII` | `Storm` | `TOME OF CELESTIAL TEMPEST` | `CONVERGENCE · PROCELLA CODEX` | `TEMPEST` |

## 3. Tienda Ética (`ARCANE SHOP` — `12/12` ítems, `CombatDelta = 0`, `RankedSafe = true`)

| Categoría | ID | Nombre | Rareza | Moneda / Precio |
|---|---|---|---|---|
| `Cosmetics` | `Aura_SolarHalo` | Solar Halo Aura | Epic | `650 Essences` |
| `Cosmetics` | `Circle_CelestialAstrolabe` | Celestial Circle Skin | Rare | `500 Essences` |
| `Cosmetics` | `Finisher_AstralCollapse` | Astral Collapse Finisher | Mythic | `900 Essences` |
| `Cosmetics` | `Title_ArcaneSovereign` | Arcane Sovereign Title | Rare | `400 Essences` |
| `Passes` | `Pass_ExtraPresets` | Build Presets (3→5) | Rare | `199 Robux` (`GamePassId=0` preview) |
| `Passes` | `Pass_VIP` | Sanctuary VIP | Mythic | `399 Robux` (`GamePassId=0` preview) |
| `Passes` | `Pass_DoubleEssences` | 2x Essences (Arena) | Epic | `299 Robux` (`GamePassId=0` preview) |
| `Passes` | `Pass_DojoHost` | Private Dojo Tools | Rare | `149 Robux` (`GamePassId=0` preview) |
| `SeasonPass` | `Season_AwakeningPremium` | Season I: Awakening | Mythic | `349 Robux` (`GamePassId=0` preview) |
| `SeasonPass` | `Season_TierSkip` | Season Tier Bundle (+5) | Epic | `99 Robux` (`GamePassId=0` preview) |
| `Gifting` | `Gift_VIPPass` | Gift Sanctuary VIP | Mythic | `399 Robux` (`GamePassId=0` preview) |
| `Gifting` | `Gift_ExtraPresets` | Gift Preset Slots | Rare | `199 Robux` (`GamePassId=0` preview) |

## 4. Bugs Reales Detectados y Corregidos en Play Solo QA

1. **Contenedores Rojo `SSS.Server` y `SPS.Client` desincronizados:** solo se había espejado `.Init`, dejando el código viejo `v44` ejecutándose primero y sin crear `ShopPurchaseRequest` / `ShopEquipCosmeticRequest` / `ShopStateSync`. Solución: espejar `.Source` en ambos (`Server` + `Server.Init` y `Client` + `Client.Init`).
2. **`UIGradient` oscuro (`ModalKit.styleSurface`) sobre `TextLabel`:** multiplicaba `TextColor3` dejando oscuros `BURN`, `FROST`, `ZERO P2W · RANKED SAFE`, `ESSENCES: 100` y `0% P2W`. Solución: usar `BackgroundColor3 = UITheme.BackgroundDeep` + `BackgroundTransparency = 0.14..0.15` + `MagitecKit.applyBevelStroke` sin `UIGradient` sobre `TextLabel`.
3. **Pulido de layout en `GrimoireModal`:** `FolioLabel` movido a `Y=0.070`, tarjetas de maestría reducidas a `0.345` para despejar `P1/P2/P3/SAVE`, caption `EQUIP FIRE`/`ICE [LOCKED]` en `UITheme.SheenLight` y cámara 3D de `GrimoireBookStage` acercada a `(0, 0.55, 5.4)`.

## 5. Evidencia Play Solo QA (`assets_src/exports/qa_m8_grimoire_shop/`)

- `m8_grimoire_fire_open.jpg` (`82,328 bytes`) — Página `I · TOME OF SOLAR ASH` verificada.
- `m8_grimoire_page_turn_ice.jpg` (`83,419 bytes`) — Página `V · TOME OF PERMAFROST SPIRES` verificada.
- `m8_ethical_shop_modal.jpg` (`62,571 bytes`) — `ARCANE SHOP` verificada con round-trip server-authoritative real: clic en `BUY · 400 ESSButton` (`Title_ArcaneSovereign`) → `ShopStatus = "Need 400 Essences"` (`HealthGlow`).
- **Remotes verificados en runtime:** `ShopEquipCosmeticRequest`, `ShopPurchaseRequest`, `ShopStateSync`.
- **Errores Lua en consola:** `0` (solo avisos pre-existentes de Studio DataStore API y 6 `ContentId` de audio M7).
