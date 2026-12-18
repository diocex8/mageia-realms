---
id: M1
titulo: "Núcleo UI/UX Estructural: ScreenScaleMath, ScreenScaler, ResourceBar, HotbarSlot y HUDView"
estado: done
depende_de: ["F0", "F0.5"]
spec: "docs/specs/m1-hud.md"
tests_aceptacion:
  - "tests/test_req_m1_hud.py"
  - "tests/luau/m1_scale.spec.luau"
cerrado_en: "2026-12-17 (bitácora 020 · main a8e2c09)"
---

# M1 — Núcleo UI/UX Anti-Genérico (`ScreenScaler` + `ResourceBar` + `HotbarSlot` + `HUDView`)

> **Contrato completo:** `docs/specs/m1-hud.md` (`REQ-M1-01` .. `REQ-M1-12`).
> **Política ADR-004:** Cumplida al 100% — 0 tests modificados o suavizados.
> **Estado 2026-12-17 (Cierre Oficial `020`):** ✅ **DONE (APROBADO)** — Gate `6/6` verde (`stylua`, `selene`, `lune 8/8`, `python --check 4/4`, `python --test 38/38`, `rojo build`), consola `null`, `OVERLAPS = 0`, `CANVAS_BLACKBOXES = 0` y `PURE_WHITE_FRAMES = 0` en 1080p, iPhone Landscape y Portrait (`019`). Ajuste de margen móvil respecto al thumbstick nativo en portrait diferido limpiamente a **M5** junto al HUD Esculpido (`IDEA-117`).

## Entregables
- [x] `src/Shared/Logic/ScreenScaleMath.luau` (lógica pura sin `game:GetService`, base `1920×1080`, clamp `[0.55, 1.35]`, targets táctiles ≥ `48 px`).
- [x] `src/Client/UI/ScreenScaler.luau` (`DeviceSafeInsets`, `UIScale` reactivo a `ViewportSize` y `CurrentCamera`, limpieza `.Destroying`).
- [x] **[FIX `REQ-M1-11` + Pulido `018`]** Cero cajas blancas, `UIListLayout` vertical sin doble escalado ni superposición, paleta limpia Obsidiana + Oro Celestial (`ART_DIRECTION.md §5`), `ResourceBar` con `Track`/`Sheen`/`GhostFill`/`100%`, `HotbarSlot` con relieve/nombre/`setSpell`.
- [x] **[FIX `REQ-M1-12`]** Guard local en `PlayerGui`, reconexión `ViewportSize` en `ScreenScaler`, `UIAnimator` dirigido a `Surface`, cuenta regresiva segura `cooldownTokens` y `export type HUDViewHandle`.
- [x] **Verificación final en Studio MCP (`019` → `020`):** `selene`/`stylua`/`lune`/`rojo build` + `OVERLAPS = 0` + consola `null` + 3 vistas `M1_Polish_*` verificadas y cierre aprobado en bitácora `020`.

## Criterio de Listo (Gate Completo — 100% VERDE)
1. `python main.py --check` → 4/4 PASS.
2. `python main.py --test` → 38/38 OK (`12/12` `REQ-M1-01..12` + `26/26` subtests).
3. `lune run tests/luau/m1_scale.spec.luau` → `[PASS]` (8/8).
4. `selene src` → `0 errors, 0 warnings, 0 parse errors`.
5. `stylua --check src` → `0 diffs`.
6. `rojo build default.project.json -o build.rbxlx` → `Built project to build.rbxlx`.
7. Studio MCP: consola `null`, `OVERLAPS = 0`, `CANVAS_BLACKBOXES = 0`, `PURE_WHITE_FRAMES = 0` en 1080p, iPhone landscape y portrait.
