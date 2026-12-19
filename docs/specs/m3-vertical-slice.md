# Spec de Aceptación — Fase M3: Vertical Slice Jugable + *Game Feel* (*Arcane Flow* + *Surge Boons*)

- **Fase:** `M3` (`tickets/hacer/M3-vertical-slice-dos-elementos.md`)
- **Tests de aceptación ADR-004 (INMUTABLES):**
  - `tests/test_req_m3_slice.py` (`REQ-M3-01` .. `REQ-M3-10`, estado inicial ROJO)
  - `tests/luau/m3_slice.spec.luau` (10 aserciones ejecutables en Lune sobre `ArcaneFlowMath.luau`)
- **División de autoridad (3 Agentes):**
  - **OpenCode:** 100% de `src/` (6 módulos Luau + pruebas en Studio MCP).
  - **Antigravity Pro + Blender 3.6 LTS MCP:** 100% de `assets_src/` (Paquete **Mesh VFX `Fire` + `Lightning`**, 0 cambios en `src/`).

---

## 1. Requisitos Funcionales y de Arquitectura (`src/` — OpenCode)

### `REQ-M3-01` — `src/Shared/Logic/ArcaneFlowMath.luau` (Puro en Lune)
- `--!strict`, 0 `game:GetService`, retorna `table.freeze(ArcaneFlowMath)`.
- Expone 4 funciones puras deterministas:
  1. `ArcaneFlowMath.computePitch(minPitch: number, maxPitch: number, roll01: number): number`
  2. `ArcaneFlowMath.computeShakeIntensity(baseShake: number, distance: number): number`
  3. `ArcaneFlowMath.canTriggerManaStep(now: number, cooldownEnd: number, isStunned: boolean): boolean`
  4. `ArcaneFlowMath.pickSurgeBoons(seed: number, poolSize: number, count: number): { number }`

### `REQ-M3-02` — Contratos Matemáticos y Guardias Anti-NaN (`ArcaneFlowMath`)
- `computePitch`: interpola en `[minPitch, maxPitch]` (default seguro `1` si hay `NaN` o rango invertido), garantizando variación anti-fatiga `±8%` (`[0.92, 1.08]`).
- `computeShakeIntensity`: atenuación por distancia `baseShake / math.max(1, distance / 25)` acotada en `[0, 2]`; devuelve `0` si `baseShake <= 0`, `distance < 0` o `NaN`.
- `canTriggerManaStep`: rechaza si `isStunned == true`, si `now < cooldownEnd` o si algún valor es `NaN`/`huge`.
- `pickSurgeBoons`: selecciona hasta `math.min(count, poolSize)` índices únicos en `[1, poolSize]` de forma determinista con `seed` (sin duplicados, `0` resultados si `poolSize <= 0` o `count <= 0` o `NaN`).

### `REQ-M3-03` — `src/Client/AudioController.luau`
- `--!strict`, consume `ElementVFXProfile`, `AssetManifest` y `ArcaneFlowMath.computePitch`.
- Usa `SoundService` / `Sound` con `PlaybackSpeed` aleatorizado (`PitchMin..PitchMax` ~ `±8%`), pool/reciclaje de instancias y limpieza en `.Destroying`.
- Expone `AudioController.playSpellPhase(element: string, phase: string, position: Vector3?)`, `AudioController.playUiSfx(kind: string)`, `AudioController.destroy()`.
- **Prohibido** hardcodear IDs numéricos `rbxassetid://123...` fuera de `AssetManifest`/`ElementVFXProfile`.

### `REQ-M3-04` — `src/Client/VFXController.luau`
- `--!strict`, consume `ElementVFXProfile`, `ArcaneFlowMath.computeShakeIntensity` y `TweenService`.
- Renderiza las **4 fases obligatorias** (`Windup`, `Release`, `Travel`, `Impact`) para `Fire` y `Lightning`, incluyendo:
  - `Highlight` fugaz en impactos (`<= 0.12s`),
  - `CameraShake` atenuado por distancia,
  - **Object pooling** de partes/efectos (sin crear basura ilimitada),
  - Suscripción a `ReplicateSpellVFX.OnClientEvent` y limpieza total en `.Destroying`.
- Expone `VFXController.init()`, `VFXController.playPhase(payload: any)`, `VFXController.destroy()`.
- **Prohibido** usar `Color3.fromRGB` / `Color3.new` literales (todos los colores vienen de `ElementVFXProfile`).

### `REQ-M3-05` — `src/Client/InputController.luau`
- `--!strict`, usa `ContextActionService` (teclas `1..5` hechizos, `Q` `ManaStep` / *Arcane Flow*, `F` `ArcaneGuard`, con compatibilidad táctil/gamepad).
- Predicción local antes de emitir red usando `CombatRules.canCast` y `ArcaneFlowMath.canTriggerManaStep`:
  - Si no puede castear → feedback local vía `UIAnimator` + `AudioController.playUiSfx("Error")` (0 tráfico de red).
  - Si puede → dispara `Windup` local en `VFXController` + `AudioController` y envía `CastSpellRequest:FireServer({ spellId, aimDirection, castId, clientTimestamp })`.
- Escucha `CombatStateSync.OnClientEvent` para actualizar `HUDView` y desconecta todo (`UnbindAction` + conexiones) en `.Destroying`.
- Expone `InputController.init(hudController: any)` y `InputController.destroy()`.

### `REQ-M3-06` — `src/Client/Init.client.luau`
- Conserva el guard idempotente `MageiaRealmsHUD`, `ScreenScaler.attach` y `HUDView.mount`.
- Conecta `VFXController.init()` e `InputController.init(hud)` en arranque limpio sin errores en consola.

### `REQ-M3-07` — `src/Server/SurgeBoonService.luau` (Prototipo *Megabonk* Server-Authoritative)
- `--!strict`, Server-Authoritative, usa `ArcaneFlowMath.pickSurgeBoons`.
- **Regla competitiva obligatoria:** los *Arcane Surge Boons* **solo aplican en `FreeArena`** y están explícitamente bloqueados cuando `mode == "Ranked"`.
- Tope estricto de multiplicador (`<= 1.25`) y duración solo durante la racha actual (se reinicia al morir y en `PlayerRemoving`).
- Valida todo `OnServerEvent` (`typeof`, anti-`NaN`, límite de rango, rate-limit), limpia conexiones en `.Destroying`, **0 `InvokeClient`**, **0 `TweenService`/`ParticleEmitter`**.
- Expone `SurgeBoonService.init()`, `SurgeBoonService.offerBoons(player: Player, mode: string)`, `SurgeBoonService.getActiveMultiplier(player: Player)`.

### `REQ-M3-08` — `src/Server/Init.server.luau`
- Mantiene intactos los 4 remotos de M2 y añade `SurgeBoonOffer` / `SurgeBoonSelect` mediante `ensureRemote` (0 usos de 2-arg `Instance.new`).
- Inicializa `SurgeBoonService.init()` junto a `CombatService.init()` y `SpellRequestService.connect(CombatService.handleCastRequest)`.

### `REQ-M3-09` — Sub-tests 1, 2 y 3 en Todos los Módulos M3
- Todos los archivos M3 cumplen `--!strict`, `<= 220` líneas, `<= 30` líneas/función, `<= 4` params, `<= 120` cols (StyLua), 0 `CRLF`, 0 `Color3`/`Font` fuera de tokens y 0 fugas `.Destroying`.

### `REQ-M3-10` — Suite Lune Ejecutable (`tests/luau/m3_slice.spec.luau`)
- Presente y ejecutada con `lune run tests/luau/m3_slice.spec.luau` → `10/10 PASS`.

---

## 2. Contrato Paralelo 3D — Mesh VFX `Fire` + `Lightning` (`assets_src/` — Antigravity Pro + Blender 3.6 LTS)
- **Carpeta:** `assets_src/blender/vfx/` (`.blend` fuente, `save_version = 0` → 0 `*.blend1`) + `assets_src/exports/vfx/` (`.fbx` + `preview_m3_vfx_pack.png`).
- **6 Meshes optimizados (silueta reconocible incluso en blanco y negro, `docs/ART_DIRECTION.md §6.1`):**
  1. `fire_projectile_cone.fbx` — Proyectil cónico estilizado con aletas flamígeras angulares (`<= 1,800` tris).
  2. `fire_impact_ring.fbx` — Anillo cortante de onda de choque en corona dentada (`<= 2,000` tris).
  3. `fire_pillar_crown.fbx` — Corona ascendente en espiral para *Solar Burst* / *Arcane Meteor* (`<= 2,500` tris).
  4. `lightning_bolt_arc.fbx` — Arco quebrado en zigzag vectorial duro (`<= 1,500` tris).
  5. `lightning_impact_star.fbx` — Estallido hexagonal quebrado de impacto (*Impact Frame*, `<= 2,000` tris).
  6. `lightning_static_ring.fbx` — Doble aro angular rúnico para *Static Field* / *Storm Verdict* (`<= 2,200` tris).
- **Requisitos técnicos Roblox (`blender-roblox-pipeline` + `blender-game-optimization`):**
  - Topología limpia (quads/tris, 0 ngons, normales hacia afuera, pivote en `(0, 0, 0)`, transformaciones aplicadas).
  - UV unwrap limpio (`0..1` sin solapes rotos) pensado para scrolling de textura emisiva/Beam en Roblox Studio.
  - Presupuesto total del pack `< 12,000` tris (cada mesh `<= 2,500` tris) + hoja de vista previa `assets_src/exports/vfx/preview_m3_vfx_pack.png` (`1600×900`) mostrando silueta en blanco y negro + versión coloreada + conteo exacto de triángulos por mesh.
