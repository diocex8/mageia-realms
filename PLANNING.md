# PLANNING — Arquitectura Maestra, Sistemas de Roblox Studio y Flujo de Desarrollo (`Mageia Realms` v2.2)

> **Fecha:** 18-Dic-2026 · **Estado:** `F0`, `F0.5`, `M1`..`M6` base completos · **Fase Activa:** 🟡 **`M6.5`** (Pulido jugable integral M1–M6, Movilidad *Arcane Flow*, Refactorización UI/Lobby Horizontal tipo *Shindo Life*, Libro Vivo del Grimorio, Iconografía personalizada y Assets/Audio reales) antes de `M7` · **Roadmap `F0 → M9`** sincronizado 1:1 con `tickets/`
> **Orquestación de 3 Agentes:** **Arquitecto** (diseño, specs, tests ADR-004, auditoría) · **OpenCode** (100% código `src/*.luau`, Rojo, Rokit, Studio MCP) · **Antigravity Pro + Blender 3.6 LTS MCP** (modelos 3D optimizados, Mesh VFX, animaciones IK y UI 2D esculpida `9-Slice` por render ortográfico, siguiendo `.agents/skills/blender-roblox-pipeline/SKILL.md`).
> **Bucle Adictivo + Arte Propio:** Combina combate fluido desacoplado + bucle dopaminérgico rejugable (`gameplay-loop-retention/SKILL.md`) + `docs/GDD.md` v1.3 + `docs/ART_DIRECTION.md` v1.2 + `docs/UI_UX_GUIDE.md §10`.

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
| **M1** | **Núcleo UI/UX (`ScreenScaler` + `HUDView`)** | ✅ `DONE` (`020`) | `ScreenScaleMath`, `ScreenScaler`, `ResourceBar`, `HotbarSlot`, `HUDView`, `UIAnimator`, `UITheme` Obsidiana/Oro. | Gate `6/6` verde, 38/38 OK, 8/8 Lune, `OVERLAPS = 0`, consola `null`. |
| **M2** | **Motor de Combate Server-Authoritative + Defensa + Reacciones** | ✅ `DONE` (`025`) | `CombatRules` (puro en Lune: Maná/CD, **Diminishing Returns**, **Arcane Guard/Parry**, **Reacciones Elementales**), `StatusEffectService`, `HitboxService`, `CombatService` + `Init.server`. | `REQ-M2-01..10` + `m2_combat.spec.luau` 10/10 + Sub-test 2 anti-exploit 100% verde + Play Solo consola `null` (`024`). |
| **M3** | **Vertical Slice Jugable + *Game Feel* (*Arcane Flow* + *Surge Boons*)** | ✅ `DONE` (`026`/`027`) | **OpenCode/Antigravity (`src/`):** `ArcaneFlowMath`, `AudioController` (`±8%`), `VFXController` (4 fases + pool + `Highlight` + `CameraShake`), `InputController`, `Init.client`, `SurgeBoonService` (bloqueado en `Ranked`). **Blender (`assets_src/`):** 6 Mesh VFX `Fire` + `Lightning` (`4,120 / 12,000` tris). | `58/58` Python, `28/28` Lune, `stylua`/`selene`/`rojo`/Play Solo `null` + `preview_m3_vfx_pack.png` aprobado (`026`/`027`). |
| **M4** | **Profundidad de Combate, Balance Real (`TTK`/`±10%`) y HUD Esculpido v1.1 en Studio** | ✅ `DONE` (`029`/`030`) | **Código (`src/`):** `CombatBalanceMath` (M1, Evasive bajo `Stun`, Air Mana-Step, Soft-Lock, Keybinds IAS, `TTK`/`±10%`, cooldown anti-deriva), `CombatDepthService` (`RespawnTime = 2.0`), `TrainingDummyService`, `AssetManifest` UI/VFX, `RelicSkinDecorator` (9-Slice + 3 `DividerTick` + `RelicCrest`), `LoadingScreen` (`Astrolabe Awakening` v1.2), `DojoDebugOverlay` (DPS + Hitboxes), `ImpactJuiceController` (`0.05 s`). | `REQ-M4-01..10` (`68/68` Python), `38/38` Lune, `stylua`/`selene`/`rojo`/Play Solo `null` (`029`/`030`). |
| **M5** | **Persistencia (`ProfileStore`), Economía Dual, `Rune Forge` + `Relic Trait Roll` y Quests** | ✅ `DONE` (`032`/`033`/`034`) | **Código (`src/`):** `ProfileSchema` + `EconomyForgeMath` (Lune), `PlayerDataService` (`UpdateAsync` + `existing.Data` + Session-Lock + `BindToClose`), `ArenaDropService`, `RuneForgeService` (`5→1` + `Relic Trait Roll` + Pity), `QuestService` (*Fail-Forward*) + `EconomyDockView` & `RuneForgeModal` (*Variant A* Reference-First). **Blender paralelo:** 6 Mesh VFX `Water` + `Wind` (`031`). | `REQ-M5-01..10` (`78/78` Python), `48/48` Lune, `stylua`/`selene`/`rojo`/Play Solo `null` (`15` remotos) + `preview_m5_hud_dock.png` aprobado. |
| **M6** | **Catálogo Elemental V1, Reacciones, Árbol de Maestría (3 Ramas) y `Fusion Altar`** | ✅ `DONE` (`035`/`036`) | **Código (`src/`):** `ElementCatalogV1` (puro Lune, `25` nuevos hechizos → `35` totales en 7 kits: `Fire`/`Water`/`Wind`/`Lightning` + `Ice`/`Mist`/`Storm`), `MasteryFusionMath` (Lune), **Reacciones V1** (`Firestorm`, `Superconduct`, `Shatter`, `VaporBurst`), `MasteryService`, `FusionService`, `GrimoireModal` + `FusionAltarModal` (*Variant A* + Error `#19`). **Blender paralelo:** 6 Mesh VFX `Ice`/`Mist` + `Storm`. | `REQ-M6-01..10` (`88/88` Python), `60/60` Lune, `±10%` vs `Fire`, `19/19` remotos, `preview_m6_grimoire_fusion.png` y `preview_vfx_fusions_v1.png` aprobados. |
| **M6.5** | **Pulido Jugable Integral (`M1`–`M6`), Movilidad, Refactor UI/Lobby Horizontal e Iconografía Real** | 🟡 `HACER` | **Bloque 1:** Baseplate, modales/CD/muerto arreglados + Dummy físico/Dojo (`F3`), M1 3-hit, Evasive, Air Mana-Step, Slide, Soft-Lock, física real Dash/Proyectiles. **Bloque 2:** `SelectElementRequest` autoritativo, Mix-and-Match + Presets + IAS, XP/Ramas/Relic en combate, Drops/Quests/Surge Boons reales. **Bloque 3:** **Menú Principal / Lobby Horizontal tipo *Shindo Life*** (separado del PvP) + `LoadingScreen`, **Libro Vivo del Grimorio** (animación por elemento + evolución visual `Lv. 1→50`), **Tipografía Arcana dibujada**, **espaciado + rediseño Economy Dock**, **iconos personalizados** (7 elementos, 35 hechizos, 3 ramas, 4 rarezas, 5 monedas), 6 PNGs UI 9-Slice, 18 Mesh VFX volumétricos y SFX reales. | Todo M1–M6 jugable de punta a punta en Play Solo, 0 look de plantilla IA, 0 bugs de estado muerto/CD/click-through, gate 100% verde. |
| **M7** | **Mundo (*Continental Valley*), Onboarding (`3 Pilares`), Movilidad 3D, Eventos Creativos y `Ranked`** | ⏳ `BACKLOG` | **OpenCode + Antigravity/Blender + Studio MCP:** *Continental Valley* (80/20 Magitec) + *Dojo* + **Runic Jump Pads** + **corrientes de viento/éter** + **destrucción 80/20** (`20 s` pilares / `30 s` landmarks), **`Chamber of Origins` (3 Pilares)** + Cristal de Práctica + **anti-spawnkill Lv.5**, **Eventos cada 6–8 min** (campana rúnica, `Blood Moon`/`Astral Eclipse`/`Solar Eclipse`/`Arcane Storm`/`Arcane Rain`, **World Bosses cooperativos por contribución**, **Rune Rain**, *Golems*/*Anomalies*), **Corona 3D de Racha + Aura + Bounties**, **`Party/Squad` (`+15% Essences`)** y **Ranked `1v1`/`2v2`** (stats igualados, 0 Surge Boons). | Onboarding `< 30 s`, movilidad 3D y eventos/bosses/Corona/Party verificados en servidor, Ranked sin P2W y servidores pequeños vivos con PvPvE. |
| **M8** | **Arte Final (Iconos *Hades*, Sellos/Estrellas del Grimorio, Auras, IK R15) y Tienda Ética** | ⏳ `BACKLOG` | **Antigravity/Blender + ForgeGUI + OpenCode:** Catálogo completo `512×512` Style Lock *Hades* (hechizos, elementos, ramas, rarezas, runas, wordmarks arcanos), **Libro Vivo del Grimorio + Estrellas/Sellos Constelación (forma + color)**, **Auras de Prestigio/Temporada + Corona 3D + Finishers**, **animaciones IK R15** (1 pista/FBX), mezcla final `SoundService` y **Tienda ética** (**Build Presets 3–5 loadouts**, **VIP + cofre diario**, **Season Pass**, **Private Server Dojo Tools**, *Gifting*, boosts controlados `<= ±10%` y 0 ventaja en Ranked). | Checklist `docs/ART_DIRECTION.md §10` al 100%, `ProcessReceipt` idempotente y cumplimiento estricto Roblox (sin P2W tóxico). |
| **M9** | **QA Multidispositivo, Optimización 60 FPS, Telemetría LiveOps y Publicación RFY** | ⏳ `BACKLOG` | **OpenCode + Arquitecto:** Device Simulator (PC/Móvil/Consola + margen thumbstick portrait), Network Simulator `200 ms`, Multi-Client 2 Players, `MicroProfiler` 60 FPS estables, telemetría de balance/retención RFY 28 días (`D1 ≥ 16%`, `D7 ≥ 6%`) y `roblox-publish-checklist`. | 60 FPS estables en móvil, 0 fugas `.Destroying`, 0 errores en consola/red y lanzamiento aprobado. |

---

## 7. Sistema de Testing y Gate de Calidad (`docs/TESTING.md`)

Todo cambio pasa por dos niveles complementarios de verificación:
1. **Nivel 1 — Gate Automatizado Offline (`python main.py --check` y `python main.py --test`):**
   - Corre en `< 1 segundo` en Windows o CI usando Python 3.14 estándar.
   - Ejecuta el **Sub-test 1** (integridad de archivos Luau, `--!strict`, paridad de `SpellDefinitions` y `UITheme`), **Sub-test 2** (escáner de seguridad anti-exploit en `src/Server`, prohibición de `InvokeClient`, validación de `OnServerEvent`) y **Sub-test 3** (auditoría AST de legibilidad humana: ≤ 220 líneas/archivo, ≤ 30 líneas/función, ≤ 4 parámetros, prohibición de colores/fuentes hardcodeadas fuera de `UITheme` y prohibición de nombres basura).
2. **Nivel 2 — Pruebas Interactivas en Roblox Studio (vía MCP + Playtest Modes):**
   - **Device Emulator:** iPhone / iPad (touch targets ≥ 48px, `DeviceSafeInsets`), PC `1920x1080`, Consola (navegación con Gamepad `GuiService.SelectedObject`).
   - **Network Simulator:** Prueba de lanzamiento de hechizos con `200 ms` de latencia entrante/saliente (verifica que el `Windup` predicho en cliente no se sienta tosco).
   - **Multi-Client Server Test (2 Players):** Verifica que el Jugador B vea los VFX del Jugador A en las 4 fases y que el servidor rechace intentos de disparo durante `Stun` o `Cooldown`.
