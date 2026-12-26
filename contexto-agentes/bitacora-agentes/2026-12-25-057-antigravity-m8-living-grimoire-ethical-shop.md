# 2026-12-25 — 057 — Antigravity — M8A/M8B Libro Vivo Grimorio (3D + 7 Páginas) y Tienda Ética Separada

## 1. Qué cambió
- **Blender 3.6 LTS + Open Cloud (`5/5 Approved`):**
  - `assets_src/blender/scripts/generate_m8_grimoire_book.py` → `grimoire_cover_half.fbx` (`94` tris, `119831384446923`), `grimoire_spine.fbx` (`192` tris, `88432102329737`), `grimoire_page_leaf.fbx` (`168` tris, `122490686606452`) en `ReplicatedStorage.Assets.UI`.
  - `assets_src/blender/scripts/generate_m8_grimoire_textures.py` → `GrimoireCover_Ancestral.png` (`137322217317140`), `GrimoireParchment_Ancestral.png` (`109367151891648`).
- **Luau (`--!strict`, `<= 220` lín., fns `<= 30` lín., `<= 4` params):**
  - Nuevos: `src/Shared/GrimoireElementThemes.luau`, `src/Shared/EthicalShopCatalog.luau`, `src/Server/EthicalShopService.luau`, `src/Client/UI/GrimoireBookStage.luau`, `src/Client/UI/GrimoireSpreadLeft.luau`, `src/Client/UI/EthicalShopCardBuilder.luau`, `src/Client/UI/EthicalShopModal.luau`.
  - Editados: `src/Shared/UITheme.luau`, `src/Server/Init.server.luau`, `src/Client/Init.client.luau`, `src/Client/UI/GrimoireRankStyle.luau`, `src/Client/UI/GrimoireBodyView.luau`, `src/Client/UI/GrimoireModal.luau` (`218` lín.), `src/Client/UI/EconomyDockView.luau`, `src/Client/UI/LobbyMenuView.luau` (`214` lín.), `src/Client/UI/RuneForgeModal.luau`.
- **Tests:** `tests/luau/m8_living_grimoire.spec.luau` y `tests/luau/m8_ethical_shop.spec.luau` (`0` cambios en `tests/test_*.py`).
- **Docs y QA:** `kb/raw/2026-12-25-m8-living-grimoire-ethical-shop-qa.md`, `kb/output/2026-12-25-sesion-m8-grimoire-shop.md`, `kb/wiki/errores-conocidos.md` (`#59`), `ESTADO_SINCRONIZACION.md`, `PLANNING.md`, `tickets/backlog/M8-...`, `prompts/2026-12-25-m8-living-grimoire-and-ethical-shop.md`, `assets_src/exports/qa_m8_grimoire_shop/*.jpg`.

## 2. Por qué y alternativas descartadas
- **Modelo 3D articulado en `ViewportFrame` + doble página UI:** permite abrir y pasar hojas reales en 3D respetando lectura nítida de estadísticas y compatibilidad con `REQ-M6-07`. Se descartó renderizar texto sobre `SurfaceGui` 3D por legibilidad deficiente en móviles.
- **Tienda Ética independiente (`ARCANE SHOP`):** separa cosméticos, pases QoL, temporada y gifting de `RUNE FORGE` (transmutación `5→1`). Los ítems Robux usan `GamePassId = 0` en dev (solo preview) para no regalar pases sin verificación real de `MarketplaceService`.
- **Pills con `BackgroundColor3` + `MagitecKit.applyBevelStroke` (sin `UIGradient`):** evita que `UIGradient` multiplique a oscuro `TextColor3` en `TextLabel` (`Error #59`).

## 3. Errores y correcciones
- `EthicalShopService.luau` Sub-test 2: cambiado `nonce == nonce` → `nonce ~= nonce` + guardia `magnitude` + extracción `bindShopRemote`.
- `GrimoireModal.luau` (`254 → 218` lín.) y `LobbyMenuView.luau` (`225 → 214` lín.): helpers extraídos (`GrimoireSpreadLeft.refreshCenter`/`buildThemeRefs`, `addHeaderImg`).
- `EthicalShopModal.luau`: `makePill` reducido de `5 → 4` parámetros (`209` lín.).
- **Play Solo QA — Bug 1:** `SSS.Server` y `SPS.Client` tenían fuente `v44` sombreando `.Init`, dejando sin crear los 3 remotos `Shop*`. Corregido espejando `.Source` en ambos pares y verificado round-trip real (`Need 400 Essences`).
- **Play Solo QA — Bug 2:** `ModalKit.styleSurface` sobre `TextLabel` oscurecía las pills `BURN`, `FROST`, `ZERO P2W · RANKED SAFE`, `ESSENCES: 100` y `0% P2W`. Corregido y re-capturado.
- **Play Solo QA — Pulido:** `FolioLabel` movido a `Y=0.070`, tarjetas de maestría ajustadas a `h=0.345` para despejar `P1..SAVE`, caption `EQUIP FIRE`/`ICE [LOCKED]` en `UITheme.SheenLight`, cámara 3D de `GrimoireBookStage` en `(0, 0.55, 5.4)`.

## 4. Verificación con salida real
- `stylua --check src tests/luau` → `EXIT 0`
- `selene src` → `0 errors, 0 warnings, 0 parse errors`
- `python main.py --check` → **`4/4 [PASS]`**
- `python main.py --check-arch` → **`8/8 [PASS]`**
- `python main.py --check-rules` → **`23/23 PASS (100.0%)`**
- `python main.py --check-assets` → **`163/163 (100.0%)`**
- `python main.py --test` → **`99/99 OK`**
- `lune run tests/luau/*.spec.luau` → **`15/15 PASS`**
- `rojo build -o build.rbxlx` → **`EXIT 0`**
- `save_place()` → **`Saved to Roblox. version: 47` (`TeamCreate`)**
- Play Solo `ShopStatus` tras clic `BUY · 400 ESSButton`: **`Need 400 Essences`** (`0` errores Lua en consola).

## 5. Dudas abiertas
- Configurar `GamePassId` reales en `src/Shared/EthicalShopCatalog.luau` antes del lanzamiento público.
- Definir si el siguiente bloque será **M8 restante** (IK R15 final, cosméticos 3D/Auras) o **M7 Mundo** (*Continental Valley*).

### Mensaje de Antigravity (push)
M8A/M8B cerrados y verificados end-to-end en `Mageia Realms Dev v47` (`origin/main`). Queda pendiente únicamente asignar `GamePassId` de producción en `EthicalShopCatalog.luau` y decidir entre continuar `M8` (IK R15 / Auras) o arrancar `M7 Mundo` (*Continental Valley*).
