# Estándar M7: Animaciones Fluidas, `KeyframeMarkers`, Trauma Shake y Pipeline Blender (`ARCH-06`)

> Complemento de `docs/VFX_ANIMATION_GUIDE.md` (§8).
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

---

## 9. Técnica Procedural Layered VFX (`7VQpF5ERE0M` / Photocraft Pattern)
1. **Síntesis programática de texturas por capas (cero partículas genéricas):**
   - Los 8 Flipbooks `4×4` (`1024×1024` RGBA, celdas `256×256`) se generan proceduralmente con **fade radial estricto a `alpha = 0` en los bordes** de cada celda para eliminar cuadros blancos o recortes duros en mipmaps.
   - Las mallas 3D `Enum.Material.ForceField` **siempre** llevan un `TextureID` UV-scrolling tileable (`512×512` RGBA: `EnergyFlow_UV`, `AnimeSlash_UV`, `BeamCore_UV`, `RunicShield_UV`). Prohibido renderizar `ForceField` sin textura (se vuelve casi invisible).
2. **Bucle de auto-verificación visual obligatorio:**
   - Antes de subir a Open Cloud (`assetType = "Image"`, nunca `"Decal"`), exportar hoja de contacto (`contact_sheet_f3.png`) e inspeccionarla visualmente con `read_file` para validar contraste, transparencia y silueta.
   - Tras integrar en Studio, capturar Play Solo (`Windup`, `Peak`, `Aftermath`, `Block`) e inspeccionar visualmente cada captura antes de aprobar el bloque.

