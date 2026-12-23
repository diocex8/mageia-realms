# Guía de Combate Data-Driven, Máquina de Estados y Movilidad PvP Táctica (`Mageia Realms` · M7)

> **Propósito:** Definir las reglas obligatorias de arquitectura para el combate Server-Authoritative, la `CombatStateMachine`, `InputBuffer`, `Block / Perfect Parry / Guard-Break`, movilidad **8-Directional Dash con `LinearVelocity`** y los **7 Movesets Elementales Únicos** (cada uno con identidad propia en M1, 5 habilidades, VFX, animaciones fluidas y sensación natural).
> **Fuentes:** Investigación de battlegrounds competitivos en Roblox (*The Strongest Battlegrounds*, *Jujutsu Shenanigans*, *Deepwoken*), referentes AAA (*Sekiro*, *Hades*, *DMC*, *Genshin Impact*) y video de referencia `https://www.youtube.com/watch?v=-RYr9ZNJPGM`.

---

## 1. Máquina de Estados de Combate (`CombatStateMachine`)

Todo personaje en combate opera bajo **8 estados mutuamente excluyentes** en `src/Shared/Logic/CombatStateMachine.luau` (módulo puro `--!strict`, testeable en Lune, validado en servidor y predicho en cliente):

| Estado | Descripción | Puede Moverse | Puede Girar | Transiciones Válidas de Salida |
|---|---|---|---|---|
| `Idle` | Estado neutro / locomoción libre. | Sí (100%) | Sí | `M1ing`, `Casting`, `Dashing`, `Blocking`, `Stunned`, `Ragdolled` |
| `M1ing` | Ejecutando golpe `1..4` de la cadena M1 elemental. | Reducido (55–75%) | Sí (suave) | `Endlag`, `M1ing` (siguiente hit tras active), `Dashing` (cancel controlado), `Casting` (combo cancel), `Stunned`, `Ragdolled` |
| `Casting` | Ejecutando habilidad `[1]..[5]` (Windup → Active). | Según skill (0–65%) | Según skill | `Endlag`, `Stunned` (si `Interruptible=true`), `Ragdolled` |
| `Dashing` | Impulso activo 8-dir (`LinearVelocity` con curva). | Controlado por física | Bloqueado o suave | `Endlag`, `M1ing` (solo Front-Dash → **Dash-Attack**), `Stunned`, `Ragdolled` |
| `Blocking` | Guardia activa con `F` (incluye ventana inicial de **Perfect Parry**). | Reducido (45%) | Sí | `Idle` (al soltar `F`), `Dashing` (evasive out), `Stunned` (por **Guard-Break**), `Ragdolled` |
| `Stunned` | Hitstun, micro-stun o rotura de guardia. | No | No | `Idle` (al expirar), `Dashing` (solo vía **Evasive / Ragdoll Cancel**) |
| `Ragdolled` | Derribo/lanzamiento por finisher o Ultimate. | No | No | `Idle` (al levantarse), `Dashing` (solo vía **Evasive / Ragdoll Cancel**) |
| `Endlag` | Recovery frames castigables tras M1, Dash o Skill. | Reducido (35%) | Suave | `Idle` (al expirar), acción guardada en `InputBuffer`, `Stunned`, `Ragdolled` |

**Reglas inquebrantables:**
1. Prohibido gestionar combate con booleanos sueltos desconectados (`inCombatState`, `sliding`, etc. sin pasar por `CombatStateMachine`).
2. Ningún jugador en `Stunned` o `Ragdolled` puede lanzar hechizos ni M1; la única salida anticipada permitida es **Evasive / Ragdoll Cancel** (cuando su cooldown y Stamina lo permiten).

---

## 2. Input Buffering (`0.12–0.18 s`, objetivo `0.15 s`)

- Módulo puro `src/Shared/Logic/InputBuffer.luau` (`--!strict`).
- Si el jugador pulsa `M1`, `Dash`, `Block/Parry` o una habilidad `[1]..[5]` durante los últimos **`0.15 s`** de `M1ing`, `Dashing`, `Casting` o `Endlag`, la entrada se almacena con su `timestamp` y **se ejecuta en el primer frame libre** al entrar a `Idle` o al abrirse ventana de cancel.
- Solo se guarda la **última** acción intencionada (reemplaza la anterior para evitar colas largas incontrolables) y expira automáticamente tras `0.15 s`.

---

## 3. Defensa Táctica: Block, Perfect Parry y Guard-Break

| Mecánica | Input | Ventana / Costo | Comportamiento Server-Authoritative | Feedback Sensorial Obligatorio |
|---|---|---|---|---|
| **Block** | Mantener `F` | Consume `Posture` al absorber golpes | Reduce daño frontal (`dot(lookVector, dirToAttacker) > 0.2`) en `65–75%` y evita hitstun en M1 frontales. Ataques por la espalda ignoran Block. | Pose `BlockHold` (`Action3`), escudo hexagonal translúcido (`shield_hex_dome.fbx`) y SFX sordo de absorción. |
| **Perfect Parry** | Pulsar `F` al momento del impacto | Ventana **`0.15–0.18 s`** al iniciar `Blocking` | Anula `100%` del daño, restaura `15` Stamina / `12` Maná, aplica micro-stun (`0.45 s`) al atacante y abre ventana de contraataque. | Pose `ParryDeflect` (`Action3`), destello blanco + chispas radiales, Hitstop `0.06 s` y *clang* cristalino agudo. |
| **Guard-Break** | Habilidades con `BreaksGuard = true` (mínimo **Slot `[4]`** en los 7 elementos) o `Posture` agotada | Costo de la skill | Rompe instantáneamente `Blocking`, inflige `100%` del daño + `Stunned (1.15 s)` + reinicia `Posture`. | Pose `GuardBreakStun` (`Action4`), estallido de escudo + Impact Frame breve (`1–2` frames) + SFX de cristal/runa rompiéndose. |

---

## 4. Hitboxes Server-Authoritative (`SpatialQuery`)

- **Prohibido `.Touched`** en combate servidor (`ARCH-07`).
- Todo daño/estado se valida exclusivamente en `src/Server/HitboxService.luau` usando:
  - `workspace:GetPartBoundsInBox(cframe, size, overlapParams)` (cortes M1, dash-attacks, conos/paredes).
  - `workspace:GetPartBoundsInRadius(position, radius, overlapParams)` (explosiones AoE, ondas expansivas).
  - `workspace:Shapecast(part, direction, raycastParams)` o `workspace:Raycast(...)` stepped (proyectiles y haces).
- `OverlapParams` y `RaycastParams` excluyen siempre al `caster.Character`, `Workspace/MageiaVFXPool` y `Workspace/ArenaDrops`.

---

## 5. Movilidad PvP Táctica: 8-Directional Dash con `LinearVelocity`

1. **Prohibido mover al personaje en dashes con `TweenService` sobre `CFrame` o asignación directa `root.CFrame =`** (atraviesa paredes y rompe física).
2. Todo dash aplica **`LinearVelocity`** (`Attachment0 = RootAttachment`, `RelativeTo = Enum.ActuatorRelativeTo.World`, `ForceLimitMode = Enum.ForceLimitMode.PerAxis`, `MaxAxesForce = Vector3.new(maxForce, 0, maxForce)` respetando gravedad en `Y`) con **curva de desaceleración `Exponential/Out`** actualizada en `RunService.Heartbeat`.
3. **8 direcciones reales:** proyectadas en plano `XZ` desde `Camera.CFrame.LookVector` y `RightVector` según `WASD` (o `Humanoid.MoveDirection` en Touch/Gamepad).
4. **Separación táctica de Dashes + Stamina (`0..100`) + Endlag castigable:**

| Tipo de Dash | Dirección / Input | Cooldown | Stamina | Duración / Endlag | Propósito Táctico |
|---|---|---|---|---|---|
| **Side-Dash / Back-Dash** | `Q` + `A`/`D`/`S` (y diagonales traseras) | `1.15 s` | `18` | `0.22 s` + `0.10 s` endlag | Evasión lateral/trasera rápida para esquivar pokes y reposicionarse. |
| **Front-Dash** | `Q` + `W` (o neutro) | `2.10 s` | `22` | `0.28 s` + `0.14 s` endlag | Engage de mayor alcance; cancelable en los últimos `0.10 s` hacia **Dash-Attack** (M1 de entrada). |
| **Evasive / Ragdoll Cancel** | `R` (o `Q` estando en `Stunned`/`Ragdolled`) | `12.0 s` | `45` | `0.26 s` (`0.35 s` i-frames) + `0.12 s` endlag | Escape de emergencia para romper combos enemigos con alto costo táctico. |

---

## 6. Arquitectura Data-Driven: 7 Movesets Elementales Únicos (`ElementRegistry` + `MovesetConfig`)

Cada uno de los **7 elementos** (`Fire`, `Water`, `Wind`, `Lightning`, `Ice`, `Mist`, `Storm`) se define en `src/Shared/ElementRegistry.luau` + `src/Shared/MovesetConfig.luau` (`--!strict`) con:
- **Cadena propia de 4 golpes M1 + Finisher** (cadencia, alcance, hitbox, knockback/efecto, animación, VFX y SFX únicos — cero clones).
- **5 Habilidades Únicas** respetando la estructura de roles tácticos **`[1] Poke/Proyectil` · `[2] Gap-Closer/Movilidad` · `[3] Control de Zona/AoE` · `[4] Guard-Break/Finisher` · `[5] Ultimate`** (con **`F`** exclusivo para **Block / Perfect Parry**).
- **Animaciones fluidas y naturales:** cada elemento tiene su propio *tempo* (blending `0.08–0.18 s`, *anticipation → strike → follow-through*) y clips R15 diferenciados para que **ningún elemento se sienta igual a otro**.

| Elemento (Identidad y Ritmo) | Cadena M1 Única (`4 hits + Finisher`) | `[1]` Poke / Proyectil | `[2]` Gap-Closer / Movilidad | `[3]` Control de Zona / AoE | `[4]` Guard-Break / Finisher (`BreaksGuard=true`) | `[5]` Ultimate |
|---|---|---|---|---|---|---|
| **Fire** *(Agresivo · Peso medio-alto · Quemadura)* | **1:** Barrido ígneo corto · **2:** Cruzado doble con brasas · **3:** Gancho ascendente de llama · **4 (Finisher):** Palmada explosiva frontal (`Burn` + knockback medio). | **Ember Lance:** Lanza de fuego veloz con arco de chispas y mini-explosión al impacto (`Burn`). | **Blazing Rush:** Embestida en espiral ardiente (`LinearVelocity`) dejando estela de fuego y golpe de rodilla al llegar. | **Cinder Ring:** Sello rúnico en suelo que detona pilares de lava en anillo expulsando rivales y dejando zona abrasadora. | **Pyroclasm Breaker:** Salto corto + puñetazo descendente de magma que fractura el suelo y **rompe guardia** con cráter. | **Solar Cataclysm:** Ascenso breve + lluvia/esfera solar colosal con telegraph amplio, Impact Frame y cráter volcánico. |
| **Water** *(Fluido · Ritmo continuo · Control/Empuje)* | **1:** Estocada de látigo acuático · **2:** Arco horizontal fluido · **3:** Giro 360° en ola corta · **4 (Finisher):** Ola de presión radial (`Wet` + empuje limpio). | **Tidal Crescent:** Media luna cortante de agua presurizada (`slash_crescent_wide.fbx`) con amplio ancho horizontal. | **Riptide Surge:** Deslizamiento rápido sobre corriente de agua (`LinearVelocity`) que atraviesa y arrastra ligeramente al rival. | **Whirlpool Vortex:** Remolino persistente en el suelo que atrae suavemente hacia el centro y ralentiza (`Wet`). | **Abyssal Geyser:** Compresión en manos → columna de agua a alta presión bajo el objetivo que **rompe guardia** y eleva. | **Leviathan Maelstrom:** Oleaje en espiral concéntrica con 3 pulsos de marea y golpe final de columna oceánica. |
| **Wind** *(Ultrarrápido · Estilo `-RYr9ZNJPGM` · Juggle/Cortes)* | **1:** Corte diagonal veloz (CD muy bajo) · **2:** Doble tajo cruzado · **3:** Corte ascendente ligero · **4 (Finisher):** Ráfaga concentrada que levanta/juggle breve (`Airborne`). | **Gale Slash:** Doble proyectil creciente de viento rápido con líneas de presión y *UV scroll* (`slash_crescent_wide.fbx`). | **Zephyr Blink-Step:** Impulso aerodinámico veloz (`LinearVelocity`) con estela de vórtices que rodea al rival y permite combo inmediato. | **Tempest Cyclone:** Tornado en zona objetivo que levanta escombros (`Aftermath`) y corta en pulsos rápidos. | **Vacuum Rend:** Carga de vacío que succiona el aire (telegraph visible) → tajo horizontal masivo que **rompe guardia** con onda expansiva. | **Sovereign Hurricane:** Vórtice masivo con múltiples cortes anime alrededor del área, Impact Frame y explosión de presión. |
| **Lightning** *(Explosivo · Instantáneo · Micro-Stun)* | **1:** Jab eléctrico ultrarrápido · **2:** Chispa corta encadenada · **3:** Corte de arco lateral · **4 (Finisher):** Descarga puntual con **micro-stun (`0.25 s`)**. | **Volt Spear:** Rayo lineal casi instantáneo (`Shapecast` + `Beam` zig-zag) de alta precisión y alcance largo. | **Thunder Flash:** Carga corta + aceleración relámpago (`LinearVelocity`) con línea de arco eléctrico y golpe de choque al contacto. | **Tesla Field:** Pilares/nodos eléctricos que triangulan rayos en un área negando espacio y aplicando `Shock`. | **Fulminate Palm:** Acumulación de arco en palma → estallido eléctrico de corto alcance que **rompe guardia** y paraliza breve. | **Judgment Rail:** Descenso de rayo celeste con telegraph de columna rúnica, Impact Frame blanco/violeta y ondas de choque. |
| **Ice** *(Metódico · Alto impacto · Ralentización/Shatter)* | **1:** Golpe cristalino pesado · **2:** Corte lateral de escarcha · **3:** Estocada de lanza helada (mayor alcance) · **4 (Finisher):** Estallido glacial (`Chill`/slow). | **Frost Shard Volley:** Abanico de 3 estalactitas de hielo escalonadas que convergen hacia el punto del cursor. | **Glacial Skate:** Deslizamiento sobre carril de hielo (`LinearVelocity`) que congela la estela y embiste con hombro cristalino. | **Permafrost Spires:** Campo de picos de hielo (`ground_spike_cluster.fbx`) que emergen en secuencia radial controlando la zona. | **Glacier Crush:** Invocación de mazo/bloque glacial que cae con peso masivo, **rompe guardia** y dispara `Shatter` si el rival está `Chill`. | **Absolute Zero:** Congelación radial del suelo con anillos de escarcha → implosión cristalina masiva con escombros helados. |
| **Mist** *(Evasivo · Engañoso · Reposicionamiento)* | **1:** Finta ágil con paso adelante · **2:** Corte espectral envolvente · **3:** Giro evasivo lateral · **4 (Finisher):** Explosión de bruma que aplica velo visual breve y empuja. | **Phantom Needle:** Proyectil silencioso de niebla condensada con estela fantasma y bajo tiempo de anticipación. | **Mirage Shift:** Impulso rápido (`LinearVelocity`) dejando un cascarón de niebla (`mist_clone_shell.fbx`) que confunde el ángulo de ataque. | **Shroud Domain:** Domo/nube densa de niebla (`MistCloud_4x4`) que reduce lectura rival y daña por pulsos espectrales. | **Vapor Rupture:** Condensa la niebla alrededor del rival y la detona desde dentro, **rompiendo guardia** con onda sorda. | **Eclipse Veil:** Expande un campo de bruma arcana con múltiples cortes fantasma convergentes y remate central. |
| **Storm** *(Fusión Elite · Alto Impacto · Combo Aire+Rayo)* | **1:** Golpe trueno contundente · **2:** Corte vendaval amplio · **3:** Descarga ascendente · **4 (Finisher):** Explosión tormentosa (alto knockback + chispas + viento). | **Squall Bolt:** Proyectil híbrido de rayo envuelto en espiral de viento que acelera en vuelo y estalla al impactar. | **Cyclone Charge:** Avance en torbellino electrificado (`LinearVelocity`) que golpea en trayectoria y empuja hacia arriba. | **Thunderhead Zone:** Nube de tormenta sobre el área objetivo que descarga relámpagos aleatorios y ráfagas de viento. | **Maelstrom Breaker:** Golpe cruzado de viento + rayo descendente sincronizado que **rompe guardia** con doble onda de choque. | **Astral Tempest:** Tormenta total de cortes de viento, pilares de rayo secuenciales, Impact Frame y cráter electrificado. |
