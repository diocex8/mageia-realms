# 2026-12-25 — 059 — Antigravity — M8D Grimorio Arcano Rasgado/Deteriorado + Nombres de Elementos

## 1. Qué cambió
- **Arte rasgado/deteriorado (`2/2` Open Cloud Approved):**
  - `assets_src/blender/scripts/process_m8c_handdrawn_grimoire.py`: añadido `--keep-wordmark` para reprocesar solo libro y hoja preservando el wordmark dorado RGBA.
  - `assets_src/exports/ui/GrimoireOpenBook_HandDrawn.png` (`111406521133873`) y `GrimoireTurningLeaf_HandDrawn.png` (`80855815984928`) + `contact_sheet_m8c_handdrawn.png`.
- **Luau (`--!strict`, `<= 220` lín., fns `<= 30` lín., `<= 4` params):**
  - `src/Shared/GrimoireElementThemes.luau` (actualiza `OpenBookTexture` y `TurningLeafTexture`).
  - `src/Client/UI/GrimoireBodyView.luau` (`188` lín., flechas `<`/`>` `w=0.042`, `7` pestañas `w=0.121` con `string.upper(elem)`, import `Themes` no usado eliminado, `BranchPanel` `X=0.534, W=0.354, H=0.720`).
  - `src/Client/UI/GrimoireSpreadLeft.luau` (`208` lín., `LeftPage` `X=0.112, W=0.354, H=0.720`).
  - `src/Client/UI/GrimoireModal.luau` (`218` lín., `tabCaptions` muestra nombre del elemento + `SheenLight`/`TextMuted` por estado de desbloqueo).
- **QA y Docs:** `assets_src/exports/qa_m8d_tattered_grimoire/*.jpg` (`2` capturas), `kb/raw/2026-12-25-m8d-tattered-grimoire-qa.md`, `kb/output/2026-12-25-sesion-m8d-tattered-grimoire.md`, `ESTADO_SINCRONIZACION.md`, `PLANNING.md`, `prompts/2026-12-25-m8d-tattered-grimoire-and-element-tabs.md`.

## 2. Por qué y alternativas descartadas
- Se mantuvo el centro del pergamino limpio para no perjudicar legibilidad de los 5 hechizos, concentrando rasgaduras, quemaduras suaves, grietas y manchas en los bordes externos/esquinas/cintas.
- En las pestañas superiores se usó color `TextMuted` para elementos bloqueados en lugar de añadir `"·"`, dejando el 100% del ancho útil a `"LIGHTNING"`.

## 3. Errores y correcciones
- Ninguno en gates ni Play Solo: todos los 9 gates pasaron en el primer intento tras ajustar márgenes.

## 4. Verificación con salida real
- `stylua --check src tests/luau` → `EXIT 0`
- `selene src` → `0 errors / 0 warnings / 0 parse errors`
- `python main.py --check` → **`4/4 [PASS]`**
- `python main.py --check-arch` → **`8/8 [PASS]`**
- `python main.py --check-rules` → **`23/23 PASS (100.0%)`**
- `python main.py --check-assets` → **`163/163 (100.0%)`**
- `python main.py --test` → **`99/99 OK`** (`0` cambios en `tests/test_*.py`)
- `lune run tests/luau/*.spec.luau` → **`15/15 PASS`**
- `rojo build -o build.rbxlx` → `EXIT 0`
- Play Solo QA: `0` errores Lua, `0` warnings `ContentId`, `2` capturas verificadas.
- `save_place()` → **`Saved to Roblox. version: 50` (`TeamCreate`)**.

## 5. Dudas abiertas
- Opcional: redibujar `FUSION ALTAR` y `RUNE FORGE` en oro luminoso como `ARCANE GRIMOIRE`, o continuar con **M8 restante** (IK R15 / Auras 3D / Finishers) / **M7 Mundo**.

### Mensaje de Antigravity (push)
M8D cerrado y guardado en `Mageia Realms Dev v50` (`origin/main`). Las hojas del Grimorio ahora tienen aspecto rasgado/deteriorado auténtico y las 7 pestañas superiores muestran los nombres completos de cada elemento sin recortes.
