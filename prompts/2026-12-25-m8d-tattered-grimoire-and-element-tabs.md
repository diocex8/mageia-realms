# Autobrief: M8D — Grimorio Arcano Rasgado/Deteriorado + Nombres de Elementos en Pestañas

```xml
<rol>
Lead UI/UX Systems Architect Roblox & Technical Illustrator (Nano Banana tattered parchment assets, Open Cloud RGBA pipeline, Luau --!strict).
</rol>

<contexto>
- Tarea/origen: Solicitud del Dueño tras M8C (`v49`): "Me gustaria que las hojas tengan un toque rasgado y deteriorado como un libro arcano, y que no sean numeros la parte de arriba de los elementos, sino que sean el nombre del elemento".
- Rama activa: `feat/m8d-tattered-grimoire-and-element-tabs` (desde `main` `d68ddfb`)
- Contratos a preservar: `REQ-M6-07` (`GrimoireModal`), `ARCH-02`, `Error #59`, `Error #60`.
</contexto>

<objetivo>
Regenerar las ilustraciones del libro abierto y la hoja suelta con aspecto **rasgado, deteriorado y antiguo** (manteniendo el interior 100% limpio y el surco central claro), y reemplazar los números romanos `I..VII` de las pestañas superiores del Grimorio por los **nombres reales de cada elemento** (`FIRE`, `WATER`, `WIND`, `LIGHTNING`, `ICE`, `MIST`, `STORM`).
</objetivo>

<entregables>
1. `GrimoireOpenBook_Tattered` (`1024×680`, RGBA) y `GrimoireTurningLeaf_Tattered` (`512×680`, RGBA) procesados sin halo verde y subidos a Open Cloud (`2/2 Approved`).
2. `src/Shared/GrimoireElementThemes.luau` actualizado con los 2 nuevos `rbxassetid://`.
3. `src/Client/UI/GrimoireBodyView.luau` y `src/Client/UI/GrimoireModal.luau` con nombres completos en las 7 pestañas superiores (sin clipping en `LIGHTNING`) y márgenes de hoja ajustados al arte rasgado.
4. `2` capturas Play Solo verificadas (`m8d_tattered_grimoire_fire.jpg`, `m8d_tattered_grimoire_lightning.jpg`) + `save_place()` + docs de cierre (`059`) + merge `--no-ff` a `origin/main`.
</entregables>

<restricciones>
- MUST: 0 ediciones en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` lín., fns `<= 30` lín., `<= 4` params, `0` `Color3` literal fuera de `UITheme.luau`.
- MUST: Preservar `REQ-M6-07` y `ARCH-02`.
</restricciones>

<criterios_aceptacion>
1. 9/9 gates locales en verde (`stylua`, `selene`, `--check`, `--check-arch`, `--check-rules`, `--check-assets`, `--test`, `lune`, `rojo build`).
2. Play Solo: `0` errores Lua, `0` warnings `ContentId`, `LIGHTNING` legible sin recortes y rasgaduras visibles en bordes del libro.
3. Merge `--no-ff` a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- Ajustar márgenes internos de `LeftPage`/`RightPage` tras medir el nuevo PNG rasgado para que ninguna letra pise rasgaduras ni el surco central.
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25, bitácora `059`, `Mageia Realms Dev v50`):
- `GrimoireOpenBook_Tattered` (`111406521133873`) y `GrimoireTurningLeaf_Tattered` (`80855815984928`) procesados con `--keep-wordmark` (0 halo verde) y aprobados `2/2 Approved`.
- 7 pestañas superiores convertidas a nombres reales (`FIRE | WATER | WIND | LIGHTNING | ICE | MIST | STORM`) con márgenes de página ajustados (`0.112..0.466` / `0.534..0.888`, `H=0.720`).
- Gates: `stylua --check` 0 · `selene` 0/0/0 · `--check` `4/4` · `--check-arch` `8/8` · `--check-rules` `23/23` · `--check-assets` `163/163` · `--test` `99/99` · `lune` `15/15` · `rojo build` 0.
- Play Solo QA: `0` errores Lua, `0` warnings `ContentId`, `2` capturas en `assets_src/exports/qa_m8d_tattered_grimoire/`, `save_place()` → `version: 50`.
</resultado_real>
```
