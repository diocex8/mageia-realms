# Referencia Visual & Técnica: `Wind Moveset | Roblox Studio VFX` (Pew / `@TeapotPew`)

- **Fuente:** `https://www.youtube.com/watch?v=-RYr9ZNJPGM` (`Wind Moveset | Roblox Studio VFX` — Pew / `@TeapotPew`)
- **Decisión del Dueño (2026-12-21):** NO adoptar el moveset de viento, pero **SÍ extraer la técnica visual y física** de suelo fracturado/"moldeable", integración natural con el escenario, capas de VFX y peso corporal para aplicarla transversalmente a **todos los elementos, impactos y escenario** de `Mageia Realms`.

## 1. Cómo se logra el "suelo fracturado / moldeable" en Roblox + Blender (100% reutilizable para los 7 elementos)
1. **Prefabs de Cráter Pre-Fracturado (Blender Cell Fracture / Voronoi):**
   - Se modela 1 disco/anillo de losas irregulares en Blender (`8–16` lajas con grosor real, no planos 2D) o 1 `Skinned Mesh` con huesos por placa, y se exporta como librería reutilizable (`CraterRing_Small`, `CraterRing_Heavy`, `GroundSlab_A/B/C`).
2. **Herencia de Material del Suelo (`Floor Material Sampling` vía `Raycast` cliente):**
   - Al ocurrir un impacto o carga pesada, el cliente lanza un `Workspace:Raycast` hacia abajo para leer `hitPart.Color`, `hitPart.Material` y `hitPart.MaterialVariant` del piso real (mármol del Dojo, piedra volcánica, césped del Valle) y aplica ese mismo aspecto a las lajas del cráter y escombros.
   - **Resultado:** el suelo parece **deformarse y romperse de verdad** sin modificar ni destruir el mapa del servidor (`100%` cliente + Object Pool).
3. **Animación de Salida y Retorno Natural (Cero `Destroy()` brusco):**
   - **Entrada (`0.08–0.14 s`):** anillos de lajas se levantan e inclinan hacia afuera (`15°–35°`, `Quint/Out` o `Back/Out` corto) + grieta oscura debajo.
   - **Salida (`0.6–1.2 s` después):** las lajas **se hunden suavemente de vuelta bajo el suelo** (`Y - grosor`, `Quad/In`) en lugar de desaparecer de golpe.

## 2. Capas Visuales que Hacen que se Vea "Natural" (y no Plástico/Neón)
1. **Fondo y cielo controlados (`Atmosphere` + `Haze` suave):** paleta desaturada/natural en el entorno para que el personaje y los destellos elementales resalten sin quemar la vista.
2. **Contraste de luz (`Núcleo brillante + Humo/Polvo opaco`):** haces finos verticales saliendo de las grietas (`LightEmission = 1`, núcleo blanco-crema) combinados con **polvo/bruma a ras de suelo con `LightEmission <= 0.2`** que ancla el efecto al terreno.
3. **Jerarquía de escombros (Regla Grande / Mediano / Pequeño):** 1 bloque o anillo héroe + 4–8 fragmentos medianos + chispas/polvo fino con parábola de gravedad.
4. **Aplicación multi-elemento en `Mageia Realms`:**
   - **Fire / Firestorm:** grietas con brillo ámbar/lava filtrándose entre las lajas del piso.
   - **Ice / Frost:** lajas cubiertas con cristales/esquirlas cian-blanco levantadas en ángulo agudo.
   - **Lightning / Storm:** suelo fracturado con arcos eléctricos delgados saltando desde las fisuras.
   - **Water / Mist:** charco/espuma laminar saliendo entre las piedras desplazadas + bruma baja.
   - **Wind:** polvo circular rasante + haces verticales finos emergiendo del anillo fracturado.

## 3. Animación de Personaje "Natural" (Peso y Centro de Gravedad)
1. **Bajar el `LowerTorso` (flexión real de rodillas y cadera)** durante *Windup* e impactos pesados — nunca dejar las piernas rígidas.
2. **Inclinación y torsión de torso/hombros** alineada con la dirección del poder (arco de brazo + contra-rotación de cadera).
3. **Recuperación (*Follow-through*) de `0.15–0.28 s`:** el cuerpo absorbe el retroceso mientras el polvo y los escombros caen; sincronizado con micro-shake vertical de cámara y empujón breve de `FOV`.
