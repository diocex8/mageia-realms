# PLANNING — Arquitectura Maestra, Sistemas de Roblox Studio y Flujo de Desarrollo (`Mageia Realms` v2.3)

> **Fecha:** 22-Dic-2026 · **Estado:** `F0`/`F0.5` cerradas · `M1`..`M6` base completos · **`M6.5` Bloque 3E COMPLETADO (`148/148` assets reales, `Mageia Realms Dev v27`, listo para auditoría `050` y apertura de `M7A`)** · **Roadmap `F0 → M9`** sincronizado 1:1 con `tickets/`
> **Orquestación de Agentes:** **Arquitecto** (diseño, specs, guardrails `ARCH-01..05`, QA, auditoría) · **Antigravity + Studio MCP + Blender 3.6 LTS** (código `src/*.luau`, Rojo/Rokit/Lune/Selene, modelos VFX low-poly, Flipbooks `4×4`/`8×8`, clips R15 y assets 2D `ScaleType.Fit` sin 9-slice en remates ornamentales).
> **Bucle Adictivo + Arte Propio:** Combina combate fluido desacoplado + bucle dopaminérgico rejugable (`gameplay-loop-retention/SKILL.md`) + `docs/GDD.md` v1.3 + `docs/ART_DIRECTION.md` v1.2 + `docs/UI_UX_GUIDE.md §10` + `docs/VFX_ANIMATION_GUIDE.md` v2.0 + `docs/QA_TESTING_MATRIX.md`.

---

## 0. Auditoría Arquitectónica del Plan Inicial (PROS, CONTRAS y 7 Huecos Resueltos)

| # | Aspecto del Plan Inicial | Veredicto | Hueco Detectado (Qué estaba pobre) | Solución Arquitectónica Definitiva |
|---|---|---|---|---|
| 1 | **Rojo + Roblox Studio MCP juntos** | ⚠️ Hueco Crítico | Si el agente edita scripts en Studio vía MCP y luego se ejecuta `rojo sync`, Rojo pisa y borra los cambios hechos en Studio (dos fuentes de verdad en conflicto). | **Regla de Autoridad Híbrida (`AGENTS.md §3`):** `src/*.luau` (Rojo + Git) es dueño del 100% de los scripts. El MCP de Studio solo toca `Workspace`, `Lighting`, `SoundService`, prefabs 3D/VFX y pruebas en vivo. |
| 2 | **Estructura del `DataModel` de Roblox** | ⚠️ Estaba pobre | Decir "carpetas en `ReplicatedStorage` y `ServerScriptService`" no define quién calcula hitboxes, quién reproduce partículas ni cómo evitar lag de red. | **Mapa completo del `DataModel` (§1) + Arquitectura Server-Authoritative con VFX Client-Predicted (§2):** el servidor valida maná/cooldown/hitbox y emite `UnreliableRemoteEvent`; los clientes renderizan VFX/Tweens a 60+ FPS. |
| 3 | **UI/UX en Luau ("usar Scale")** | ⚠️ Incompleto | Usar `Scale` puro rompe textos y `UIStroke.Thickness` en 4K vs. móvil. No contemplaba el notch del teléfono (`ScreenInsets`), `CanvasGroup` ni cómo estructurar primitivos UI. | **Arquitectura UI/UX de 4 Capas (§3):** `ScreenInsets.DeviceSafeInsets` + controlador `UIScale` base `1920x1080` + `CanvasGroup` para transiciones + `UITheme.luau` + `UIAnimator.luau` (tweens simples con presupuesto). |
| 4 | **Toolchain local (Rokit / Rojo / Selene / Lune)** | ❌ Hueco Real | Se asumió que los binarios de Roblox ya estaban instalados. En la PC hay **Git 2.53, Node v24.16, Python 3.14.2 y Roblox Studio**, pero **no** estaban preinstalados `rokit`/`selene`/`lune`. | **Gate Nativo en Python 3.14 (`main.py --check`) + Configuración Rojo/Rokit lista (§7):** igual que en `std agent`, un validador estático AST en Python ejecuta los **3 Sub-tests sobre Luau** hoy mismo con 0 dependencias externas, mientras `rokit.toml` y `default.project.json` quedan listos para sincronizar con Studio. |
| 5 | **Estrategia "Copiar mecánicas primero, guiar arte después"** | ⚠️ Riesgo de retrabajo | Si los colores, fuentes, sonidos y partículas se escriben dentro de los scripts de hechizos, cambiar el arte después obliga a reescribir todo el juego. | **Patrón Token & Profile Driven (§3 y §4):** El combate solo usa IDs (`"Fire"`, `"Fireball"`). Todo color, forma, sonido y partícula vive en `UITheme.luau` y `ElementVFXProfile.luau`. Cambiar el arte es cambiar un archivo de tokens. |
| 6 | **Delegación, Orquestación y Prompting (Claude)** | ⚠️ Faltaba en reglas | No estaba codificado cómo redactar prompts verificables para subagentes, UI, combate o ForgeGUI sin caer en "AI slop". | **Integrado en `AGENTS.md §8`, `.agents/skills/prompt-craft/SKILL.md` y `kb/wiki/reglas-prompting.md`** con las 10 leyes de Anthropic y 5 plantillas listas para copiar. |
| 7 | **Instalación de Skills sin colgar el entorno** | ✅ Corregido | `npx skills add` masivo puede tardar >1 min (Trampa #1 de `errores-conocidos.md`). | Se copian las skills probadas de `auto-cotization` y `std agent` y se descargan directamente los `SKILL.md` de los repositorios líderes de Roblox (`gamedev-skills`, `tabooharmony/roblox-brain`, `el4cteo/roblox-skills`). |

---

## 1. Mapa Completo del `DataModel` de Roblox Studio y Relación entre Componentes

En Roblox Studio, cada servicio del `DataModel` tiene reglas estrictas de replicación, memoria y seguridad. Esta es la estructura exacta del proyecto:

```text
game (DataModel)
├── Workspace                              [Autoridad: Studio MCP para mapa/física · Código para combate]
│   ├── Map                                (Geometría estática, zonas de destrucción, iluminación ambiental)
│   ├── SpawnLocations                     (Puntos de aparición seguros con ForceField controlado)
│   ├── Characters                         (Modelos de jugadores vivos en combate; CollisionGroup = "Characters")
│   ├── ActiveProjectiles                  (Contenedor visual en cliente / marcadores de servidor)
│   └── Drops                              (Cristales de Maná / Shards de Gemas en el mapa)
│
├── ReplicatedStorage                      [Replicado a Servidor y Cliente — LECTURA COMPARTIDA]
│   ├── Shared/                            (Sincronizado por Rojo desde src/Shared/)
│   │   ├── Types.luau                     (Contratos Luau --!strict: SpellDef, ElementDef, CombatState, ThemeTokens)
│   │   ├── SpellDefinitions.luau          (Catálogo declarativo de elementos y sus 5 hechizos: costos, cooldowns, hitboxes)
│   │   ├── UITheme.luau                   (Design System central: paleta base, acentos por elemento, fuentes, curvas, SFX IDs)
│   │   ├── UIAnimator.luau                (Microinteracciones: un tween + un SFX por botón, shake corto, cooldown radial)
│   │   ├── ElementVFXProfile.luau         (Perfiles visuales/sonoros desacoplados por elemento para las 4 fases del hechizo)
│   │   └── AssetManifest.luau             (Registro único de rbxassetid:// para iconos de ForgeGUI, sonidos y animaciones)
│   ├── Remotes/                           (Creados o validados al iniciar el servidor)
│   │   ├── CastSpellRequest               (RemoteEvent: Cliente → Servidor, intención de lanzar hechizo)
│   │   ├── SelectElementRequest           (RemoteEvent: Cliente → Servidor, equipar/comprar elemento)
│   │   ├── CombatStateSync                (RemoteEvent: Servidor → Cliente, actualización autoritativa de Maná/Cooldown/Status)
│   │   └── ReplicateSpellVFX              (UnreliableRemoteEvent: Servidor → Todos los Clientes, disparo de VFX/SFX en 4 fases)
│   └── Assets/                            (Modelos de partículas, Beams y meshes en Studio)
│
├── ServerScriptService                    [SOLO SERVIDOR — Invisible para el cliente / Anti-Exploit]
│   └── Server/                            (Sincronizado por Rojo desde src/Server/)
│       ├── Init.server.luau               (Punto de entrada del servidor: inicializa servicios en orden determinista)
│       ├── CombatService.luau             (Validador de casteo, maná, cooldowns, estados alterados y aplicación de daño)
│       ├── HitboxService.luau             (Detección espacial Server-Authoritative con OverlapParams y RaycastParams)
│       ├── StatusEffectService.luau       (Máquina de estados: Burn, Freeze, Stun, Knockback, InvulnerabilityFrames)
│       └── PlayerDataService.luau         (DataStoreService con Session-Locking, guardado de Shards, Nivel y Elementos)
│
├── StarterPlayer
│   ├── StarterPlayerScripts               [SOLO CLIENTE — Se clona una vez al entrar el jugador]
│   │   └── Client/                        (Sincronizado por Rojo desde src/Client/)
│   │       ├── Init.client.luau           (Punto de entrada del cliente: monta UI reactiva, input y receptor de VFX)
│   │       ├── InputController.luau       (ContextActionService: teclas 1-5, ratón, botones táctiles móvil y gamepad)
│   │       ├── VFXController.luau         (Renderizador local de las 4 fases: Windup, Release, Travel, Impact + CameraShake)
│   │       ├── AudioController.luau       (Pool de sonidos 2D/3D con variación aleatoria de Pitch ±8% anti-fatiga auditiva)
│   │       └── UI/
│   │           ├── ScreenScaler.luau      (Calcula UIScale dinámico desde base 1920x1080 y respeta DeviceSafeInsets)
│   │           ├── HUDView.luau           (Barras de Vida/Maná con UIGradient animado, Hotbar de 5 ranuras y Cooldown radial)
│   │           └── ElementSelectModal.luau(Menú de selección/tienda de elementos con apertura Back + BlurEffect)
│   └── StarterCharacterScripts            (Scripts ligados al ciclo de vida del personaje cada vez que reaparece)
│
├── StarterGui                             [Vacío o con ResetOnSpawn = false; la UI se construye desde src/Client/UI/]
├── Lighting                               [Atmosphere, BloomEffect, ColorCorrectionEffect, BlurEffect dinámico para menús]
└── SoundService                           [SoundGroups: Master → SFX_Combat, SFX_UI, Ambience, Music]
```

---

## 2. Arquitectura del Ciclo de Combate (Cómo se Relacionan los Componentes en Tiempo Real)

Para que el combate se sienta instantáneo como en los mejores juegos de pelea de Roblox pero sea **imposible de hackear**, cada hechizo sigue este flujo de 6 pasos:

```text
[Jugador presiona Tecla "1" / Botón Táctil]
       │
       ▼
1. InputController (Cliente)
   • Verifica predicción local: ¿está vivo, sin Stun y con Cooldown libre y Maná suficiente?
   • Si NO: dispara `UIAnimator.shakeInsufficientMana()` o flash de cooldown en la Hotbar + sonido seco (0 tráfico de red).
   • Si SÍ: reproduce animación de `Windup` local inmediata (0 ms de latencia percibida) y envía:
     `CastSpellRequest:FireServer({ spellId = "Fire_1", aimDirection = unitVector, clientTimestamp = os.clock() })`
       │
       ▼
2. CombatService (Servidor — Única Autoridad)
   • Valida tipos (`typeof`), anti-NaN (`v == v`), magnitud de `aimDirection`, rate-limit (< 12 req/s).
   • Verifica en la tabla autoritativa del servidor: `playerState.mana >= spell.manaCost`, `now >= cooldownEnd`, `not isStunned`.
   • Descuenta maná, registra nuevo `cooldownEnd` y sincroniza al dueño con `CombatStateSync:FireClient(player, state)`.
       │
       ▼
3. Replicación Visual No-Bloqueante (Servidor → Clientes)
   • El servidor emite `ReplicateSpellVFX:FireAllClients({ casterId, spellId, phase = "Release", originCFrame, aimDir })`
     usando `UnreliableRemoteEvent` (baja latencia, sin bloquear cola TCP de eventos críticos).
       │
       ▼
4. HitboxService & StatusEffectService (Servidor)
   • Para ataques instantáneos/AoE: ejecuta `workspace:GetPartBoundsInBox(hitboxCFrame, size, overlapParams)`.
   • Para proyectiles: avanza un raycast por pasos (`workspace:Raycast(prevPos, stepVec, rayParams)`) en `RunService.Heartbeat`.
   • Al impactar un enemigo válido: calcula daño, aplica estado (`Burn`, `Stun`, `Knockback`) y emite
     `ReplicateSpellVFX:FireAllClients({ spellId, phase = "Impact", hitPosition, hitNormal, hitTargetId })`.
       │
       ▼
5. VFXController & AudioController (Todos los Clientes)
   • Al recibir `"Release"` / `"Impact"`: lee `ElementVFXProfile[elementId]`, emite ráfaga de partículas (`ParticleEmitter:Emit(N)`),
     anima `Beam`/luces con `TweenService` local, aplica sacudida de cámara proporcional a la distancia y reproduce SFX con `PlaybackSpeed = Random(0.92, 1.08)`.
       │
       ▼
6. HUDView & UIAnimator (Cliente)
   • La barra de Maná se desliza con interpolación suave, la ranura de la Hotbar ejecuta el barrido de cooldown y al terminar emite **un solo** pulso `"ReadyFlash"`.
```

---

## 3. Arquitectura UI/UX Anti-Genérica en Roblox Studio

### 3.1 Por qué las interfaces hechas con IA se ven baratas (y cómo lo prohibimos por arquitectura)
Las IAs suelen generar un `Frame` negro (`0,0,0` al `0.5` de transparencia) con `UICorner(0,8)` y un `TextButton` plano sin estados. En `Mageia Realms`, la UI se construye en **4 capas obligatorias**:

| Capa | Módulo (`src/`) | Componentes Nativos de Roblox que Orquesta | Regla de Diseño |
|---|---|---|---|
| **1. Tokens (`UITheme`)** | `src/Shared/UITheme.luau` | `Color3`, `ColorSequence`, `NumberSequence`, `Font` | Máximo 3 tonos base de superficie + 1 paleta de acento por elemento (`Primary`, `Glow`, `DarkShade`). Prohibido usar colores sueltos fuera de este archivo. |
| **2. Movimiento (`UIAnimator`)** | `src/Shared/UIAnimator.luau` | `TweenService`, `UIScale`, `UIStroke`, `UIGradient`, `Lighting.BlurEffect` | • **Hover:** `UIScale` a `1.04`–`1.06` + un cambio de borde (`Quad/Out`, `0.10`–`0.14s`)<br>• **Press:** compresión a `0.94`–`0.97` (`Quad/Out`, `0.07`–`0.09s`) + **un** SFX<br>• **Modal Open:** `CanvasGroup` + `Back` y `BlurEffect ≤ 14` solo en modales<br>• **Barras:** interpolación suave + un solo pulso al terminar el cooldown. Presupuesto completo en `docs/UI_UX_GUIDE.md §4`. |
| **3. Escala y Contenedores (`ScreenScaler`)** | `src/Client/UI/ScreenScaler.luau` | `ScreenGui` (`DeviceSafeInsets`), `UIScale`, `UIAspectRatioConstraint`, `CanvasGroup` | Todo panel principal usa `CanvasGroup` (permite hacer fade de opacidad con `GroupTransparency` sin iterar hijos) y `Scale` relativo, adaptado automáticamente a PC (1080p/4K), Móvil y Consola. |
| **4. Vistas (`HUDView`, `Modals`)** | `src/Client/UI/*.luau` | `UIListLayout`, `UIGridLayout`, `UIPadding`, `ImageLabel` (9-slice / sprites ForgeGUI) | Cada ranura de hechizo tiene 4 sub-capas: (1) Marco inclinado/biselado con `UIGradient`, (2) Icono PNG transparente de ForgeGUI, (3) Máscara de Cooldown + contador en décimas (`1.4s`), (4) Insignia de tecla (`[1]`–`[5]`) que rompe el borde superior. |

---

## 4. Sistema de VFX, Animaciones y Audio ("Game Feel & Juice")

Cada hechizo en `SpellDefinitions.luau` y `ElementVFXProfile.luau` define obligatoriamente **4 fases sensoriales**:

1. **Fase 1 — Anticipación (`Windup`, 0.15s–0.40s):**
   - Animación de postura del personaje (`AnimationTrack` con prioridad `Action2`).
   - Anillo o runa de carga en las manos/suelo (`Attachment` + `ParticleEmitter` convergente).
   - Sonido ascendente de carga elemental (le da al rival una ventana justa de lectura/counterplay).
2. **Fase 2 — Liberación (`Release`):**
   - Flash corto de `PointLight` en el punto de disparo (`Tween` de `Brightness` a `0` en `0.12s`).
   - Onda expansiva direccional (`MeshPart` o partículas con `Orientation = VelocityParallel`).
   - Sonido principal de disparo con variación de tono (`PlaybackSpeed` entre `0.92` y `1.08`).
3. **Fase 3 — Trayectoria (`Travel`):**
   - Proyectil con núcleo brillante + `Trail` o `Beam` con `TextureSpeed` activo y partículas secundarias (chispas, brasas, gotas o arcos eléctricos).
4. **Fase 4 — Impacto (`Impact`):**
   - Explosión por capas: destello central (`0.08s`), onda de choque rápida (`0.20s`), escombros/chispas con gravedad (`Acceleration = Vector3.new(0, -35, 0)`) y humo/residuo que se disipa suave.
   - `Highlight` fugaz sobre el personaje golpeado (`FillColor` del elemento por `0.10s`) para confirmar el hit visualmente a distancia.
   - Sacudida de cámara (`CameraShake`) atenuada por distancia (`1 / math.max(1, distance / 25)`).

---

## 5. Roles de Importancia (Gates de Calidad del Proyecto)

Aunque trabajemos con agentes de IA, cada cambio cruza **8 roles con entregables y criterios de rechazo** (detallados en `docs/ROLES.md`):

1. **Product Owner & Game Director (Dueño + Orquestador):** Define alcance, aprueba la dirección de arte y prioriza el backlog en `kb/ideas/BACKLOG.md`.
2. **Lead Systems Architect:** Custodia el `DataModel`, la separación Rojo vs. MCP, los contratos en `Types.luau` y el desacoplamiento Mecánica vs. Skin.
3. **Combat & Gameplay Designer:** Define tiempos de `Windup`/`Cooldown`, costos de maná, sinergias/combos entre elementos y legibilidad del combate (que ningún ataque sea invisible o injusto).
4. **Art Director & Style Guardian:** Custodia `docs/ART_DIRECTION.md`, `UITheme.luau` y las referencias/anti-referencias para que ningún icono de ForgeGUI ni partícula desentone.
5. **UI/UX & Motion Engineer:** Programa `ScreenScaler`, `UIAnimator`, `HUDView` y menús asegurando 60 FPS, soporte táctil/gamepad y cero rectángulos genéricos.
6. **Luau Security & Backend Engineer:** Programa `CombatService`, `HitboxService`, `StatusEffectService` y `PlayerDataService` bajo `--!strict` con protección anti-exploit total.
7. **VFX, Animation & Sound Designer:** Ensambla `ElementVFXProfile.luau`, curvas de partículas, `Beams`, `CameraShake` y mezcla de `SoundGroups`.
8. **QA & Performance Auditor:** Ejecuta los 3 Sub-tests (`python main.py --check`), simulador de dispositivos/red en Studio y audita presupuestos de `MicroProfiler` y memoria.

---

## 6. Flujo Paso a Paso para Crear el Juego (Roadmap Refactorizado `F0 → M9` — Sincronizado 1:1 con `tickets/`)

| Fase | Nombre | Estado | Qué se Construye (Responsable) | Criterio de Listo (Gate de Aceptación) |
|---|---|---|---|---|
| **F0 / F0.5** | **Bases, Arquitectura, KB y Gates** | ✅ `DONE` | `AGENTS.md`, `PLANNING.md`, `kb/` (36 docs oficiales), `.agents/skills/` (48 skills), contratos Luau y validador `main.py`. | `python main.py --check` 4/4 PASS + Rokit/MCP operativos. |
| **M1** | **Núcleo UI/UX (`ScreenScaler` + `HUDView`)** | 🟡 `EN PROGRESO` *(Base ✅)* | `ScreenScaleMath`, `ScreenScaler`, `ResourceBar`, `HotbarSlot`, `HUDView`, `UIAnimator`, `UITheme`. **Pendiente (`tickets/hacer/M1`):** HUD Compuesto 3 Partes (`ScaleType.Fit` sin 9-slice, Medallón Octogonal + 2 barras apiladas `"562 / 720"`), 35 iconos, tipografía arcana (`ARCH-03`), margen móvil portrait y avisos discretos de movilidad/defensa. | Gate `4/4` + `ARCH-01..05` verde; cierre definitivo al completar `tickets/hacer/M1`. |
| **M2** | **Motor de Combate Server-Authoritative + Defensa + Reacciones** | 🟡 `EN PROGRESO` *(Base + Integración ✅)* | `CombatRules`, `StatusEffectService`, `HitboxService`, `CombatService`, `CombatImpactResolver`, `SpellDeliveryService`, `CombatProgressionBridge`. **Pendiente (`tickets/hacer/M2`):** espera real de `Windup` + `Interruptible` en servidor (`Error #39`) y prueba Multi-Client 2 jugadores. | Base `REQ-M2-01..10` verde + `Error #39` cerrado; cierre definitivo al completar `tickets/hacer/M2`. |
| **M3** | **Vertical Slice Jugable + *Game Feel* (*Arcane Flow* + *Surge Boons*)** | 🟡 `EN PROGRESO` *(Base + Meshes ✅)* | `ArcaneFlowMath`, `AudioController`, `VFXController`, `VFXMeshLayers`, `VFXRecipes`, `InputController`, `SurgeBoonService`, `18/18` `.fbx` aprobados. **Pendiente (`tickets/hacer/M3`):** Flipbooks `4×4`/`8×8` + pooling real + sincronía visual proyectil (`Error #38`) y SFX reales 4 fases. | Base `REQ-M3-01..10` verde + Flipbooks/SFX; cierre definitivo al completar `tickets/hacer/M3`. |
| **M4** | **Profundidad de Combate, Movilidad Real, Dojo y HUD/Lobby v1.1** | 🟡 `EN PROGRESO` *(Combate/Movilidad ✅)* | `CombatBalanceMath`, `CombatDepthService`, `TrainingDummyService`, `DojoGuardDummy`, `DummyRigBuilder`, `LoadingScreen`, `LobbyMenuView`, `ArenaContextBar`, `DojoDebugOverlay`, `ImpactJuiceController`, Baseplate + 24/24 assets base. **Pendiente (`tickets/hacer/M4`):** Fix `#35` (`LoadingScreen` anti-hang), rediseño anti-slop del Lobby (`ARCH-02`) y animaciones `PreSimulation`/R15 (`#36`). | Base `REQ-M4-01..10` verde + Fix `#35/#36`; cierre definitivo al completar `tickets/hacer/M4`. |
| **M5** | **Persistencia (`ProfileStore`), Economía Dual, `Rune Forge` y Quests** | 🟡 `EN PROGRESO` *(Drops/Quests ✅)* | `ProfileSchema`, `EconomyForgeMath`, `PlayerDataService`, `ArenaDropService`/`Spawner`/`Controller`, `RuneForgeService`, `QuestService`/`Popover`, `EconomyDockView` v2, `RuneForgeModal`. **Pendiente (`tickets/hacer/M5`):** Fix `#37` (no ocultar `ALTAR`/`SHOP` al pulsar `F`), eliminar `addDiamond` (`ARCH-02`) y enlazar iconos propios. | Base `REQ-M5-01..10` verde + Fix `#37`; cierre definitivo al completar `tickets/hacer/M5`. |
| **M6** | **Catálogo Elemental V1, Reacciones, Maestría y `Fusion Altar`** | 🟡 `EN PROGRESO` *(Sistemas ✅)* | `ElementCatalogV1` (`35` hechizos), `MasteryFusionMath`, Reacciones V1, `MasteryService`, `FusionService`, `LoadoutPresetService` (Mix-and-Match + 3 Presets), `KeybindController`/`Modal` IAS, `GrimoireModal`, `FusionAltarModal`, `18/18` `.fbx`. **Pendiente (`tickets/hacer/M6`):** rediseño doble página Grimorio, tipografía arcana (`ARCH-03`) e iconos sin `addDiamond`. | Base `REQ-M6-01..10` verde + rediseño anti-slop; cierre definitivo al completar `tickets/hacer/M6`. |
| **M6.5** | **Tracker Maestro de Cierre (`M1`–`M6`) — Guardrails, QA 4 Capas, HUD 1:1 y Combate Cohesivo** | ✅ `CERRADO (v27)` | Completados: Paso 1 (`038`), Bloque 1..3D (`039`–`049`) y **Bloque 3E (`050`):** HUD esquinado (`GuiService:GetGuiInset() / HudScale.Scale` Top-Left + `Y=0.014` Top-Right) + drops ocultos en Lobby, `MouseAimResolver` (`52.3°` off-center + yaw turn), preload Flipbooks `4×4` + v2 (`FlameBurst`/`MistCloud`), **`38/38` SFX** `44.1 kHz` WAV + **`3/3` Wordmarks** ForgeGUI `1024×256` (`148/148 = 100.0%`), hook `--from-forgegui` y `Mageia Realms Dev v27`. | Cerrado en `main` (`4cdf34e`); abre `M7` Refactor de Combate, Movilidad, VFX/SFX y HUD (`docs/PLAN_M7_REFACTOR_COMBATE_MOVILIDAD_VFX.md`). |
| **M7** | **Refactor Combate Data-Driven (7 Movesets Únicos), Movilidad PvP 8-Dir, VFX/SFX AAA, Loading/HUD y Mundo (*Continental Valley*)** | ✅ `CERRADO (v44)` *(M7 Mundo pendiente)* | **M7.1–M7.5B (`docs/PLAN_M7_REFACTOR_COMBATE_MOVILIDAD_VFX.md`):** **(F1 ✅ `051`):** `ElementRegistry` + `MovesetConfig` (**7 Movesets Únicos**), `Looped=false` + `Impact` marker, `CombatStateMachine` (8 estados) + `InputBuffer (0.15s)` + `SpatialQuery`, `v33`; **(F2 ✅ `052`):** `MobilityRules` + `LinearVelocity PerAxis` 8-dir `Exponential/Out`, Stamina `0..100`, `DashAttack`, `Slide-Jump`, **8 clips R15 (`24` total)**, `v34`; **(F3 ✅ `053`):** 5 hotfixes + `BlockHold` (`94936465660729`) + `BlockShieldVFX`, **12 texturas `7VQpF5ERE0M`**, **3 meshes `<3k` tris (`21/21`)**, `13` SFX cálidos `<6.5 kHz`, `v39`; **(F4 ✅ `054`):** **38/38 SFX cálidos live**, `Element_Fire` ForgeGUI + Atlas 2 (`107076179935750`), `LoadingScreen` rúnica multicapa + `LoadingPreloadHelper`, HUD simétrico (`delta=0.00 px`), `v41`; **(F5 ✅ `055`):** **`54/54` iconos cohesivos** (`131014615762813` Spells + `93131052646399` Emblems/Economy, `0 fallback`), logo `TitleWordmark` esquinado, Dual-Core `Beam`, `CoreEmitter`, **`ARCH-06..08` (`8/8 [PASS]`)**, `v42`; **(F5B ✅ `056`):** **`7/7` VFX, texturas, partículas, slashes, físicas y mallas 100% únicos** (`28` texturas + `3` mallas Blender `<400` tris = `31/31` Approved, `ElementVFXTextures.luau`, `BeamCore_UV_v2` `104915377032443`), fix fuga `VFXPool` (`2,372→84`), fix `REQ-M4-07` (`99/99`), `m7_vfx_element_uniqueness.spec.luau` (`13/13` Lune), **`v44`**. **M7 Mundo (posterior):** *Continental Valley*, Onboarding 3 Pilares, Eventos/World Bosses, Corona 3D, Party y Ranked. | `0` skills con `Looped=true`, 7/7 movesets y VFX/texturas/mallas 100% únicos, `0` CFrame teleport en dash, `0` `.Touched`, `ARCH-06..08` (`8/8`), `54/54` iconos y `v44`. |
| **M8** | **Arte Final (Iconos *Hades*, Sellos/Estrellas del Grimorio, Auras, IK R15) y Tienda Ética** | 🟡 `EN PROGRESO (M8A/M8B ✅ v47)` | **M8A/M8B ✅ (`057`, `v47`):** Libro Vivo Grimorio 3D articulado en `ViewportFrame` (3 FBX Blender 3.6 + 2 texturas `1024×1024` Approved) + **7 páginas temáticas `I..VII`** (`GrimoireElementThemes`) + **Tienda Ética independiente `ARCANE SHOP`** (`EthicalShopCatalog` `12/12` `0% P2W` + `EthicalShopService` `ProcessReceipt` idempotente + dock `5` botones). **Pendiente:** `GamePassId` de producción, **Auras de Prestigio/Temporada + Corona 3D + Finishers**, **animaciones IK R15** finales y checklist `ART_DIRECTION.md §10`. | Checklist `docs/ART_DIRECTION.md §10` al 100%, `ProcessReceipt` idempotente y cumplimiento estricto Roblox (sin P2W tóxico). |
| **M9** | **QA Multidispositivo, Optimización 60 FPS, Telemetría LiveOps y Publicación RFY** | ⏳ `BACKLOG` | **Antigravity + Arquitecto:** Device Simulator (PC/Móvil/Consola + margen thumbstick portrait), Network Simulator `200 ms`, Multi-Client 2 Players, `MicroProfiler` 60 FPS estables, telemetría de balance/retención RFY 28 días (`D1 ≥ 16%`, `D7 ≥ 6%`) y `roblox-publish-checklist`. | 60 FPS estables en móvil, 0 fugas `.Destroying`, 0 errores en consola/red y lanzamiento aprobado. |

---

## 7. Sistema de Testing y Gate de Calidad en 4 Capas (`docs/QA_TESTING_MATRIX.md` + `docs/TESTING.md`)

Todo cambio pasa por **4 capas obligatorias** (positivos, negativos, geometría y flujo real):
1. **Capa 1 — Gate Estático + Guardrails en Código (`python main.py --check` y `--check-arch`):**
   - Ejecuta los **3 Sub-tests** (`--!strict` + paridad `35/7`, seguridad `OnServerEvent` anti-exploit, legibilidad `<= 220` lín. / `<= 30` lín./función y tokens UI) + los **5 Guardrails en Código (`ARCH-01..05`)** contra hangs (`#35`), primitivas/rombos sueltos (`MagitecKit`), `BuilderSans` en Display, falta de `SpellCombatProfile` y `Motor6D.C0` estático (`#36`).
2. **Capa 2 — Tests Unitarios e Interacciones Cruzadas (`python main.py --test` + `lune`):**
   - `93+` pruebas Python (`REQ-M1..M6` + `test_arch_guardrails.py`) y specs Lune puras incluyendo matriz positiva/negativa (`Lobby×Combate`, `Modal×Hotkeys`, `Muerto×Recursos`, `CD×MasterySync`, `Guard F×HUD`, `Stun×Expiración`, `Fases×Counterplay`).
3. **Capa 3 — Verificación Visual y Geométrica Automatizada (`tools/qa_play_solo_matrix.lua` en Studio MCP):**
   - Audita en Play Solo `0` solapamientos `AABB` (`1920×1080`, `1280×720`, `844×390`), `TopBar >= 54 px`, `LoadingScreen` cerrado `< 3.5 s`, `MedallionUnclipped`, `TextFits == true` y `5/5` botones del dock visibles tras pulsar `F`.
4. **Capa 4 — Pruebas Interactivas End-to-End en Roblox Studio:**
   - Device Emulator (PC/Móvil/Consola), Network Simulator (`200 ms`), Multi-Client Server Test (2 Players) y verificación real de `Motor6D.Transform` + sincronía proyectil/hitbox (`#38/#39`).
