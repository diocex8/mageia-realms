---
id: M4
titulo: "Profundidad de Combate (M1, Evasive, Air Mana-Step, Slide, Soft-Lock), Balance Real y HUD/Lobby Esculpido v1.1"
estado: en_progreso
depende_de: ["M3"]
spec: "docs/specs/m4-combat-balance-hud.md"
tests_aceptacion:
  - "tests/test_req_m4_combat_hud.py"
  - "tests/luau/m4_balance.spec.luau"
reabierto_en: "2026-12-19 (faltan inputs/física real de M1/Evasive/Air Mana-Step/Slide/Soft-Lock, Dummy físico, LoadingScreen + Menú Horizontal y upload de assets)"
---

# M4 — Profundidad de Combate, Movilidad Real, Dojo y HUD/Lobby Esculpido — `EN PROGRESO`

> **Contrato completo:** `docs/specs/m4-combat-balance-hud.md` (`REQ-M4-01` .. `REQ-M4-10`).
> **Política ADR-004:** Cumplida al 100% (`0` ediciones a `tests/*`).
> **Estado 2026-12-19:** Servicios/matemáticas creados y tests `REQ-M4-01..10` verdes, pero los controles reales, el Dummy físico, la física de movilidad, `LoadingScreen` y los IDs de assets aún no están conectados en juego.

## Entregables Base (Completados)
- [x] `src/Shared/Logic/CombatBalanceMath.luau` (M1, Evasive, Air Mana-Step, Soft-Lock, Keybinds IAS, `TTK`/`±10%`).
- [x] `src/Shared/AssetManifest.luau` (estructura `UI`, `VFXMeshes`, `SliceCenters`).
- [x] `src/Server/CombatDepthService.luau` + `src/Server/TrainingDummyService.luau` (`RespawnTime = 2.0`, telemetría DPS).
- [x] `src/Client/UI/RelicSkinDecorator.luau` + `LoadingScreen.luau` + `DojoDebugOverlay.luau` + `ImpactJuiceController.luau`.
- [x] 6 Mesh VFX `Water` + `Wind` exportados y aprobados en `assets_src/exports/vfx/` (`031`).
- [x] `Baseplate` `512×512` + `SpawnLocation` en `default.project.json`.

## Pendientes Reales para Cierre Definitivo (Reapertura 2026-12-19)
- [x] **Paso 1 — Subir a Roblox Creator Dashboard los 6 PNGs UI v1.1 (`assets_src/exports/`) y los 18 `.fbx` VFX (`assets_src/exports/vfx/`)** y registrar los `rbxassetid://` reales en `AssetManifest.luau` *(completado y aprobado en `038`, 24/24 `Approved`)*.
- [x] **Basic Magic M1 (Combo 3 tiempos):** conectar click izquierdo en `CombatDepthController` → `BasicAttackRequest` (`CombatDepthService`/`CombatDepthResolver`) con hit a Dummies/jugadores y feedback visual/audio *(verificado `8→10→16 = +34` en Play Solo `039`)*.
- [x] **Arcane Break (Evasive bajo `Stun`):** conectar tecla `R` / botón táctil → `EvasiveRequest` con `0.45 s` i-frames, limpieza de `Stun`/`Freeze`, VFX defensivo y cooldown visible `12 s` *(verificado `11.9998 s` CD + `statuses = {}` en Play Solo `039`)*.
- [x] **Air Mana-Step real:** impulso físico direccional en el aire (`LinearVelocity`/impulso controlado) con 1 carga aérea recargable al tocar suelo (`FloorMaterial`) + micro-círculo rúnico bajo los pies *(verificado en Play Solo `039`)*.
- [x] **Slide por pendientes + casteo móvil:** deslizamiento (`Ctrl`/`C`) en carrera/bajadas, casteo libre en movimiento/aire para hechizos ligeros/medios y anclaje solo en Ultimates (Slot 5) *(verificado `42 studs/s`, `Space` cancela Slide y `Fire_5` `WalkSpeed 0→16` en `039`)*.
- [x] **Soft-Lock opcional (`LeftAlt` / `G` / `MiddleClick` + móvil/gamepad):** enfoque suave de cámara sin auto-hit *(cerrado en `040`: `Tab` reemplazado + `PlayerList` OFF; verificado `G` ON / `LeftAlt` OFF en Play Solo)*.
- [x] **Training Dummy físico + Dojo (`F3`):** spawnear Dummy físico sobre el Baseplate conectado a `TrainingDummyService` y activar tecla `F3` / botón para mostrar/ocultar `DojoDebugOverlay` (DPS, `Stun`, toggle Hitboxes) *(verificado en Play Solo `039`)*.
- [ ] **Estabilizar y elevar `LoadingScreen` → Menú Principal Horizontal (tipo *Shindo Life* — `IDEA-131`):** flujo base implementado en `043`; pendiente **Fix `#35`** (failsafe `task.delay(3.5)` + `pcall` + timeouts en `WaitForChild`) y **rediseño anti-slop** (`ARCH-02`/`ARCH-03`: eliminar tarjetas genéricas con `ModalKit.addDiamond` y usar `MagitecKit` + `FontDisplay` arcana).

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + pruebas reales en Play Solo (`tools/qa_play_solo_matrix.lua` `0 FAIL`) sobre el Baseplate con Dummy físico, toda la movilidad/animaciones dinámicas (`#36`) funcionando y gate completo 100% verde.
