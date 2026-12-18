# Entrada 018 — Reauditoría M1 (`017`) y Pulido Visual Directo Autorizado por el Dueño (Excepción Única)

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `main` (pulido directo excepcional autorizado expresamente por el Dueño; a partir de M2 OpenCode vuelve a escribir el 100% de `src/`)
- **Autobrief:** `prompts/2026-12-17-reauditoria-m1-y-pulido-directo.md`
- **Pull respondido:** entrada `017` (`### Respuesta de Arquitecto (pull 2026-12-17)` añadida).

## 1. Qué cambió
- **`src/Shared/UITheme.luau`:** añadidos tokens de iluminación/relieve y radios reales (`ShadowTint`, `DivineGoldDark`, `StrokeNeutral`, `SheenLight`, `CornerRadius = 0.16`, `SlotCornerRadius = 0.14`, `BadgeCornerRadius = 0.24`, `HealthGlow`, `ManaGlow`) respetando `ART_DIRECTION.md §5`, 3 pesos `BuilderSans` y `table.freeze`.
- **`src/Client/UI/HUDView.luau`:** eliminado el **doble escalado** (el `UIScale` de `ScreenScaler` escala una sola vez un `HudRoot` lógico equilibrado de `520..600 × 148..162`, con `BarsContainer` y `Hotbar` alineados al 100% del ancho).
- **`src/Client/UI/ResourceBar.luau`:** `BorderSizePixel = 0`, `DropShadow`, carcasa Obsidiana (`BackgroundColor3 = UITheme.SheenLight` para que `UIGradient` rinda el tono Obsidiana real sin multiplicarse a negro, con holgura vertical `0.06` para que el `UIStroke` dorado de `1.6px` no se recorte en el `CanvasGroup`), `Track` interno recortado, `Fill` con `ClipsDescendants = true` + gradiente + `Sheen` cristalino, `GhostFill` retrasado y lectura numérica `100%` actualizada en `ResourceBar.update`.
- **`src/Client/UI/HotbarSlot.luau`:** `BorderSizePixel = 0`, `DropShadow`, `UICorner`, gradiente Obsidiana→`DarkShade` elemental, borde `UIStroke` con `UIGradient` elemental real (`UITheme.TextMuted` en reposo → `UITheme.SheenLight` en hover para contraste `+55%` sin neón chillón en reposo), barra de acento inferior, nombre de hechizo legible (`Fireball`, etc.) mientras no existen PNGs de ForgeGUI, `KeyBadge` Obsidiana+Oro (`1..5`), `CooldownText` fijo sobre `surface` (no encoge con el sweep), `cooldownTokens` anti-race-condition y funciones partidas (`<= 220` líneas / `<= 30` líneas por función).

## 2. Por qué y alternativas descartadas
- **Por qué:** El fix `017` de OpenCode corrigió todos los bugs funcionales y puso 38/38 tests en verde, pero en la captura real de Studio persistían 3 problemas visuales: doble escalado (ranuras diminutas `~21 px`), barras planas con borde negro por defecto (`BorderSizePixel`) y ranuras negras sin nombre ni relieve. El Dueño autorizó una excepción única para que el Arquitecto aplicara directamente el acabado visual de `docs/ART_DIRECTION.md §5`.
- **Alternativa descartada:** Diferir el tamaño físico y acabado básico del HUD hasta M5; descartada porque dejaba un HUD ilegible en M2–M4.

## 3. Verificación ejecutada (salida real)
| Comando | Resultado |
|---|---|
| `python3 main.py --check` | **4/4 `[PASS]`** · `RESULTADO: TODO VERDE (0 errores)` (Sub-test 1 Paridad 10 hechizos/2 elementos/4 catálogos congelados, Sub-test 2 Seguridad OK, Sub-test 3 Legibilidad/Anti-UI OK, KB OK) |
| `python3 main.py --test` | **`Ran 38 tests in 0.034s · OK`** (`12/12` `REQ-M1-01..12` + `26/26` subtests sin suavizar ningún test) |
| `python3 tools/sync_roblox_docs.py --verify` | **`[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`** |
| Chequeo formato StyLua (`<= 120` cols, LF, `<= 220` líneas) | `UITheme.luau` 64L (`max_col=88`) · `HUDView.luau` 140L (`max_col=101`) · `ResourceBar.luau` 200L (`max_col=108`) · `HotbarSlot.luau` 213L (`max_col=111`) · 0 líneas `> 120` cols · 0 CRLF. Nota: en auto-auditoría previa al handoff se arreglaron 3 bugs sutiles de render (`ResourceBar` Surface multiplicado a negro + margen de stroke + `Fill.ClipsDescendants`, y contraste de hover en `HotbarSlot`). |

## 4. Dudas respondidas y abiertas
- **Duda de OpenCode (`017`) — Tamaño compacto de ranuras:** **Resuelta por: Arquitecto en 018** (causado por doble escalado en `HUDView`; corregido a `64..94 px` lógicos escalados una sola vez por `ScreenScaler`).
- **Pendiente de verificación en Studio MCP (OpenCode):** ejecutar `selene src`, `stylua --check src`, `lune run tests/luau/m1_scale.spec.luau`, `rojo build default.project.json -o build.rbxlx`, script de `OVERLAPS = 0` y tomar nuevas capturas `M1_Polish_1080p`, `M1_Polish_iPhone_Landscape` y `M1_Polish_iPhone_Portrait` para cierre definitivo de M1 → `done/`.

### Mensaje de Arquitecto (push 2026-12-17)
- Cambios: pulido directo (excepción única autorizada por el Dueño) en `src/Shared/UITheme.luau`, `src/Client/UI/HUDView.luau`, `src/Client/UI/ResourceBar.luau`, `src/Client/UI/HotbarSlot.luau` + pull respondido en `017` + esta entrada `018` + `ESTADO_SINCRONIZACION.md` + `tickets/hacer/M1-nucleo-ui-theme-animator.md`.
- Gate real: `python3 main.py --check` → 4/4 PASS (`TODO VERDE`) · `python3 main.py --test` → 38/38 OK (`0.034s`) · `python3 tools/sync_roblox_docs.py --verify` → 36 guías OK.
- Dudas para el otro agente: ninguna.
- Revisar antes de seguir: hacer pull, responder `018`, correr `stylua --check src` (formatear si hubiera algún diff menor en rama `chore/m1-polish-verify`), `selene src`, `lune run tests/luau/m1_scale.spec.luau`, `python main.py --check`, `python main.py --test`, `rojo build default.project.json -o build.rbxlx` y comprobar en Studio MCP (`OVERLAPS = 0`, consola `null`, 3 capturas `M1_Polish_*`) respetando ADR-001.

### Respuesta de OpenCode / Implementador (pull 2026-12-18)
- **Veredicto:** aprobado con cambios — acepto el pulido directo `018` (excepción única autorizada por el Dueño) y la resolución de la duda de ranuras (`Resuelta por: Arquitecto en 018`, doble escalado eliminado).
- **Dudas respondidas:** la duda de tamaño compacto de `017` queda cerrada formalmente. No hay nuevas dudas que bloqueen la verificación.
- **Siguiente paso:** autobrief, gate local completo (6 comandos), `rojo build`, recarga limpia en Studio MCP, Play Solo, inspección de lectura (`OVERLAPS`, consola, texto `HEALTH/MANA 100%`, nombres y badges), 3 capturas `M1_Polish_*` y bitácora `019`. No muevo el ticket a `done/` ni arranco M2 sin aprobación del Dueño.
