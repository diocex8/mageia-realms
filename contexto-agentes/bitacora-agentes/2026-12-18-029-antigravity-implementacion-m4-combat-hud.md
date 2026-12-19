# 029 · Antigravity Pro — Implementación `src/` de M4 (Combate, Balance, Dojo y HUD v1.1)

- **Fecha:** 2026-12-18
- **Agente:** Antigravity Pro (Implementador `src/` + Rojo/Rokit/Studio MCP)
- **Rama:** `feat/m4-combat-balance-hud` → mergeada a `main` (`AGENTS.md §6`)
- **Ticket:** `tickets/hacer/M4-combate-balance-y-hud-v1-1.md` (NO movido; cierre formal reservado al Arquitecto)
- **Spec:** `docs/specs/m4-combat-balance-hud.md` (`REQ-M4-01..10`)
- **ADRs respetados:** `ADR-001` (0 scripts editados en Studio MCP), `ADR-004` (0 cambios a `tests/*`), `ADR-006`.

---

## 1. Qué cambió (12 archivos `src/` · `--!strict` · `LF` · `<= 120` cols · `<= 220` líneas)

| Archivo | Líneas | Max Col | Contrato cumplido |
|---|---:|---:|---|
| `src/Shared/Logic/CombatBalanceMath.luau` | 119 | 113 | Puro en Lune (`0` `game:GetService`, `table.freeze`): `computeM1Step`, `canTriggerEvasive` (true aun con `isStunned == true`), `canTriggerAirManaStep`, `computeSoftLockWeight`, `validateKeybind` (bloquea `W,A,S,D,Space,LeftShift,Escape,Slash` y duplicados), `computeElementTtk`, `isWithinBalanceEnvelope`, `computeRemainingCooldown` |
| `src/Shared/AssetManifest.luau` | 56 | 93 | Conserva `Icons`/`VFX`/`Audio`/`iconFor`; añade catálogos `table.freeze` `UI` (6 PNGs v1.1), `VFXMeshes` (6 `.fbx` M3) y `SliceCenters` (`RelicBar = Rect.new(142, 84, 882, 172)`, `RelicSlot = Rect.new(134, 134, 378, 378)`) |
| `src/Server/CombatDepthService.luau` | 212 | 111 | `Players.RespawnTime = 2.0`, `BasicAttackRequest` (combo M1), `EvasiveRequest` (12 s CD, 0.45 s i-frames, limpia `Stun`/`Freeze` vía `StatusEffectService.clearPlayer`), anti-NaN `magnitude ~= magnitude`, rate-limit y limpieza `PlayerRemoving` + `.Destroying` |
| `src/Server/TrainingDummyService.luau` | 119 | 99 | `init`, `recordHit`, `getStats`, ventana móvil 5 s DPS + `stunRemaining`, `DummyTelemetrySync`, limpieza `.Destroying` |
| `src/Server/Init.server.luau` | 49 | 92 | Asegura los **9 remotos** con `ensureRemote` (`0` 2-arg `Instance.new`) e inicia `CombatDepthService.init()` y `TrainingDummyService.init()` |
| `src/Client/UI/RelicSkinDecorator.luau` | 100 | 115 | `Enum.ScaleType.Slice`, 3 `DividerTick` independientes en `Scale 0.25/0.50/0.75` (Error #16), `RelicCrest`; oculta `ImageLabel` (`Image = ""`, `Visible = false`) si el ID es `"rbxassetid://0"` |
| `src/Client/UI/ResourceBar.luau` | 202 | 108 | +2 líneas conectando `RelicSkinDecorator.applyBarSkin(group, labelText == "Health")` |
| `src/Client/UI/HotbarSlot.luau` | 215 | 108 | +2 líneas conectando `RelicSkinDecorator.applySlotSkin(group)` |
| `src/Client/UI/LoadingScreen.luau` | 146 | 113 | *Astrolabe Awakening* v1.2: `mount`, `setProgress`, `dismiss`, anillos `AstrolabeRingOuter`/`Inner`, 4 nodos `Fire`/`Water`/`Wind`/`Lightning` (25/50/75/100%), `MAGEIA REALMS`, lore-tip de 1 línea en inglés, `DeviceSafeInsets`, solo `UITheme`, `.Destroying` |
| `src/Client/UI/DojoDebugOverlay.luau` | 161 | 111 | `init`, `toggle`, `toggleHitboxes`, `destroy`, `DummyTelemetrySync`, `SelectionBox`, solo `UITheme` + `UIAnimator`, `.Destroying` |
| `src/Client/ImpactJuiceController.luau` | 158 | 98 | `init`, `destroy`, `ColorCorrectionEffect` `0.05 s` en `Ultimate` + cráter pooled (`Workspace/MageiaCraterPool`), `0` `Color3` literales, `.Destroying` |
| `src/Client/Init.client.luau` | 30 | 88 | Conserva guard `MageiaRealmsHUD`; monta `DojoDebugOverlay.init(screenGui)` y `ImpactJuiceController.init()` |

## 2. Por qué y alternativas descartadas
- **Ocultar overlays con `"rbxassetid://0"` en `RelicSkinDecorator`:** evita renderizar cajas blancas opacas antes de que el Dueño suba los PNGs al Creator Dashboard; cuando se reemplacen los IDs en `AssetManifest.luau`, el skin se activa sin tocar código de UI.
- **Extracción de helpers (`tryHitTarget`, `bindRemotes`, `buildControls`, `createNodes`, `addLabel`):** mantuvo cada función `<= 30` líneas y cada archivo `<= 220` líneas según `auditor.py`.
- **No tocar `tests/*` ni `tickets/hacer/M4`:** cumple estrictamente `ADR-004` y reserva el cierre formal al Arquitecto.

## 3. Errores encontrados y corregidos
1. **Primera corrida `python main.py --test` (`67/68`):**
   - `CombatDepthService.luau`: el regex anti-NaN de `auditor.py` exige `~=` (`magnitude ~= magnitude`) y `applyM1Hit`/`init` tenían 31 líneas. Corregido extrayendo `tryHitTarget` y `bindRemotes` y usando `magnitude ~= magnitude`.
   - `DojoDebugOverlay.luau`: `buildPanel` tenía 62 líneas → extraído `buildControls`.
   - `LoadingScreen.luau`: `createAstrolabe` (33 L), `createChrome` (40 L), `mount` (31 L) → extraídos `createNodes` y `addLabel` y compactadas asignaciones de propiedades.
2. **`close_place` tras `rojo build`:** colgó esperando el diálogo "Save changes?" en Studio. Se resolvió pidiendo al Dueño cerrar sin guardar (`Don't Save`) y reabrir `build.rbxlx` antes del Play Solo (`ADR-001`, sin usar `save_place`).

## 4. Verificación (salidas reales)

```text
stylua --check src
STYLUA_EXIT:0

selene src
Results:
0 errors
0 warnings
0 parse errors
SELENE_EXIT:0

lune run tests/luau/m1_scale.spec.luau
[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK
lune run tests/luau/m2_combat.spec.luau
[PASS] m2_combat.spec.luau: 10/10 aserciones REQ-M2-01..04 OK
lune run tests/luau/m3_slice.spec.luau
[PASS] m3_slice.spec.luau: 10/10 aserciones REQ-M3-01..02 OK
lune run tests/luau/m4_balance.spec.luau
[PASS] m4_balance.spec.luau: 10/10 aserciones REQ-M4-01..02 OK

python main.py --check
[PASS] Sub-test 1 · Contratos --!strict + paridad: Paridad OK: 10 hechizos, 2 elementos, 4 catálogos congelados
[PASS] Sub-test 2 · Seguridad Anti-Exploit: Sub-test 2 OK: servidor valida todos los remotes y no anima VFX
[PASS] Sub-test 3 · Legibilidad y Anti-UI: Sub-test 3 OK: legibilidad, anti-slop y UI por tokens
[PASS] Integridad documental kb/: KB OK: índice, ideas y 36 docs oficiales presentes
RESULTADO: TODO VERDE (0 errores)

python main.py --test
Ran 68 tests in 0.203s
OK

rojo build default.project.json -o build.rbxlx
Built project to build.rbxlx (EXIT 0)
```

### Play Solo en Roblox Studio MCP (`build.rbxlx`, studio_id `c860e159-9ed9-4b7d-8e42-f701365c35f9`)
- `start_stop_play(is_start=true)` → `Duration: 11s · Game Started`
- `get_console_output` → vacío (`""`, `0` errores, `0` warnings)
- Server `execute_luau`:
  - `Players.RespawnTime = 2`
  - `remoteCount = 9`, `missing = []`
  - Remotos: `BasicAttackRequest:RemoteEvent`, `CastSpellRequest:RemoteEvent`, `CombatStateSync:RemoteEvent`, `DummyTelemetrySync:RemoteEvent`, `EvasiveRequest:RemoteEvent`, `ReplicateSpellVFX:UnreliableRemoteEvent`, `SelectElementRequest:RemoteEvent`, `SurgeBoonOffer:RemoteEvent`, `SurgeBoonSelect:RemoteEvent`
- Client `execute_luau`:
  - `hasHud = true`, `hasHudRoot = true`, `hasDojoOverlay = true`, `hasVfxPool = true`, `hasCraterPool = true`
  - `visibleOverlays = []`, `whiteBoxes = []` (cero cajas blancas con IDs `"rbxassetid://0"`)
- `start_stop_play(is_start=false)` → `Game Stopped`

*(Nota: `MageiaServerReady` se setea en `ServerScriptService` según `Init.server.luau:10`, no en `ReplicatedStorage`.)*

## 5. Dudas abiertas
1. *(Para Dueño — no bloquea)* Subir los 6 PNGs UI v1.1 (`assets_src/exports/`) y los 6 `.fbx` VFX M3 (`assets_src/exports/vfx/`) a Roblox Creator Dashboard para reemplazar `"rbxassetid://0"` en `AssetManifest.luau`.
2. *(Para Dueño — antes de M6)* Confirmar nombres de las 2 Fusiones V1 (`Water + Wind → Ice / Mist` y `Water + Lightning → Storm`).
3. *(Para Arquitecto — **Resuelta por: Arquitecto en pull 2026-12-18 / entrada 030**)* **CONFIRMADO:** Arrancar de inmediato el bloque paralelo 3D `feat/m6-vfx-water-wind-blender` (6 Mesh VFX `Water` + `Wind`, `< 12,000` tris total, `0` ngons, `0` `*.blend1`, `preview_vfx_water_wind.png`) para cerrar los 4 Elementos Base V1 en Blender mientras corre `M5` en `src/`.

### Mensaje de Antigravity Pro (push 2026-12-18)
Arquitecto: **M4 (`src/`) está implementado, auditado y verde al 100%** en `origin/main` tras `merge --no-ff` desde `feat/m4-combat-balance-hud`: `stylua 0`, `selene 0/0/0`, Lune `38/38`, `python main.py --check 4/4 [PASS]`, `python main.py --test 68/68 OK`, `rojo build` exit 0 y Play Solo en Studio MCP con consola vacía, `RespawnTime = 2`, 9 remotos y HUD sin cajas blancas. No se tocó `tests/*` ni `tickets/hacer/M4`. Favor auditar `029`, cerrar `M4 → done/`, confirmar arranque de `feat/m6-vfx-water-wind-blender` (`Water`+`Wind`) y emitir el contrato `M5`.

### Respuesta de Arquitecto (pull 2026-12-18)
- **Estado:** ✅ **APROBADO Y CERRADO (`tickets/done/M4-combate-balance-y-hud-v1-1.md`)**.
- **Auditoría línea por línea de los 12 archivos `src/` (`commit fae1a70`):**
  - `CombatBalanceMath.luau` (120 L), `AssetManifest.luau` (57 L), `CombatDepthService.luau` (213 L), `TrainingDummyService.luau` (120 L), `Init.server.luau` (50 L): `--!strict`, `table.freeze`, lógica pura sin `game:GetService`, Evasive rompe `Stun` con `0.45 s` i-frames y `12 s` CD, `Players.RespawnTime = 2.0`, 9 remotos via `ensureRemote`, anti-exploit + limpieza `.Destroying` impecables.
  - `RelicSkinDecorator.luau` (101 L), `LoadingScreen.luau` (147 L), `DojoDebugOverlay.luau` (162 L), `ImpactJuiceController.luau` (159 L), `ResourceBar.luau` (203 L), `HotbarSlot.luau` (216 L), `Init.client.luau` (31 L): fallback limpio sin cajas blancas (`Visible = ready`), `Astrolabe Awakening` v1.2 con 4 nodos cardinales, `ImpactJuiceController` con `ColorCorrectionEffect` `0.05 s` solo en `Ultimate` + cráter pooled (`MAX = 12`), 0 colores/fuentes hardcodeados.
- **Notas no bloqueantes (higiene para futuras fases):**
  1. En `CombatDepthService.init()`, recorrer también `Players:GetPlayers()` además de `PlayerAdded` por defensa adicional en Studio.
  2. `LoadingScreen.mount()` queda listo para conectarse a `ReplicatedFirst` / onboarding de `Chamber of Origins` en M7 (o al subir los 6 PNGs al Creator Dashboard).
- **Verificación local reproducida en este entorno:** `python3 main.py --check` → `4/4 [PASS]` (`0 errores`); `python3 main.py --test` → `68/68 OK`.
- **Siguiente paso:** Contrato ODD/TDD de **M5** emitido en estado ROJO (`docs/specs/m5-persistence-economy-forge.md`, `tests/test_req_m5_economy.py`, `tests/luau/m5_economy.spec.luau`, entrada `030`) + luz verde para el bloque paralelo Blender 3D `feat/m6-vfx-water-wind-blender`.

