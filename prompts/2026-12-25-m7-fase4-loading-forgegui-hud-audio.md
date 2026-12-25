# Autobrief: M7 Fase 4 — 25 Warm SFX + ForgeGUI Icons (54) + LoadingScreen Rúnica + Simetría HUD

```xml
<rol>
Arquitecto de UI/UX Luau (--!strict) & Technical Artist Roblox (Open Cloud Audio/Image + ForgeGUI MCP + Atlas Packer).
</rol>

<contexto>
- Tarea/origen: Luz verde del Dueño para ejecutar M7 Fase 4 y subir también los 25 WAV secundarios regenerados (< 6.5 kHz).
- Archivos leídos: LoadingScreen.luau, Init.client.luau, HUDView.luau, MagitecKit.luau, SpriteAtlasCatalog.luau, AssetManifest.luau, build_ui_sprite_atlases.py, assets_src/forgegui_icons/README.md, tests/test_req_m1_hud.py, tests/test_arch_guardrails.py.
- Rama actual: feat/m7-fase4-loading-forgegui-hud-audio (desde main 619b21c)
- Estado base: stylua clean · selene 0/0/0 · --check 4/4 · --check-arch 5/5 · --test 99/99 · --check-rules 23/23 · --check-assets 163/163 · lune 11/11 · rojo build OK · Mageia Realms Dev v39.
</contexto>

<objetivo>
Completar los 38/38 SFX cálidos (< 6.5 kHz) en Open Cloud, generar e integrar iconos ForgeGUI vía forge-mcp empaquetados en 2 atlases 1024x1024 (respetando créditos/fallback Style-Lock si se agotan), restaurar la pantalla de carga con círculo mágico rúnico multicapa (`PreloadAsync` + `%` + Skip + failsafe 3.5s) y centrar Vida/Maná sobre la hotbar desplazando el medallón elemental a la izquierda.
</objetivo>

<entregables>
1. 25 SFX cálidos (< 6.5 kHz) subidos a Open Cloud y actualizados en `src/Shared/AssetManifest.luau` (38/38 live).
2. Iconos ForgeGUI vía `forge-mcp:generation_gui` en `assets_src/forgegui_icons/`, re-empaquetado de `ui_atlas_spells_1024.png`, `ui_atlas_emblems_economy_1024.png` y `atlas_manifest.json`, inspección visual y subida `assetType = "Image"`.
3. `src/Client/UI/LoadingScreen.luau` (CanvasGroup fade, círculo mágico contrarrotante 3 capas + CoreSigil pulsante, `TitleWordmark`, porcentaje real, `SkipButton`, `preloadCoreAssets`, failsafe `3.5s`, solo `MagitecKit`) + wiring en `src/Client/Init.client.luau`.
4. Simetría HUD en `src/Client/UI/HUDView.luau` (`BarsStack` centrado en `X=0.500` sobre la hotbar) y `src/Shared/UI/MagitecKit.luau` (`ElementMedallion` anclado a la izquierda del clúster).
5. QA Play Solo en `Mageia Realms Dev`: 4 capturas `1280×720` en `assets_src/exports/qa_m7_f4/` inspeccionadas con `read_file`, telemetría de simetría `<= 2 px`, `save_place()`, docs de cierre y merge `--no-ff` a `main`.
</entregables>

<restricciones>
- MUST: 0 ediciones en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, limpieza `.Destroying`.
- MUST: `ARCH-02` — cero `Instance.new("UICorner"|"UIStroke"|"UIGradient")` fuera de `MagitecKit`/`ModalKit`.
- MUST: `ARCH-01` — mantener `task.delay(3.5, ...)` failsafe en `LoadingScreen.luau` y `WaitForChild` con timeout.
- MUST: Si `forge-mcp` devuelve `insufficient_credits` o `upgrade_url`, detener llamadas pagas inmediatamente, enlazar `https://forgegui.com/plans` y empacar atlases con `--from-forgegui` preservando fallback Style-Lock.
- MUST NOT: Iniciar M7 Fase 5 hasta confirmación del usuario.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `BarsStack` centrado (`AnchorPoint=(0.5, 0.5)`, `Position=(0.5, 0.5)`) alineado al eje exacto de la hotbar (`|barsCenterX - hotbarCenterX| <= 2 px`) con `ElementMedallion` a la izquierda sin solapar (`medallionRightX < barsLeftX`).
- ANTI-PATRÓN: Barras desplazadas a `X=0.185` respecto al centro de la hotbar, `UICorner` sueltos en `LoadingScreen`, o reintentos en bucle tras `insufficient_credits`.
</ejemplo_contraste>

<criterios_aceptacion>
1. Gates verdes: `stylua --check`, `selene src`, `--check` (4/4), `--check-arch` (5/5), `--test` (99/99), `--check-rules` (23/23), `--check-assets` (163/163), `lune` (11/11), `rojo build`.
2. Play Solo: `|barsCenterX - hotbarCenterX| <= 2 px`, `medallionRightX < barsLeftX`, `0` errores Lua, `0` warnings de audio en los 25 nuevos WAVs, `4` capturas `1280×720` verificadas.
3. Place guardado en Roblox Cloud + docs (`kb/raw`, `kb/output`, bitácora `054`, `ESTADO_SINCRONIZACION.md`, `PLANNING.md`) + merge `--no-ff` a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- Saldo de créditos disponibles en `forge-mcp` para los 54 iconos (`generation_gui`). Reportar y detener llamadas pagas si aparece `insufficient_credits`.
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25) — Place guardado `Mageia Realms Dev v41` (`placeId: 81626108076219`).
- 25 WAV secundarios subidos a Open Cloud (`38/38` SFX cálidos `< 6.5 kHz` live en `AssetManifest.luau`, `0` warnings de audio).
- `Element_Fire.png` generado con ForgeGUI y empaquetado en Atlas 2 (`rbxassetid://107076179935750`, `Approved`); llamadas restantes detenidas por `insufficient_credits` (`978/1600`, `https://forgegui.com/plans`) conservando `53/54` fallback Style-Lock.
- `LoadingScreen.luau` (`199` lín.) + `LoadingPreloadHelper.luau` (`61` lín.) + `Init.client.luau` (`185` lín.): círculo mágico rúnico 3 capas + `CoreSigil` pulsante, `TitleWordmark`, `%` real, `SkipLabel` dorado y failsafe `3.5s`.
- Simetría HUD: `HUDView.luau` + `MagitecKit.luau` (`delta=0.00 px`, `margin=11.86 px`, `gap=9.66 px`, `UNCLIPPED=true`, `NO_OVERLAP=true`).
- 4 capturas Play Solo `1280×720` inspeccionadas con `read_file` en `assets_src/exports/qa_m7_f4/`. Ver `kb/raw/2026-12-25-m7-fase4-loading-forgegui-hud-qa.md` y bitácora `054`.
</resultado_real>
```
