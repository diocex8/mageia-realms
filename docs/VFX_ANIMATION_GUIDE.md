# Guía de VFX Volumétricos y Animación en Roblox Studio (`Mageia Realms`)

> **Propósito:** Elevar los VFX y animaciones de hechizos a nivel AAA **sin usar Unity** (y sin depender de licencias de Unreal), aprovechando Roblox Studio nativo + nuestros **`18/18` Mesh VFX en Blender 3.6 LTS** (`assets_src/exports/vfx/`).
> **Referencia técnica analizada:** `UNREAL VFX TO ROBLOX STUDIO EXPORT` (`youtube.com/watch?v=PCqbjtha_6o` · *Astra 6.3* — reconstrucción multicapa de efectos volumétricos en Roblox Studio).

---

## 1. Qué Hace que un VFX Parezca "Barato" vs. Volumétrico AAA

| Problema Clásico en Roblox | Por qué se ve plano | Solución de Arquitectura (`Mageia Realms`) |
|---|---|---|
| **Un solo `ParticleEmitter` 2D (billboard)** | Al girar la cámara alrededor del ataque, la textura se aplana y delata un cuadrado 2D. | **Reconstrucción volumétrica por capas:** combinar `MeshPart` 3D de Blender + `ParticleEmitter` con `FlipbookLayout` (`4×4`/`8×8`) + `Beam`/`Trail` + luz puntual. |
| **Efecto sin fases temporales** | Todo aparece y muere en el mismo frame: cero peso, cero lectura competitiva (*counterplay*). | **Curva de 4 Fases obligatoria:** `Anticipation (25%)` → `Release Snap (10%)` → `Impact + Hitstop (0.04–0.06 s)` → `Decay & Residue (65%)`. |
| **Texturas estáticas sin dirección** | Un cilindro o aro que solo crece se siente de juguete. | **UV Scrolling `[0..1]` + Rotación + Escala asimétrica:** nuestros 18 `.fbx` ya tienen UV `[0..1]` limpios para desplazar máscaras de erosión y energía sobre la malla 3D. |
| **Ejecutar tweens/partículas en el Servidor** | Lag a 20 Hz y congestión de red. | **100% Cliente (`VFXController` + Object Pool):** el servidor solo envía `{ spellId, phase, origin, aimDirection }` por `UnreliableRemoteEvent`. |

---

## 2. Anatomía Volumétrica en 7 Capas por Hechizo (Sin Unity)

Inspirado directamente en la descomposición capa por capa de `PCqbjtha_6o` (*Summon*, *Flame Stream*, *Whirl Ball*), todo hechizo insignia (`Slot 2 AoE`, `Slot 5 Ultimate` y `Fusiones`) se construye en cliente separando **hasta 7 capas independientes** sobre un `Model`/ancla del pool `MageiaVFXPool`:

| Capa | Instancia Roblox Nativa | Qué Aporta al *Game Feel* | Presupuesto / Propiedad Clave |
|---|---|---|---|
| **1. Núcleo 3D (`Core Mesh`)** | `MeshPart` (`.fbx` de Blender `assets_src/exports/vfx/`) | Silueta volumétrica legible desde cualquier ángulo 360° (ej. `fire_pillar_crown`, `ice_shard_cluster`, `storm_cyclone_funnel`). | `Material = Neon` o `SurfaceAppearance`, `CanCollide = false`, Tween `Scale` explosivo (`Exponential/Out` `0.12 s`) + rotación axial. |
| **2. Anillo de Suelo (`Ground Shockwave`)** | `MeshPart` plano (`*_ring.fbx`) + `Decal` temporal | Ancla el impacto al terreno y comunica el radio exacto del hitbox al rival. | Expande en XZ `0.2 → 1.4` en `0.18 s`, `Transparency 0 → 1` en `0.28 s`. |
| **3. Cintas / Velos (`Ribbon / Slash Mesh`)** | `MeshPart` (`wind_slash_arc`, `mist_veil_ribbon`, `water_wave_crescent`) | Sensación direccional de corte, corriente o torbellino que un billboard jamás logra. | Rotación rápida + `Texture` con `OffsetStudsU/V` animado o `Transparency` escalonada. |
| **4. Humo / Polvo Flipbook (`Volumetric Dust`)** | `ParticleEmitter` con `FlipbookLayout = Grid4x4` | Volumen orgánico y disipación sin bordes duros. | `FlipbookMode = OneShot`, `LightEmission = 0.2` (humo oscuro) o `0.85` (energía), `Emit(6..14)` desde pool. |
| **5. Chispas / Escombros (`Sparks & Debris`)** | `ParticleEmitter` (`Orientation = VelocityParallel`) | Velocidad percibida, dirección de impacto y gravedad física. | `Acceleration = Vector3.new(0, -35, 0)`, `Drag = 4`, `Size` afilado al inicio y `0` al final. |
| **6. Energía Continua (`Beams & Trails`)** | `Beam` (con `TextureSpeed > 0`) + `Trail` en proyectil | Conecta al lanzador con el impacto (rayos `Storm`, látigos `Water`, arcos `Lightning`). | `CurveSize0/1` distinto de 0, `LightEmission = 1`, `Transparency` suave en extremos. |
| **7. Feedback Sensorial (`Juice`)** | `PointLight` + `Highlight` + `CameraShake` + `Hitstop` + `Audio` | Confirma el golpe en `< 50 ms` incluso a distancia y diferencia ataques ligeros de definitivos. | `PointLight` flash `0.10 s`, `Highlight` blanco/elemental `0.08 s`, `CameraShake` atenuado por `1 / max(1, dist/25)`, `PlaybackSpeed` `±8%`. |

---

## 3. Mapa de Uso de los `18/18` Mesh VFX de Blender (`assets_src/exports/vfx/`)

| Elemento | Mesh 1 (Proyectil / Corte) | Mesh 2 (Anillo / Suelo) | Mesh 3 (Pilar / Definitiva) |
|---|---|---|---|
| **Fire** | `fire_slash_arc.fbx` | `fire_impact_ring.fbx` | `fire_pillar_crown.fbx` |
| **Lightning** | `lightning_bolt_spear.fbx` | `lightning_shock_ring.fbx` | `lightning_arc_cage.fbx` |
| **Water** | `water_wave_crescent.fbx` | `water_vortex_ring.fbx` | `water_geyser_column.fbx` |
| **Wind** | `wind_slash_arc.fbx` | `wind_gust_ring.fbx` | `wind_tornado_ribbon.fbx` |
| **Ice / Mist** | `ice_shard_cluster.fbx` | `ice_frost_ring.fbx` | `mist_veil_ribbon.fbx` |
| **Storm** | `storm_bolt_trident.fbx` | `storm_thunder_ring.fbx` | `storm_cyclone_funnel.fbx` |

---

## 4. Curvas de Animación y Reglas de Rendimiento (60 FPS en Móvil)

1. **Principio de Contraste Temporal (Anticipation → Snap → Hold → Decay):**
   - `Windup`: escala lenta `0.3 → 0.8` (`Quad/In`), partículas convergentes (`Speed < 0` hacia el centro), sonido ascendente.
   - `Release / Impact`: salto casi instantáneo (`0.06–0.12 s`, `Exponential/Out` o `Quart/Out`) — jamás usar `Linear` para explosiones.
   - `Impact Frame / Hitstop`: en `Ultimate` y `Parry`, micro-congelación visual de `0.04–0.05 s` + pulso de FOV (`+3°` y retorno suave en `0.15 s`) ejecutado solo en `ImpactJuiceController`.
   - `Decay`: caída suave (`Quad/Out`, `0.30–0.65 s`) mientras las brasas/gotas/copos residuales se apagan por separado.
2. **Contraste de Valor (3 Tonos por Efecto):** núcleo casi blanco (`SheenLight`), cuerpo con `Primary` saturado y borde/humo en `DarkShade` (`UITheme.Elements[elem]`). Sin oscuro de contraste, el `Neon` parece lavado.
3. **Presupuesto Estricto de Rendimiento:**
   - Máximo **25–40 partículas emitidas por ráfaga** en móvil (`UserInputService.TouchEnabled` reduce `Emit` al `60%`).
   - Reutilizar todos los `MeshPart` y `Attachment` desde `MageiaVFXPool` (0 `Instance.new` en bucles rápidos; limpieza obligatoria en `.Destroying`).
   - Animaciones de personaje R15 en Blender (M8): **1 pista/acción por `.fbx`**, prioridad `Action2` para `Windup`/`Cast` y `Action3` para `Ultimate`/`Hitstop`.
