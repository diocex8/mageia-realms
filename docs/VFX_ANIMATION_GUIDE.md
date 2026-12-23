# Guía de VFX Modulares (Flipbooks + Meshes + Beams) y Animación R15 (`Mageia Realms` v2.0)

> **Propósito:** Definir la arquitectura real de **VFX, modelos, ataques y animaciones** en Roblox Studio a nivel AAA/Anime (*Elemental Battlegrounds*, *Blox Fruits*, *Strongest Battlegrounds*), usando **bloques atómicos reutilizables** (Flipbooks `4×4`/`8×8` + Meshes low-poly + Beams/Trails + Object Pool) en lugar del anti-patrón de "1 modelo estático por ataque".
> **Fuentes verificadas:** Documentación oficial Roblox Creator Docs (`ParticleEmitter.FlipbookLayout`, `Beam.TextureSpeed`, `Animator`, `AnimationPriority`, `RunService.PreSimulation`, `Motor6D.Transform`) + auditoría técnica del proyecto (`2026-12-21`).

---

## 1. Arquitectura Correcta: Librería Atómica Modular vs. "1 Modelo por Ataque"

**NO se construye 1 modelo 3D único por cada uno de los 35 hechizos.** Los juegos profesionales de combate en Roblox combinan **4 pilares reutilizables** ensamblados por datos en el cliente:

| Pilar Reutilizable | Cantidad necesaria para todo el juego | Qué hace en combate | Propiedades clave en Roblox |
|---|---|---|---|
| **1. Flipbook Sprite Sheets (`ParticleEmitter`)** | **8–12 texturas `1024×1024` (`Grid4x4` o `Grid8x8`)** | Llamas animadas (ignición → pico → brasa), humo con volumen, chispas de impacto, salpicaduras de agua, arcos eléctricos, cortes anime. | `FlipbookLayout = Grid4x4` (o `8x8`), `FlipbookMode = OneShot` (para impactos: dura exactamente `Lifetime`, ignora `FlipbookFramerate`) o `Loop` (auras/proyectiles), `Rate = 0` + `:Emit(N)`. |
| **2. Meshes 3D Low-Poly (`MeshPart`)** | **6–12 arquetipos geométricos** (ya tenemos 18 en Blender `assets_src/exports/vfx/`) | Silueta 360° que un billboard 2D jamás logra: conos, anillos de choque, crecientes de corte, embudos/tornados, pilares y cristales. | **NO usar `Neon` sólido puro sin textura** (se quema con `Bloom`). Usar `ForceField` / `Texture` con máscara alfa y desplazamiento UV (`OffsetStudsU/V`) + núcleo brillante + humo oscuro de contraste. |
| **3. `Beam` y `Trail` con textura alfa** | **4–6 texturas lineales tileables** | Rayos, haces continuos, estelas de proyectil, líneas de velocidad en Dash/Slide y arcos de golpe M1. | `Beam.TextureSpeed > 0`, `FaceCamera = true`, `LightEmission = 1`, `Transparency` con curva `NumberSequence` suave en los extremos. |
| **4. Recetas por Datos + Object Pool Cliente** | **1 tabla congelada (`SpellCombatProfile` + `VFXRecipes`)** | Cada hechizo declara qué flipbooks, meshes, beams, luces, shake y audio combina en cada fase (`Anticipation → Release → Travel → Impact`). | Pool pre-creado en `Workspace/MageiaVFXPool` (reutilizar `MeshPart`/`Emitter`/`Trail` con `:Clear()`, **cero `:Clone()`/`:Destroy()` por casteo**). |

### Por qué fallaba nuestro VFX anterior (5 errores reales detectados el 2026-12-21)
1. **Partículas default de Roblox sin Flipbook (`VFXMeshLayers.luau:81-92`):** `emitBurst` creaba `ParticleEmitter` **sin `.Texture` ni `.FlipbookLayout`**, emitiendo puntos blancos genéricos de Roblox en los 35 hechizos.
2. **Mallas Blender forzadas a `Neon` sólido (`VFXMeshLayers.luau:77`):** Pintar toda la malla en `Enum.Material.Neon` plano borra el relieve 3D bajo el `BloomEffect` y produce un bloque brillante sin detalle.
3. **Proyectil visual desincronizado del hitbox real (`Error #38`):** `VFXMeshLayers.renderTravel` siempre volaba `36 studs` en `0.55 s` y no se detenía al impactar, mientras el servidor (`SpellDeliveryService`) volaba a `120–200 studs/s` hasta `160 studs`.
4. **Daño instantáneo ignorando `Windup` (`Error #39`):** `SpellDeliveryService.execute` disparaba `"Windup"` y en el mismo milisegundo aplicaba el daño de `AoE`/`Ultimate`, rompiendo la sincronía entre animación, telégrafo y ventana de `Parry`/`Dodge`.
5. **Object Pool falso:** `VFXMeshLayers` y `VFXRecipes` clonaban y destruían `MeshPart`, `Part`, `ParticleEmitter` y `Trail` en cada casteo en vez de reciclarlos.

---

## 2. Cómo Se Sincronizan Ataques, Hitboxes, Animaciones y VFX (Pipeline Profesional)

Todo hechizo en `Mageia Realms` se rige por **un único contrato temporal (`src/Shared/SpellCombatProfile.luau`, 35/35)** dividido en 4 fases reales tanto en Servidor como en Cliente:

```text
[1. ANTICIPATION / WINDUP]  (ej. 0.14 s ligero · 0.42 s AoE · 0.78 s Ultimate)
  • Servidor: registra casteo pendiente; si el caster muere o recibe Stun y Interruptible=true, CANCELA el hechizo antes del impacto.
  • Cliente: dispara AnimationTrack (Action/Action2/Action4) o curva PreSimulation .Transform fase 1 + Flipbook de carga + Telegraph de suelo + Audio Windup.

[2. ACTIVE / RELEASE]       (frame exacto = fin de Anticipation / KeyframeMarker "CastPoint")
  • Servidor: AHORA ejecuta el hitbox (AoE/Ultimate/Shield) o spawnea el proyectil paso-a-paso con velocidad real y castId.
  • Cliente: ejecuta el snap de brazo/torso (fase 2 de animación) + flash PointLight + Mesh direccional + Audio Release.

[3. TRAVEL]                 (solo Projectile y Dash; sincronizado por castId + speed + maxRange)
  • Servidor: raycast stepped por Heartbeat; al chocar con enemigo o muro emite Impact(castId, hitPos).
  • Cliente: mueve el proyectil visual a la MISMA velocidad (`speed`) con Flipbook `Loop` + `Trail`; al recibir `Impact(castId)` detiene y recicla el proyectil en el punto exacto.

[4. IMPACT + RECOVERY]      (impacto en objetivo + 0.12–0.30 s de retorno natural del cuerpo)
  • Cliente: Flipbook `OneShot` (`FlameBurst_4x4`/`SparkBurst_4x4`/`WaterSplash_4x4`) + Shockwave Mesh + Humo oscuro contraste (`LightEmission 0.15`) + Highlight fugaz + CameraShake + Audio Impact + curva fase 3 de recuperación de postura.
```

---

## 3. Catálogo Base de Flipbooks Recomendados (`AssetManifest.VFXFlipbooks`)

Con solo **8 sprite sheets `1024×1024` (`Grid4x4`, fondo negro para `LightEmission = 1` o alfa transparente para humo)** cubrimos los **7 elementos y 35 hechizos** tiñéndolos por `ColorSequence` de `UITheme.Elements`:

| Clave en `AssetManifest` | Grid / Modo | Uso en `Mageia Realms` |
|---|---|---|
| `FlameBurst_4x4` | `Grid4x4` · `OneShot` / `Loop` | `Fire` (proyectil, explosiones, quemadura `Burn`) y núcleo de `Firestorm`. |
| `SmokePuff_4x4` | `Grid4x4` · `OneShot` (alfa, `LightEmission 0.15`) | Contraste oscuro detrás de explosiones, `Mist`, polvo de `Dash`/`Slide` y caídas. |
| `SparkSlash_4x4` | `Grid4x4` · `OneShot` | Chispas de `M1`, `Parry`, `Wind`, `Lightning` y `Storm`. |
| `LightningArc_4x4` | `Grid4x4` · `Loop` / `OneShot` | Descargas de `Lightning`, `Storm`, `Superconduct` y `Stun`. |
| `WaterSplash_4x4` | `Grid4x4` · `OneShot` | Salpicaduras de `Water`, `VaporBurst` y `Wet`. |
| `FrostShatter_4x4` | `Grid4x4` · `OneShot` | Fragmentación de `Ice`, `Shatter` y escarcha. |
| `ArcaneRing_1x1` | `1×1` (rotación `RotSpeed`) | Sello rúnico en suelo (`Windup`, `Mana-Step`, `Ultimate Telegraph`). |
| `EnergyStreak_Beam` | Tileable horizontal (`Beam`/`Trail`) | Estela de proyectiles, dash y haces de energía (`TextureSpeed = 3..6`). |

---

## 4. Estándar de Animaciones R15 (`Error #36` / `ARCH-05`)

1. **Jerarquía oficial de `Enum.AnimationPriority`:**
   - `Idle` / `Movement`: locomoción arcana base (postura de combate, carrera inclinada).
   - `Action`: combo `M1_1..3` (solo tren superior cuando el jugador camina).
   - `Action2`: hechizos `Slot 1..4` (`Cast_Light`, `Cast_Heavy`, `Shield`).
   - `Action3`: movilidad defensiva (`Dash`, `AirStep`, `Slide`, `Guard`, `Evasive`).
   - `Action4`: `Ultimate` (cuerpo completo) y reacciones de `Stun`/`Parry`.
2. **Prohibido mutar o tweenear `Motor6D.C0`:** el fallback procedural mientras se completan todos los clips `.fbx`/R15 debe ejecutarse en **`RunService.PreSimulation`** aplicando curvas suaves en 3 tramos (`Anticipation → Strike → Recovery`) sobre **`Motor6D.Transform`**, compatible con `Animator`.
3. **Presupuesto de rendimiento (60 FPS en móvil):** máximo `25–40` partículas emitidas por ráfaga (`60%` en `UserInputService.TouchEnabled`), 100% cliente vía `UnreliableRemoteEvent`, 0 fugas en `.Destroying` y reciclaje real desde `MageiaVFXPool`.

---

## 5. Ciclo Cerrado de VFX con IA (Patrón Flare / Studio MCP)
1. **Cero partículas stock de Roblox:** todo efecto nuevo genera o reutiliza texturas Flipbook propias y mallas UV-unwrapped en Blender (`Error #38`).
2. **Storyboard de Escena por Beats (obligatorio antes de codificar):** cada hechizo declara su línea de tiempo completa:
   - `t = 0.00–0.20 s` (*Anticipation*): telegrafiado en suelo + carga + postura.
   - `t = 0.20–0.45 s` (*Release / Travel*): malla UV + trail + humo de contraste.
   - `t = 0.45–0.55 s` (*Impact / Peak*): Hitstop `0.05 s` + `Highlight` blanco + Flipbook `4×4` + FOV kick + camera shake amortiguado.
   - `t = 0.55–1.80 s` (*Aftermath*): marca/cráter en suelo + brasas residuales + humo disipándose.
3. **Bucle de Autocorrección Visual vía Studio MCP (`screen_capture`):** nunca aprobar un VFX solo por logs de consola. En Play Solo se capturan **3 instantes del hechizo (`Windup`, `Peak/Impact`, `Aftermath`)**, se inspeccionan visualmente escala/contraste/silueta y se corrigen antes de entregar al Dueño.

---

## 6. Estándar Universal de Atlases, Flipbooks y Trim Sheets (`1024×1024` Máx.)
1. **VFX (`ParticleEmitter`):** siempre **Flipbooks `4×4` u `8×8`** (`1024×1024` RGBA, `Enum.FlipbookLayout.Grid4x4`) — 1 textura = 16–64 frames con 1 sola descarga.
2. **Iconos UI (`<= 256 px` — hechizos, blasones, divisas, ramas):** empaquetar en **UI Sprite Atlases `1024×1024`** leídos con `ImageRectOffset` + `ImageRectSize` y **`4–8 px` de padding transparente** entre celdas (evita *color bleeding* en mipmaps y reduce 40+ subidas/draw calls a 1–2 texturas en VRAM).
3. **Escenario y Props 3D (Blender):** usar **Trim Sheets / Color Palette Atlases `1024×1024`** compartidos por múltiples `MeshPart` de la Arena.
4. **Excepciones (PNG individual obligatorio):** marcos `ScaleType.Slice` (9-Slice incompatible con `ImageRectOffset` en Roblox) y assets hero grandes `>= 512 px` (Logo `MAGEIA REALMS`, Anillos del Astrolabio `1024×1024`, End-Caps de alta nitidez).

---

## 7. Reglas Estrictas de Dirección Visual y Game Juice (Bloque 3D, 2026-12-22)
1. **Prohibido modelar o animar a ciegas por código:** ningún script crea geometría compleja con `Part` ni sustituye clips R15 manipulando `Motor6D.C0`. Los clips base vienen de Blender/Mixamo/Studio; Luau solo orquesta `AnimationTrack` (blending `0.15–0.25 s`, `Enum.AnimationPriority`), **Hitstop** (`0.04–0.08 s` congelando `Animator` + `VFXPool.setActiveTimeScale(0.05)`), **Camera Shake** amortiguado y **FOV Kick** (`70 → 78`, `Exponential/Out`).
2. **VFX obligatoriamente en 4 fases no-lineales (0 `Neon` plano):** *Anticipación* (`AstrolabePlane SurfaceGui` + `ChargeEmitter` + `PointLight`), *Impacto* (Mesh Blender `ForceField` + Flipbook `4×4 OneShot` + `ColorSequence` 3 paradas + `PointLight Exponential/Out`), *Disipación* (`SparksEmitter` gravedad `-34` + `Squash` + `VFXGroundFracture`) y *Residuo* (`SmokePuff_4x4` lento + marca rúnica en suelo). Prohibidos `Size`/`Transparency` estáticos en `ParticleEmitter`.

---

## 8. Estándar M7: Animaciones Fluidas, `KeyframeMarkers`, Trauma Shake y Pipeline Blender (`ARCH-06`)

> **Referencia visual y de ritmo:** Video `https://www.youtube.com/watch?v=-RYr9ZNJPGM` adaptado a la identidad propia de *Mageia Realms*.

1. **Cero bucles accidentales (`Looped = false` obligatorio):**
   - `CharacterAnimationController.loadTrack()` **fuerza `track.Looped = false`** en toda habilidad `[1]..[5]`, todo golpe `M1_1..M1_4`, `Dash*`, `DashAttack`, `ParryDeflect`, `GuardBreakStun` y `Evasive`.
   - Única lista blanca permitida con `Looped = true`: `LobbyIdle`, `CombatIdle`, `CombatRun` y `BlockHold`.
2. **Jerarquía estricta de `Enum.AnimationPriority` + Cancelación Limpia:**
   - `Idle` / `Movement`: `LobbyIdle`, `CombatIdle`, `CombatRun`.
   - **`Action2`:** cadena completa `M1_1..M1_4` (permite fluidez natural y respuesta inmediata).
   - **`Action3`:** habilidades `[1]..[3]`, `Dash_Front/Left/Right/Back`, `DashAttack`, `BlockHold`, `ParryDeflect`, `Evasive`.
   - **`Action4`:** `[4]` Guard-Break/Finisher, `[5]` Ultimate, `Stunned`, `GuardBreakStun`, `Ragdolled`.
   - Antes de reproducir un clip nuevo de combate, **detener tracks conflictivos** con crossfade corto (`0.06–0.14 s`) adaptado al *tempo* de cada elemento para evitar poses robóticas o estáticas.
3. **Sincronización por `Keyframe Markers` + Fallback Timeout Garantizado:**
   - Todo golpe o hechizo dispara su ventana de ejecución vía **`track:GetMarkerReachedSignal("Impact")`** (con compatibilidad `"CastPoint"`).
   - Siempre se adjunta un **fallback timeout (`task.delay`)** para que un clip sin marker o interrumpido **jamás** falle en silencio ni deje al jugador bloqueado.
4. **VFX en 3 Fases + Game Feel AAA:**
   - **Anticipation / Telegraph:** anillos/líneas/grietas en suelo ajustadas al hitbox real + postura de carga.
   - **Impact / Burst:** mallas 3D animadas (`Exponential`/`Quint`), `Beam`/`Trail` con *UV scrolling* (`TextureSpeed`), Flipbook `4×4 OneShot`, **Hitstop (`0.04–0.07 s`)**, **Trauma Camera Shake rotacional** (`trauma² * maxAngle`, con decaimiento cuadrático y atenuación por distancia), **FOV Kick dinámico** y **Impact Frame monocromático (`1–2 frames`)** reservado a Finishers, Guard-Breaks y Ultimates.
   - **Aftermath:** `GroundCrack_Decal` + cuñas/escombros client-side heredando material/color del piso (`CanCollide = false`, `CanQuery = false`, reciclados por *Object Pooling*).
5. **Estándar Blender VFX (`assets_src/exports/vfx/`):**
   - Presupuesto estricto **`< 3,000` triángulos** por mesh de VFX.
   - Transformaciones aplicadas (`Ctrl+A` Rotation & Scale), pivote en origen `(0,0,0)` (o base inferior en ondas de suelo), UVs rectos alineados al eje para *UV scrolling*, exportación estandarizada `.fbx` y registro obligatorio en `AssetManifest.luau` (**`0` archivos huérfanos**).

