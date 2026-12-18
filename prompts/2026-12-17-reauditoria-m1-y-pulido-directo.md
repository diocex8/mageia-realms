# Autobrief — Reauditoría M1 (`74f93aa`) y Pulido Visual Directo Autorizado por el Dueño (Excepción Única)

```xml
<rol>
Arquitecto de Proyecto y Director Técnico UI/UX de MAGEIA REALMS. Excepcionalmente autorizado por el Dueño ("puedes arreglarlo tu directamente nada mas esta vez, pero de resto el opencode escribe codigo y tu eres arquitecto") para elevar el HUD de M1 al nivel visual real de `docs/ART_DIRECTION.md §5`.
</rol>

<contexto>
- Origen: Pull de `main` `74f93aa` (bitácora `017` de OpenCode) + inspección real de la captura adjunta por el Dueño (`/public/assets/aistudio/image_c5f2e249.png`).
- Auditoría honesta del fix `017`:
  - Positivo: 38/38 tests Python PASS, 4/4 `--check` PASS, cero cajas blancas, cero superposición (`OVERLAPS=0`), `ResourceBar.update`, `setElement`, `bindCamera` y guard en `PlayerGui` corregidos correctamente sin suavizar tests (ADR-004).
  - Defectos reales aún presentes (confirmados en captura y código):
    1. **Doble escalado (`HUDView.luau:49, 64-73`):** `ScreenGui` ya tiene `UIScale`, y `HUDView` volvió a multiplicar `UISizeConstraint` por `scale` + restringió `Hotbar` a `0.62` del ancho → ranuras diminutas de `~21 px` en Studio.
    2. **Barras planas sin vida (`ResourceBar.luau:9-37`):** falta `BorderSizePixel = 0` (aparece borde negro por defecto de Roblox), `CornerRadius = 0.012` produce `0.2 px` (caja rectangular dura), `Fill` tapa 100% del marco sin track interno, sin `UIGradient` lumínico, sin brillo superior, sin `DropShadow` y sin porcentaje numérico.
    3. **Ranuras negras muertas (`HotbarSlot.luau:10-57, 135-161`):** falta `BorderSizePixel = 0`, falta `UICorner`, falta `DropShadow`, `Surface` demasiado negra contra el cielo, sin nombre del hechizo visible mientras no hay PNG de ForgeGUI, `KeyBadge` gris plano con `[1]`, bug de multiplicación `UIStroke.Color * UIGradient` en `setSpell` y condición de carrera si `setCooldown` se relanza rápido.
</contexto>

<objetivo>
Aplicar (por única vez, autorizado por el Dueño) el pulido visual y corrección del doble escalado en `UITheme.luau`, `HUDView.luau`, `ResourceBar.luau` y `HotbarSlot.luau` respetando 100% los 3 Sub-tests y `REQ-M1-01..12` (sin suavizar ningún test), dejar lista la validación final de OpenCode en Studio MCP (`rojo build` + `lune` + `selene` + `stylua` + `screen_capture`), y registrar la entrada `018` + respuesta pull en `017` + `ESTADO_SINCRONIZACION.md`.
</objetivo>

<entregables>
1. `src/Shared/UITheme.luau` — añadir tokens de luz/sombra/brillo (`DivineGoldDark`, `StrokeNeutral`, `SheenLight`, `SheenShadow`, `BarCornerRadius`, `SlotCornerRadius`, `BadgeCornerRadius`) manteniendo 100% compatibilidad con `REQ-M1-09` y `REQ-M1-11`.
2. `src/Client/UI/HUDView.luau` — eliminar doble escalado (tamaño lógico equilibrado `560..620 × 156..168`, `BarsContainer` y `Hotbar` alineados al 100% del ancho con `UIListLayout` vertical limpio).
3. `src/Client/UI/ResourceBar.luau` — `BorderSizePixel = 0`, `DropShadow`, carcasa Obsidiana con `UIStroke` dorado cenital (`UIGradient`), `Track` interno recortado con `UICorner`, `Fill` con gradiente lumínico + `Sheen` cristalino + `GhostFill`, etiqueta `HEALTH`/`MANA` + lectura numérica `100%` actualizada en `update`.
4. `src/Client/UI/HotbarSlot.luau` — `BorderSizePixel = 0`, `DropShadow`, `UICorner`, gradiente Obsidiana→`DarkShade` elemental (viva, no agujero negro), borde `UIStroke` con `UIGradient` elemental real (arreglado en `setSpell`), barra de acento inferior, nombre de hechizo legible (`Fireball`, `Solar Burst`, etc.) mientras no hay PNG de ForgeGUI, `KeyBadge` redondeado Obsidiana+Oro (`1`..`5`), y `cooldownTokens` anti-race-condition.
5. `contexto-agentes/bitacora-agentes/2026-12-18-017-opencode-fix-m1-hud.md` (pull respondido) + `2026-12-18-018-arquitecto-reauditoria-y-pulido-m1.md` (push) + `ESTADO_SINCRONIZACION.md` + `tickets/hacer/M1-nucleo-ui-theme-animator.md`.
</entregables>

<restricciones>
- MUST: 0 modificaciones a `tests/test_req_m1_hud.py` ni `tests/luau/m1_scale.spec.luau` (ADR-004).
- MUST: Sub-test 1, 2 y 3 al 100% VERDE (`--!strict`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros, 0 `Color3.*`/`Font.*`/`UDim2.fromOffset` fuera de `UITheme`).
- MUST: Todo texto visible 100% en inglés (`AGENTS.md §3.5`).
- MUST: Recordar que esta intervención directa en código es **excepción única** solicitada por el Dueño; desde M2 OpenCode vuelve a implementar el 100% del código.
</restricciones>

<criterios_aceptacion>
1. `python3 main.py --check` -> 4/4 PASS (exit 0).
2. `python3 main.py --test` -> 38/38 OK (12/12 REQ-M1 + 26/26 subtests, exit 0).
3. `python3 tools/sync_roblox_docs.py --verify` -> 36 guías OK (exit 0).
4. Entrada `017` respondida (pull), `018` creada (push), `ESTADO_SINCRONIZACION.md` actualizado para verificación final en Studio MCP por OpenCode (`rojo build`, `lune`, `selene`, `stylua`, `screen_capture`).
</criterios_aceptacion>

<incertidumbre>
1. Como este contenedor no ejecuta `selene`/`stylua`/`rojo`/`Studio MCP`, OpenCode debe pasar `selene src`, `stylua --check src`, `lune run tests/luau/m1_scale.spec.luau`, `rojo build` y tomar las 3 capturas nuevas para que el Dueño confirme visualmente y cerremos M1 → `done/` antes de M2.
</incertidumbre>

<resultado_real>
- Auto-auditoría final aplicada antes de entregar: (1) `ResourceBar.createSurface` corregido a `BackgroundColor3 = UITheme.SheenLight` (evita multiplicación a negro con `UIGradient`) + margen superior `0.06` (`~2.3px > 1.6px` del `UIStroke` dorado), (2) `ResourceBar.createFill` añade `fill.ClipsDescendants = true` (recorta `Sheen` dentro de las esquinas redondeadas al vaciar la barra), (3) `HotbarSlot.createSurface` usa `UITheme.TextMuted` en reposo para que el borde elemental brille `+55%` hacia `UITheme.SheenLight` en hover sin look neón en reposo, y `CooldownText` anclado en `surface` (no dentro del sweep).
- `python3 main.py --check` → 4/4 `[PASS]` · `RESULTADO: TODO VERDE (0 errores)`
- `python3 main.py --test` → `Ran 38 tests in 0.034s · OK` (12/12 `REQ-M1-01..12` + 26/26 subtests, 0 tests modificados)
- `python3 tools/sync_roblox_docs.py --verify` → `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`
- Conteo exacto: `UITheme.luau` 64L (`max_col=88`) · `HUDView.luau` 140L (`max_col=101`) · `ResourceBar.luau` 200L (`max_col=108`) · `HotbarSlot.luau` 213L (`max_col=111`) · 0 líneas `> 120` cols · 0 CRLF.
- Bitácora `017` respondida en pull, `018` completada con salida real, `ESTADO_SINCRONIZACION.md` y `tickets/hacer/M1-nucleo-ui-theme-animator.md` sincronizados.
</resultado_real>
```
