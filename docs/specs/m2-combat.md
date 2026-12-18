# Spec M2 — Motor de Combate Server-Authoritative, Defensa y Reacciones Base

> **Estado:** Aprobada por Arquitectura (ODD + ADR-004 + ADR-006) · **Fecha:** 2026-12-18
> **Dependencias:** `M1` cerrada (`tickets/done/M1-nucleo-ui-theme-animator.md`).
> **Rol en M2:** OpenCode implementa el **100% de `src/`** en rama `feat/m2-combat-engine` (la excepción de `018` terminó en M1).
> **Regla de seguridad (`AGENTS.md §4.2` / `ADR-006`):** El cliente **NUNCA** es fuente de verdad para daño, cooldown, maná, posición de impacto ni objetivo. Toda regla vive en el servidor y toda matemática pura vive en `src/Shared/Logic/CombatRules.luau` (testeable en Lune).

---

## 1. Arquitectura de Módulos (≤ 220 líneas/archivo, ≤ 30 líneas/función, ≤ 4 parámetros)

| Archivo | Capa | Responsabilidad única |
|---|---|---|
| `src/Shared/Logic/CombatRules.luau` | Lógica pura (Lune, sin `game:GetService`) | Reglas puras deterministas: (1) validación/consumo de maná y regeneración acotada, (2) chequeo de cooldown, (3) **Diminishing Returns** de `Stun`/`Freeze` (`1.º = 100%`, `2.º en < 8s = 50%`, `3.º = Inmune 4s`), (4) **Arcane Guard / Parry** (ventana perfecta `<= 0.28s` = `0%` daño + reflejo; guardia sostenida = `55%` mitigación), (5) **Reacciones Elementales** (`Burn + Wind → Firestorm`, `Freeze + Lightning → Superconduct`, `Freeze + Heavy → Shatter`, con techo `<= +25%` bonus), (6) guardias anti-`NaN`/`huge`. |
| `src/Server/StatusEffectService.luau` | Servidor | Estado alterado autoritativo por `Humanoid` / `UserId`: `Burn` (DoT periódico seguro), `Stun`, `Freeze`, `Knockback` (impulso acotado), **Diminishing Returns** delegados a `CombatRules`, verificación `isStunned`, limpieza obligatoria en `PlayerRemoving` y `.Destroying`. |
| `src/Server/HitboxService.luau` | Servidor | Detección espacial Server-Authoritative usando `workspace:GetPartBoundsInRadius` / `GetPartBoundsInBox` (`OverlapParams`) para `AoE`/`Shield`/`Ultimate` y `workspace:Raycast` por pasos (`RaycastParams`) para `Projectile`/`Dash`. Excluye al lanzador, valida que el objetivo esté vivo (`Humanoid.Health > 0`) y dentro del rango `SpellDef.Range`, nunca acepta `hitPosition` ni `targetHumanoid` del cliente. |
| `src/Server/CombatService.luau` | Servidor | Orquesta el ciclo de combate: mantiene `PlayerCombatState` (Maná + regeneración en `Heartbeat`, Cooldowns, estado de `Guard`/`Parry`), valida `castSpell(player, payload)` (vivo, no aturdido, maná y cooldown vía `CombatRules`), descuenta recurso, dispara `ReplicateSpellVFX:FireAllClients` (`UnreliableRemoteEvent`, fases `"Release"` y `"Impact"` — **PROHIBIDO** instanciar `TweenService` o partículas en el servidor), ejecuta `HitboxService` + `StatusEffectService` + reacciones elementales, sincroniza estado al dueño vía `CombatStateSync:FireClient` y limpia memoria en `PlayerRemoving` y `.Destroying`. |
| `src/Server/Init.server.luau` | Bootstrap servidor | Inicializa remotos (manteniendo idempotencia `MageiaServerReady`), arranca `CombatService.init()` y conecta `SpellRequestService.connect(CombatService.handleCastRequest)` (eliminando el stub vacío de F0). |

---

## 2. Matriz de Requerimientos Verificables (`REQ-M2-01` .. `REQ-M2-10`)

> **Política ADR-004:** Si falla **1 solo requerimiento**, la entrega de M2 es **RECHAZADA**. Prohibido modificar o suavizar `tests/test_req_m2_combat.py` o `tests/luau/m2_combat.spec.luau`.

| ID | Requerimiento (Given / When / Then) | Prueba automática |
|---|---|---|
| **REQ-M2-01** | **Given** `src/Shared/Logic/CombatRules.luau` **When** se audita y se ejecuta en Lune **Then** es `--!strict`, NO usa `game:GetService`, usa `table.freeze` y expone `canCast`, `computeManaRegen`, `computeDiminishingReturn`, `resolveParry` y `resolveReaction` con guardias anti-`NaN`/`huge`. | `tests/test_req_m2_combat.py` + `tests/luau/m2_combat.spec.luau` |
| **REQ-M2-02** | **Given** impactos repetidos de `Stun` o `Freeze` dentro de `8 s` **When** se llama `CombatRules.computeDiminishingReturn` **Then** 1.º aplica `1.0` (100%), 2.º aplica `0.5` (50%), 3.º devuelve `0` e inmunidad de `4 s`, y tras expirar la ventana de `8 s` se reinicia a `1.0`. | `tests/luau/m2_combat.spec.luau` |
| **REQ-M2-03** | **Given** un ataque entrante contra un objetivo en `Arcane Guard` **When** se llama `CombatRules.resolveParry` **Then** dentro de ventana perfecta (`<= 0.28 s`) devuelve daño `0` y `deflected = true`; en guardia sostenida (`> 0.28 s`) mitiga `55%` (`multiplier = 0.45`); fuera de guardia devuelve daño íntegro. | `tests/luau/m2_combat.spec.luau` |
| **REQ-M2-04** | **Given** un objetivo con estado activo (`Burn`, `Freeze`) golpeado por un elemento compatible (`Wind`, `Lightning`, `Fire`) **When** se llama `CombatRules.resolveReaction` **Then** detecta `"Firestorm"`, `"Superconduct"` o `"Shatter"` con multiplicador acotado `<= 1.25` (nunca inflación descontrolada). | `tests/luau/m2_combat.spec.luau` |
| **REQ-M2-05** | **Given** `src/Server/StatusEffectService.luau` **When** aplica `Burn`, `Stun`, `Freeze` o `Knockback` **Then** usa `CombatRules`, actualiza DoT de `Burn` y expiraciones sin bloquear hilos, expone `applyStatus`, `isStunned`, `getActiveStatuses`, `clearPlayer` y limpia conexiones/tablas en `PlayerRemoving` y `.Destroying`. | `tests/test_req_m2_combat.py` |
| **REQ-M2-06** | **Given** `src/Server/HitboxService.luau` **When** resuelve hechizos `Projectile`, `AoE`, `Dash`, `Shield` o `Ultimate` **Then** usa `OverlapParams` y `RaycastParams`, excluye al caster (`FilterDescendantsInstances`), valida rango finito y devuelve objetivos vivos sin aceptar coordenadas de impacto del cliente. | `tests/test_req_m2_combat.py` |
| **REQ-M2-07** | **Given** `src/Server/CombatService.luau` **When** recibe una petición validada por `SpellRequestService` **Then** consulta `SpellDefinitions` en servidor, verifica estado vivo/no-aturdido/maná/cooldown vía `CombatRules`, deduce maná/cooldown, dispara `HitboxService` + `StatusEffectService`, sincroniza estado por `CombatStateSync:FireClient`, replica VFX por `ReplicateSpellVFX:FireAllClients` (`UnreliableRemoteEvent`) y limpia en `PlayerRemoving`/`.Destroying`. | `tests/test_req_m2_combat.py` |
| **REQ-M2-08** | **Given** `src/Server/Init.server.luau` **When** arranca el servidor **Then** inicializa `CombatService` y conecta `SpellRequestService.connect` al handler real de `CombatService` (sin stub vacío `return`). | `tests/test_req_m2_combat.py` |
| **REQ-M2-09** | **Given** todos los módulos de M2 **When** corre el gate de seguridad y legibilidad (`python main.py --check`) **Then** 0 `InvokeClient`, 0 `TweenService`/`ParticleEmitter` en `src/Server`, `--!strict`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros y 0 nombres basura. | `tests/test_req_m2_combat.py` + `python main.py --check` |
| **REQ-M2-10** | **Given** el toolchain Rokit + Studio MCP **When** OpenCode entrega M2 **Then** pasan `stylua --check src`, `selene src`, `lune run tests/luau/m1_scale.spec.luau`, `lune run tests/luau/m2_combat.spec.luau`, `python main.py --check`, `python main.py --test`, `rojo build default.project.json -o build.rbxlx` y Play Solo en Studio MCP con consola `null` (0 errores de servidor al cargar y simular casteo sobre Dummy). | Gate completo en entrega M2 |

---

## 3. Anti-Metas (Motivo de Rechazo Inmediato)
- Confiar en `damage`, `manaCost`, `cooldown`, `hitPosition` o `targetHumanoid` enviados por el cliente.
- Instanciar `TweenService`, `ParticleEmitter`, `Beam` o sonidos visuales dentro de `src/Server/`.
- Usar `RemoteFunction:InvokeClient`.
- Dejar fugas de memoria por jugador desconectado (no borrar `UserId` en `PlayerRemoving`).
- Suavizar o modificar `tests/test_req_m2_combat.py` o `tests/luau/m2_combat.spec.luau`.
