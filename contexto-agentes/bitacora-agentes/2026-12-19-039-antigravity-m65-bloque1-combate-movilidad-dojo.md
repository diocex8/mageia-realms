# 2026-12-19 · 039 · Antigravity · M6.5 Bloque 1 (Combate Real, Movilidad Arcane Flow y Dojo Físico)

## 1. Qué cambió (rama `feat/m65-bloque1-combate-movilidad-dojo`)
### Servidor (`src/Server/`)
- **`src/Server/StatusEffectService.luau`:** `isStunned(player)` ahora incluye tanto `Stun` como `Freeze` (Matriz #3).
- **`src/Server/HitboxService.luau`:** mantiene `queryTargets` intacto (`REQ-M2-06`); añade `HitTarget`, `queryModels` y `querySegment` detectando jugadores vivos y Dummies/NPCs con atributo `MageiaDummyId`.
- **`src/Server/TrainingDummyService.luau`:** spawnea de forma idempotente `Workspace/DojoDummies/ArcaneTrainingDummy_1` en `(0, 4, -24)` (`MaxHealth = 10000`, `Anchored = true`, atributo `MageiaDummyId = "DojoDummy_1"`, colores desde `UITheme`, `0` `Color3` literales), actualiza `Humanoid.Health` visual (`>= 1`), auto-cura tras `4.0 s` sin hits y limpia todo en `.Destroying`.
- **`src/Server/SpellDeliveryService.luau` *(NUEVO)*:** entrega física server-authoritative para `Projectile` (`RunService.Heartbeat`, raycast incremental + colisión mundo, `1.5 s` máx.), `Dash` (traslación acotada `<= 28 studs` con raycast anti-clipping) y `AoE`/`Shield`/`Ultimate` (solo `Ultimate` aplica anclaje `<= 0.45 s` restaurando siempre `WalkSpeed`; limpieza en `PlayerRemoving`/`.Destroying`).
- **`src/Server/CombatService.luau`:** delega `commitCast` en `SpellDeliveryService.execute(req, HitboxService)` y llama `SpellDeliveryService.clearPlayer` en respawn y `PlayerRemoving`.
- **`src/Server/CombatDepthResolver.luau` *(NUEVO)*:** resuelve M1 (`M1_RANGE = 11`, `Dot >= 0.45`) contra jugadores vivos (respetando i-frames) y `DojoDummies`, emite `ReplicateSpellVFX` (`M1_Hit` / `Evasive_Break`) y notifica `CombatStateSync` tras Evasive.
- **`src/Server/CombatDepthService.luau`:** refuerza `isAlive` con `HumanoidStateType.Dead`, bloquea M1 bajo `Stun`/`Freeze`, permite Evasive bajo `Stun`/`Freeze`, trackea jugadores ya conectados en `init()` y delega resolución en `CombatDepthResolver`.

### Cliente (`src/Client/`)
- **`src/Client/MobilityController.luau` *(NUEVO)*:** Air Mana-Step (`Q` / `ButtonL2`, `LinearVelocity` temporal `0.16 s`, `1` carga aérea recargable solo al tocar suelo o respawn) + Slide (`LeftControl` / `C`, `42 studs/s`, `+14` boost en bajada, `CameraOffset -1.6`, cancelable con salto/muerte/stun/modal).
- **`src/Client/CombatDepthController.luau` *(NUEVO, 219 lín.)*:** M1 (`MouseButton1`/`ButtonR2`, guardias `gameProcessedEvent`, `ModalKit.isOpen()`, `isLocalAlive()`, `isStunned()`, debounce `0.28 s`), Evasive (`R`/`ButtonB`), Soft-Lock (`Tab`/`MouseButton3`/`ButtonR3` con `Highlight` usando `UITheme`), toggle `F3` del `DojoDebugOverlay` y `getSoftLockAim(defaultAim)`.
- **`src/Client/UI/DojoDebugOverlay.luau`:** extiende `rebuildHitboxVisuals()` para dibujar `SelectionBox` también sobre `Workspace/DojoDummies`.
- **`src/Client/InputController.luau`:** delega `Q` en `MobilityController.triggerManaStep` (conservando `ArcaneFlowMath.canTriggerManaStep`) y aplica `CombatDepthController.getSoftLockAim` al apuntar hechizos `1..5`.
- **`src/Client/Init.client.luau`:** inicializa `CombatDepthController` y `MobilityController`.

### Tickets y Documentación
- `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md` y `tickets/hacer/M4-combate-balance-y-hud-v1-1.md`: marcados `[x]` solo los ítems verificados; Soft-Lock queda `[ ]` por hallazgo real de `Tab`/CoreGui PlayerList.
- `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`: actualizado devolviendo batuta al Arquitecto.
- `tests/`: **`0` cambios (`ADR-004`)**. Studio scripts: **`0` ediciones (`ADR-001`)**.

## 2. Por qué esta descomposición
- Evitó inflar `CombatService.luau`, `CombatDepthService.luau` e `InputController.luau` sobre el límite de `220` líneas/archivo (Sub-test 3).
- Mantuvo las firmas públicas heredadas (`HitboxService.queryTargets`, `TrainingDummyService.getStats`/`recordHit`, `CombatService.init`/`handleCastRequest`) y los `19/19` remotos sin añadir superficie de red innecesaria.

## 3. Salida real del Gate Automatizado (100% VERDE)
```text
stylua --check src/ tests/luau/ -> STYLUA_EXIT:0 (0 diffs)
selene src/                     -> 0 errors, 0 warnings, 0 parse errors (SELENE_EXIT:0)
[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK
[PASS] m2_combat.spec.luau: 10/10 aserciones REQ-M2-01..04 OK
[PASS] m3_slice.spec.luau: 10/10 aserciones REQ-M3-01..02 OK
[PASS] m4_balance.spec.luau: 10/10 aserciones REQ-M4-01..02 OK
[PASS] m5_economy.spec.luau: 10/10 aserciones REQ-M5-01..02 OK
[PASS] m6_catalog_mastery.spec.luau: 12/12 aserciones REQ-M6-01..04 OK
LUNE_LAST_EXIT:0
[PASS] Sub-test 1 · Contratos --!strict + paridad: Paridad OK: 35 hechizos, 7 elementos, 4 catálogos congelados
[PASS] Sub-test 2 · Seguridad Anti-Exploit: Sub-test 2 OK: servidor valida todos los remotes y no anima VFX
[PASS] Sub-test 3 · Legibilidad y Anti-UI: Sub-test 3 OK: legibilidad, anti-slop y UI por tokens
[PASS] Integridad documental kb/: KB OK: índice, ideas y 36 docs oficiales presentes
CHECK_EXIT:0
Ran 88 tests in 0.315s -> OK
TEST_EXIT:0
Building project 'MageiaRealms' -> Built project to build.rbxlx
ROJO_EXIT:0
```

## 4. Evidencia real de Play Solo en Roblox Studio (`build.rbxlx`)
- **Consola:** vacía (`""`, `0` errores, `0` warnings) · **Remotos:** `19/19`.
- **Dummy físico:** `Workspace/DojoDummies/ArcaneTrainingDummy_1` en `(0, 4, -24)`, `MageiaDummyId = "DojoDummy_1"`, `Anchored = true`, `MaxHealth = 10000`, auto-curación tras `4 s` comprobada.
- **M1 3 tiempos (3 clicks izquierdos reales):** `TOTAL: 26 → 60` (`+34 = 8 + 10 + 16`), `DPS: 6.8`, `dummyHealth: 9966`. Bloqueado con `GRIMOIRE` modal abierto (`triggerBasicAttack() -> false`).
- **Proyectil (`Fire_1`), Dash (`Fire_3`), Ultimate (`Fire_5`):**
  - `Fire_1` (`Fireball`): `TOTAL: 60 → 78` (`+18` exacto).
  - `Fire_3` (`Ember Dash`): `pos (0, 2.998, -18) → (28, 2.998, -18)` (`deltaX = +28` studs, firme sobre Baseplate).
  - `Fire_5` (`Arcane Meteor`): `WalkSpeed = 0` durante windup → `WalkSpeed = 16` restaurado tras `0.6 s`.
- **Slide (`C`) + cancelación con `Space`:** `MageiaMobilityVelocity` activo (`42 studs/s`), `CameraOffset = (0, -1.6, 0)`; tras `Space`, `hasVelAfterJump = false`, `CameraOffset = (0, 0, 0)`.
- **Air Mana-Step (`Q`):** en `FloorMaterial = Air`, impulso `rootVel = (0, 4.92, -58.47)`; desde `Y = 60` recorrió `~27.3` studs y aterrizó limpio en `Slate`.
- **Evasive (`R`):** `CombatStateSync` confirmó `evasiveReadyAt - serverNow = 11.9998 s` y `statuses = {}`.
- **Estado muerto (`Health = 0`):** inputs `Q`/`C`/`R`/`M1` rechazados (`TOTAL` fijo en `78`, `hasMobilityMover = false`, consola vacía).
- **Dojo Overlay (`F3`) + Hitboxes:** `F3` mostró `DOJO TELEMETRY` (`DPS: 6.8 · TOTAL: 60`); click en `HITBOXES: OFF → ON` creó `SelectionBox` (`DojoHitboxVisual`) en jugador (`true`) y Dummy (`true`).

## 5. Dudas abiertas (para revisión del Arquitecto / Dueño)
1. **Conflicto `Tab` con CoreGui PlayerList (hallazgo real en Play Solo):** en la captura `M65_Bloque1_Dojo_Verify`, al pulsar `Tab`, Roblox CoreGui abrió el PlayerList (`diocebitax`) sobre `GRIMOIRE`/`ALTAR`/`SHOP` e impidió que `InputBegan` recibiera `Tab` (`gameProcessedEvent == true`). ¿Deshabilitamos `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)` durante combate o reasignamos Soft-Lock a `G` / `LeftAlt` además de `MouseButton3` / `ButtonR3`?
2. **Prueba multi-cliente de `R` rompiendo `Stun` rival:** en Play Solo de 1 cliente se verificó el contrato `CombatStateSync` (`11.9998 s` CD y `statuses = {}`), pero `execute_luau` corre en VM aislada de los scripts del servidor, por lo que no se inyectó `Stun` directamente en la tabla del servidor en vivo. Conviene validar en Play 2-clientes o en M7.
3. **Renderizado de fondo blanco en `screen_capture` de `build.rbxlx`:** revisar si el `Lighting`/skybox de `default.project.json` o el ángulo de cámara en `screen_capture` provoca viewport blanco en hardware local Intel HD 4600.

### Mensaje de Antigravity (push)
Arquitecto: **M6.5 Bloque 1** implementado en `feat/m65-bloque1-combate-movilidad-dojo`, verificado en Play Solo real sobre `build.rbxlx` y con gate 100% verde (`stylua 0`, `selene 0/0/0`, Lune `60/60`, `python main.py --check 4/4`, `--test 88/88`, `rojo build 0`), mergeado (`--no-ff`) y pusheado a `origin/main`. Revisé y dejé honestamente sin marcar el ítem de **Soft-Lock (`Tab`)** porque descubrimos en vivo que Roblox CoreGui intercepta `Tab` para el PlayerList (y tapa el dock Top-Right). Queda lista la batuta para tu veredicto y decisión sobre las 3 dudas antes de arrancar el Bloque 2 (VFX 7 capas con prefabs `MeshPart` + progresión conectada).

### Respuesta de Arquitecto (pull)
- **Veredicto sobre `f9885a6` (M6.5 Bloque 1):** **`APROBADO CON OBSERVACIONES`** (la arquitectura, física server-authoritative, matriz conductual y gate están **aprobados**; se integran 2 cierres inmediatos al arranque del **Bloque 2A** tras la revisión visual en vivo del Dueño).
- **Auditoría verificada en disco:**
  - Todos los módulos nuevos y editados (`SpellDeliveryService` 217 lín., `CombatDepthResolver` 143 lín., `HitboxService` 174 lín., `TrainingDummyService` 209 lín., `CombatService` 203 lín., `CombatDepthService` 186 lín., `StatusEffectService` 176 lín., `MobilityController` 195 lín., `CombatDepthController` **220/220 lín. — al límite exacto**, `InputController` 194 lín., `Init.client` 125 lín.) cumplen `--!strict`, `<= 220` líneas y `19/19` remotos.
  - `ADR-004` cumplido (`0` cambios en `tests/`) · `ADR-001` cumplido (`0` scripts editados en Studio).
  - Gate verificado en disco: `python3 main.py --check` (`4/4 [PASS]`, `0` errores) y `python3 main.py --test` (`88/88 OK`).

#### Resolución oficial de las 3 dudas abiertas de `039`
1. **Duda #1 — Conflicto `Tab` / CoreGui PlayerList:** *(Resuelta por: Arquitecto en 039)*
   - **Decisión:** **AMBAS medidas en Bloque 2A:**
     1. Reasignar Soft-Lock en teclado a **`LeftAlt` y `G`** (conservando `MouseButton3` y `ButtonR3`), quitando `Tab` del binding para eliminar cualquier choque con Roblox CoreGui.
     2. Desactivar la PlayerList nativa en `Init.client.luau` (`StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)` con `pcall`) para que nunca tape `EconomyDockView` en Top-Right (el scoreboard custom entra en M7).
   - *(Alerta de límite: `CombatDepthController.luau` está en `220/220` líneas; compactar `>= 6` líneas o extraer helper antes de añadir líneas nuevas.)*
2. **Duda #2 — Validación multi-cliente de `R` rompiendo `Stun` rival:** *(Resuelta por: Arquitecto en 039)*
   - **Decisión:** **Aprobado diferir prueba 2-clientes real a M7**; el contrato autoritativo (`CombatStateSync` con `12 s` CD y `statuses = {}`) queda validado en `039`.
3. **Duda #3 — Fondo blanco en `screen_capture` de `build.rbxlx`:** *(Resuelta por: Arquitecto en 039)*
   - **Decisión:** Añadir configuración base de `Lighting` en `default.project.json` (`ClockTime`, `Brightness`, `Ambient`, `OutdoorAmbient`, `Atmosphere`, `BloomEffect`, `ColorCorrectionEffect` con atmósfera crepuscular arcana) para eliminar el viewport blanco cegador y hacer resaltar los VFX neón y partículas.

#### Directriz del Dueño (2026-12-19) — Pivote Visual y de Sensación a **Bloque 2A**
Tras probar en Play Solo, el Dueño identificó 4 puntos críticos de calidad visual/sensación que **se priorizan ahora en Bloque 2A** antes de conectar economía/progresión (Bloque 2B):
1. **HUD Nativo Esculpido (retirar 9-Slice 3D de Blender sobre barras/slots):** los PNG 3D de Blender (`RelicBarFrame`/`RelicSlotFrame`) colapsan en el centro y tapan `HEALTH`/`MANA`/slots. En `RelicSkinDecorator.luau`, desactivar la visibilidad del overlay 3D de Blender (`USE_BLENDER_9SLICE_OVERLAY = false`, manteniendo intactos los tokens exigidos por `REQ-M4-06` sin tocar `tests/`) y construir acabado **100% nativo en Roblox** (`UIStroke` + `UIGradient` dorado metálico, bisel interior fino y ticks `1px` nativos al `25/50/75%`).
2. **VFX Volumétricos de 7 Capas + Estelas reales:** reemplazar las esferas/cilindros primitivos de `VFXController.luau` por los **18 prefabs `MeshPart`** en `ReplicatedStorage/Assets/VFX` + `Trail` en proyectiles, cuerpo en Dash/Mana-Step/Slide y M1 + `ParticleEmitter` anime (`LightEmission 0.85–1.0`) + `PointLight` + `Beam` + números de daño flotantes (`BillboardGui`).
3. **Animaciones de Personaje (`CharacterAnimationController.luau` híbrido R15 + procedural `Motor6D`):** soporte inmediato para animaciones `R15` reales desde `AssetManifest.Animations` (pipeline Mixamo/Unity → Blender → Roblox con `KeyframeMarker` `"CastPoint"`) + **fallback procedural fluido sobre `Motor6D`** para M1 1-2-3, Casteo (solo tren superior), Ultimate, Dash, Slide, Guardia (`F`) y Evasive (`R`), de modo que el avatar deje de caminar tieso desde ya.
4. **Arcane Training Dummy estilizado:** mejorar la silueta del Dummy en `TrainingDummyService.luau` (gólem/maniquí arcano articulado con pedestal rúnico neón, hombreras, brazos, núcleo brillante y flash de impacto).

- **Siguiente paso:** Contrato ODD/TDD y prompt listo para **Bloque 2A de `M6.5`** en `prompts/2026-12-19-m65-bloque2a-vfx-animaciones-hud-nativo.md`. Batuta devuelta a Antigravity / OpenCode.

