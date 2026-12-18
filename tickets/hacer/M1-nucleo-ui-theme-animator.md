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

> **Contrato completo:** `docs/specs/m1-hud.md` (`REQ-M1-01` .. `REQ-M1-10`).
> **Política ADR-004:** Prohibido suavizar `tests/test_req_m1_hud.py` o `tests/luau/m1_scale.spec.luau`. Si falla 1 requerimiento, la entrega se rechaza y se corrige/rehace.
> **Estado 2026-12-18:** implementado al 100% en `feat/m1-nucleo-ui` (36/36 tests, 8/8 Lune, gate y Studio MCP verdes). **Pendiente de auditoría del Arquitecto antes de merge a `main`**. Ver bitácora `015`.

## Entregables
- [x] `src/Shared/Logic/ScreenScaleMath.luau` (lógica pura sin `game:GetService`, base `1920×1080`, clamp `[0.55, 1.35]`, targets táctiles ≥ `48 px`).
- [x] `src/Client/UI/ScreenScaler.luau` (`DeviceSafeInsets`, `UIScale` reactivo a `ViewportSize`, limpieza `.Destroying`).
- [x] `src/Client/UI/ResourceBar.luau` (barra líquida en `CanvasGroup` con `UIGradient`, `GhostFill`, `TextScaled`, `UIPadding`).
- [x] `src/Client/UI/HotbarSlot.luau` (ranura 1:1 en 3 capas, icono desde `AssetManifest.iconFor`, contador numérico en décimas `%.1f` para daltonismo, `ClipsDescendants = false` para tecla).
- [x] `src/Client/UI/HUDView.luau` (2 barras + 5 ranuras en `UIListLayout` con API reactiva completa).
- [x] Ajustes de `src/Shared/UIAnimator.luau` (`isHovered` touch-safe, `animateCooldownSweep` → `UDim2.fromScale(1, 0)`, `pulseReady`, `shakeRejected`, `tweenBarFill`) y `src/Shared/UITheme.luau` (3 pesos tipográficos + `HealthFill`/`ManaFill`/`GhostFill`).
- [x] `src/Client/Init.client.luau` montando `ScreenScaler` + `HUDView` en `"MageiaRealmsHUD"`.

## Criterio de Listo (Gate Completo)
1. `python main.py --check` → 4/4 PASS.
2. `python main.py --test` → 100% OK (incluidos los 10 tests `REQ-M1-*`).
3. `lune run tests/luau/m1_scale.spec.luau` → `[PASS]`.
4. `selene src` → 0 errors / 0 warnings.
5. `stylua --check src` → sin diffs.
6. `rojo build default.project.json -o build.rbxlx` → exit 0.
