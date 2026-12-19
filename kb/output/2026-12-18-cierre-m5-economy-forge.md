# Entregable de Cierre — M5 (`Persistencia, Economía Dual, Drops, Rune Forge y Quests`)

- **Fecha:** 2026-12-18
- **Commits cerrados en `main`:** `406574a` (`feat/m5-persistence-economy-forge`) + `096adfd` (`fix/m5-ui-dock-y-datastore`)
- **Bitácoras:** `030` (contrato), `032` (implementación inicial), `033` (hotfix visual Reference-First + fix `existing.Data`), `034` (cierre y apertura M6)
- **Ticket:** `tickets/done/M5-persistencia-economia-forge-y-quests.md`
- **Evidencia visual aprobada:** `assets_src/exports/ref_m5_ui_concepts.png` y `assets_src/exports/preview_m5_hud_dock.png` (captura real Play Solo Studio MCP)

## 1. Resumen de Entregables Verificados (`10` módulos `src/`)
| Capa | Módulo | Líneas | Resultado Auditoría |
|---|---|---:|---|
| Shared Pure | `src/Shared/Logic/ProfileSchema.luau` | 214 | ✅ `--!strict`, `0` servicios, `table.freeze`, `migrate` anti-NaN |
| Shared Pure | `src/Shared/Logic/EconomyForgeMath.luau` | 154 | ✅ `5→1`, `RELIC_ROLL_ODDS` suma `1.0`, Pity `10`, `±10%`, Fail-Forward, Anti-AFK |
| Server | `src/Server/PlayerDataService.luau` | 220 | ✅ Único `DataStoreService` (`ADR-005`), `UpdateAsync` + unwrap `existing.Data` (`unwrapOk = true`), fail-closed, `BindToClose` |
| Server | `src/Server/ArenaDropService.luau` | 210 | ✅ `Workspace/Drops`, TTL `30 s`, distancia `<= 14 studs`, anti-doble-claim, anti-AFK |
| Server | `src/Server/RuneForgeService.luau` | 142 | ✅ `RuneForgeRequest` (`5→1`) + `RelicRollRequest` (Pity, `±10%`, Traits/Auras) |
| Server | `src/Server/QuestService.luau` | 221 | ✅ Fail-Forward Daily/Weekly Quests + Login Streaks diarios |
| Client UI | `src/Client/UI/EconomyDockView.luau` | 215 | ✅ Rediseño `Variant A` Top-Right (`CurrencyStrip` + `ActionRail`), `0` esquinas cápsula |
| Client UI | `src/Client/UI/RuneForgeModal.luau` | 203 | ✅ `CanvasGroup → Surface` (Error `#19` evitado), 4 tarjetas rareza, barra Pity visual |
| Server Init | `src/Server/Init.server.luau` | 64 | ✅ `15/15` remotos vía `ensureRemote`, arranque ordenado |
| Client Init | `src/Client/Init.client.luau` | 37 | ✅ Guard `MageiaRealmsHUD` + montaje Dock/Modal |

## 2. Lecciones Promovidas a `kb/wiki/errores-conocidos.md`
- **Error `#17`:** Prohibido `UICorner` en `Scale` alto sobre paneles/modales y `TextScaled` sin `UITextSizeConstraint`.
- **Error `#18`:** Desempaquetar siempre `existing.Data` en `UpdateAsync` con wrapper de Session-Lock.
- **Error `#19`:** Jamás aplicar `UIGradient` oscuro directamente sobre `CanvasGroup` (usar `CanvasGroup` transparente + `Frame("Surface")` interno).

## 3. Gate Verificado
- `stylua 0`, `selene 0/0/0`, Lune `48/48`, `python3 main.py --check 4/4 [PASS]`, `python3 main.py --test 78/78 OK`, `rojo build EXIT 0`, Play Solo Studio MCP consola vacía + `FORGE 5→1` en vivo (`B 100→80`, `I 0→4`).
