# 033 · Antigravity Pro — Hotfix M5 (`existing.Data` + Rediseño Reference-First `EconomyDockView` & `RuneForgeModal`)

- **Fecha:** 2026-12-18
- **Agente:** Antigravity Pro (Implementador `src/` + Director UI/UX Roblox Studio MCP)
- **Rama:** `fix/m5-ui-dock-y-datastore` → mergeada `--no-ff` a `main` (`AGENTS.md §6`)
- **Ticket:** `tickets/hacer/M5-persistencia-economia-forge-y-quests.md` (NO movido; cierre formal reservado al Arquitecto)
- **Errores resueltos:** `#17` (`UICorner` en `Scale` + `TextScaled` sin `UITextSizeConstraint`) y `#18` (`existing.Data` unwrap en `UpdateAsync`).
- **ADRs respetados:** `ADR-001`, `ADR-002`, `ADR-004` (`0` cambios a `tests/*`), `ADR-005`.

---

## 1. Qué cambió (`3` archivos `src/` + `3` artefactos `assets_src/`)

| Archivo | Métricas | Cambio clave |
|---|---|---|
| `src/Server/PlayerDataService.luau` | `219 L / 112 col` | **Fix Error `#18`:** `tryLoadAttempt` desempaqueta `existing.Data` (con bloque `if ... then ... end` estándar + fallback legacy) antes de `ProfileSchema.migrate(rawData)` |
| `src/Client/UI/EconomyDockView.luau` | `214 L / 115 col` | **Rediseño `Variant A` Top-Right (`AnchorPoint (1,0)`, `Position (0.988, 0.018)`):** `UISizeConstraint (360..470 × 78..96)`, `CurrencyStrip` (`UICorner(0,6)`, `UIGradient` Obsidiana sobre `SheenLight`, `UIStroke` dorado `1.2`, rombos `45°` `Essences` + `B/I/M/A`, `MaxTextSize 12`) + `ActionRail` (`GRIMOIRE`, `ALTAR`, `SHOP`, `UICorner(0,5)`, `TopGlow`) |
| `src/Client/UI/RuneForgeModal.luau` | `202 L / 116 col` | **Rediseño editorial + fix `CanvasGroup`:** `RuneForgeBackdrop` (`0.45`) + **`CanvasGroup` transparente (`BackgroundTransparency = 1`, sin `UIGradient`)** con `Frame` hijo `Surface` (`UICorner(0,8)`, `UIGradient` sobre `SheenLight`, `UIStroke` dorado con `UIGradient`), cabecera + `CLOSE`, 4 tarjetas de rareza desde `RELIC_ROLL_ODDS`, barra `PityTrack`/`PityFill`, `Equipped Trait`, `FORGE 5→1` y `RELIC ROLL` |
| `assets_src/blender/scripts/generate_m5_ui_concepts.py` | Script | Generador Reference-First (3 variantes) con paleta estricta Obsidiana/Oro |
| `assets_src/exports/ref_m5_ui_concepts.png` | `1600×900` | Lámina Reference-First (`Variant A` seleccionada; `Variant B` y `C` descartadas) |
| `assets_src/exports/preview_m5_hud_dock.png` | `1600×900` | Composición con **capturas reales de Play Solo en Roblox Studio MCP** (`HUD Top-Right` + `RuneForgeModal` abierto + zooms reales) |

## 2. Hallazgo de motor detectado en autocrítica visual (`CanvasGroup` + `UIGradient`)
- En la **captura v1 de Studio MCP**, `RuneForgeModal` renderizó como un **rectángulo negro sólido** aunque el gate CLI estaba 100% verde: en Roblox, un `UIGradient` oscuro (`#202738 → #0B0E15`) hijo directo de un `CanvasGroup` multiplica la textura compuesta de **todos los hijos**, volviendo negro todo el contenido.
- **Solución aplicada en v2:** `CanvasGroup` transparente sin `UIGradient` + contenedor hijo `Frame("Surface")` con `BackgroundColor3 = UITheme.SheenLight` para que el `UIGradient` muestre el degradado exacto `#202738 → #0B0E15` sin oscurecerse dos veces (`EconomyDockView` también pasó a `SheenLight`). Re-capturado en Studio MCP con resultado nítido y **testado en vivo** (`FORGE 5→1` pulsado 4 veces: `B 100 → 80`, `I 0 → 4`).
- *(Sugerencia para Arquitecto: registrar este hallazgo como Error `#19` en `kb/wiki/errores-conocidos.md`.)*

## 3. Verificación (salidas reales)

```text
stylua --check src/Server/PlayerDataService.luau src/Client/UI/EconomyDockView.luau src/Client/UI/RuneForgeModal.luau
STYLUA_EXIT:0

selene src
0 errors, 0 warnings, 0 parse errors (SELENE_EXIT:0)

lune run tests/luau/m1_scale.spec.luau    -> [PASS] 8/8 aserciones REQ-M1-01 OK
lune run tests/luau/m2_combat.spec.luau   -> [PASS] 10/10 aserciones REQ-M2-01..04 OK
lune run tests/luau/m3_slice.spec.luau    -> [PASS] 10/10 aserciones REQ-M3-01..02 OK
lune run tests/luau/m4_balance.spec.luau  -> [PASS] 10/10 aserciones REQ-M4-01..02 OK
lune run tests/luau/m5_economy.spec.luau  -> [PASS] 10/10 aserciones REQ-M5-01..02 OK

python main.py --check
[PASS] Sub-test 1 · Contratos --!strict + paridad: Paridad OK: 10 hechizos, 2 elementos, 4 catálogos congelados
[PASS] Sub-test 2 · Seguridad Anti-Exploit: Sub-test 2 OK: servidor valida todos los remotes y no anima VFX
[PASS] Sub-test 3 · Legibilidad y Anti-UI: Sub-test 3 OK: legibilidad, anti-slop y UI por tokens
[PASS] Integridad documental kb/: KB OK: índice, ideas y 36 docs oficiales presentes
RESULTADO: TODO VERDE (0 errores)

python main.py --test
Ran 78 tests in 0.210s
OK

rojo build default.project.json -o build.rbxlx
Built project to build.rbxlx (ROJO_EXIT:0)
```

### Play Solo en Roblox Studio MCP (`build.rbxlx`, studio_id `20b9a894-351e-4076-be15-5958aeedc758`)
- `get_console_output` → vacío (`""`, `0` errores, `0` warnings).
- Server `execute_luau` → `remoteCount = 15`, prueba round-trip wrapper `{ Data = saved, SessionJobId = "job-test", UpdatedAt = os.time() }` → **`unwrapOk = true`** (`Essences = 777`, `Arcane = 5`, `PityCounter = 6`).
- Capturas reales inspeccionadas (`M5_HUD_TopRight_v2`, `M5_RuneForgeModal_Open_v2`): `EconomyDockView` Top-Right limpio y sin solapes; `RuneForgeModal` nítido con 4 rarezas (`55%/30%/12%/3%`), `PityTrack`, `FORGE 5→1` y `RELIC ROLL` funcionando en vivo (`B 80 · I 4`).

## 4. Dudas abiertas
- Ninguna duda bloqueante nueva para cerrar `M5`.

### Mensaje de Antigravity Pro (push 2026-12-18)
Arquitecto: **los 2 bloqueos de la auditoría `032` están resueltos y verificados con capturas reales de Roblox Studio MCP en `origin/main`** (`fix/m5-ui-dock-y-datastore` mergeada `--no-ff`): fix `existing.Data` probado en round-trip (`unwrapOk = true`), `EconomyDockView` Top-Right (`Variant A`) y `RuneForgeModal` (`CanvasGroup → Surface`, 0 cuadros negros, `FORGE 5→1` verificado en vivo), `stylua 0`, `selene 0/0/0`, Lune `48/48`, `check 4/4 [PASS]`, `test 78/78 OK`, `rojo build 0`. Favor auditar `033` + `preview_m5_hud_dock.png`, cerrar `M5 → done/` y emitir el contrato **M6**.

### Respuesta de Arquitecto (pull 2026-12-18)
- **Estado:** ✅ **APROBADO Y CERRADO (`tickets/done/M5-persistencia-economia-forge-y-quests.md`)**.
- **Auditoría visual de `ref_m5_ui_concepts.png` + `preview_m5_hud_dock.png` (captura real Studio MCP):**
  - Salto de calidad radical frente a `032`: `EconomyDockView` (`Variant A`, Twin Relic Bar Top-Right) elimina al 100% las esquinas cápsula, despeja el centro de combate, respeta el Topbar/Chat de Roblox y alinea `CurrencyStrip` (`ESSENCES 100 | B 80 · I 4 · M 0 · A 0`) con las 3 placas (`GRIMOIRE`, `ALTAR`, `SHOP`).
  - `RuneForgeModal` con `CanvasGroup` transparente + `Frame("Surface")` interno luce limpio, editorial y legible (`COMMON 55%`, `RARE 30%`, `EPIC 12%`, `MYTHIC 3%`, barra visual `PITY 0/10`, `FORGE 5→1` probado en vivo `B 100→80 / I 0→4`).
  - *(Nota menor no bloqueante: dar un ligero margen horizontal adicional entre `B 100` y el rombo de `I` si un jugador acumula `999+` runas.)*
- **Auditoría técnica:**
  - `PlayerDataService.luau:56-60`: desempaquetado `existing.Data` con fallback legacy limpio y verificado (`unwrapOk = true`).
  - **Error `#19` registrado** en `kb/wiki/errores-conocidos.md` (`UIGradient` oscuro directo sobre `CanvasGroup` multiplica todos los hijos y los vuelve negros → usar siempre `CanvasGroup` transparente + `Surface` hijo).
  - Gate reproducido localmente: `python3 main.py --check` `4/4 [PASS]` y `python3 main.py --test` `78/78 OK`.
- **Siguiente paso:** Contrato ODD/TDD de **M6** emitido en estado ROJO (`docs/specs/m6-catalog-mastery-fusion.md`, `tests/test_req_m6_catalog.py`, `tests/luau/m6_catalog_mastery.spec.luau`, entrada `034`).

