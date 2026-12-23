# Master Plan — Refactorización de Combate, Movilidad PvP, VFX/SFX, Pantalla de Carga y Auditoría de Assets (`Mageia Realms · M7`)

> **Estado:** 🟢 **FASE 0 DOCUMENTAL COMPLETADA — DECISIONES BLOQUEADAS — ESPERANDO LUZ VERDE DEL DUEÑO PARA ARRANCAR FASE 1 (0 cambios en `src/` ni `tests/` todavía)**
> **Fecha:** 2026-12-22 · **Base del repositorio:** `main` (`4cdf34e`, `Mageia Realms Dev v27`)
> **Documentos de reglas creados/actualizados en Fase 0:** `docs/COMBAT_STATE_MOVILIDAD_GUIDE.md` (nuevo), `docs/AUDIO_DESIGN_GUIDE.md` (nuevo), `docs/VFX_ANIMATION_GUIDE.md` (§8), `docs/UI_UX_GUIDE.md` (§12), `kb/wiki/errores-conocidos.md` (`#52..#55`) y `PLANNING.md`.
> **Fuentes internas auditadas:** `src/**/*.luau`, `default.project.json`, `assets_src/`, `PLANNING.md`, `docs/VFX_ANIMATION_GUIDE.md`, `docs/UI_UX_GUIDE.md`, `kb/wiki/errores-conocidos.md`, `contexto-agentes/bitacora-agentes/2026-12-22-050-antigravity-m65-bloque3e-cierre.md`.
> **Objetivo del documento:** Resolver raíz por raíz cada bug reportado tras Bloque 3E, elevar el combate/movilidad/VFX/SFX al estándar del video de referencia (`-RYr9ZNJPGM`) y juegos competitivos de referencia, y definir un plan ejecutable **en fases y subfases cerradas** con testing, capturas reales y nuevos guardrails de infraestructura.

---

## 1. Auditoría Forense de Bugs Actuales y Causa Raíz (Evidencia Real en `src/`)

| # | Problema Reportado | Evidencia Exacta en el Código | Causa Raíz Técnica |
|---|---|---|---|
| **B1** | **M1 idéntico en todos los elementos** (el M1 de Fuego, Agua, Rayo, etc. es el mismo). | `src/Client/CombatDepthController.luau:106-119`, `src/Server/CombatDepthResolver.luau:95-118`, `src/Client/VFXController.luau:88`, `src/Shared/Logic/CombatBalanceMath.luau:5-8` | El cliente siempre envía `spellId = "M1_Hit"`, siempre reproduce `M1_1..M1_3` (cadena de **3** golpes, no 4), `CombatBalanceMath` usa daño/knockback globales `{8,10,16}` / `{0,4,18}`, `VFXController.resolveSpellMeta("M1_Hit")` **hardcodea `"Fire"`**, y el audio siempre dispara `Hit1..Hit3` genéricos. |
| **B2** | **Movesets idénticos entre elementos** (mismos roles/timings/animaciones). | `src/Shared/ElementCatalogV1.luau:35-69`, `src/Shared/SpellDefinitions.luau:35-210`, `src/Shared/SpellCombatProfile.luau:25-30` | Los 7 elementos copian la misma plantilla rígida `[1]=Projectile, [2]=AoE, [3]=Dash, [4]=Shield, [5]=Ultimate` con variaciones de apenas `±1–3` daño o `±0.2 s` CD. En `SpellCombatProfile.luau`, todos comparten los mismos 5 `AnimationKey` (`Cast_Light`, `Cast_Heavy`, `Dash`, `Guard`, `Ultimate`) y no existe ningún **Guard-Break** ni **ElementRegistry/MovesetConfig**. |
| **B3** | **Habilidad 4 repite la animación mucho y "no hace nada"**. | `src/Client/CharacterAnimationController.luau:46-54, 93-120`, `src/Client/InputController.luau:161-164`, `src/Server/SpellDeliveryService.luau:197-210`, `src/Server/HitboxService.luau:120-125` | Cuatro causas combinadas: (1) `loadTrack()` **no fuerza `loaded.Looped = false`** (si el asset `Guard` viene con `Looped = true`, se repite indefinidamente); (2) `InputController` bindea `ACTION_GUARD` (`F`) directamente a `tryCastSlot(4)`; (3) `SpellDeliveryService` resuelve `Shield` como un `GetPartBoundsInRadius(4 studs)` sobre uno mismo tras `Windup`, sin malla visual de escudo/barrera ni feedback claro si no hay rival pegado; (4) `bindCastPoint` escucha `"CastPoint"` (no `"Impact"`) mientras `InputController` dispara `CastSpellRequest` en el frame `0` sin sincronizar con el marcador del `AnimationTrack`. |
| **B4** | **Animaciones se sienten "estáticas" / sin transición natural**. | `src/Client/CharacterAnimationController.luau:77-92, 114-126, 152-160` | `onPreSimulation` re-ejecuta `playLoop("CombatIdle"|"CombatRun")` cada frame y **no detiene tracks conflictivos según una máquina de estados**. Además, si un track se reproduce con `Looped = true` o sin `Priority` estricta (`Action2` M1, `Action3/Action4` skills), compite contra `CombatIdle`/`CombatRun` y con el `Action` de movilidad. `AnimationPoseCurves.luau` tiene prioridad `Action` (demasiado baja) para `M1`. |
| **B5** | **Iconos y logos de ForgeGUI siguen siendo los mismos**. | `assets_src/forgegui_icons/` (solo contiene `README.md`, **`0/54` PNGs**) | Los 2 atlases actuales (`129463690070999` y `112034677271961`) siguen siendo los atlases provisionales creados por el subagente `image-generator` en Bloque 3C. En Bloque 3E **solo los 3 Wordmarks** (`Grimoire`, `FusionAltar`, `RuneForge`) se generaron con `forge-mcp:generation_image`; los 54 iconos nunca se sustituyeron porque la carpeta `assets_src/forgegui_icons/` está vacía. |
| **B6** | **Pantalla de carga con círculo mágico casi no se ve / no precarga de verdad**. | `src/Client/UI/LoadingScreen.luau:106-163`, `src/Client/Init.client.luau:136-152` | La pantalla `Astrolabe Awakening` **sí existe**, pero: (1) usa progreso simulado (`0.25→0.55→0.80→1.00`) en vez de `ContentProvider:PreloadAsync()`; (2) no tiene **porcentaje numérico real**, **núcleo pulsante**, **fade-out suave** ni **botón Skip**; (3) desaparece en `~0.18 s` (por lo que el jugador ni alcanza a leerla). |
| **B7** | **Movilidad se siente limitada para PvP rápido y táctico**. | `src/Client/MobilityController.luau:15-138` | `ManaStep` tiene `GROUND_STEP_CD = 2.0 s` único para cualquier dirección (no distingue **Side-Dash/Back-Dash evasivo** de **Front-Dash engage** con dash-attack), no usa **curva de desaceleración** (aplica velocidad constante `STEP_SPEED = 68` y la destruye en seco con `clearForces()`), no tiene **recurso Stamina** ni **recovery frames (endlag castigable)**, ni **Input Buffering (0.12–0.18 s)**, ni **CombatStateMachine**. Además `SpellDeliveryService.executeDash` (`línea 147`) usa **`root.CFrame = CFrame.lookAt(endPos, ...)`** (teletransporte directo en vez de física controlada). |
| **B8** | **Sonidos molestos/repetitivos y efectos genéricos**. | `src/Client/AudioController.luau:46-127`, `assets_src/blender/scripts/generate_sfx_pack_38.py`, `src/Client/VFXMeshLayers.luau`, `src/Client/ImpactJuiceController.luau` | En audio: `AudioController` **no asigna `Sound.SoundGroup`** (deja vacío el routing `SoundService/Master/{SFX_Combat, SFX_UI}` de `default.project.json`), no limita voces simultáneas por categoría ni evita clipping, y los 38 WAV sintetizados con `numpy` puro (ruido filtrado + senoidales) producen zumbidos/agudos sintéticos fatigosos al repetirse. En VFX: los 4 `ContentId` recién subidos lanzaban avisos CDN `do_not_fallback_to_baseline`, no hay *Impact Frame* monocromático estilo anime en finishers, el *Camera Shake* es desplazamiento `Humanoid.CameraOffset` lineal (no **Trauma rotacional** con decaimiento cuadrático), y falta capa `Beam`/`UV-scroll` de cortes por elemento. |
| **B9** | **Barras de Vida y Maná asimétricas respecto a la Hotbar**. | `src/Client/UI/HUDView.luau:35-46` | `BarsContainer` mide `0.96` de ancho, `ElementMedallion` ocupa `0.165` a la izquierda y `BarsStack` empieza en `X = 0.185` con `Size.X = 0.805`. **Centro geométrico de las barras = `0.185 + 0.805/2 = 0.5875` (+8.75% a la derecha)**, mientras la `Hotbar` (`1..5`) está centrada exactamente en **`X = 0.50`**. Esto produce asimetría visual clara en `16:9` y se acentúa en Ultrawide. |

---

## 2. Diagnóstico de Infraestructura: ¿Por Qué Pasaron Todos los Gates con Estos Bugs?

Los gates actuales (`--check 4/4`, `--check-arch 5/5`, `--test 99/99`, `--check-rules 23/23`, `--check-assets 148/148`) **miden estructura y cobertura de IDs**, pero tenían **7 puntos ciegos** que debemos cerrar en la infraestructura de QA:

| Punto Ciego Actual | Consecuencia Real | Nuevo Check Automático Propuesto (`auditor.py` / `lune`) |
|---|---|---|
| `auditar_cobertura_assets` solo cuenta si el ID `~= 0`. | Contó los 2 atlases provisionales como `35/35` Icons y `5/5` EconomyIcons sin distinguir **ForgeGUI real vs provisional**, ni detectar archivos huérfanos en `assets_src/`. | **`--check-assets-integrity`:** valida que cada archivo activo en `assets_src/exports/` esté referenciado en `AssetManifest.luau` / `VERSION_INDEX.md` (`0` huérfanos) y etiqueta fuente real (`ForgeGUI` / `Blender` / `Audio` / `Provisional`). |
| `ARCH-05` solo busca `PreSimulation`, `.Transform` y `AnimationPriority`. | No exigía **`Looped = false`**, ni **`GetMarkerReachedSignal("Impact")`**, ni prohibía **`Action` para M1** ni `root.CFrame =` para dashes. | **`ARCH-06 (Animaciones & Markers)`:** exige `Looped = false` explícito en skills/M1, prioridad `Action2` (M1) / `Action3-4` (skills), `GetMarkerReachedSignal("Impact")` con timeout de seguridad, y prohíbe teletransporte `root.CFrame =` en dashes. |
| No existe check para **`CombatStateMachine`** ni **Input Buffering**. | Estados se gestionaban con booleanos sueltos (`inCombatState`, `sliding`, `isStunnedNow`), permitiendo bugs entre `Guard`, `Dash`, `Casting` y `Stun`. | **`ARCH-07 (FSM + Buffer + SpatialQuery)`:** verifica que las transiciones pasen por `CombatStateMachine`, exista `InputBuffer` (`0.12–0.18 s`) y `0` usos de `.Touched` en combate servidor. |
| No existe check de **Routing `SoundGroup` / voz máxima**. | `AudioController` ignoraba `SoundService/Master/SFX_Combat` y `SFX_UI`. | **`ARCH-08 (Layered Audio Routing)`:** exige asignación de `SoundGroup`, `RollOffMinDistance`/`MaxDistance` y tope de instancias simultáneas. |
| No existe check de **paridad elemental en M1 / Moveset**. | `VFXController` hardcodeó `"Fire"` para `"M1_Hit"` y todos los kits tenían los mismos 4–5 arquetipos. | **Test Lune `m7_moveset_parity.spec.luau`:** exige que los 7 elementos en `ElementRegistry`/`MovesetConfig` tengan **4 M1 únicos** (timing/alcance/knockback/VFX distintos) y **4 skills con 4 roles distintos** (incluyendo >= 1 `GuardBreak`). |
| `ScreenScaler` / `HUDView` no tenían test de simetría matemática. | El centro de `BarsStack` quedó en `X = 0.5875` vs `Hotbar` en `0.50`. | **Test Lune `m7_hud_symmetry.spec.luau`:** verifica `abs(centerBarsX - centerHotbarX) <= 0.005` y `Medallion` anclado a la izquierda del clúster con `UIAspectRatioConstraint`. |
| `LoadingScreen` no tenía test de `PreloadAsync` + `Skip`. | Desaparecía en `0.18 s` con progreso simulado. | **Test Play Solo QA:** verifica `PreloadAsync`, porcentaje real `0→100%`, `RenderStepped` activo, botón `Skip` funcional y cierre garantizado por failsafe. |

---

## 3. Auditoría Completa de `assets_src/` y `ForgeGUI` (Qué Está Conectado vs. Huérfano)

### 3.1 Inventario Actual de `assets_src/`
| Carpeta / Grupo | Cant. | Estado Actual en Código | Acción en M7 |
|---|---|---|---|
| `exports/vfx/*.fbx` (`18` mallas Blender) | `18` | `18/18` en `AssetManifest.VFXMeshes` (Fire 3, Lightning 3, Water 3, Wind 3, Ice 2, Mist 1, Storm 3). | **Auditar y reformar:** verificar `< 3,000 tris`, pivote en origen (`0,0,0` o base para anillos), `Ctrl+A` aplicado y UVs listos para scrolling. Añadir mallas faltantes: **`ice_wall_barrier.fbx`**, **`mist_clone_shell.fbx`**, **`shield_hex_dome.fbx`**, **`slash_crescent_wide.fbx`**, **`ground_spike_cluster.fbx`**. |
| `exports/arena/*.fbx` (`9` mallas + `arena_trim_sheet_1024.png`) | `10` | `10/10` en `AssetManifest.ArenaProps`. | Conservar en producción; usar `ground_slab_a/b/c.fbx` con *Object Pooling* (`CanCollide=false`, `CanQuery=false`) para escombros de impactos/finishers. |
| `exports/flipbooks/*_4x4.png` (`8` sheets `1024×1024`) | `8` | `10/10` claves en `AssetManifest.VFX` (`ImpactRing` reutiliza `ArcaneImpact_4x4` y `SpellTrail` reutiliza `WindSlash_4x4`). | **Separar `ImpactRing` y `SpellTrail`**, añadir **`EnergyBeam_Scroll.png`** (tileable para UV scrolling en `Beam`/`Trail`) y **`GroundCrack_Decal.png`** (marca oscura de Aftermath tipo `-RYr9ZNJPGM`), y validar cero avisos `do_not_fallback_to_baseline`. |
| `exports/animations/*.fbx` (`16` clips + `r15_keyframes.json`) | `16` | `16/16` en `AssetManifest.Animations` (`M1_1..3`, `Cast_Light`, `Cast_Heavy`, `Ultimate`, `Dash`, `AirStep`, `Slide`, `Guard`, `Evasive`, `LobbyIdle`, `CombatIdle`, `CombatRun`, `EnterCombat`, `ExitCombat`). | **Crítico:** faltan **`M1_4` (finisher)**, **`Dash_Left`/`Dash_Right`/`Dash_Back`**, **`DashAttack`**, **`BlockHold`/`ParryDeflect`**, **`GuardBreakStun`** y variaciones por arquetipo elemental. Auditar propiedad `Looped` en el `.fbx` / `Animation` de `Guard` y `Slide`. |
| `mixamo/` (`24` FBX + `Magic Spell Pack.zip` + `unused/`) | `25` | **Solo fuente local (parcialmente sin usar):** existen **`Standing 1H Magic Attack 02/03`**, **`Standing 2H Magic Attack 01/02/03/05`**, **`Standing 2H Magic Area Attack 02`**, **`Standing 1H/2H Cast Spell 01`**, **`Bouncing Fight Idle.fbx`** sin aprovechar. | **Reutilizar en Blender** (`retarget_mixamo_to_r15.py`) para construir cadenas de M1 de 4 golpes diferenciadas y animaciones únicas para skills `[1]..[4]` y dashes 8-dir sin partir de cero. |
| `audio/*.wav` (`38` WAV `44.1 kHz`) + `sfx_manifest.json` | `39` | `38/38` en `AssetManifest.Audio` + `SpellPhases`. | **Reformar a Layered SFX (3 capas reales):** reemplazar los tonos estridentes sintéticos por mezcla limpia (sub-bass punch + textura orgánica filtrada `< 7 kHz` + transient/whoosh suave) + routing a `SoundGroup` con voice cap. |
| `exports/branding/*` (`5` archivos) | `5` | `4/4` Wordmarks reales (`Title` + `Grimoire`, `FusionAltar`, `RuneForge` de `forge-mcp:generation_image`) + `lobby_logo_halo_256.png`. | ✅ Mantener (`Title` de origen oficial; 3 modales ya son ForgeGUI real). Verificar solo transparencia/encuadre final. |
| `exports/atlases/` (`2` atlases + `atlas_manifest.json`) | `3` | Provisionales (`image-generator` Bloque 3C) conectados en `AssetManifest.Icons` (`129463690070999`) y `EconomyIcons` (`112034677271961`). | **Reemplazar** cuando existan los PNGs reales de ForgeGUI en `assets_src/forgegui_icons/` (actualmente `0/54`). |
| `exports/style_lock_v3/` (`3` PNGs) + `exports/hud_*.png` (`5`) + `arcane_loading_ring_*.png` (`2`) | `10` | `arcane_loading_ring_outer/inner`, `hud_octagon_medallion`, `hud_endcap_left/right` conectados; **`hud_arcane_crest_emblem`** y **`hud_element_core_sigil`** solo fallback. | **Integrar `arcane_loading_ring_outer/inner`** en la nueva `LoadingScreen` multicapa (con núcleo pulsante + porcentaje real) y documentar fallbacks explícitamente. |
| `forgegui_icons/` | `0` PNGs | Solo `README.md`. | **Auditar y documentar tabla exacta 54/54** (`Elemento/Skill` → `Archivo` → `Atlas Cell` → `AssetId`). Si el usuario tiene plan ForgeGUI activo o genera imágenes con `forge-mcp:generation_image` (`type="mixed"`), automatizar o guiar lote a lote; **no afirmar nunca que están cambiados hasta que `atlas_manifest` y `AssetManifest` apunten a los IDs nuevos**. |
| `archive/` (`v1_legacy_m1_m6`, `v2_ai_concepts`, `v2_bloque3b_previews`) | `20` | Histórico archivado (no producción). | Mantener aislado; verificar que ningún script `src/` referencie nada de `archive/`. |

---

## 4. Investigación y Benchmark Comparativo (Video `-RYr9ZNJPGM` + Roblox + Juegos AAA)

### 4.1 Referencia Principal del Dueño: *"Wind Moveset | Roblox Studio VFX"* (`youtube.com/watch?v=-RYr9ZNJPGM`)
- **Identidad observada:** Showcase estilo battlegrounds moderno en Roblox Studio (autor: TreyZVFX / estilo *The Strongest Battlegrounds*).
- **Qué lo hace sentir "vivo" y real (qué adaptaremos a *Mageia Realms* sin copiarlo):**
  1. **Anticipación y telegrafía clara en suelo:** antes del golpe, el suelo/aire muestra anillos y líneas direccionales de energía que anuncian la trayectoria y el tamaño exacto del impacto.
  2. **Cortes geométricos y capas múltiples:** nunca una sola esfera o partícula — combina mallas crescentes/espirales con *UV scrolling*, líneas de viento/estelas `Beam`/`Trail` y ráfagas `ParticleEmitter` Flipbook sincronizadas.
  3. **Destrucción ambiental ligera (*Aftermath*):** cuñas de terreno/escombros que emergen del suelo con inclinación radial y color heredado del piso (`CanCollide=false, CanQuery=false`, recicladas por *Object Pooling*).
  4. **Peso y ritmo de cámara:** *Hitstop* corto (`0.04–0.07 s`), *Impact Frame* monocromático fugaz en remates, *Camera Shake* por **trauma** (rotacional, con decaimiento cuadrático) y *FOV kick* dinámico.
  5. **Animaciones con línea de acción clara:** torso girado en anticipación, extensión completa en *active*, y *follow-through* limpio sin quedarse rígido ni repetir bucles accidentales.

### 4.2 Tabla Comparativa: Roblox Líderes vs. Juegos AAA vs. *Mageia Realms*

| Dimensión | Roblox Battlegrounds (`TSB` / `JJS`) | Roblox Táctico (`Deepwoken` / `Elemental BG` / `Voxel Element Arena`) | Juegos AAA (`Hades` / `Genshin` / `Sekiro` / `DMC`) | Objetivo *Mageia Realms* (`M7`) |
|---|---|---|---|---|
| **M1 & Moveset** | Cadena 4 M1 con finisher (knockback / downslam / uppercut) + 4 skills diferenciadas por personaje. | M1 rápido de arma/magia + skills con arquetipos claros; *Deepwoken* prioriza frame data estricta. | *DMC*: libertad/cancels. *Genshin*: sinergia elemental visual/sonora instantánea en cada golpe. | **Data-Driven `ElementRegistry`/`MovesetConfig`:** 4 M1 + finisher propios por elemento + 4 skills tácticas (`[1] Poke`, `[2] Gap-Closer`, `[3] Zone/AoE`, `[4] Guard-Break/Finisher`). |
| **Defensa (Táctica)** | Block universal contra M1; rompe-guardia por skills específicas/grabs. | *Deepwoken*: **Parry (`F`, `0.2–0.4 s`)** + Block que consume **Posture** → **Guard-Break** (`1 s` stun). | *Sekiro*: ritmo *Deflect → Counter* con sonido metálico inconfundible y chispas blancas. | **Block + Perfect Parry (`0.15–0.18 s`) + Posture/Guard-Break** (al menos 1 habilidad `GuardBreak` por elemento) + aviso visual/sonoro distinto en *Parry* vs *Block* vs *Break*. |
| **Movilidad PvP** | **8-dir Dash (`Q`)** con `LinearVelocity`, separación Front-Dash (engage) vs Side/Back-Dash (evasivo) y Evasive. | Roll con *i-frames* + *roll-cancel* con costo de ritmo y endlag castigable. | *Hades*: dash responsivo con *input buffer*, polvo/ghost trail y cancel de recovery frames. | **8-dir Dash con `LinearVelocity` + curva de desaceleración** (cero `CFrame` teleport), Front/Side/Back + Dash-Attack + Evasive (alto costo/CD) + Stamina + endlag castigable. |
| **Control & Respuesta** | **Input Buffering (`0.15–0.25 s`)** para encadenar M1→Dash→Skill sin perder inputs. | FSM estricta (`Idle`, `Attack`, `Parry`, `Stun`, `Ragdoll`). | *DMC* / *Hades*: **Animation Canceling** controlado en recovery + cero sensación de "controles duros". | **`CombatStateMachine`** (8 estados excluyentes) + **`InputBuffer` (`0.15 s`)** + predicción cliente + validación servidor `SpatialQuery`. |
| **VFX & Cinemática** | Impact frames, cráteres/escombros, knockback de cámara y estelas anime. | Círculos mágicos legibles en suelo y telegrafía clara por color/forma. | *Hades*: Hitstop + silhouette contrast. *Genshin*: color coding + reacciones con popup único. | **3 Fases** (`Anticipation → Impact → Aftermath`), mallas `< 3,000 tris` con UV scroll, Flipbooks `4×4`, trauma shake, FOV kick, impact frame breve en finishers y pooling real. |
| **Audio** | Impactos con sub-bass grave + whoosh + chispas; parry agudo brillante. | Foley distintivo por arma/elemento; evitación de spam con cooldown/ducking. | *Sekiro*: el *clang* metálico es memoria muscular. *Hades*: mezcla balanceada sin fatiga. | **Layered SFX (3 capas):** sub-bass punch + textura elemental filtrada + whoosh/transient agudo; `PlaybackSpeed` `0.92–1.08`; `RollOff`; `SoundGroup` + voice cap anti-clipping. |
| **UI / HUD / Botones / Carga** | HUD minimalista abajo-centro, barras simétricas y botones discretos. | *Voxel Element Arena*: pantalla de carga memorable con **círculo mágico giratorio** y tip de combate. | *Hades*: 1 solo foco, microinteracciones `1.04×` / `0.95×` sin exceso de efectos, alto contraste. | **`LoadingScreen` rúnica multicapa** (`PreloadAsync` + `RenderStepped` + núcleo pulsante + `%` real + `Skip` + timeout); **HUD 100% simétrico** (`Bars` centradas en `X=0.50` sobre `Hotbar` + `Medallion` a la izquierda con `UIAspectRatioConstraint`). |

### 4.3 Buenas Prácticas Investigadas (Fuentes Web)
1. **Battlegrounds FSM + 8-Dir `LinearVelocity` + Input Buffering:** [Roblox DevForum — Dash & Combat Architecture](https://devforum.roblox.com/) (reemplazar `BodyVelocity` y teletransporte `CFrame` por `LinearVelocity` con `Attachment0` + `RelativeTo = World` + desaceleración progresiva y ventana de buffer `150–250 ms`).
2. **Game Feel / Hitstop / Trauma Shake / Layered Audio:** [Roclicks — Roblox Game Feel](https://roclicks.gg/) (`GetMarkerReachedSignal("Impact")`, *Hitstop* `3–6` frames congelando tracks + partículas al unísono, trauma shake rotacional `trauma² * maxAngle` con atenuación por distancia y routing vía `SoundGroup` / `AudioPlayer` sin saturación).
3. **Blender → Roblox VFX Mesh Pipeline:** [Roblox Creator Docs — Meshes](https://create.roblox.com/docs/art/modeling/specifications) (límite motor 20k tris, presupuesto VFX `< 3,000 tris`, `Unit System = None` / `1 unit = 1 stud`, `Ctrl+A` transforms, pivote en centro o base del mesh según sea proyectil o shockwave, UVs rectos alineados al eje `U/V` para scrolling).
4. **Action Combat Feel (AAA):** *DMC* (animation canceling), *Hades* (hitstop + dashboard limpio), *Sekiro* (telegraphing visual/sonoro + deflect), *Genshin* (claridad de color/reacción elemental).

---

## 5. Nuevas Reglas a Incorporar en la Documentación del Proyecto (`docs/` y `auditor.py`)

Se agregarán formalmente en la **Fase 0** (antes de escribir código):
1. **`docs/COMBAT_STATE_MOVILIDAD_GUIDE.md` (nueva):**
   - Matriz de 8 estados excluyentes de `CombatStateMachine` (`Idle`, `M1ing`, `Casting`, `Dashing`, `Blocking`, `Stunned`, `Ragdolled`, `Endlag`).
   - Contrato `ElementRegistry` / `MovesetConfig` (4 M1 + finisher propios + 4 roles de skill + `GuardBreak`).
   - Reglas `InputBuffer` (`0.12–0.18 s`), `Block` + `Perfect Parry` (`0.15–0.18 s`) + `Posture / Guard-Break`.
   - Prohibición explícita de `.Touched` en combate (solo `SpatialQuery`: `GetPartBoundsInBox`, `GetPartBoundsInRadius`, `Shapecast` con `OverlapParams` filtrados) y prohibición de `TweenService`/teletransporte `CFrame` para dashes (solo `LinearVelocity` con curva de desaceleración).
2. **Actualización de `docs/VFX_ANIMATION_GUIDE.md` (§8):**
   - `AnimationTrack.Looped = false` obligatorio en toda habilidad y M1.
   - Prioridades estrictas: `Idle`/`Movement` (base), **`Action2` (M1)**, **`Action3` (Dash/Block/Parry/Evasive/Skills 1–3)**, **`Action4` (Guard-Break/Finisher/Ultimate/Stun)**.
   - Uso obligatorio de `GetMarkerReachedSignal("Impact")` + *fallback timeout* garantizado.
   - VFX 3 fases (`Anticipation → Impact → Aftermath`), **Trauma Camera Shake** rotacional, *Impact Frame* breve en finishers y Blender `< 3,000 tris` con UVs rectos para scrolling.
3. **Actualización de `docs/AUDIO_DESIGN_GUIDE.md` (nueva o sección en `ART_DIRECTION.md`):**
   - **Layered SFX (3 capas):** sub-bass punch (`40–110 Hz`) + textura elemental media (`250–2,800 Hz`, sin resonancias estridentes) + transient/whoosh agudo suave (`2,500–7,000 Hz`, roll-off encima de `8 kHz`).
   - `PlaybackSpeed` aleatorio `0.92–1.08`, `RollOffMinDistance = 12`, `RollOffMaxDistance = 140`, routing obligatorio a `SoundService.Master.{SFX_Combat, SFX_UI, Ambience, Music}` y tope de voces simultáneas por categoría (`Combat <= 8`, `UI <= 4`, cooldown de mismo SFX `>= 0.04 s`).
4. **Actualización de `docs/UI_UX_GUIDE.md` (§12):**
   - Contenedor inferior unificado simétrico (`AnchorPoint = (0.5, 1)`, `Position = (0.5, 0.96)`), barras de Vida/Maná centradas sobre el eje `X = 0.50` de la hotbar, y emblema circular del elemento anclado a la **izquierda del clúster** con `UIAspectRatioConstraint`.
   - Estándar de `LoadingScreen`: `PreloadAsync`, `RenderStepped` anillos contrarrotantes, núcleo pulsante, porcentaje real, `Skip` y timeout.
5. **Nuevos guardrails automáticos en `auditor.py` (`ARCH-06..08`):** verificación de `Looped=false`, `Impact` marker, `CombatStateMachine`, `InputBuffer`, `0 .Touched`, `0 CFrame teleport en dash`, `SoundGroup`, y `0` huérfanos en `assets_src/exports/`.

---

## 6. Plan Completo Ejecutable por Fases, Subfases, Testing y Capturas

> **Regla de Oro de Ejecución:** Cada fase se ejecuta en su propia rama `feat/m7-fase<N>-<tema>`, supera sus tests + capturas reales Play Solo + actualización de bitácora, y **se reporta al Dueño antes de iniciar la siguiente fase**.

### Fase 0 — Documentación de Reglas, Contratos de Infraestructura y Diseño Data-Driven *(✅ COMPLETADA — 0 cambios en `src/`)*
- **Subfase 0.1 (✅ Completada):** Creados `docs/COMBAT_STATE_MOVILIDAD_GUIDE.md` y `docs/AUDIO_DESIGN_GUIDE.md`; ampliados `docs/VFX_ANIMATION_GUIDE.md` (§8), `docs/UI_UX_GUIDE.md` (§12), `kb/wiki/errores-conocidos.md` (`#52..#55`) y `PLANNING.md`.
- **Subfase 0.2 (✅ Completada — 7 Movesets Únicos por Elemento):**
  - Respetando la arquitectura de **5 slots + `F`** aprobada (`[1] Poke/Proyectil` · `[2] Gap-Closer/Movilidad` · `[3] Control de Zona/AoE` · `[4] Guard-Break/Finisher` · `[5] Ultimate` + **`F`** exclusivo para **Block / Perfect Parry**), **cada elemento posee un moveset 100% único** en mecánica, trayectoria/patrón, VFX multicapa, ritmo/blending de animaciones fluidas y firma sonora (tabla maestra completa en `docs/COMBAT_STATE_MOVILIDAD_GUIDE.md §6`):
    - **Fire *(Agresivo · Peso medio-alto)*:** M1 ardiente 4 hits + explosión `Burn` · `[1]` *Ember Lance* · `[2]` *Blazing Rush* (espiral `LinearVelocity`) · `[3]` *Cinder Ring* (pilares de lava en anillo) · `[4]` *Pyroclasm Breaker* (salto + puñetazo magma rompe-guardia con cráter) · `[5]` *Solar Cataclysm*.
    - **Water *(Fluido · Ritmo continuo)*:** M1 látigo/arco/giro 360° + ola radial `Wet` · `[1]` *Tidal Crescent* (media luna cortante) · `[2]` *Riptide Surge* (deslizamiento hidráulico) · `[3]` *Whirlpool Vortex* (remolino de atracción) · `[4]` *Abyssal Geyser* (columna presurizada rompe-guardia + elevación) · `[5]` *Leviathan Maelstrom*.
    - **Wind *(Ultrarrápido · Estilo `-RYr9ZNJPGM`)*:** M1 cortes rápidos + ráfaga juggle · `[1]` *Gale Slash* (doble creciente con *UV scroll*) · `[2]` *Zephyr Blink-Step* (impulso aerodinámico de flanqueo) · `[3]` *Tempest Cyclone* (tornado corta-zona con escombros) · `[4]` *Vacuum Rend* (succión telegraph → tajo horizontal masivo rompe-guardia) · `[5]` *Sovereign Hurricane*.
    - **Lightning *(Explosivo · Instantáneo)*:** M1 jab eléctrico + cadena corta + finisher `micro-stun 0.25 s` · `[1]` *Volt Spear* (`Shapecast` + `Beam` zig-zag veloz) · `[2]` *Thunder Flash* (aceleración relámpago con choque) · `[3]` *Tesla Field* (nodos triangulados `Shock`) · `[4]` *Fulminate Palm* (estallido de arco rompe-guardia) · `[5]` *Judgment Rail*.
    - **Ice *(Metódico · Alto impacto)*:** M1 cristal pesado + lanza frontal + finisher `Chill` · `[1]` *Frost Shard Volley* (abanico convergente de 3 estalactitas) · `[2]` *Glacial Skate* (carril helado + embestida) · `[3]` *Permafrost Spires* (picos radiales `ground_spike_cluster.fbx`) · `[4]` *Glacier Crush* (bloque glacial rompe-guardia + `Shatter`) · `[5]` *Absolute Zero*.
    - **Mist *(Evasivo · Engañoso)*:** M1 finta ágil + corte espectral + giro evasivo + velo visual · `[1]` *Phantom Needle* (aguja silenciosa rápida) · `[2]` *Mirage Shift* (impulso dejando cascarón `mist_clone_shell.fbx`) · `[3]` *Shroud Domain* (domo de niebla por pulsos) · `[4]` *Vapor Rupture* (implosión desde dentro rompe-guardia) · `[5]` *Eclipse Veil*.
    - **Storm *(Fusión Elite · Aire+Rayo)*:** M1 trueno + vendaval + descarga + explosión tormentosa · `[1]` *Squall Bolt* (proyectil híbrido que acelera en vuelo) · `[2]` *Cyclone Charge* (torbellino electrificado ascendente) · `[3]` *Thunderhead Zone* (nube con descargas aleatorias) · `[4]` *Maelstrom Breaker* (corte viento + rayo sincronizado rompe-guardia) · `[5]` *Astral Tempest*.
- **Subfase 0.3 (Planificada para activación progresiva en Fases 1–5):** Guardrails `ARCH-06..08` documentados y listos para conectarse en `auditor.py`.

---

### Fase 1 — Auditoría, Corrección de Bugs Críticos y Arquitectura Data-Driven
- **Subfase 1.1 (`ElementRegistry` + `MovesetConfig` `--!strict`):**
  - Crear `src/Shared/ElementRegistry.luau` y `src/Shared/MovesetConfig.luau` con datos puros (testeables en Lune) para los 7 elementos: `M1Chain[1..4]` (timing, alcance, ancho, daño, knockback, animación, marker, VFX, SFX) y `Skills` con propiedad `Role` (`Poke`/`GapCloser`/`ZoneAoE`/`GuardBreak`/`Ultimate`) y flag `BreaksGuard: boolean`.
  - Refactorizar `CombatDepthController.luau`, `CombatDepthResolver.luau` y `VFXController.luau` para leer el elemento equipado real del jugador en vez del hardcoded `"M1_Hit" -> "Fire"`.
- **Subfase 1.2 (Fix Bug Animaciones & Habilidad 4):**
  - En `CharacterAnimationController.luau`:
    - Forzar `track.Looped = false` en **todo** M1 y skill (excepción explícita solo para `LobbyIdle`, `CombatIdle`, `CombatRun`, `BlockHold`).
    - Prioridades estrictas: `Action2` (M1 `1..4`), `Action3` (Dash/SideDash/Block/Parry/Skills 1–3), `Action4` (Guard-Break/Finisher/Ultimate/Stun/Ragdoll).
    - Cancelar tracks conflictivos antes de reproducir el nuevo.
    - Unificar **`GetMarkerReachedSignal("Impact")`** (con soporte legacy `"CastPoint"`) + *fallback timeout* garantizado (`task.delay`) para que **nunca** falle silenciosamente ni bloquee al jugador.
  - Desacoplar `ACTION_GUARD` (`F`) de `tryCastSlot(4)`: `F` activa **Block/Parry real**, mientras `[4]` lanza el **Guard-Break / Finisher** del elemento equipado.
- **Subfase 1.3 (`CombatStateMachine` + `InputBuffer` + `Block/Parry/Guard-Break` + `SpatialQuery`):**
  - Crear `src/Shared/Logic/CombatStateMachine.luau` (puro Lune): 8 estados excluyentes (`Idle`, `M1ing`, `Casting`, `Dashing`, `Blocking`, `Stunned`, `Ragdolled`, `Endlag`) + tabla estricta de transiciones válidas.
  - Crear `src/Shared/Logic/InputBuffer.luau` (puro Lune): ventana **`0.15 s`** (`0.12–0.18 s`) para encadenar M1 → Dash → Skill en el primer frame libre tras `Endlag`.
  - Ampliar `CombatRules.luau` y `CombatImpactResolver.luau`: **Block** (reduce daño y evita hitstun en M1 frontales usando producto punto), **Perfect Parry (`0.15–0.18 s`)** (anula daño, genera chispas/clang y abre ventana de castigo), y **Posture / Guard-Break** (skills con `BreaksGuard = true` rompen la guardia al instante con `Stunned` + VFX/SFX de rotura).
  - Auditar `HitboxService.luau`: confirmar `0` `.Touched`, añadir `GetPartBoundsInBox` y `workspace:Shapecast` con `OverlapParams` filtrados.
- **Subfase 1.4 (Testing Fase 1 + Capturas QA):**
  - **Tests Lune:** `tests/luau/m7_moveset_parity.spec.luau` (7/7 elementos distintos en M1 + 4 roles + `GuardBreak`), `tests/luau/m7_state_machine.spec.luau` (transiciones válidas/inválidas, `InputBuffer 0.15s`, `Block/Parry/GuardBreak`).
  - **Tests Python:** `--check`, `--check-arch`, `--test` (`0` regresiones), `selene`, `stylua`, `rojo build`.
  - **Play Solo QA + Capturas (`assets_src/exports/qa_m7_f1/`):**
    1. `f1_m1_fire_vs_water.jpg` (confirmar VFX/animación M1 distintos entre 2 elementos).
    2. `f1_slot4_guardbreak_noloop.jpg` (confirmar Slot 4 ejecuta Guard-Break una sola vez, `Looped=false`, vuelve limpio a `CombatIdle`).
    3. `f1_block_parry_break.jpg` (confirmar Block, Perfect Parry y Guard-Break contra `DojoGuardDummy`).
- **Gate Fase 1:** Cero habilidades con `Looped = true`, cero ataques sin evento `"Impact"` + timeout, 7/7 movesets diferenciados y test de `CombatStateMachine` 100% verde.

---

### Fase 2 — Sistema de Movilidad PvP Táctico (8-Directional Dash + Stamina + Endlag)
- **Subfase 2.1 (Contrato & Matemática Pura `MobilityRules.luau`):**
  - Definir Stamina (`0..100`, regen con retraso breve tras gastar), costos, cooldowns y frames de recuperación (*endlag castigable*) para:
    - **Side-Dash / Back-Dash:** cooldown corto (`~1.0–1.3 s`), evasivo, costo moderado de Stamina (`20`), vector horizontal relativo a cámara.
    - **Front-Dash:** mayor distancia/velocidad, cooldown medio (`~2.0–2.4 s`), cancelable hacia **Dash-Attack** (ataque de entrada).
    - **Evasive / Ragdoll Cancel (`R`):** cooldown largo (`12 s`) o costo alto de Stamina (`45`), rompe `Stunned`/`Ragdolled` con *i-frames* breves (`0.35 s`).
- **Subfase 2.2 (Física `LinearVelocity` con Curva de Desaceleración):**
  - Refactorizar `MobilityController.luau` y **eliminar el teletransporte `root.CFrame =` de `SpellDeliveryService.executeDash`**.
  - Implementar **8-Directional Dash** desde `Camera.CFrame` (`LookVector` y `RightVector` aplanados en `XZ`) + `WASD` (en Touch/Gamepad usa `MoveDirection`).
  - Usar `LinearVelocity` (`Attachment0`, `RelativeTo = World`, `MaxForce` limitado en `XZ`, respetando gravedad en `Y`) actualizando `VectorVelocity` por curva **Exponential/Out** en `RunService.Heartbeat` (desaceleración suave, nunca frenazo seco ni atraviesa paredes).
  - Respetar `CombatStateMachine` (`Dashing` / `Endlag`), conectar con `InputBuffer` y permitir `Slide` cancelable en salto (`Slide-Jump`) sin perder inercia natural.
- **Subfase 2.3 (Nuevos Clips R15 desde `assets_src/mixamo/`):**
  - Extender `assets_src/blender/scripts/retarget_mixamo_to_r15.py` para exportar **`M1_4.fbx`**, **`Dash_Left.fbx`**, **`Dash_Right.fbx`**, **`Dash_Back.fbx`**, **`DashAttack.fbx`**, **`BlockHold.fbx`**, **`ParryDeflect.fbx`**, **`GuardBreakStun.fbx`** (aprovechando los FBX ya presentes en `assets_src/mixamo/`), verificar `verify_fk()`, subir a Open Cloud y registrar en `AssetManifest.Animations`.
- **Subfase 2.4 (Testing Fase 2 + Capturas QA):**
  - **Tests Lune:** `tests/luau/m7_mobility.spec.luau` (8 direcciones unitarias, anti-NaN, costos de Stamina, cooldowns independientes Front/Side/Back/Evasive, bloqueo en `Stunned`, excepción de `Evasive`).
  - **Play Solo QA + Capturas (`assets_src/exports/qa_m7_f2/`):**
    1. `f2_front_dash_attack.jpg` (estela `Trail` + curva + transición a Dash-Attack).
    2. `f2_side_dash_evasive.jpg` (Side-Dash lateral con inclinación R15 correcta).
    3. `f2_wall_collision_check.jpg` (dash contra pilar/borde de arena sin atravesarlo).
- **Gate Fase 2:** `0` usos de `TweenService` o `CFrame` teleport para mover el personaje en dashes; 8 direcciones funcionales y *endlag* verificable.

---

### Fase 3 — Overhaul de VFX (Estilo `-RYr9ZNJPGM`), Pipeline Blender y Layered SFX
- **Subfase 3.1 (Auditoría & Reforma Blender `assets_src/exports/vfx/`):**
  - Script de auditoría Blender (`audit_vfx_meshes.py`): mide triángulos (`< 3,000 tris` estricto por mesh), escala/rotación aplicadas (`Ctrl+A`), pivote en origen/base según tipo, y UVs rectos para scrolling.
  - Reformar/añadir los meshes faltantes para variedad visual real por elemento: `slash_crescent_wide.fbx`, `shield_hex_dome.fbx` (para Block/Ward), `ground_spike_cluster.fbx` (Ice/Guard-Break), `beam_cylinder_uv.fbx` (UV scrolling limpio), exportar a `.fbx`, subir vía Open Cloud y registrar en `AssetManifest.VFXMeshes` (`0` huérfanos).
- **Subfase 3.2 (VFX Client-Side en 3 Fases + Trauma Shake + Impact Frames + Texturas Propias):**
  - Generar/subir `EnergyBeam_Scroll.png` (tileable horizontal para `Beam`/`Trail` UV scrolling) y `GroundCrack_Decal.png` (marca oscura de cráter en suelo).
  - Separar `ImpactRing` y `SpellTrail` en `AssetManifest.VFX` (no reutilizar `ArcaneImpact_4x4`/`WindSlash_4x4` duplicados) y esperar/validar propagación CDN sin errores en consola.
  - Refactorizar `VFXController.luau`, `VFXMeshLayers.luau` y `ImpactJuiceController.luau`:
    - **Fase 1 (`Anticipation / Telegraph`):** anillo/grieta/línea direccional en suelo ajustada al hitbox real + carga convergente.
    - **Fase 2 (`Impact / Burst`):** mallas 3D animadas (`Exponential`/`Quint`), `Beam`/`Trail` con `TextureSpeed`, Flipbook `4×4 OneShot`, **Hitstop (`0.04–0.06 s`)**, **Trauma Camera Shake rotacional** (`trauma² * maxAngle`, con decaimiento y falloff por distancia, sin drift!), **FOV Kick dinámico** y **Impact Frame monocromático (`ColorCorrectionEffect`, `1–2 frames`)** exclusivo en finishers/`Guard-Break`/Ultimates.
    - **Fase 3 (`Aftermath`):** `GroundCrack_Decal` + cuñas de terreno heredando material/color del piso (`VFXGroundFracture`, `CanCollide=false, CanQuery=false`, *Object Pooling* real).
- **Subfase 3.3 (Layered SFX — Reemplazo de Sonidos Estridentes):**
  - Re-diseñar `assets_src/blender/scripts/generate_sfx_pack_layered.py` (o integrar packs con licencia CC0 / ForgeGUI cuando haya plan pago) aplicando **3 capas limpias con EQ cálida** (sin picos `> 7 kHz` molestos):
    1. **Sub-bass punch** (`45–110 Hz`, envolvente corta y limpia).
    2. **Textura elemental media** (`220–2,200 Hz`, carácter único para Fire/Water/Wind/Lightning/Ice/Mist/Storm).
    3. **Whoosh / transient agudo controlado** (`2,200–6,200 Hz`, fade suave).
  - Añadir diferenciación para **Block (golpe sordo escudo)**, **Perfect Parry (campana/clang cristalino)**, **Guard-Break (vidrio/runa quebrándose)**, **Dash Front/Side** y **M1 × 7 elementos**.
  - Refactorizar `AudioController.luau`:
    - Enrutar **100%** de los sonidos a `SoundService.Master.SFX_Combat` / `SoundService.Master.SFX_UI`.
    - Aplicar tope de voces simultáneas por categoría (`Combat <= 8`, `UI <= 4`) + cooldown mínimo de repetición del mismo sonido (`>= 0.045 s`) + compresor/`EqualizerSoundEffect` suave en `SFX_Combat` para **cero clipping**.
    - Mantener `PlaybackSpeed` aleatorio `0.92–1.08` y atenuación 3D (`RollOffMinDistance = 12`, `RollOffMaxDistance = 140`).
- **Subfase 3.4 (Testing Fase 3 + Capturas QA de 3 Beats):**
  - Validar `< 3,000 tris` en todos los `.fbx` activos y `0` huérfanos.
  - **Play Solo QA + Capturas (`assets_src/exports/qa_m7_f3/`):**
    1. `f3_wind_telegraph.jpg` (*Anticipation* legible en suelo).
    2. `f3_impact_burst_frame.jpg` (*Impact* con mesh 3D + Flipbook + beam + flash/crack).
    3. `f3_aftermath_crater.jpg` (*Aftermath* escombros heredando material + marca oscura).
    4. `f3_audio_routing_log.txt` (dump de consola confirmando `SoundGroup` activo, voces acotadas y `0` errores de carga).
- **Gate Fase 3:** `0` mallas `> 3,000 tris`, `0` warnings de audio, `SoundGroup` en 100% de sonidos y 3 beats visuales aprobados por el Dueño.

---

### Fase 4 — Pantalla de Carga Rúnica, Auditoría de `ForgeGUI` y Simetría del HUD
- **Subfase 4.1 (`LoadingScreen` — Círculo Mágico Multicapa Real):**
  - Restaurar y mejorar `src/Client/UI/LoadingScreen.luau`:
    - Círculo rúnico multicapa (`AstrolabeRingOuter`, `AstrolabeRingInner` + **nuevo núcleo pulsante** + 4 nodos cardinales que se iluminan progresivamente).
    - **Precarga asíncrona real con `ContentProvider:PreloadAsync()`** de UI/Wordmarks/Atlases/Flipbooks/Audio prioritario, actualizando barra y **porcentaje real (`0% → 100%`)**.
    - Animación fluida con `RunService.RenderStepped` + fade-out suave (`CanvasGroup.GroupTransparency`) al entrar al Lobby.
    - **Botón `SKIP`** visible desde el inicio (o tras `0.6 s`) + **failsafe timeout (`6.0 s`)** para evitar congelamientos.
    - Conservar tiempo mínimo visual breve (`~1.2 s` solo si no se pulsa `Skip`) para que se aprecie sin resultar pesado.
- **Subfase 4.2 (Auditoría Total de `ForgeGUI` y Mapeo Final):**
  - Auditar uno por uno los **54 iconos + 4 Wordmarks**:
    - Si el Dueño deposita los PNGs en `assets_src/forgegui_icons/` (o autoriza generarlos por lotes vía `forge-mcp:generation_image` `type="mixed"`), ejecutar `build_ui_sprite_atlases.py --from-forgegui`, subir ambos atlases nuevos a Open Cloud (`AssetType = Image`) y actualizar `AssetManifest.luau` + `SpriteAtlasCatalog.luau`.
    - Entregar **tabla completa auditada**: `Elemento/Skill → Archivo Local → Atlas + Celda → AssetId Roblox → Estado (ForgeGUI Real / Oficial / Provisional)`.
- **Subfase 4.3 (Simetría Exacta del HUD Inferior):**
  - Refactorizar `src/Client/UI/HUDView.luau`:
    - Contenedor inferior unificado con `AnchorPoint = Vector2.new(0.5, 1)` y `Position = UDim2.fromScale(0.5, 0.96)`.
    - **Centrar las barras de Vida y Maná exactamente en `X = 0.50`** (mismo eje vertical central que la hotbar `1..5`!).
    - **Anclar el `ElementMedallion` circular fuera/a la izquierda del clúster central** (`AnchorPoint = Vector2.new(1, 0.5)`, `Position = UDim2.new(0, -10, 0.5, 0)` respecto a `BarsStack` o `BarsRow` unificado, con `UIAspectRatioConstraint = 1`) de modo que **NO desplace el centro de las barras** ni en `16:9` (`1920×1080`, `1280×720`) ni en **Ultrawide (`2560×1080`)** ni en **Móvil (`844×390`)**.
- **Subfase 4.4 (Testing Fase 4 + Capturas Multiresolución):**
  - **Test Lune:** `tests/luau/m7_hud_symmetry.spec.luau` (`centerBarsX == centerHotbarX == 0.50`, tolerancia `0.005`).
  - **Play Solo QA + Capturas (`assets_src/exports/qa_m7_f4/`):**
    1. `f4_loading_screen_circle.jpg` (círculo mágico multicapa + núcleo pulsante + `%` + botón `SKIP`).
    2. `f4_hud_symmetry_16_9.jpg` (`1280×720` con línea guía mental/medición verificando centro barras = centro hotbar = `0.50` y medallón limpio a la izquierda).
    3. `f4_hud_ultrawide.jpg` (emulación ultrawide / móvil `844×390`).
    4. `f4_forgegui_hotbar_and_grimoire.jpg` (iconos reales actualizados tras el reemplazo).
- **Gate Fase 4:** `LoadingScreen` con `PreloadAsync` + `Skip` + timeout; simetría HUD exacta en 16:9/Ultrawide/móvil; tabla completa `ForgeGUI` 100% trazable.

---

### Fase 5 — QA Integrado Multi-Capa, Multi-Client, Benchmark de Feeling y Cierre Documental
- **Subfase 5.1 (Nuevos Guardrails `ARCH-06..08` en `auditor.py`):** activar los 3 nuevos guardrails automáticos en `python main.py --check-arch` y cubrirlos en `tests/test_arch_guardrails.py`.
- **Subfase 5.2 (Batería Completa de Testing):**
  - `stylua --check`, `selene src/`, `lune` (todos los specs incluyendo `m7_*`), `python main.py --check`, `--check-arch`, `--test`, `--check-rules`, `--check-assets`, `rojo build`.
  - Playtest **2-Client / Local Server** (`Studio`): probar M1 distintos, Dash 8-dir, Block, Perfect Parry, Guard-Break, Evasive en medio de Stun, y replicación VFX/SFX en el cliente contrario.
  - Device Emulator (`1920×1080`, `1280×720`, `2560×1080`, `844×390`).
- **Subfase 5.3 (Cierre Documental & Bitácora):** actualizar `PLANNING.md`, `kb/wiki/errores-conocidos.md`, `assets_src/VERSION_INDEX.md`, `kb/output/`, bitácora inter-agentes y `ESTADO_SINCRONIZACION.md`.

---

## 7. Protocolo de Ejecución: Skills, Reglas, Specs y Herramientas por Fase

Al recibir la luz verde del Dueño, cada fase aplicará explícitamente las **skills de `.agents/skills/`**, las **reglas del proyecto** (`AGENTS.md`, `ADR-001..004`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros, `--!strict`, `.Destroying`, `0` ediciones a `tests/test_*.py`), las **investigaciones documentadas** y los **MCPs** correspondientes:

| Fase | Skills de `.agents/skills/` Aplicadas | Reglas / Guías / Specs Obligatorias | Herramientas / MCPs Activos |
|---|---|---|---|
| **Fase 1** *(Data-Driven + Anim Fix + FSM)* | `replay-learnings`, `error-memory-guard`, `roblox-luau`, `roblox-architecture`, `roblox-game-systems`, `roblox-networking`, `roblox-security`, `roblox-characters`, `roblox-animation-vfx`, `clean-code`, `roblox-testing` | `AGENTS.md §3-§6`, `docs/COMBAT_STATE_MOVILIDAD_GUIDE.md`, `docs/VFX_ANIMATION_GUIDE.md §8`, `kb/wiki/errores-conocidos.md (#52-#53)` | `lune`, `selene`, `stylua`, `rojo build`, `python main.py --check/--test`, **Roblox Studio MCP** (`start_stop_play`, `execute_luau`, `screen_capture`) |
| **Fase 2** *(Movilidad 8-Dir + Mixamo→R15)* | `roblox-physics`, `roblox-characters`, `roblox-input`, `roblox-animation-vfx`, `blender-roblox-pipeline`, `clean-code`, `roblox-testing` | `docs/COMBAT_STATE_MOVILIDAD_GUIDE.md §5`, `kb/wiki/errores-conocidos.md (#49, #54)` | **Blender 3.6 LTS** (`retarget_mixamo_to_r15.py` + `verify_fk()`), **Open Cloud**, `lune`, **Roblox Studio MCP** |
| **Fase 3** *(VFX `-RYr9ZNJPGM` + Blender + Layered SFX)* | `blender-roblox-pipeline`, `blender-game-optimization`, `roblox-animation-vfx`, `roblox-audio`, `roblox-camera`, `roblox-performance`, `clean-code` | `docs/VFX_ANIMATION_GUIDE.md §1-§8`, `docs/AUDIO_DESIGN_GUIDE.md`, `kb/wiki/errores-conocidos.md (#38, #50, #51, #54)` | **Blender MCP / CLI** (`< 3,000 tris`, UVs rectos), **Open Cloud**, `python` audio DSP (`< 7 kHz`), **Roblox Studio MCP** (3-beat captures) |
| **Fase 4** *(LoadingScreen + ForgeGUI 54 Iconos + HUD Simétrico)* | `roblox-ui`, `ui-ux-pro-max`, `design-taste-frontend`, `frontend-design`, `clean-code`, `roblox-testing` | `docs/UI_UX_GUIDE.md §1-§12`, `docs/ART_DIRECTION.md`, `kb/wiki/errores-conocidos.md (#19, #35, #51, #55)` | **`forge-mcp:generation_image` (`type="mixed"`)**, `build_ui_sprite_atlases.py --from-forgegui`, **Open Cloud**, **Roblox Studio MCP** (16:9 / Ultrawide / Mobile) |
| **Fase 5** *(Guardrails `ARCH-06..08` + QA Multi-Client + Cierre)* | `roblox-code-review`, `roblox-testing`, `roblox-performance`, `roblox-security`, `error-memory-guard` | `AGENTS.md §9-§10`, `docs/QA_TESTING_MATRIX.md`, `PLANNING.md` | `python main.py --check/--check-arch/--test/--check-rules/--check-assets`, **Studio MCP** Multi-Client, Git merge + push `origin/main` |

---

## 8. Decisiones Aprobadas por el Dueño (Bloqueadas para Ejecución)

1. **Estructura de slots:** ✅ **Aprobado `5 slots + F`** (`[1] Poke` · `[2] Gap-Closer` · `[3] Zone/AoE` · `[4] Guard-Break/Finisher` · `[5] Ultimate` + **`F`** exclusivo para **Block / Perfect Parry**), con **moveset 100% único por elemento** en mecánica, VFX, animaciones fluidas y sensación natural.
2. **Iconos de `ForgeGUI` (54 pendientes):** ✅ **Aprobado generarlos dinámicamente vía `forge-mcp:generation_image` (`type="mixed"`)** en Fase 4, empaquetándolos en `assets_src/forgegui_icons/` con `--from-forgegui` y entregando la tabla completa de mapeo `54/54`.
3. **Audio Layered SFX:** ✅ **Aprobado rediseñar localmente los 38+ SFX con 3 capas cálidas (`< 7 kHz`) + subir vía Open Cloud + routing `SoundGroup` + voice cap** (sin dependencia de plan pago externo).
4. **Orden de arranque:** ✅ **Aprobado Fase 0 (completada aquí) → Fase 1 en rama `feat/m7-fase1-combate-datadriven-anim-fix`** en cuanto el Dueño dé la **luz verde final**.
