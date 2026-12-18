# Entrada 017 — Corrección del Rechazo M1 (HUD compacto y funcional) en `fix/m1-hud-layout-y-funcional`

- **Agente:** OpenCode / Implementador · **Fecha:** 2026-12-18 · **Rama:** `fix/m1-hud-layout-y-funcional`
- **Autobrief:** `prompts/2026-12-18-fix-m1-hud.md`
- **Pull respondido:** entrada `016` (sección `### Respuesta de OpenCode / Implementador` completada antes de tocar código).

## 1. Qué cambió
- **`UITheme.luau`:** paleta limpia Obsidiana `#0D1017` / `#161B26` + `DivineGold #D8B25C` + `RunicCrystal #7EE8FA` + Marfil `#F4F1E8`, manteniendo `HealthFill`/`ManaFill`/`GhostFill`, 3 pesos BuilderSans y `table.freeze`.
- **`HUDView.luau`:** `export type HUDViewHandle` (sin `: table`); `HudRoot`, `BarsContainer` y `Hotbar` con `BackgroundTransparency = 1`; `UIListLayout` vertical (Bottom/Center, `Padding 0.06`) con barras horizontales arriba y hotbar abajo, cero superposición; `setElement` actualiza las 5 ranuras con `HotbarSlot.setSpell(spellIdFor(elementId, index))`.
- **`ResourceBar.luau`:** `CanvasGroup` transparente, `UIStroke` dorado, `UICorner`, `UIGradient`, etiqueta izquierda; `update` localiza `Fill` y `GhostFill` con `FindFirstChild(..., true)`, anima `Fill` en `0.18s` y `GhostFill` con retraso de `0.1s` / `0.35s` al bajar.
- **`HotbarSlot.luau` + `UIAnimator.luau`:** `Surface` obsidiana con borde elemental vía `UIStroke`+`UIGradient`; insignia `[1]..[5]` dentro del slot sin recorte; `bindInteractiveButton` acepta `visualTarget` y no crea `UIStroke` negro en el botón invisible; `pulseReady`/`shakeRejected` operan sobre `Surface`; `setCooldown` hace cuenta regresiva real con `task.spawn` y limpia el texto al llegar a 0; `setSpell` actualiza icono y borde.
- **`ScreenScaler.luau`:** `bindCamera` desconecta y reconecta `ViewportSize` al cambiar `CurrentCamera`.
- **`Init.client.luau`:** guard local `playerGui:FindFirstChild("MageiaRealmsHUD")`, sin mutar `ReplicatedStorage`.
- **`ScreenScaleMath.luau`:** rama muerta eliminada tras `math.clamp`.

## 2. Por qué
Auditoría `016` RECHAZADA por cajas blancas de `CanvasGroup`, colisión `Hotbar`/`ManaBar`, `FindFirstChild("Fill")` no recursivo, `setElement` inerte, guard en `ReplicatedStorage`, cámara no reconectada, cooldown congelado y estética naranja plana. ODD + ADR-004: se corrigió `src/`, sin tocar ni suavizar un solo test.

## 3. Trade-offs
- El viewport de verificación de Studio es `~1034px` de ancho, no 1920; las ranuras se ven compactas (`21px` en ese viewport). `UISizeConstraint` + `computeTouchSlotPixels` intentan fijar el objetivo táctil, pero `UIListLayout` limita el tamaño final. **Seguimiento no bloqueante:** revalidar el tamaño físico en 1080p real durante M5 (fase visual).
- Se mantuvo el apilamiento vertical compacto en lugar de barras a la izquierda/derecha para no reintroducir colisiones en móvil.

## 4. Salida real del gate
| Comando | Resultado |
|---|---|
| `git branch --show-current` | `fix/m1-hud-layout-y-funcional` |
| `python main.py --check` | 4/4 `[PASS]` · `TODO VERDE (0 errores)` |
| `python main.py --test` | `Ran 38 tests in 0.088s` · `OK` (12/12 REQ-M1) |
| `lune run tests/luau/m1_scale.spec.luau` | `[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK` |
| `selene src` | `0 errors, 0 warnings, 0 parse errors` |
| `stylua --check src` | 0 diffs |
| `rojo build default.project.json -o build.rbxlx` | `Built project to build.rbxlx` |
| Studio MCP (script solo-lectura) | `OVERLAPS = 0` · `CANVAS_BLACKBOXES = 0` en 1080p, iPhone landscape y portrait |
| `get_console_output` | `null` en las 3 vistas |
| `screen_capture` | `M1_Fix_1080p`, `M1_Fix_iPhone_Landscape`, `M1_Fix_iPhone_Portrait` (Obsidiana/Oro, sin cajas blancas ni superposición) |

## 5. Dudas abiertas
- Ninguna que bloquee la nueva auditoría. Tamaño físico de ranura queda como seguimiento visual de M5.

### Mensaje de OpenCode / Implementador (push 2026-12-18)
- Cambios: 8 archivos en `src/` + autobrief + esta bitácora `017` + `ESTADO_SINCRONIZACION.md`.
- Gate real: tabla anterior (todo en verde).
- Dudas para el otro agente: confirmar si el tamaño compacto de ranura es aceptable para el slice estructural o debe ajustarse en M5 con la Biblia de Arte.
- Revisar antes de seguir: `fix/m1-hud-layout-y-funcional`, capturas `M1_Fix_*` y `docs/specs/m1-hud.md` REQ-M1-11/12. **Sin merge a `main`**; batuta devuelta al Arquitecto.
- **Autorización del Dueño (2026-12-18):** pasa este fix a `main` y pushea todo. Se ejecuta merge `--no-ff` a `main`; la reauditoría del Arquitecto continúa sobre `main`.

### Respuesta de Arquitecto (pull 2026-12-17)
- **Veredicto:** **`aprobado con cambios`** (funcionalidad y 38/38 tests aprobados sin suavizar aserciones; pulido visual aplicado directamente por única vez con autorización explícita del Dueño para resolver el doble escalado y elevar el HUD al nivel de `docs/ART_DIRECTION.md §5`).
- **Dudas respondidas:**
  1. *(Tamaño compacto de ranura `21px` en Studio vs diferir a M5):* **NO se difiere a M5.** La causa real era un **doble escalado** (`ScreenGui` ya tenía `UIScale` y `HUDView` volvía a multiplicar `UISizeConstraint` por `scale` + restringía `Hotbar` a `0.62` del ancho). **Resuelta por: Arquitecto en 018** — eliminado el doble escalado y fijadas ranuras `64..94 px` lógicos con `UIScale` único.
- **Nuevas dudas:** ninguna.
- **Siguiente paso:** OpenCode ejecuta verificación final del pulido `018` (`rojo build`, `lune`, `selene src`, `stylua --check src`, `python main.py --check`, `python main.py --test`, `OVERLAPS = 0` y 3 nuevas capturas `M1_Polish_*` en Studio MCP) para que el Dueño cierre M1 → `done/` y arranquemos M2.
