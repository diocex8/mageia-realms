# 🎨 Biblia de Dirección de Arte — `Mageia Realms` (v1.0)

> **Estado:** Definida por el Dueño (Reference-First) · **Fecha:** 2026-12-17
> **Regla de idioma (`AGENTS.md §3.5`):** Todo texto visible en el juego (UI, títulos de zonas, nombres de hechizos/elementos/monedas, avisos) es **100% en inglés**.
> **Regla de desacople (`ADR-002`):** En M1–M4 se construyen mecánicas y estructura UI neutra; en **M5** se aplica esta Biblia de Arte directamente sobre `UITheme.luau`, `ElementVFXProfile.luau`, `AssetManifest.luau`, `Lighting`, `Workspace` y `SoundService` sin reescribir el motor de combate.

---

## 1. Manifiesto Visual y "Sello de 1 Segundo" (Qué Hace Único a `Mageia Realms`)

**Identidad Central:** *Divine Arcane Valley (80%) × Contrasted Magitec (20%)*.
Un mundo elemental con **esencia propia e inconfundible** (filosofía *Hollow Knight*): basta ver una silueta de círculo mágico, una runa esculpida o la interfaz limpia de obsidiana y oro para saber al instante que es `Mageia Realms` y no otro battlegrounds genérico de Roblox.

**El Sello Reconocible en 1 Segundo (Firma Híbrida Aprobada):**
1. **Círculos Mágicos Vivos que Evolucionan con tu Maestría:**
   - Todo conjuro proyecta un **sello geométrico giratorio** con glifos propios de su elemento (en las manos para hechizos ligeros; bajo los pies o frente al mago en Ultimates).
   - A mayor **Mastery**, el sello gana anillos exteriores y detalles celestiales más complejos (progreso visible en combate, sin inflar el tamaño hasta cegar la pantalla).
2. **Chispas de Esencia Viva al Impactar:**
   - Los impactos liberan breves partículas prismáticas de *Essence* que flotan `0.4–0.7 s` y reaccionan sutilmente con la luz del terreno antes de disiparse.
   - El protagonista no parece un NPC más: su combinación de elemento, rama de maestría y sello proyectado lo distingue al instante en el valle.

---

## 2. Moodboard Oficial (*Reference-First*) y Anti-Referencias Prohibidas

### 2.1 Referencias Aprobadas (Qué principio exacto tomamos de cada una)
| Obra | Principio que adoptamos (nunca copiar assets) | Dónde se aplica |
|---|---|---|
| **Hollow Knight** | Pureza de identidad y siluetas artesanales; cada icono y rincón se siente hecho con cariño y coherencia total. | Iconos, glifos, arquitectura y siluetas de hechizos. |
| **Black Myth: Wukong** | UI limpia, editorial, serena y ordenada; espacio negativo generoso, jerarquía impecable y cero ruido. | `HUDView`, menús, Grimorio y Altar de Fusión (`UITheme`). |
| **The Rising of the Shield Hero** | Paraísos naturales luminosos, cielos vivos, ruinas nobles y fantasía clásica legible. | Valle Continental (80% del mundo) y `Lighting` diurno. |
| **Sword Art Online (SAO)** | Worldbuilding creativo, biomas distintos bien conectados y landmarks claros que te ubican sin perderte. | Distribución del Valle Continental y zonas elementales. |
| **Sekiro** | Claridad de combate por encima de todo: *windups* legibles, respuesta de parry/impacto seca y satisfactoria. | Fases `Windup`/`Impact`, `AudioController` y `Hitbox` visual. |
| **Elden Ring** | Sensación de libertad no lineal, variedad profunda de builds/stats y guía visual por monumentos en el horizonte. | Progresión, diseño de landmarks y variedad de builds. |
| **Hunter x Hunter** | Sistema de poder personal donde dos usuarios del mismo elemento juegan diferente según su especialización. | Árbol de Maestría (3 ramas) y Fusiones Bifurcadas. |
| **Solo Leveling** | Variedad dramática de poderes y siluetas de aura con contraste limpio y presencia de "protagonista". | Evoluciones/Ascensiones y auras de alta Maestría. |
| **Sol's RNG** *(uso estrictamente selectivo)* | Composición majestuosa de auras y encuadres de vista para elementos raros/maestría máxima. **JAMÁS su gameplay simulador.** | Auras de Maestría 100%, *Blood Moon* y vistas del Dojo. |
| **Hades** | Iconos pintados a mano con relieve estilizado, silueta fuerte y brillo elemental en bordes. | Pipeline **ForgeGUI Style Lock** (`512×512 PNG`). |

### 2.2 Lista Negra — Anti-Referencias (Motivo de Rechazo Inmediato)
- ❌ **UI de plantilla IA (ej. lobby/UI tipo *Untitled MMA*):** rectángulos oscuros genéricos sin carácter, botones repetitivos sin jerarquía ni alma.
- ❌ **Mapas sobrecargados sin guía visual:** clutter de props al azar donde el jugador no sabe a dónde ir ni dónde está la acción.
- ❌ **Tutoriales largos o invasivos:** prohibidas paredes de texto; la guía es visual, orgánica y `< 30 s` al primer hechizo.
- ❌ **Sobrecarga de botones, colores sin sentido, neón barato y RGB:** prohibido arcoíris de simulador o botones flotando por toda la pantalla.
- ❌ **Look de simulador infantil ("clicker/pet simulator"):** nada de plásticos inflados, fuentes infantiles genéricas ni popups agresivos en el HUD.
- ❌ **VFX cegador que arruina el gameplay:** ningún hechizo puede tapar la pantalla entera ni bajar FPS; **jugabilidad limpia > exceso de humo/brillo**.

---

## 3. Mundo: Valle Continental, Guía Visual y Contraste `80/20 Magitec`

### 3.1 Estructura Espacial del Mapa Central (*Continental Valley*)
- **Corazón del Valle — `Arcane Dojo & Sanctuary` (SafeZone):**
  - Ubicado en una meseta central amplia del valle con **líneas de visión abiertas 360°** hacia los biomas periféricos.
  - Contiene: **Fusion Altar**, **Rune Forge**, **DPS Training Dummies** y arcos de salida hacia cada región.
- **Guía Visual Natural (Cero mapas confusos — estilo SAO / Elden Ring):**
  - Cada bioma elemental tiene un **Landmark monumental visible desde el Dojo** (un templo, arco, cascada suspendida o torre) y **senderos rúnicos en el suelo** con luz tenue que guían al jugador sin flechas gigantes invasivas.
  - Densidad controlada: zonas de combate amplias y limpias (`35–45%` espacio abierto despejado) para favorecer movilidad *Arcane Flow* y legibilidad *Sekiro*.

### 3.2 Contraste Natural del 20% `Magitec` (Sin Forzarse)
El 20% `Magitec` convive en **dos expresiones separadas geográficamente** para que jamás choquen visualmente:
1. **`Ancient Celestial Magitec` (Reliquias Antiguas — transición suave con el Valle):**
   - Materiales: mármol blanco tallado, bronce/oro envejecido, anillos astrolábicos flotantes y núcleos de energía turquesa/dorada.
   - Dónde aparece: el **Arcane Dojo**, el **Fusion Altar**, observatorios elevados y templos antiguos.
2. **`Runic Industrial Magitec` (Enclave Profundo / Sector Tecnológico):**
   - Materiales: acero forjado oscuro, conductos de maná iluminados, compuertas geométricas y arcos de plasma contenidos.
   - Dónde aparece: una zona dedicada del valle (ej. *Aether Foundry* / excavación rúnica en un borde rocoso del valle) y en las evoluciones/elementos Magitec puros (`Plasma`, `Geo-Construct`).
- **Regla de transición:** Nunca pegar una tubería industrial encima de un bosque natural sin zona de transición (piedra tallada → ruina antigua → conducto rúnico).

---

## 4. Ciclo Dinámico de Iluminación (`Lighting`) y Eventos de Mundo

Cada fase del ciclo tiene personalidad visual **y** utilidad en el juego:

| Fase del Ciclo | Atmósfera (`Lighting`) | Identidad y Gameplay |
|---|---|---|
| **1. Radiant Day** *(Base — 8 min)* | Cielo azul limpio, sol cálido natural, nubes pintadas, visibilidad máxima del Valle Continental. | Claridad total estilo *Tate no Yuusha*; ideal para aprender rutas, Dojo y peleas limpias. |
| **2. Golden Dusk** *(Transición — 3 min)* | Luz ámbar rasante, sombras largas suaves, contraste dorado sobre ruinas y mármol. | Momento heroico; anuncia la llegada inminente de la noche o de un evento de mundo. |
| **3. Starlit Arcane Night** *(6 min)* | Azul índigo profundo (nunca negro ciego; luz lunar legible), los **círculos mágicos, templos y runas brillan** con protagonismo total. | Los drops de `Runes` emiten pilares de luz más visibles en el valle; sube el atractivo de exploración. |
| **4. World Event: `Blood Moon` / `Astral Eclipse`** *(Cada 2–3 ciclos, duración 4 min)* | `Blood Moon`: cielo carmesí-obsidiana limpio con luna gigante y luz de contorno roja controlada (sin quemar la vista). `Astral Eclipse`: corona dorada/violeta celestial. | Dispara **Mana Anomalies** mayores, aumenta aparición de `Intermediate`/`Master Runes` y marca **Bounties** de alto valor en el valle. |

> **Regla técnica `Lighting`:** usar `Future` / `ShadowMap` calibrado con `BloomEffect` controlado (`Intensity <= 0.35`, `Threshold >= 1.1`) para que los colores nunca quemen la pantalla ni parezcan neón barato.

---

## 5. Identidad de la Interfaz (UI/UX Divina-Elemental — Limpia y Ordenada)

**Inspiración estructural:** orden editorial y silencio visual de **Black Myth: Wukong**, construido con materialidad **Elemental-Divina** (Obsidiana + Oro Celestial + acentos sutiles de Mármol y Cristal Rúnico), **sin sobrecargar nunca**.

### 5.1 Paleta Base Propuesta para M5 (`UITheme.luau`)
| Token | Hex Base | Rol Exacto |
|---|---|---|
| `BackgroundDeep` | `#0D1017` | Obsidiana arcana profunda (fondos de modal y base del HUD). |
| `SurfacePanel` | `#161B26` | Pizarra obsidiana translúcida (`UIGradient` vertical sutil). |
| `SurfaceSacred` | `#EDE8DC` *(uso selectivo)* | Mármol celestial cálido reservado solo a detalles/encabezados sagrados en Grimorio y Altar (nunca fondo cegador en HUD). |
| `DivineGold` | `#D8B25C` | Filigrana dorada fina (`1–1.5px`), divisores, títulos principales y marcos de nivel/maestría. |
| `RunicCrystal` | `#7EE8FA` | Micro-destello cristalino para maná, runas y confirmaciones limpias. |
| `TextPrimary` | `#F4F1E8` | Marfil limpio de máxima lectura (evita blanco puro quemado `#FFFFFF`). |
| `TextMuted` | `#9BA5B8` | Etiquetas secundarias y métricas. |

### 5.2 Reglas de Composición UI (Anti-Sobrecarga)
- **HUD de Combate minimalista:** Solo lo esencial visible (Vida/Maná abajo izquierda o centro-bajo, Hotbar de 5 ranuras abajo centro, brújula/indicador de evento discreto arriba). **Máximo 3 capas** (`docs/UI_UX_GUIDE.md §3`).
- **Geometría propia:** Marcos con **bisel fino / acento en rombo dorado** en las esquinas clave + sellos circulares muy tenues detrás de los modales importantes (Grimorio / Fusion Altar).
- **Cero saturación:** Máximo **1 color de acento elemental activo** a la vez en la ranura o encabezado; el resto es Obsidiana + Oro Celestial.
- **Movimiento simple (`UIAnimator.luau`):** Hover `1.04–1.06` (`0.12s`), Press `0.95` (`0.08s`) + 1 SFX limpio; `Back` + `BlurEffect <= 12` reservado solo a modales principales.

---

## 6. Gramática de VFX (`Anime Estilizado + Geométrico Rúnico`) y Siluetas Maestras

**Regla de oro de VFX:** Cada elemento debe ser reconocible **incluso en blanco y negro** por su **forma geométrica**, su **círculo mágico** y su **movimiento**, jamás solo por cambiarle el color a la misma bola de partículas.

### 6.1 Tabla de Siluetas Maestras (Catálogo V1 + Magitec)
| Elemento | Paleta (`Primary` / `Glow` / `Core`) | Silueta Maestra (Forma) | Geometría del Círculo Mágico | Lectura en Combate (4 Fases) |
|---|---|---|---|---|
| **`Fire`** | `#FF5722` / `#FFB74D` / `#FFF3C4` | Flamas angulares afiladas tipo pincelada anime + brasas ascendentes. | Triángulo solar inscrito + puntas flamígeras. | `Windup` brillante en puño → proyectil cónico estilizado → impacto con anillo cortante y brasas finas. |
| **`Water`** | `#1E88E5` / `#64D8FF` / `#E0F7FF` | Cintas líquidas curvas, arcos crecientes y gotas nítidas tipo cel-shading. | Anillos concéntricos ondulantes con medias lunas. | Corriente en espiral alrededor del brazo → látigo/ola laminar → salpicadura con anillo de espuma estilizada. |
| **`Wind`** | `#26C69A` / `#A7FFEB` / `#F0FFF9` | Cuchillas de aire finas, espirales veloces y líneas de corte limpias. | Rosa de los vientos geométrica de 4/8 puntas girando rápido. | Vórtice fino bajo los pies → medialunas cortantes translúcidas → corte seco con líneas cinéticas. |
| **`Lightning`** | `#7C4DFF` / `#5CE1E6` / `#FFFFFF` | Quebraduras en zigzag nítidas (arcos vectoriales duros, cero humo pesado). | Hexágono/estrella quebrada con chispas angulares. | Destello breve + crujido seco → haz instantáneo con estela geométrica → *impact frame* de `0.05s`. |
| **`Magitec`** *(Ej. `Plasma`, `Geo-Construct`)* | `#E040FB` / `#00E5FF` / `#F8E7B9` | Prismas hexagonales, retículas holográficas rúnicas y haces precisos. | Doble anillo astrolábico con engranajes/glifos simétricos. | Ensamblaje geométrico de precisión → disparo de energía contenida → implosión cristalina ordenada. |

### 6.2 Presupuesto Anti-VFX Cegador (Legibilidad Sekiro + 60 FPS)
- Transparencia en el centro de explosiones (`>= 0.25` después de `0.12 s`) para **nunca ocultar al rival** ni sus animaciones de contraataque.
- Máximo **20.000 triángulos** por Mesh VFX en Blender (`kb/referencias/blender.md`), usando **object pooling** en cliente (`VFXController`).
- *Impact frames* breves (`0.04–0.06 s`) solo en Ultimates, parries perfectos o impactos pesados.

---

## 7. Protocolo `ForgeGUI Style Lock` (Iconos Pintados a Mano tipo *Hades* + Gemas/Runas)

### 7.1 Reglas Inquebrantables de Exportación
- Resolución: **`512×512 PNG`** con **fondo 100% transparente**.
- **Sin texto, sin números de tecla y sin marcos cuadrados quemados** en el PNG (el marco biselado y el número `[1]`–`[5]` los dibuja Luau).
- **Flujo obligatorio:** aprobar **1 icono maestro** (ej. `Fire_1` o `Basic Rune`) y bloquearlo como *Reference-Guided Style* en ForgeGUI antes de producir el resto del catálogo.

### 7.2 Escala Visual de Monedas (`Essences` y las `4 Tiered Runes`)
| Asset | Diseño Esculpido (Style Lock) | Progresión Visual Clara |
|---|---|---|
| **`Essences`** | Gota/cristal prismático luminoso suspendido con halo dorado-celestial fino. | Lectura inmediata como energía mágica pura (moneda de hechizos/árbol). |
| **`Basic Rune` (Tier I)** | Piedra rúnica tallada sencilla (obsidiana/mármol) con **1 glifo grabado** brillante. | Humilde, limpia, reconocible a 32 px. |
| **`Intermediate Rune` (Tier II)** | Piedra biselada con **engaste de bronce/oro** y núcleo de gema elemental incrustada. | Salto claro de valor y artesanía. |
| **`Master Rune` (Tier III)** | Reliquia octogonal con **filigrana de oro celestial**, doble aro rúnico y gema multifacetada intensa. | Se siente poderosa y codiciada. |
| **`Arcane Rune` (Tier IV)** | Núcleo cristalino flotante rodeado de **anillos astrolábicos Magitec-Celestiales** rotando en oro y luz prismática. | Máximo prestigio visual del juego. |

### 7.3 Prompt Base de Referencia para ForgeGUI (En Inglés, listo para Style Lock)
> *"Hand-painted fantasy game icon inspired by Hades art style, bold crisp inked silhouette, sculpted painterly shading with directional top-left lighting, subtle divine gold filigree accent and clean elemental rim glow, centered isolated object, 512x512 transparent background, NO border frame, NO text, NO UI box, NO noisy background, high readability at small size."*

---

## 8. Blender (Mallas, Círculos, Personajes y Landmarks)
- **Avatar R15:** Se respeta el avatar del jugador para identidad Roblox, enriquecido con **círculos mágicos flotantes, auras de Maestría limpias y animaciones IK expresivas** (1 pista por FBX: postura de casteo ligero, carga de Ultimate, *Mana-Step* aéreo, *Arcane Guard/Parry*).
- **Arquitectura del Valle:** Módulos low-poly estilizados con **biseles limpios** (piedra blanca tallada, arcos celestiales, pilares destruibles con piezas pre-fracturadas para regeneración limpia de 20 s). Colisión `Box`/`Hull` para rendimiento.

---

## 9. Firma Sonora (`SoundService` + `AudioController`)
**Identidad:** **Sub-bajos potentes y épicos + resonancia divina/cristalina + cortes limpios (cero ruido sucio).**
- **Capas obligatorias de un hechizo:**
  1. `Windup`: armónico celestial/cristalino ascendente + resonancia del elemento (avisa al rival con elegancia).
  2. `Release`: *whoosh* limpio + golpe seco de aire/energía.
  3. `Impact`: **sub-bajo profundo controlado (`50–80 Hz`)** + firma física del elemento (crujido de rayo, estallido de llama, corte de viento) con variación de tono `PlaybackSpeed ∈ [0.92, 1.08]`.
  4. `Parry / Deflect` (inspiración *Sekiro*): choque metálico-cristalino agudo y nítido que confirma la defensa perfecta al instante.
- **UI Audio:** Toques suaves de piedra/cristal/oro fino (jamás *beeps* plásticos de simulador).

---

## 10. Checklist de Aceptación Artística (Gate para Fase M5)
- [ ] ¿Una captura sin logo se reconoce al instante como `Mageia Realms` (círculo mágico + paleta obsidiana/oro + valle luminoso)?
- [ ] ¿La UI conserva el orden y espacio negativo estilo *Wukong* sin botones sobrantes ni neón barato?
- [ ] ¿Se distinguen `Fire`, `Water`, `Wind`, `Lightning` y `Magitec` incluso en blanco y negro por su silueta?
- [ ] ¿Desde el *Arcane Dojo* se ven claramente los landmarks del Valle Continental sin necesidad de flechas gigantes?
- [ ] ¿Los ciclos (`Day / Dusk / Night / Blood Moon`) mantienen legibilidad de combate y `BloomEffect <= 0.35`?
- [ ] ¿Todos los iconos de ForgeGUI pasaron por Style Lock con fondo transparente `512×512` y sin marcos/texto quemados?
- [ ] ¿Los VFX nunca ciegan la animación del rival y corren a 60 FPS con pool en cliente?
