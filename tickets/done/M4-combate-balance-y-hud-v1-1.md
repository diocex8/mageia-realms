---
id: M4
titulo: "Profundidad de Combate (M1, Evasive, Soft-Lock, Slide), Balance Real (TTK/±10%) e Integración HUD Esculpido v1.1"
estado: done
depende_de: ["M3"]
spec: "docs/specs/m4-combat-balance-hud.md"
tests_aceptacion:
  - "tests/test_req_m4_combat_hud.py"
  - "tests/luau/m4_balance.spec.luau"
cerrado_en: "2026-12-18 (commit fae1a70 · bitácora 029/030)"
---

# M4 — Profundidad de Combate, Balance Real (`TTK`/`±10%`) y HUD Esculpido v1.1 en Studio

> **Contrato completo:** `docs/specs/m4-combat-balance-hud.md` (`REQ-M4-01` .. `REQ-M4-10`).
> **Política ADR-004:** Cumplida al 100% (`0` ediciones a `tests/*`).

## Entregables Código (`src/` — Rama `feat/m4-combat-balance-hud`, commit `fae1a70`)
- [x] `src/Shared/Logic/CombatBalanceMath.luau`: pura en Lune (M1 3 tiempos, Evasive usable bajo `Stun`, Air Mana-Step, Soft-Lock acotado, validador Keybinds IAS, `TTK`/`±10%`, `computeRemainingCooldown` anti-deriva).
- [x] `src/Shared/AssetManifest.luau`: tablas congeladas `UI` (6 PNGs v1.1), `VFXMeshes` (6 `.fbx` M3) y `SliceCenters` (`Rect.new(142, 84, 882, 172)` y `Rect.new(134, 134, 378, 378)`).
- [x] `src/Server/CombatDepthService.luau`: M1 (`BasicAttackRequest`), Evasive (`EvasiveRequest`, `12 s` CD, `0.45 s` i-frames, limpia `Stun`), `Players.RespawnTime = 2.0`, limpieza por `UserId`.
- [x] `src/Server/TrainingDummyService.luau`: DPS Dummies autoritativos en Dojo (`recordHit`, `getStats`, ventana `Stun`, `DummyTelemetrySync`).
- [x] `src/Client/UI/RelicSkinDecorator.luau` + conexión en `ResourceBar.luau` / `HotbarSlot.luau`: 9-Slice limpio + 3 `DividerTick` independientes (`0.25/0.50/0.75`) + `RelicCrest`, con fallback limpio sin cajas blancas si ID es `"rbxassetid://0"`.
- [x] `src/Client/UI/LoadingScreen.luau`: pantalla de carga original **`Astrolabe Awakening` v1.2** (anillos giratorios, 4 nodos `Fire`/`Water`/`Wind`/`Lightning` en `25/50/75/100%`, lore-tip en inglés).
- [x] `src/Client/UI/DojoDebugOverlay.luau` + `src/Client/ImpactJuiceController.luau`: overlay DPS + barra `Stun` + toggle Hitboxes (`IDEA-108`) e *Impact Frame* `ColorCorrectionEffect` `0.05 s` + cráter pooled (`IDEA-104`).
- [x] `src/Server/Init.server.luau` + `src/Client/Init.client.luau`: 9 remotos en total + montaje completo preservando guard `MageiaRealmsHUD`.

## Bloque 3D Paralelo (`assets_src/` — Transferido a seguimiento paralelo en `M6`)
- [ ] *(En ejecución paralela en rama `feat/m6-vfx-water-wind-blender`, no bloqueó cierre `src/` de M4)* 6 Mesh VFX optimizados de `Water` + `Wind` (`< 12,000` tris total, `0` ngons, `UV [0..1]`, `0` `*.blend1`) + `water_wind_vfx_pack.blend` + `preview_vfx_water_wind.png`.

## Dependencia opcional del Dueño (NO bloqueó cierre de M4)
- [ ] Subir los 6 PNGs aprobados (`assets_src/exports/`) y 6 `.fbx` M3 (`assets_src/exports/vfx/`) a Creator Dashboard para sustituir `"rbxassetid://0"` por IDs reales en `AssetManifest.luau`.

## Criterio de Listo (Gate Completo Verificado en `029` y `030`)
- [x] `stylua --check src` → 0 diffs · `selene src` → 0/0/0.
- [x] `lune` M1 (`8/8`) + M2 (`10/10`) + M3 (`10/10`) + M4 (`10/10`) = **`38/38`**.
- [x] `python main.py --check` → `4/4 [PASS]` · `python main.py --test` → **`68/68 OK`**.
- [x] `rojo build default.project.json -o build.rbxlx` → exit 0 + Play Solo Studio MCP consola vacía (`RespawnTime = 2`, 9 remotos, `whiteBoxes = []`).
