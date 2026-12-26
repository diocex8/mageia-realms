# 2026-12-25 — 058 — Antigravity — M8C Libro Vivo Grimorio Dibujado a Mano + Contraste de Logos e Iconos

## 1. Qué cambió
- **Arte dibujado a mano + pipeline chroma (`3/3` Open Cloud Approved):**
  - `assets_src/blender/scripts/process_m8c_handdrawn_grimoire.py` (chroma `#00FF00` + despill + contact sheet).
  - `assets_src/exports/ui/GrimoireOpenBook_HandDrawn.png` (`1024×680`, `105744620914573`), `GrimoireTurningLeaf_HandDrawn.png` (`512×680`, `122330775158903`), `assets_src/exports/branding/wordmark_grimoire_handdrawn.png` (`1024×256`, `97073772075228`) y `contact_sheet_m8c_handdrawn.png`.
- **Luau (`--!strict`, `<= 220` lín., fns `<= 30` lín., `<= 4` params):**
  - `src/Shared/UITheme.luau` (`InkDark`, `InkMuted`, `InkRule`, `InkGold`, `ParchmentWarm`, `ParchmentShade`).
  - `src/Shared/GrimoireElementThemes.luau` (`OpenBookTexture`, `TurningLeafTexture`).
  - `src/Shared/AssetManifest.luau` (`Wordmarks.Grimoire = "rbxassetid://97073772075228"`).
  - `src/Shared/UI/ModalHeaderTitle.luau` (`52` lín., `addBackGlow` `0.80` Grimoire / `0.56` otros modales).
  - `src/Client/UI/GrimoireSpreadLeft.luau` (`208` lín.), `GrimoireBodyView.luau` (`189` lín.), `GrimoireRankStyle.luau` (`211` lín.), `GrimoireModal.luau` (`218` lín.), `LoadoutPresetBar.luau`, `LobbyMenuView.luau` (`214` lín.).
- **Tests:** `tests/luau/m8_living_grimoire.spec.luau` actualizado (`OpenBookTexture` + `TurningLeafTexture`, `0` cambios en `tests/test_*.py`).
- **QA y Docs:** `assets_src/exports/qa_m8c_handdrawn_grimoire/*.jpg` (`4` capturas), `kb/raw/2026-12-25-m8c-handdrawn-grimoire-qa.md`, `kb/output/2026-12-25-sesion-m8c-handdrawn-grimoire.md`, `ESTADO_SINCRONIZACION.md`, `PLANNING.md`, `prompts/2026-12-25-m8c-handdrawn-grimoire-and-logo-contrast.md`.

## 2. Por qué y alternativas descartadas
- **Ilustración cenital real + tinta sobre pergamino:** sustituye el rectángulo gris/cajas oscuras por un libro verdadero con pilas de papel, costura central y cintas carmesí, conservando lectura nítida y los `REQ-M6-07`.
- **Nuevo wordmark `ARCANE GRIMOIRE` dorado luminoso + `HeaderBackGlow`:** evita que los logos de piedra oscura se fundan contra fondos oscuros, mejorando también `FUSION ALTAR` y `RUNE FORGE`.
- **Despeje vertical en `LobbyMenuView` (`Y = 0.135`):** evita que el pill TopBar de Roblox toque el emblema `MAGEIA REALMS` en viewports compactos (`840×460`).

## 3. Errores y correcciones
- `REQ-M6-07`: al mover `stripShellBackdrop` a `GrimoireSpreadLeft`, faltaba el literal `"Surface"` en `GrimoireModal.luau` → restaurado pasando `"Surface"` como parámetro.
- `selene` warning `roblox_manual_fromscale_or_fromoffset` en `ModalHeaderTitle.luau` → reemplazado `UDim2.new(..., 0, ..., 0)` por `UDim2.fromScale(...)`.
- `GrimoireRankStyle.luau` (`234 → 211` lín.): constantes `LEAF_IN`/`LEAF_OUT` y separación `applySealElement` (`applyToChamber` `5 → 4` params).
- `Subtitle` en `GrimoireModal` poco legible sobre fondos claros → fondo `BackgroundDeep` (`0.25`) + `TextStrokeTransparency = 0.3`.

## 4. Verificación con salida real
- `stylua --check src tests/luau` → `EXIT 0`
- `selene src` → `0 errors / 0 warnings / 0 parse errors`
- `python main.py --check` → **`4/4 [PASS]`**
- `python main.py --check-arch` → **`8/8 [PASS]`**
- `python main.py --check-rules` → **`23/23 PASS (100.0%)`**
- `python main.py --check-assets` → **`163/163 (100.0%)`**
- `python main.py --test` → **`99/99 OK`**
- `lune run tests/luau/*.spec.luau` → **`15/15 PASS`**
- `rojo build -o build.rbxlx` → `EXIT 0`
- Play Solo QA: `0` errores Lua, `0` warnings `ContentId`, `4` capturas verificadas.
- `save_place()` → **`Saved to Roblox. version: 49` (`TeamCreate`)**.

## 5. Dudas abiertas
- Opcional: si deseas también redibujar a mano los wordmarks `FUSION ALTAR` y `RUNE FORGE` con la misma paleta dorada luminosa de `ARCANE GRIMOIRE`, se pueden generar con el mismo pipeline chroma en ~2 min.

### Mensaje de Antigravity (push)
M8C cerrado y guardado en `Mageia Realms Dev v49` (`origin/main`). El Grimorio ahora es un libro real dibujado a mano con hojas apiladas, surco central, cintas carmesí, tinta sepia sobre pergamino, iconos `1:1` y wordmark dorado luminoso.
