---
tipo: output
estado: final
tema: [m1, cierre, hud, gate, studio-mcp]
fuente: "Cierre de implementación M1 en feat/m1-nucleo-ui (2026-12-18)"
creado: 2026-12-18
validado: 2026-12-18
---

# Entregable — M1 Núcleo UI/UX Estructural (2026-12-18)

> **Resultado en 1 línea:** M1 implementado en `feat/m1-nucleo-ui` con 10/10 REQ verdes, 8/8 Lune, gate Rokit/Python verde y HUD visible en Studio desktop + móvil sin errores de consola; pendiente de auditoría del Arquitecto antes de merge.

## Contexto
Contrato: `docs/specs/m1-hud.md` (REQ-M1-01..10), ADR-004 (tests inmodificables), ADR-006 (`AuthorityMode=Automatic`, lógica pura para Lune), regla 100% inglés visible (`AGENTS.md §3.5`) y Regla de Oro ADR-001.

## Contenido y archivos entregados
- `src/Shared/Logic/ScreenScaleMath.luau` — matemática pura (base 1920×1080, clamp [0.55,1.35], targets ≥48px, anti-NaN/huge/cero, `table.freeze`).
- `src/Client/UI/ScreenScaler.luau` — DeviceSafeInsets, UIScale, ViewportSize/CurrentCamera, limpieza `.Destroying`.
- `src/Client/UI/ResourceBar.luau` — CanvasGroup + GhostFill + UIGradient + UIPadding + etiquetas Health/Mana.
- `src/Client/UI/HotbarSlot.luau` — 5 ranuras 1:1, insignias `[1]..[5]`, cooldown `%.1fs`, UIAnimator completo, limpieza.
- `src/Client/UI/HUDView.luau` — 2 barras + 5 slots + UIListLayout, API reactiva.
- `src/Client/Init.client.luau` — bootstrap idempotente del HUD.
- `src/Shared/UITheme.luau` — 3 pesos BuilderSans + HealthFill/ManaFill/GhostFill.
- `src/Shared/UIAnimator.luau` — isHovered touch-safe, sweep a `UDim2.fromScale(1,0)`, `pulseReady`, `shakeRejected`, `tweenBarFill`, `openModal`.
- Ajustes de robustez en `src/Server/Init.server.luau` y `src/Server/SpellRequestService.luau`.

## Hechos verificables
| Hecho | Evidencia |
|---|---|
| Branch correcta | `git branch --show-current` → `feat/m1-nucleo-ui` |
| Suite completa | `python main.py --test` → `Ran 36 tests in 0.090s` · `OK` |
| Gate Python | `python main.py --check` → 4/4 `[PASS]` · `TODO VERDE (0 errores)` |
| Lune | `[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK` |
| Selene | `0 errors, 0 warnings, 0 parse errors` |
| StyLua | `--check src` sin diffs |
| Rojo | `Built project to build.rbxlx` |
| Studio MCP | `get_console_output` → `null` en 1080p, iPhone 17 Pro landscape y portrait; `screen_capture` → HUD legible en 3 vistas |

## Impacto / próximos pasos
- Batuta devuelta al Arquitecto para revisión de aceptación en `feat/m1-nucleo-ui`. **No se hizo merge a `main`.**
- M2(arranque) depende de aprobación: motor de combate + catálogo V1 `Fire/Water/Wind/Lightning`.
- Arte definitivo y moodboard siguen pendientes del Dueño (`docs/ART_DIRECTION.md`).
