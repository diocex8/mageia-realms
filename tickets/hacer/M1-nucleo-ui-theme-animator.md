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
> **Estado 2026-12-17 (Auditoría 016):** 🔴 **RECHAZADO** — `REQ-M1-01..10` pasaron, pero la auditoría detectó cajas blancas de `CanvasGroup`, superposición `Hotbar`/`ManaBar`, `ResourceBar.update` roto (`FindFirstChild("Fill")` superficial), `HUDView.setElement` sin efecto, `UIStroke` negro en `TextButton` invisible y mutación de `ReplicatedStorage` en `Init.client`. Corrección obligatoria en **`fix/m1-hud-layout-y-funcional`** hasta pasar **12/12 `REQ-M1-*`**. Ver bitácora `016`.

## Entregables
- [x] `src/Shared/Logic/ScreenScaleMath.luau` (lógica pura sin `game:GetService`, base `1920×1080`, clamp `[0.55, 1.35]`, targets táctiles ≥ `48 px`).
- [x] `src/Client/UI/ScreenScaler.luau` (`DeviceSafeInsets`, `UIScale` reactivo a `ViewportSize`, limpieza `.Destroying`).
- [ ] **[FIX `REQ-M1-11`]** Cero cajas blancas (`BackgroundTransparency = 1` en todos los `CanvasGroup`), `UIListLayout` vertical sin superposición (0 colisiones `AbsoluteRect` en Studio MCP), paleta limpia **Obsidiana + Oro Celestial (`DivineGold`, `RunicCrystal`)** de `docs/ART_DIRECTION.md §5`, `ResourceBar.update` recursivo + `GhostFill` animado, `HUDView.setElement` actualizando realmente las 5 ranuras.
- [ ] **[FIX `REQ-M1-12`]** Guard local en `PlayerGui` (sin mutar `ReplicatedStorage`), reconexión `ViewportSize` en `ScreenScaler` al cambiar `CurrentCamera`, `UIAnimator` dirigido a `Surface` (sin `UIStroke` negro en `TextButton` invisible y compatible con `UIListLayout`), cuenta regresiva real `%.1fs` hasta limpiar texto y `export type HUDViewHandle` sin `: table`.

## Criterio de Listo (Gate Completo)
1. `python main.py --check` → 4/4 PASS.
2. `python main.py --test` → 100% OK (incluidos **12/12** tests `REQ-M1-01..12`).
3. `lune run tests/luau/m1_scale.spec.luau` → `[PASS]` (8/8).
4. `selene src` → 0 errors / 0 warnings.
5. `stylua --check src` → sin diffs.
6. `rojo build default.project.json -o build.rbxlx` → exit 0.
7. Studio MCP: consola `null`, **0 colisiones `AbsolutePosition`/`AbsoluteSize`**, y `screen_capture` limpia (Obsidiana + Oro Celestial) en 1080p, iPhone landscape y portrait.
