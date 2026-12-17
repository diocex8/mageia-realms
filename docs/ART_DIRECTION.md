# 🎨 Marco de Dirección de Arte y Guía de Evolución Visual (`Mageia Realms`)

> **Estrategia acordada con el Dueño:**
> 1. **Etapa A (Fases M1–M4):** Construir y validar todas las mecánicas de combate, UI reactiva y progresión replicando la precisión funcional de *Elemental Battlegrounds*, usando el tema base desacoplado en `src/Shared/UITheme.luau` y `src/Shared/ElementVFXProfile.luau`.
> 2. **Etapa B (Fase M5 — Giro de Identidad Propia):** Elegir y bloquear la dirección artística definitiva del juego. Como el 100% de los colores, tipografías, bordes, sonidos y partículas están centralizados en tokens, el cambio de identidad se aplica sin tocar el motor de combate.

---

## 1. Las 3 Direcciones de Arte Candidatas para la Etapa B (Registradas en `kb/ideas/BACKLOG.md`)

| Dirección | Paleta de Superficie | Geometría de UI y Tipografía | Estilo de VFX y Audio |
|---|---|---|---|
| **A. Arcane Runic Obsidian** *(Fantasía Oscura Noble)* | Obsidiana profunda (`#10131A`), pizarra arcana (`#1A202C`) y filigrana de bronce/oro antiguo (`#D4AF37`). | Marcos biselados con esquinas cortadas a 45°, grabados rúnicos en `UIStroke` con `UIGradient` rotatorio; fuente ` Marcellus / Fantasy / GothamBold`. | Círculos mágicos geométricos en `Windup`, partículas de brasa/cristal pesado y audio con resonancia metálica y coral. |
| **B. Cyber-Elemental High-Contrast** *(Energía Táctica Moderna)* | Carbón translúcido (`#0B0E14`), acero azulado (`#161C28`) y bordes neón saturados por elemento. | Paneles inclinados (`Rotation = -2°` o máscaras diagonales), indicadores digitales de décimas de segundo; fuente `Michroma / Rajdhani / GothamBlack`. | Distorsión energética limpia, `Beams` con pulsos de alta velocidad, chispas geométricas y audio con sub-bajo sintético + impacto físico. |
| **C. Stylized Cel-Anime Action** *(Expresivo y Ultra-Legible en Móvil)* | Tinta oscura (`#14111A`) con sombras sólidas desplazadas (`DropShadow` duro sin difuminar) y contrastes vibrantes. | Contornos gruesos (`UIStroke = 3px`), insignias de teclas que rompen el marco, destellos 2D en las esquinas; fuente `FredokaOne / Bangers / BuilderSansExtraBold`. | *Impact frames* de alto contraste, estelas tipo pincelada en `Trail`, anillos de choque planos estilizados y audio explosivo tipo anime fighting. |

---

## 2. Reglas Inquebrantables Anti-UI Genérica (Activas desde la Etapa A)

1. **Regla 3+1 de Color:** Toda pantalla usa exactamente 3 tonos de superficie neutra (`BackgroundDeep`, `SurfacePanel`, `SurfaceElevated`) + 1 paleta de acento del elemento equipado (`Primary`, `SecondaryGlow`, `DarkShade`).
2. **Profundidad en 3 Capas:**
   - Capa 1: Sombra paralela desplazada (`DropShadow` a `+4px Y`).
   - Capa 2: Cuerpo del panel con `UIGradient` vertical u oblicuo (`75°`).
   - Capa 3: Borde `UIStroke` con `UIGradient` que brilla más en la arista superior que en la inferior (simula luz cenital).
3. **Lenguaje de Movimiento con Presupuesto (`UIAnimator.luau`):**
   - Ningún elemento aparece o desaparece con `.Visible = true/false` en seco.
   - Un botón = **un tween + un sonido**: hover `1.04`–`1.06` (`0.10`–`0.14 s`), click `0.94`–`0.97` (`0.07`–`0.09 s`). Sin rotación ni glow por defecto.
   - `Back` y `BlurEffect` se reservan para la apertura de un modal principal; los paneles secundarios usan `CanvasGroup` + `GroupTransparency` con `Quad`.
   - Regla completa: `docs/UI_UX_GUIDE.md §4`.
4. **Protocolo de Style Lock para ForgeGUI:**
   - Antes de generar iconos de un elemento, se sube una imagen maestra de referencia en ForgeGUI (*Reference-Guided Style*).
   - Todos los iconos se exportan en `512x512 PNG` con fondo transparente, sin marcos ni textos quemados en la imagen (el marco y el número de tecla los dibuja Luau).

## 3. Tipografía, Iconografía y Jerarquía Visual (Anti-UI Genérica)

5. **Prohibición de Fuentes por Defecto y Jerarquía Estricta:**
   - Queda prohibido usar `FredokaOne`, `Cartoon`, `SourceSans` o `GothamBold` sin tratamiento. Definir máximo **2 familias** por proyecto (ej. `BuilderSans` o `Oswald` para títulos/números de daño + `Montserrat` o `Gotham` para cuerpo).
   - Toda etiqueta numérica (cooldowns, daño, munición, energía) usa `TextXAlignment` consistente y **números tabulares** o fuente monoespaciada si cambia rápido, para evitar que el texto "baile" frame a frame.
6. **Micro-Layout y Respiración (Zero Clutter):**
   - Prohibido pegar texto a los bordes: todo contenedor con texto o icono lleva `UIPadding` mínimo de `8px–12px` y `UICorner` coherente (si el marco exterior es `12px`, el interior es `8px`; nunca mezclar esquinas rectas con botones cápsula sin justificación).
   - Los estados vacíos, deshabilitados o en cooldown nunca se dejan "muertos": usan desaturación (`0.35–0.45` de opacidad) + barrido radial/lineal de recarga, nunca un simple `TextLabel` que diga "Cooldown".

## 4. Reglas Anti-Modelos Genéricos (Geometría, Materiales y Silueta)

7. **Silueta Primero (Test del Negro Puro):**
   - Todo modelo (arma, armadura, prop, enemigo o altar, o algun otro que no necesariamente tiene que ser esto.) debe ser reconocible al 100% pintado de negro sólido contra fondo blanco. Si parece una caja con cilindros pegados, se descarta.
   - **Regla de Proporciones 70/20/10:** 70% de masa primaria (forma base limpia), 20% de detalle secundario (bordes, biseles, correas, placas), 10% de detalle terciario (runas, tornillos, cristales, acentos emisivos).
8. **Prohibición de Materiales Plásticos Planos:**
   - Prohibido dejar `SmoothPlastic` o `Plastic` puro en superficies protagonistas. Toda pieza clave combina al menos **2 materiales con contraste de rugosidad** (ej. `Metal` + `Slate`, `Basalt` + `Neon` atenuado, `Marble` + `ForceField` sutil) o mapas PBR en `SurfaceAppearance`.
   - El material `Neon` se limita a un máximo del **5%–10% del área superficial** del modelo. Prohibido bañar objetos enteros en `Neon` para que "se vean mágicos".
9. **Bordes y Chaflanes (No Cubos de 90°):**
   - En assets modulares o low-poly estilizados, evitar aristas infinitamente afiladas en piezas cercanas a la cámara; usar `WedgePart`, `CornerWedgePart` o biseles en Blender para atrapar la luz cenital.

## 5. Reglas Anti-VFX Genéricos (Partículas, Shaders y Timing)

10. **Anatomía Obligatoria de 3 Capas en Todo Impacto/Habilidad:**
    - Prohibido un solo `ParticleEmitter` tirando cuadrados o chispas al azar. Todo efecto de habilidad tiene:
      1. **Core/Flash:** Destello breve (`0.05s–0.12s`), alta intensidad y geometría limpia (esfera/anillo/mesh).
      2. **Shape/Motion:** Estela direccional, `Beam`, `Trail` o *flipbook* (`4x4` u `8x8`) que comunique la trayectoria y el elemento.
      3. **Aftermath/Residue:** Humo disipándose, chispas con gravedad, grietas/decals en el suelo (`Decal` temporal con fade out) o distorsión sutil.
11. **Paleta y Comportamiento de `ParticleEmitter`:**
    - Ninguna partícula usa un solo color plano de principio a fin: todo `ColorSequence` transita de un **núcleo brillante/caliente** (ej. blanco amarillento o cian pálido) al **color primario del elemento** y termina en un **tono oscuro/complementario** antes de desaparecer.
    - Todo `Size` y `Transparency` usa curvas no lineales (`NumberSequence`): entrada explosiva (`0.0 -> 1.0` en el primer 10% de vida) y salida suave/estirada.
    - El `LightEmission` nunca se pone en `1` para humo, polvo o sombras (pierden volumen y parecen fantasmas radiactivos).
12. **Ritmo Visual (Anticipación y Disipación):**
    - Prohibido que un VFX aparezca y desaparezca de golpe. Todo ataque lleva **telegrafía/carga** (contraste de color o contracción hacia el origen), **pico de impacto** (1–2 frames de alto contraste + micro `ScreenShake` calibrado) y **cola de disipación** (`0.25s–0.8s`).

## 6. Reglas Anti-Animaciones Genéricas (Kinestesia y Game Feel)

13. **Principios de Combate: Anticipación, Impacto y Recuperación:**
    - Prohibidas las animaciones lineales o "de robot" (solo mover el brazo derecho mientras el torso y las piernas están congelados). Toda acción ofensiva o de casteo mueve la **cadena cinética completa**: cadera/raíz -> torso -> hombros -> brazo -> cabeza.
    - Dividir explícitamente los tiempos: **Anticipación** (pose de carga legible), **Frame de Impacto** (aceleración máxima) y **Follow-Through/Recovery** (inercia y frenado con *overshoot* sutil).
14. **Curvas de Interpolación (`EasingStyle`) con Intención:**
    - Prohibido dejar el `Linear` por defecto en keyframes principales. Usar `Cubic`/`Exponential` para ataques rápidos, `Back`/`Elastic` solo en poses de impacto o rebote de armas pesadas, y `Quad`/`Sine` para `Idle` y respiración.
15. **Asimetría y Silueta en Poses Clave:**
    - El personaje nunca se queda en simetría espejo durante un `Idle` de combate o un ataque. Un pie ligeramente adelantado, hombros en ángulos opuestos y cabeza compensando hacia el objetivo.
    - **Hitstop y Feedback:** Para golpes pesados o habilidades clave, implementar pausa de impacto breve (*hitstop* de `0.04s–0.07s` solo en atacante/objetivo o VFX) + impulso de cámara proporcional al peso de la habilidad.