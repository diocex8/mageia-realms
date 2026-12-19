---
id: M3
titulo: "Vertical Slice Jugable: Arcane Flow, Fire + Lightning en 4 Fases VFX/Audio, Surge Boons y Mesh VFX Blender"
estado: hacer
depende_de: ["M2"]
spec: "docs/specs/m3-vertical-slice.md"
tests_aceptacion:
  - "tests/test_req_m3_slice.py"
  - "tests/luau/m3_slice.spec.luau"
---

# M3 — Vertical Slice Jugable + *Game Feel* (*Arcane Flow* + *Surge Boons* + Mesh VFX)

> **Contrato completo:** `docs/specs/m3-vertical-slice.md` (`REQ-M3-01` .. `REQ-M3-10`).
> **Política ADR-004:** Prohibido modificar o suavizar `tests/test_req_m3_slice.py` o `tests/luau/m3_slice.spec.luau`.

## Entregables Código (`src/` — OpenCode en rama `feat/m3-vertical-slice`)
- [ ] `src/Shared/Logic/ArcaneFlowMath.luau` (puro en Lune: `computePitch`, `computeShakeIntensity`, `canTriggerManaStep`, `pickSurgeBoons`, `table.freeze`).
- [ ] `src/Client/AudioController.luau` (`ElementVFXProfile`, `AssetManifest`, `PlaybackSpeed` `±8%`, `.Destroying`, 0 IDs hardcodeados).
- [ ] `src/Client/VFXController.luau` (4 fases `Windup`/`Release`/`Travel`/`Impact`, `Highlight`, `CameraShake`, object pool, `ReplicateSpellVFX`, `.Destroying`, 0 `Color3` literal).
- [ ] `src/Client/InputController.luau` (`ContextActionService` `1..5` + `Q` + `F`, predicción `CombatRules`/`ArcaneFlowMath`, `CastSpellRequest`, `CombatStateSync`, `UnbindAction` + `.Destroying`).
- [ ] `src/Client/Init.client.luau` (monta `ScreenScaler`, `HUDView`, `VFXController` e `InputController` conservando guard `MageiaRealmsHUD`).
- [ ] `src/Server/SurgeBoonService.luau` + `src/Server/Init.server.luau` (prototipo *Arcane Surge Boons* bloqueado en `Ranked`, tope `<= 1.25`, anti-exploit, `SurgeBoonOffer`/`SurgeBoonSelect`).

## Entregables Arte 3D (`assets_src/` — Antigravity Pro + Blender 3.6 LTS en rama `feat/m3-vfx-meshes-blender`)
- [x] **APROBADO (`026`):** 6 Mesh VFX optimizados en `assets_src/exports/vfx/` (`4,120 / 12,000` tris total, `<= 1,044` tris/mesh, UV `[0..1]`, `0` ngons, `0` `*.blend1` en `vfx/`): `fire_projectile_cone.fbx`, `fire_impact_ring.fbx`, `fire_pillar_crown.fbx`, `lightning_bolt_arc.fbx`, `lightning_impact_star.fbx`, `lightning_static_ring.fbx` + `m3_vfx_pack.blend` + `preview_m3_vfx_pack.png`.

## Criterio de Listo (Gate Completo)
- [ ] `stylua --check src` → 0 diffs.
- [ ] `selene src` → 0 errors / 0 warnings.
- [ ] `lune` M1 (`8/8`) + M2 (`10/10`) + M3 (`10/10`).
- [ ] `python main.py --check` → `4/4 [PASS]`.
- [ ] `python main.py --test` → `58/58 OK` (48 previos + 10 `REQ-M3-01..10`).
- [ ] `rojo build default.project.json -o build.rbxlx` → exit 0 + Play Solo Studio MCP consola `null`.
- [x] Auditoría visual/técnica de `preview_m3_vfx_pack.png` + conteo de triángulos `<= 2,500` por mesh (`4,120 / 12,000` tris — `026` aprobado).
