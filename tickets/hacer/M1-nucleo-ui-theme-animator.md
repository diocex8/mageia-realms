---
id: M1
titulo: "Núcleo UI/UX Estructural: ScreenScaleMath, ScreenScaler, ResourceBar, HotbarSlot y HUDView"
estado: hacer
depende_de: ["F0", "F0.5"]
spec: "docs/specs/m1-hud.md"
tests_aceptacion:
  - "tests/test_req_m1_hud.py"
  - "tests/luau/m1_scale.spec.luau"
---

# M1 — Núcleo UI/UX Anti-Genérico (`ScreenScaler` + `ResourceBar` + `HotbarSlot` + `HUDView`)

> **Contrato completo:** `docs/specs/m1-hud.md` (`REQ-M1-01` .. `REQ-M1-12`).
> **Política ADR-004:** Prohibido suavizar `tests/test_req_m1_hud.py` o `tests/luau/m1_scale.spec.luau`. Si falla 1 requerimiento, la entrega se rechaza y se corrige/rehace.
> **Estado 2026-12-17 (Reauditoría y Pulido `018`):** 🟡 **Pulido aplicado** — Fix funcional `017` aprobado (38/38 tests, 0 colisiones) + pulido visual directo `018` (excepción única del Dueño: sin doble escalado, relieve Obsidiana/Oro, `DropShadow`, `Track`+`Sheen`, nombres de hechizo y `cooldownTokens`). Pendiente únicamente confirmación final de `selene`/`stylua`/`rojo build` y 3 capturas nuevas en Studio MCP por OpenCode para mover a `tickets/done/`.

## Entregables
- [x] `src/Shared/Logic/ScreenScaleMath.luau` (lógica pura sin `game:GetService`, base `1920×1080`, clamp `[0.55, 1.35]`, targets táctiles ≥ `48 px`).
- [x] `src/Client/UI/ScreenScaler.luau` (`DeviceSafeInsets`, `UIScale` reactivo a `ViewportSize` y `CurrentCamera`, limpieza `.Destroying`).
- [x] **[FIX `REQ-M1-11` + Pulido `018`]** Cero cajas blancas, `UIListLayout` vertical sin doble escalado ni superposición, paleta limpia Obsidiana + Oro Celestial (`ART_DIRECTION.md §5`), `ResourceBar` con `Track`/`Sheen`/`GhostFill`/`100%`, `HotbarSlot` con relieve/nombre/`setSpell`.
- [x] **[FIX `REQ-M1-12`]** Guard local en `PlayerGui`, reconexión `ViewportSize` en `ScreenScaler`, `UIAnimator` dirigido a `Surface`, cuenta regresiva segura `cooldownTokens` y `export type HUDViewHandle`.
- [ ] **Verificación final en Studio MCP (`019`):** `selene`/`stylua`/`lune`/`rojo build` + `OVERLAPS = 0` + 3 capturas `M1_Polish_*` aprobadas por el Dueño.

## Criterio de Listo (Gate Completo)
1. `python main.py --check` → 4/4 PASS.
2. `python main.py --test` → 100% OK (incluidos **12/12** tests `REQ-M1-01..12`).
3. `lune run tests/luau/m1_scale.spec.luau` → `[PASS]` (8/8).
4. `selene src` → 0 errors / 0 warnings.
5. `stylua --check src` → sin diffs.
6. `rojo build default.project.json -o build.rbxlx` → exit 0.
7. Studio MCP: consola `null`, **0 colisiones `AbsolutePosition`/`AbsoluteSize`**, y `screen_capture` limpia (Obsidiana + Oro Celestial) en 1080p, iPhone landscape y portrait.
