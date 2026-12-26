# Autobrief: M8A/M8B — Libro Vivo Grimorio (Modelo 3D Ancestral + 7 Páginas Temáticas) y Tienda Ética Separada

```xml
<rol>
Lead Systems Architect Roblox & Technical Artist (Blender 3.6 LTS, ViewportFrame 3D Articulated Rig, Luau --!strict, MarketplaceService Ethical Monetization).
</rol>

<contexto>
- Tarea/origen: Solicitud del Dueño tras M7 F5B (a1bf0cb, v44): "Libro vivo grimorio, con animacion como si fuera un libro abriendose con retoques ancestrales, y animacion limpia con modelo, y que por pagina sea un elemento diferente con tematica, y asi, y la tienda etica un apartado diferente".
- Rama actual: feat/m8-living-grimoire-and-ethical-shop (desde main a1bf0cb)
- Studio activo: c5b315d5-2c6c-42d2-896b-d814c0376cab (`Mageia Realms Dev v44`, creatorUserId: 11951841447)
- Contratos a preservar: `REQ-M5-07` (`EconomyDockView`), `REQ-M5-08` (`RuneForgeModal`), `REQ-M6-07` (`GrimoireModal`), `ARCH-02`, `R-FIN-03`.
</contexto>

<objetivo>
(1) Modelar en Blender 3.6 LTS un Grimorio ancestral 3D articulado (pivote en bisagra X=0) con 2 texturas `1024×1024` y animarlo dentro de `GrimoireBookStage` (`ViewportFrame`) al abrir y pasar página, (2) rediseñar `GrimoireModal` como libro abierto de doble página con **7 páginas temáticas distintas (`I..VII`, una por elemento)**, y (3) crear la **Tienda Ética (`ARCANE SHOP`)** como apartado independiente de `RUNE FORGE` con servidor autoritativo (`EthicalShopService`), `ProcessReceipt` idempotente y navegación de 5 accesos (`GRIMOIRE`, `ALTAR`, `FORGE`, `SHOP`, `KEYS`).
</objetivo>

<entregables>
1. `assets_src/blender/scripts/generate_m8_grimoire_book.py` -> 3 FBX (`grimoire_cover_half.fbx`, `grimoire_spine.fbx`, `grimoire_page_leaf.fbx`, `< 800` tris c/u) + importados en `ReplicatedStorage.Assets.UI`.
2. `assets_src/blender/scripts/generate_m8_grimoire_textures.py` -> 2 texturas `1024×1024` (`GrimoireCover_Ancestral.png`, `GrimoireParchment_Ancestral.png`) + contact sheet auditado con `read_file`.
3. `src/Shared/UITheme.luau` (tokens ancestrales + esmeralda ética), `src/Shared/GrimoireElementThemes.luau` (7 páginas temáticas), `src/Shared/EthicalShopCatalog.luau` (12 ítems 100% éticos, `0% P2W`).
4. `src/Client/UI/GrimoireBookStage.luau`, `GrimoireRankStyle.luau`, `GrimoireBodyView.luau`, `GrimoireModal.luau`.
5. `src/Server/EthicalShopService.luau`, `src/Server/Init.server.luau`, `src/Client/UI/EthicalShopCardBuilder.luau`, `EthicalShopModal.luau`, `EconomyDockView.luau`, `LobbyMenuView.luau`, `RuneForgeModal.luau`, `src/Client/init.client.luau`.
6. Specs Lune `tests/luau/m8_living_grimoire.spec.luau` y `tests/luau/m8_ethical_shop.spec.luau` + QA Play Solo (`3` capturas `1280×720`) + `save_place()` + docs de cierre (`057`) + merge `--no-ff` a `origin/main`.
</entregables>

<restricciones>
- MUST: 0 ediciones en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, limpieza `.Destroying`, `0` `Color3` literal fuera de `UITheme.luau`.
- MUST: Preservar todos los símbolos verificados por `REQ-M5-07`, `REQ-M5-08` y `REQ-M6-07`.
- MUST: Ningún ítem de `EthicalShopCatalog` puede alterar daño/cooldown/HP (`CombatDelta == 0`, `RankedSafe == true`).
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: Grimorio con modelo 3D articulado abriéndose en `ViewportFrame` (bisagras `X=0`), hojas que voltean entre 7 capítulos temáticos (`I..VII`) y `ARCANE SHOP` separada de `RUNE FORGE` con sello esmeralda `ZERO P2W · RANKED SAFE`.
- ANTI-PATRÓN: Modal plano oscuro que solo cambia el color de borde, mezclar compras de cosméticos con la forja de runas o regalar ítems Robux en modo dev sin `GamePassId`.
</ejemplo_contraste>

<criterios_aceptacion>
1. `stylua --check`, `selene src`, `--check` (`4/4`), `--check-arch` (`8/8`), `--test` (`99/99`), `--check-rules` (`23/23`), `--check-assets` (`163/163`), `lune` (`15/15`), `rojo build` -> EXIT 0.
2. Play Solo: `0` errores Lua, `0` warnings audio, 3 capturas `1280×720` verificadas + `save_place()`.
3. Merge `--no-ff` a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- En Studio offline los ítems `Robux` usan `GamePassId = 0` (modo catálogo seguro sin entrega gratuita); los `4` cosméticos por `Essences` sí se compran y equipan de verdad en servidor.
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25, bitácora `057`, `Mageia Realms Dev v47`):
- 3 modelos Blender 3.6 LTS (`94`/`192`/`168` tris) + 2 texturas `1024×1024` (`5/5` Open Cloud Approved) importados en `ReplicatedStorage.Assets.UI`.
- `GrimoireBookStage` (`ViewportFrame` 3D), `GrimoireElementThemes` (`I..VII`), `GrimoireSpreadLeft`, `GrimoireBodyView`, `GrimoireRankStyle` y `GrimoireModal` (`218` lín., todos los símbolos `REQ-M6-07` intactos).
- `EthicalShopCatalog` (`12/12` ítems, `CombatDelta = 0`, `RankedSafe = true`), `EthicalShopService` (`ProcessReceipt` idempotente, `~=` anti-`NaN` + `magnitude` guard), `EthicalShopCardBuilder`, `EthicalShopModal` (`209` lín.), `EconomyDockView` (5 botones), `LobbyMenuView` (`214` lín.) y `RuneForgeModal`.
- Gates: `stylua --check` 0 · `selene` 0/0/0 · `--check` `4/4` · `--check-arch` `8/8` · `--check-rules` `23/23` · `--check-assets` `163/163` · `--test` `99/99` · `lune` `15/15` · `rojo build` 0.
- Play Solo QA: 0 errores Lua, round-trip server-authoritative verificado (`Need 400 Essences`), 3 capturas en `assets_src/exports/qa_m8_grimoire_shop/`, bugs `#59` (`UIGradient` en `TextLabel`) y `#60` (espejo `SSS.Server`/`SPS.Client`) corregidos y documentados.
- Cloud save: `Saved to Roblox. version: 47` (`TeamCreate`).
</resultado_real>
```
