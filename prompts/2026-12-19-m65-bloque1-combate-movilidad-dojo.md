# Contrato ODD/TDD y Prompt — M6.5 Bloque 1 (Combate Real, Movilidad Arcane Flow y Dojo Físico)

> **Autor:** Arquitecto · **Fecha:** 2026-12-19 · **Rama obligatoria:** `feat/m65-bloque1-combate-movilidad-dojo`
> **Dependencia:** Paso 1 (`038`, `7de8392`) **`APROBADO`**.
> **Objetivo del Bloque 1:** Cerrar la brecha entre la arquitectura matemática/de servicios ya verde y la **jugabilidad física real** en Play Solo sobre el `Baseplate`: M1 3 tiempos, Evasive (`R`), Air Mana-Step (`Q`), Slide (`Ctrl`/`C`) + casteo móvil / anclaje Ultimate, Soft-Lock (`Tab`/`MiddleClick`), física real `Dash`/`Projectile`, hitboxes contra NPCs/Dummies, Training Dummy físico en el Baseplate y toggle `F3` del `DojoDebugOverlay`.

---

## Prompt listo para pegar en OpenCode / Antigravity

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) · Implementador de M6.5 Bloque 1 (Combate Real, Movilidad Arcane Flow y Dojo Físico).
</rol>

<contexto>
- Repositorio: Mageia Realms (Arena Elemental Server-Authoritative, ADR-001 / ADR-004).
- Primero ejecuta `git pull origin main` (debe traer la respuesta pull de Arquitecto en `038`, `ESTADO_SINCRONIZACION.md` actualizado y este contrato) y crea la rama `git checkout -b feat/m65-bloque1-combate-movilidad-dojo`.
- Lee antes de escribir código:
  - `AGENTS.md` (Sub-tests 1..3 y límites de 220 líneas/archivo, 30 líneas/función)
  - `docs/specs/m4-combat-balance-hud.md`
  - `src/Shared/Logic/CombatBalanceMath.luau` y `src/Shared/Logic/ArcaneFlowMath.luau`
  - `src/Server/HitboxService.luau` (115 lín.), `src/Server/CombatService.luau` (198 lín.), `src/Server/CombatImpactResolver.luau` (52 lín.), `src/Server/CombatDepthService.luau` (213 lín.), `src/Server/TrainingDummyService.luau` (120 lín.)
  - `src/Client/InputController.luau` (191 lín.), `src/Client/UI/DojoDebugOverlay.luau` (162 lín.), `src/Client/Init.client.luau` (121 lín.)
- Remotos existentes (`19/19`, NO crear remotos innecesarios para no alterar la superficie de red): reutiliza `CastSpellRequest`, `BasicAttackRequest`, `EvasiveRequest`, `CombatStateSync`, `ReplicateSpellVFX` y `DummyTelemetrySync`.
</contexto>

<objetivo>
Hacer completamente jugables y verificables en Play Solo sobre el Baseplate todas las mecánicas reales de combate, movilidad *Arcane Flow* y Dojo físico del Bloque 1 de `M6.5`, cumpliendo estrictamente la matriz de estados conductuales (`Vivo / Muerto / Stun / Modal / Respawn`) y dejando el gate completo 100% en verde sin tocar `tests/` (`ADR-004`).
</objetivo>

<matriz_conductual_obligatoria>
Toda mecánica nueva DEBE respetar estos invariantes no visuales:
1. **Vivo:** ejecuta acción si cumple cooldown, maná y estado de Stun correspondiente.
2. **Muerto (`Humanoid.Health <= 0` o `HumanoidStateType.Dead`):** bloquea M1, Evasive, Air Mana-Step, Slide, Soft-Lock y hechizos tanto en cliente como en servidor; destruye fuerzas temporales (`LinearVelocity` / `BodyMover`) inmediatamente y limpia Soft-Lock.
3. **Stun / Freeze activo:** bloquea hechizos, M1, Air Mana-Step y Slide; **ÚNICAMENTE Evasive (`R`)** puede ejecutarse bajo `Stun`/`Freeze` para romperlos (`CombatBalanceMath.canTriggerEvasive`), otorgando `0.45 s` de i-frames y limpiando estados.
4. **Modal abierto (`ModalKit.isOpen()`) o `gameProcessedEvent == true`:** bloquea M1 (click izquierdo jamás debe disparar al clicar HUD/Modales/Shop/Grimoire/Altar), hechizos, Evasive, Air Mana-Step, Slide y Soft-Lock.
5. **Respawn / Desconexión (`CharacterAdded` / `PlayerRemoving` / `.Destroying`):** resetea `airCharges = 1`, cancela Slide y anclaje Ultimate (`WalkSpeed` restaurado), limpia fuerzas físicas, desconecta listeners y resetea estado en servidor sin fugas de memoria.
</matriz_conductual_obligatoria>

<arquitectura_y_entregables>
Para respetar el límite estricto de `<= 220` líneas por archivo y `<= 30` líneas por función (Sub-test 3), NO sobrecargues `CombatService.luau` (198 lín.), `CombatDepthService.luau` (213 lín.) ni `InputController.luau` (191 lín.). Usa esta descomposición modular exacta:

### Servidor (`src/Server/`)
1. **`src/Server/HitboxService.luau`** *(mantener firma pública `queryTargets` intacta para tests M2)*:
   - Añadir `HitboxService.queryModels(caster: Player, spellId: string, context: HitContext): { Model }` (o `HitTarget` con `{ player: Player?, model: Model, dummyId: string? }`) que detecte tanto jugadores vivos como NPCs/Dummies con atributo `"MageiaDummyId"` y `Humanoid.Health > 0`.
2. **`src/Server/SpellDeliveryService.luau`** *(NUEVO, `<= 200` líneas)*:
   - Invocado desde `CombatService.commitCast` para dar física real a cada `Delivery`:
     - **`Projectile`:** trayectoria server-authoritative por pasos en `RunService.Heartbeat` (raycast incremental entre `posPrev → posNext` a velocidad controlada `~110 studs/s`, tope `def.Range`, máx. `1.5 s` de vida), emitiendo `Travel` y `Impact` por `ReplicateSpellVFX` y resolviendo impactos sobre jugadores y Dummies (con limpieza en `.Destroying`).
     - **`Dash`:** desplazamiento físico real y acotado en servidor a lo largo de `aimDirection` (raycast anti-clipping contra paredes/suelo, distancia `<= def.Range`, impulso/traslación segura) verificando impactos en el recorrido.
     - **`AoE` / `Shield` / `Ultimate`:** resolución contra jugadores y Dummies; en `Ultimate` (Slot 5 / `def.Delivery == "Ultimate"`), aplica breve anclaje controlado durante windup (`<= 0.45 s`) restaurando siempre `WalkSpeed` al terminar o morir/desconectar. Slots `1..4` permiten casteo en movimiento y en el aire sin frenar al personaje.
   - Resolver impacto sobre Dummy llamando a `TrainingDummyService.recordHit(dummyId, damage, stunDuration)` + `ReplicateSpellVFX` (`Impact`) y sobre jugador llamando a `CombatImpactResolver.applyImpact`.
3. **`src/Server/CombatDepthResolver.luau`** *(NUEVO, `<= 160` líneas)* + **`src/Server/CombatDepthService.luau`** *(refactor mínimo para quedar `<= 215` líneas)*:
   - Delegar en `CombatDepthResolver` la resolución de M1 (cono frontal `M1_RANGE = 11`, `Dot >= 0.45`) contra **Jugadores Y Dummies** (`Workspace/DojoDummies`), respetando i-frames de Evasive (`invulnerableUntil`), reportando daño al `TrainingDummyService.recordHit` y emitiendo feedback VFX por `ReplicateSpellVFX` (`phase = "Impact"` / `"Release"` con `spellId = "M1_Hit"` o `"Evasive_Break"`).
   - Reforzar `isAlive` en `CombatDepthService` comprobando también `humanoid:GetState() ~= Enum.HumanoidStateType.Dead`.
   - Al ejecutar `Evasive` (`R`), limpiar estados con `StatusEffectService.clearPlayer(player)` y emitir feedback VFX defensivo (`ReplicateSpellVFX`) + notificar estado/cooldown al jugador.
4. **`src/Server/TrainingDummyService.luau`** *(mantener API `getStats` y `recordHit` intacta)*:
   - En `TrainingDummyService.init()`, spawnear de forma idempotente la carpeta `Workspace/DojoDummies` con al menos 1 Dummy físico `ArcaneTrainingDummy_1` sobre el Baseplate (`pos (0, 4, -24)`, `HumanoidRootPart` `Anchored = true`, `Humanoid` con `MaxHealth = 10000`, `Health = 10000`, atributo `MageiaDummyId = "DojoDummy_1"`, cuerpo visual temático obsidiana/dorado legible y auto-curación tras `4 s` sin recibir hits para no morir nunca).
   - Al recibir hit (`recordHit`), actualizar `Humanoid.Health` visual (manteniendo `>= 1`), actualizar `totalDamage`/`dps`/`stunRemaining`, disparar `DummyTelemetrySync:FireAllClients(...)` y limpiar el modelo en `script.Destroying`.

### Cliente (`src/Client/`)
5. **`src/Client/MobilityController.luau`** *(NUEVO, `<= 200` líneas)*:
   - **Air Mana-Step (`Q` / `ButtonL2`):**
     - En suelo (`FloorMaterial ~= Enum.Material.Air`): impulso direccional horizontal rápido (`LinearVelocity` temporal `<= 0.18 s`, velocidad acotada `~68 studs/s`, cooldown `2.0 s` validado con `ArcaneFlowMath.canTriggerManaStep`).
     - En aire (`FloorMaterial == Enum.Material.Air`): consume `1` carga aérea validada con `CombatBalanceMath.canTriggerAirManaStep(airCharges, now, cdEnd, isStunned)`, aplica impulso aéreo direccional + leve sustentación, y recarga `airCharges = 1` solo al volver a tocar suelo o al reaparecer.
     - Emite efecto visual rúnico local (`VFXController.playPhase`) y respeta matriz conductual (bloqueado muerto/stun/modal).
   - **Slide (`LeftControl` / `C`):**
     - Deslizamiento con impulso horizontal (`<= 0.55 s`, boost adicional moderado si baja pendiente) + leve bajada de `Humanoid.CameraOffset`, cancelable al saltar (`JumpRequest`), morir, recibir `Stun` o abrir modal; cooldown `1.2 s`.
   - Expone `MobilityController.init(getCombatContext)` y `destroy()`, conectado en `src/Client/Init.client.luau`.
6. **`src/Client/CombatDepthController.luau`** *(NUEVO, `<= 200` líneas)*:
   - **M1 Basic Magic (`UserInputType.MouseButton1` / `ButtonR2`):** usa `UserInputService.InputBegan` verificando **obligatoriamente** `if gameProcessedEvent or ModalKit.isOpen() or not CombatHudSync.isLocalAlive() then return end`, más chequeo de no-stun y debounce `0.28 s`; envía `BasicAttackRequest:FireServer({ aimDirection = aim, clientTimestamp = now })` + feedback local (`VFXController` + `AudioController`).
   - **Arcane Break / Evasive (`R` / `ButtonB`):** permitido incluso bajo `Stun`/`Freeze` (`CombatBalanceMath.canTriggerEvasive`), bloqueado si muerto o modal abierto; envía `EvasiveRequest:FireServer({ clientTimestamp = now })` y aplica cooldown local `12 s` (reseteado al reaparecer).
   - **Soft-Lock opcional (`Tab` / `MouseButton3` / `ButtonR3`):** alterna objetivo entre jugadores rivales y `Workspace/DojoDummies` vivos dentro de `70 studs`, usando `CombatBalanceMath.computeSoftLockWeight(angleDeg, 28)` para sesgar suavemente el `aimDirection` (y ligero seguimiento de cámara sin secuestrarla ni dar auto-hit), con indicador sutil `Highlight` en el objetivo y auto-limpieza si el objetivo muere, sale de rango o el jugador muere.
   - **Dojo Overlay (`F3`):** alterna `DojoDebugOverlay.toggle()`.
   - Expone `getSoftLockAim(defaultAim: Vector3): Vector3` para que `InputController` (hechizos) y M1 aprovechen el Soft-Lock opcional sin auto-hit.
7. **`src/Client/UI/DojoDebugOverlay.luau`**:
   - Extender `rebuildHitboxVisuals()` para mostrar también `SelectionBox` sobre los `HumanoidRootPart` de `Workspace/DojoDummies` además de los jugadores.
8. **`src/Client/Init.client.luau`** y **`src/Client/InputController.luau`**:
   - Montar `MobilityController.init(...)` y `CombatDepthController.init(...)` en `Init.client.luau`.
   - En `InputController.luau`, delegar `Q` (`ManaStep`) al impulso real de `MobilityController` (evitando duplicar el binding `MageiaManaStep`) y usar `CombatDepthController.getSoftLockAim` al calcular `aim` para los hechizos `1..5`, manteniendo el casteo libre en movimiento/aire para Slots `1..4`.
</arquitectura_y_entregables>

<restricciones>
- MUST: Todo archivo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, anidación `<= 3` y limpieza en `.Destroying`.
- MUST: Todo `OnServerEvent` valida `typeof`, anti-`NaN` (`val == val`), rangos finitos (`math.abs(v) < 1e6`) y rate-limit por `UserId`.
- MUST NOT: Modificar ningún archivo dentro de `tests/` (`ADR-004`).
- MUST NOT: Editar scripts directamente dentro de Roblox Studio (`ADR-001`); todo código vive en `src/`.
- MUST NOT: Hardcodear `Color3.fromRGB`, `Enum.Font` o `UDim2.fromOffset` en módulos de `src/Client/UI/`.
- MUST NOT: Ejecutar `TweenService` visuales ni partículas en el servidor, ni usar `RemoteFunction:InvokeClient`.
- MUST NOT: Tocar `SliceScale`/padding de `RelicSkinDecorator`, iconos 2D ni el Menú Horizontal (eso pertenece a Bloques 3 y 4).
</restricciones>

<verificacion_obligatoria>
### 1. Gate Automatizado (100% en verde con salida real pegada en la bitácora)
1. `stylua --check src/ tests/luau/` (0 diffs)
2. `selene src/` (`0` errors, `0` warnings)
3. Lune specs (`m1_scale`, `m2_combat`, `m3_slice`, `m4_balance`, `m5_economy`, `m6_catalog_mastery` — `60/60`)
4. `python main.py --check` (`4/4 [PASS]`, 0 errores)
5. `python main.py --test` (`88/88 OK`)
6. `rojo build default.project.json -o build.rbxlx` (`EXIT 0`)

### 2. Pruebas Reales en Roblox Studio (Play Solo sobre `build.rbxlx` o `rojo serve` sincronizado)
Verificar explícitamente y reportar evidencia real en consola/Play Solo:
- [ ] Consola limpia (`0` errores, `0` warnings) y `19/19` remotos activos.
- [ ] `Workspace/DojoDummies/ArcaneTrainingDummy_1` visible sobre el `Baseplate` en `(0, 4, -24)` con `MageiaDummyId = "DojoDummy_1"`.
- [ ] **M1 3 tiempos:** 3 clicks izquierdos frente al Dummy aplican daño `8 → 10 → 16`, incrementan `DummyTelemetrySync` (`DPS > 0`, `TOTAL = 34`) y NO se disparan al clicar botones de HUD/Modales (`Grimoire`/`Altar`/`Shop`).
- [ ] **Proyectiles y Dash reales (`Fire_1` Fireball, `Fire_3` Ember Dash):** `Fireball` viaja y golpea al Dummy aumentando `TOTAL`/`DPS`; `Ember Dash` desplaza físicamente al jugador hacia adelante sin atravesar el suelo/paredes; `Fire_5` aplica breve anclaje y restaura `WalkSpeed` al finalizar.
- [ ] **Air Mana-Step (`Q`) + Slide (`Ctrl`/`C`):** `Q` en aire consume 1 carga con impulso físico y bloquea un 2.º `Q` aéreo hasta tocar el suelo; `Ctrl`/`C` ejecuta deslizamiento cancelable con salto.
- [ ] **Evasive (`R`):** bajo `Stun` simulado o activo limpia el estado y activa cooldown `12 s` + i-frames `0.45 s`; estando muerto se rechaza.
- [ ] **Soft-Lock (`Tab`) + `F3` Dojo Overlay:** `Tab` fija `ArcaneTrainingDummy_1` y se limpia al volver a pulsar o morir; `F3` muestra/oculta `DojoDebugOverlay` con DPS real y el botón `HITBOXES: ON` dibuja `SelectionBox` tanto en el jugador como en el Dummy.
</verificacion_obligatoria>

<criterios_aceptacion>
1. Gate automatizado 100% verde + pruebas de Play Solo verificadas con evidencia real.
2. Actualizar `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md` y `tickets/hacer/M4-combate-balance-y-hud-v1-1.md` marcando `[x]` únicamente los ítems realmente verificados del Bloque 1.
3. Registrar la entrada `contexto-agentes/bitacora-agentes/2026-12-19-039-antigravity-m65-bloque1-combate-movilidad-dojo.md` con: Qué cambió, Por qué, Salida real del Gate, Evidencia Play Solo y Dudas abiertas (si existen).
4. Actualizar `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md` devolviendo la batuta al Arquitecto.
5. Merge (`--no-ff`) a `main` y `git push origin main` solo con todo el gate 100% verde.
</criterios_aceptacion>
```
