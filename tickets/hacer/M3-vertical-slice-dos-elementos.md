---
id: M3
titulo: "Vertical Slice Jugable: Arcane Flow, Fire + Lightning en 4 Fases VFX/Audio, Surge Boons y Mesh VFX Blender"
estado: en_progreso
depende_de: ["M2"]
spec: "docs/specs/m3-vertical-slice.md"
tests_aceptacion:
  - "tests/test_req_m3_slice.py"
  - "tests/luau/m3_slice.spec.luau"
reabierto_en: "2026-12-19 (faltan Mesh VFX volumétricos conectados, SFX reales y UI/efecto real de Surge Boons)"
---

# M3 — Vertical Slice Jugable + *Game Feel* (*Arcane Flow* + *Surge Boons* + Mesh VFX) — `EN PROGRESO`

> **Contrato:** `docs/specs/m3-vertical-slice.md` (`REQ-M3-01` .. `REQ-M3-10`).
> **Estado 2026-12-19:** Arquitectura y 6 `.fbx` base listos, pero `VFXController` aún dibuja esferas/cilindros primitivos, `AudioController` tiene IDs `"rbxassetid://0"` y `SurgeBoonService` no tiene UI cliente (`Z/X/C`).

## Entregables Base (Completados)
- [x] `src/Shared/Logic/ArcaneFlowMath.luau` (puro en Lune, `table.freeze`).
- [x] `src/Client/AudioController.luau` (pool 12 sonidos/attachments, pitch ±8%, `.Destroying`).
- [x] `src/Client/VFXController.luau` (pool 24 partes, 4 fases, `Highlight`, `CameraShake`, `.Destroying`).
- [x] `src/Client/InputController.luau` + `CombatHudSync.luau` (`CAS` `1..5`/`Q`/`F`, clicks Hotbar, predicción maná, bloqueo muerto/modal, `serverNow`).
- [x] `src/Server/SurgeBoonService.luau` (autoritativo, bloqueado en `Ranked`, tope `1.25`, reset en muerte/desconexión).
- [x] 6 Mesh VFX `Fire` + `Lightning` exportados en `assets_src/exports/vfx/` (`4,120 / 12,000` tris, aprobados en `026`).

## Pendientes Reales para Cierre Definitivo (Reapertura 2026-12-19)
- [x] **Subir los 18 `.fbx` VFX V1 a Roblox Creator Dashboard y enlazar sus `rbxassetid://` reales en `AssetManifest.VFXMeshes`** (incluyendo `IceFrostRing`, `StormBoltTrident`, `StormThunderRing`) *(completado y aprobado en `038`, 18/18 `Approved`)*.
- [x] **Reemplazar primitivas por Mesh VFX 3D en `VFXController.luau`:** `VFXPrefabLoader` (18/18 `MeshPart` reales de Blender cargados en Play Solo `041`), `VFXMeshLayers`, `VFXRecipes` (`ShockwaveRing`, `VortexFunnel`, `AuraPulse`, `UltimateTelegraphOuter`, daño semántico y pop-up de reacciones).
- [ ] **Upgrade VFX Modular v2.0 (`docs/VFX_ANIMATION_GUIDE.md` + Error `#38`):** reemplazar partículas default sin textura por Flipbooks `4×4` (`FlameBurst_4x4`, `SmokePuff_4x4`, `SparkSlash_4x4`, `LightningArc_4x4`, `WaterSplash_4x4`, `FrostShatter_4x4`), contraste oscuro frente al `Neon`, sincronía de velocidad/`castId` del proyectil visual con el servidor y Object Pool real (cero `:Clone()`/`:Destroy()` por casteo).
- [ ] **Enlazar SFX reales en `AssetManifest.Audio` y `AssetManifest.SpellPhases`:** `InterfaceClick`, `InterfaceError`, windup cristalino, release/impact con sub-bajos `50–80 Hz` por elemento y parry seco estilo *Sekiro*.
- [x] **UI cliente y conexión real de `Arcane Surge Boons` (`Z/X/C`):** `SurgeBoonBar.luau` conectado a `SurgeBoonOffer`/`SurgeBoonSelect` + multiplicador real en `CombatService` vía `CombatProgressionBridge` *(verificado en Play Solo `041`)*.

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + hechizos con Flipbooks `4×4` + Mesh VFX sincronizados (`#38`), audio audible en Play Solo, `Surge Boons` (`Z/X/C`) y gate completo (`--check` + `--check-arch`) 100% verde.
