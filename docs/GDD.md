# GDD — Biblia de Diseño Maestra de `Mageia Realms` (v1.3)

> **Estado:** Aprobada por el Dueño (Rondas 1–3 + Biblia de Arte v1.1 + Bucle Adictivo "Efecto Megabonk" + Pipeline Antigravity Pro/Blender) · **Fecha:** 2026-12-18
> **Idioma del juego (`AGENTS.md §3.5` / `ADR-004`):** Todo texto visible para el jugador (UI, menús, hechizos, elementos, monedas, notificaciones, tienda) es **100% en inglés**. Esta documentación interna se mantiene en español.
> **Propósito:** Sucesor espiritual moderno de *Elemental Battlegrounds* en Roblox Studio — combate mágico aéreo y espacial con identidad visual propia, progresión profunda pero blindada contra explosión combinatoria, y diseño optimizado para el algoritmo RFY de 28 días de Roblox.

---

## 1. Identidad Visual y Mundo (*Arcane Paradise 80/20*)
- **80% Base Principal — Fantasía Arcana Natural Luminosa:**
  - Paraísos naturales vibrantes inspirados estructuralmente en mundos de fantasía clásica (*Tate no Yuusha*): islas, templos elementales, ruinas de piedra tallada, cascadas de maná, vegetación viva y cielos de alto contraste (máxima legibilidad en móvil y alto QPTR en miniaturas).
  - Magia expresada mediante **círculos mágicos geométricos**, runas flotantes, barreras translúcidas y Mesh VFX estilizados (Blender).
- **20% Contraste — ¿Qué es `Magitec` en Mageia Realms?**
  - **Definición exacta:** *Magitec* = **Magia + Tecnología Arcana** (maquinaria rúnica antigua, conductos de éter, núcleos de cristal energizados, arcos de plasma y geometría tecnológica impulsada por maná — estética hermana de *Hextech* en Arcane o *Magitek* en Final Fantasy, **NO** cyberpunk moderno de neón genérico).
  - **Dónde vive:** Solo en enclaves concretos de ciertos mapas (observatorios flotantes, monolitos rúnicos, reliquias tecnológicas olvidadas) y en elementos raros/evolucionados de grado alto (ej. `Plasma`, `Gravity`, `Aether-Core`). Así da variedad y factor sorpresa sin romper la fantasía arcana principal.
- **Estructura de Mapas y Ciclo Dinámico (`docs/ART_DIRECTION.md §3–§4`):**
  - **Central Map (*Continental Valley*):** Amplio valle continental con el **Arcane Dojo & Sanctuary** (SafeZone) en el corazón y visibilidad directa 360° hacia landmarks monumentales de cada bioma elemental (guía visual orgánica estilo SAO / Elden Ring sin mapas confusos ni tutoriales largos).
  - **Ciclo Dinámico + Eventos de Mundo:** `Radiant Day` → `Golden Dusk` → `Starlit Arcane Night` (cada fase con identidad visual y de gameplay) + eventos periódicos mayores (**`Blood Moon`**, **`Astral Eclipse`**) que activan *Mana Anomalies*, drops raros de Runas y *Bounties*.
  - **Contraste 20% `Magitec`:** Enclaves geográficamente separados entre `Ancient Celestial` (Dojo, templos, altares) y `Runic Industrial` (sector tecnológico dedicado), sin forzarse encima de la naturaleza.
  - **Mapas adicionales seleccionables desde menú** y arenas competitivas (`1v1` / `2v2`).

---

## 2. Combate Dinámico ("Arcane Flow"), Cámara y Modos `1v1` / `2v2`
- **Hotbar Mix-and-Match (alma de EB OG):**
  - El jugador combina libremente hechizos de **distintos elementos** desbloqueados en sus 5 ranuras (`Slots 1–5`).
  - **Teclas personalizables (IAS — `ADR-005`):** por defecto `1–5`, remapeables a letras (`Q, E, R, F, Z, X, C, V`, etc.) con validador que prohíbe teclas reservadas (`W, A, S, D, Space, Shift, Esc, /`) y duplicados.
- **Cámara y Apuntado (Aprobado: Opción A — `Free-Aim + Optional Soft-Lock`):**
  - **PC:** Mira libre (*Free-Aim*) para habilidad pura, con tecla opcional de **Soft-Lock** (enfoca la cámara suavemente hacia un objetivo sin garantizar *auto-hit* en proyectiles; los hechizos siguen viajando por trayectoria real esquivable).
  - **Móvil y Gamepad:** Asistencia de apuntado ligera (*Soft-Lock* con magnetismo angular acotado) para mantener retención D1 alta en pantallas táctiles sin volver injusto el cross-play.
- **Movimiento Libre:**
  - **Casteo en movimiento / aéreo:** hechizos ligeros y medios se lanzan deslizando o en el aire (solo Ultimates/conjuros pesados anclan postura con círculo rúnico en el suelo para lectura clara).
  - **Mana-Step (impulso aéreo):** doble salto / dash direccional (1 carga aérea que se recarga al tocar suelo) sobre un micro-círculo rúnico + *Slide* por pendientes.
  - **Defensa activa:** **Arcane Guard / Parry** (refleja proyectiles o mitiga daño en ventana justa) + **Arcane Break (Evasive)** con cooldown para evitar combos infinitos.
  - **Basic Magic M1:** ráfaga ligera de 3 tiempos para mantener presión entre cooldowns.
- **Identidad de `1v1` y `2v2` (Aprobado: Híbrido `80% Táctico-Cinético / 20% Destructivo`):**
  - **Arena Ranked (`1v1` / `2v2`):** Suelo firme y confiable (sin agujeros aleatorios que rompan el duelo) + **pilares y muros rúnicos destruibles que se regeneran cada 20 s** (80% táctico) + **1 o 2 estructuras focales espectaculares destruibles** por mapa (ej. un puente de cristal o una aguja central de maná que colapsa ante Ultimates y altera líneas de visión por 30 s, 20% destructivo).
  - **Central Map / Free Arena:** Permite destrucción ambiental más agresiva en estructuras periféricas regenerables.
- **Guardias Anti-Abuso (Server-Authoritative — `ADR-006`):**
  - **Diminishing Returns de Stun/Freeze:** 1.º = 100%, 2.º en `< 8s` = 50%, 3.º = **Inmune 4s** (aura visual).
  - **Límite de Ultimate:** máximo **1 Ultimate (Slot 5)** equipada (o cooldown compartido global).
  - **Límites de velocidad/desplazamiento** validados en servidor (`AuthorityMode = Automatic`).

---

## 3. Economía Dual (100% Inglés In-Game): `Essences` y `Tiered Runes`

### 3.1 Experiencia Inicial: Pantalla de Carga → Menú Principal Horizontal (*Shindo Life*) + `Chamber of Origins`
1. **Pantalla de Carga Arcana Original (`Astrolabe Awakening` — Anti-Clon):** Mientras cargan los assets, el jugador ve una silueta atmosférica del Valle Continental en penumbra con un astrolabio de anillos Blender giratorios que **encienden los 4 nodos cardinales (`Fire → Water → Wind → Lightning`) al cruzar `25/50/75/100%`**, el logotipo **`MAGEIA REALMS`** con respiración editorial, un lore-tip táctico de 1 línea y la barra reliquia esculpida (`docs/ART_DIRECTION.md §5.3`).
2. **Menú Principal / Lobby con Scroll Horizontal (tipo *Shindo Life* — `IDEA-131`):**
   - Al completar la carga, el jugador entra a un **Menú Principal interactivo con desplazamiento horizontal** donde navega limpiamente entre **`PLAY / ARENA`**, **`GRIMOIRE`** (con **animación de Libro Vivo** única por elemento, evolución visual de nivel `Lv. 1 → 50` y futuro concepto de **Estrellas / Sellos** por forma y color inspirado en *Black Clover*, 100% original), **`FUSION ALTAR`** y **`RUNE FORGE / SHOP`**.
   - **Regla Lobby vs. PvP:** Al entrar a la Arena/PvP desaparecen los menús invasivos de tienda/altar para priorizar el combate limpio; el jugador tiene un **botón compacto de `QUESTS`** directamente en la UI in-game (misiones diarias/semanales y racha) y un botón controlado para regresar al Menú Principal **únicamente cuando está en SafeZone o fuera de combate**.
3. **Cinemática de Despertar (`Chamber of Origins` — solo primera vez, validada en servidor):**
   - Reemplaza al típico menú plano de inicio: una cámara cinematográfica corta (`~4–5 s`) entra a un santuario antiguo con **3 Pilares Monumentales** frente al avatar: **`FIRE`**, **`WATER`** y **`WIND`**, cada uno coronado por un **círculo mágico 3D giratorio**.
   - El jugador selecciona su pilar, ve un resumen mínimo de su estilo y pulsa **`AWAKEN`** para despertar su primer elemento (disparando su primera **animación de Grimorio Vivo** y un estallido de `Essences`), entrar directo al **Arcane Dojo**, romper un **Cristal de Práctica** con recompensa instantánea y contar con protección **anti-spawnkill opcional hasta Lv. 5**.
4. **Pack Inicial otorgado al despertar:**
   - **1 Starter Element elegido en los 3 Pilares** (`Fire`, `Water` o `Wind`, equivalente al coste inicial de `100 Basic Runes`, que además quedan disponibles si el Dueño quiere otorgar un bono adicional o reflejar la entrega en el altar).
   - **`100 Essences`** → desbloquea sus **primeros 2 spells** al instante y prueba combate en `< 30 s`.

### 3.2 Monedas y los 4 Grados de Runas
| Moneda In-Game | Obtención | Uso exacto |
|---|---|---|
| **`Essences`** | Combate (daño, asistencias, eliminaciones), Dojo, misiones diarias, *Mana Anomalies*. | Comprar los 5 spells de cada elemento y subir nodos del **Mastery Tree**. |
| **`Basic Rune` (Tier I)** | Drops de mapa, diarias, niveles, pack inicial (`100`). | Desbloquear **Base Elements (Tier I)**. |
| **`Intermediate Rune` (Tier II)** | Eventos de mapa, cofres disputados, semanales, **Rune Forge (`5 Basic → 1 Intermediate`)**. | Desbloquear **Bifurcated Fusions (Tier II)**. |
| **`Master Rune` (Tier III)** | *Mana Anomalies*, jefes, Bounties, Ranked, **Rune Forge (`5 Intermediate → 1 Master`)**. | Desbloquear **Elemental Evolutions / Ascensions (Tier III)** y fusiones avanzadas. |
| **`Arcane Rune` (Tier IV)** | Logros de Maestría máxima, eventos mayores, **Rune Forge (`5 Master → 1 Arcane`)**. | Desbloquear **Magitec / Mythic Evolutions (Tier IV)** y variaciones ancestrales. |

> **Rune Forge (`5 → 1`):** Ninguna runa de grado bajo se vuelve inútil jamás; además sirve de sumidero natural anti-inflación.

---

## 4. Progresión Completa: Maestría → Fusión Bifurcada → Evolución (Sin Explosión Combinatoria)

### 4.1 Ciclo de Vida en 3 Escalones Fijos (Techo Duro = 3 Tiers)
```text
[TIER I: Base Elements]       [TIER II: Bifurcated Fusion]         [TIER III/IV: Ascension / Magitec]
  Water (Mastery 100) ──┐      ┌─► Path A: Ice (Control/Freeze) ──► Glacial Sovereign (Master Rune)
                        ├──► Fusion Altar (Intermediate Rune)
  Wind  (Mastery 100) ──┘      └─► Path B: Mist (Mobility/Feint) ─► Phantom Aether [Magitec] (Arcane Rune)
```

1. **Escalón 1 — Dominar Elementos Base (`Mastery Lv. 1 → 50`):**
   - La **Maestría** sube usando los hechizos del elemento en combate real (daño válido en servidor, bloqueos/parries, objetivos de *Mana Anomalies*; protegido contra AFK/farm con amigos por techo por minuto).
   - Con `Essences` compras sus 5 hechizos e inviertes en su **Árbol de Maestría de 3 Ramas**:
     - **`Offensive`** (potencia/quemadura/presión — *trade-off:* +maná o -alcance)
     - **`Tactical`** (control/barreras/área — *trade-off:* +cooldown)
     - **`Kinetic`** (velocidad de casteo/movilidad — *trade-off:* -daño directo)
2. **Escalón 2 — Fusión Bifurcada (Cómo se decide el camino):**
   - Cuando dos elementos compatibles llegan al umbral de Maestría (ej. `Mastery Lv. 25+`), el **Fusion Altar** habilita la fusión con `Intermediate Runes`.
   - Cada par válido tiene **exactamente 2 caminos claros** (nunca 8 aleatorios).
   - **Cómo influye tu Maestría:** la rama dominante de tus elementos padre resalta su afinidad natural (y otorga un **descuento de Essences** en ese camino), **pero el jugador siempre tiene decisión consciente** de elegir Camino A o Camino B — y puede desbloquear el segundo camino más adelante pagando Runas + Essences extra (nadie "arruina" su cuenta).
   - *Ejemplo de tu idea (`Water + Earth` en V2):* en vez de evolucionar al azar, `Water + Earth` bifurca en **Camino A (`Crystal` / `Concrete` — fortificación, muros y proyectiles pesados)** o **Camino B (`Nature` / `Swamp` — control de zona, raíces y drenaje)**.
3. **Escalón 3 — Evolución / Ascensión Elemental (`Master Rune` / `Arcane Rune`):**
   - Cuando llevas una Fusión (o un Elemento Base) a **Mastery 100%**, **NO** se abre un árbol infinito de "fusión de fusión de fusión" (`N³` = colapso de balance y producción).
   - En su lugar, desbloqueas una **Ascensión / Evolución dirigida** (con `Master Rune` para Ascensión Arcana o `Arcane Rune` para Evolución **Magitec**):
     - Mantiene el chasis de 5 slots, pero transforma **su Pasiva + 1–2 Hechizos Evolucionados + su Círculo Mágico / VFX**.
     - Ejemplo: `Water + Earth → Concrete/Earthbound` (Mastery 100) + `Master Rune` → **Monolith** (Ascensión Arcana) o + `Arcane Rune` → **Geo-Construct [Magitec]** (torretas/pilares rúnico-mecánicos).

### 4.2 Los 4 Candados Anti-Desastre (Por qué esto NUNCA explota)
1. **Techo duro de 3 escalones (`Base → Fusion [max 2 paths] → Ascension/Magitec`):** crecimiento lineal y controlable; nunca combinaciones libres de 3 o 4 elementos.
2. **Envolvente de Poder `±10%` (*Complexity > Raw Stat Inflation*):** un elemento Tier III/IV **jamás** hace el doble de daño que `Fire` o `Wind`. Tiene mecánicas más ricas, sinergias y espectacularidad visual, pero paga su mayor impacto con mayor coste de maná, `Windup` más legible o hitbox más exigente. Un maestro de `Fire` sigue pudiendo ganar a un `Magitec`.
3. **Stats RPG con Soft-Cap:** máximo **`+25–30%`** total en *Free Arena*; **stats igualados** en *Ranked `1v1`/`2v2`* (solo importan build, ramas y habilidad).
4. **Arquitectura 100% Data-Driven:** cada Elemento, Fusión, Evolución y Rama vive en tablas congeladas (`ElementDefinitions`, `SpellDefinitions`, `MasteryDefinitions`, `ElementVFXProfile`, `AssetManifest`). El motor servidor no tiene excepciones hardcodeadas por elemento.

### 4.3 Bucle de Rejugabilidad Adictiva ("Efecto *Megabonk*" + Retención RFY 28 Días)
Para que `Mageia Realms` no sea solo "bonito" sino **imposible de soltar**, se integran 5 sistemas de dopamina limpios (`.agents/skills/gameplay-loop-retention/SKILL.md`):
1. **`Arcane Surge Boons` (Dopamina Roguelite en Free Arena / PvPvE):** Cada 2 eliminaciones, racha de asistencias o *Mana Anomaly* destruida aparece una micro-barra rápida no bloqueante de **3 cartas aleatorias** (`Z/X/C`, rarezas `Common/Rare/Epic/Mythic` con animación y SFX de jackpot — ej. *"+18% Cast Speed 90s"*, *"Fireball splits into 2 sparks"*, *"Mana-Step resets on kill"*). Se pierden al morir (tensión de racha) y **jamás aplican en Ranked `1v1`/`2v2`**.
2. **`Relic Trait Roll` en la Rune Forge (Emoción de Tirada Ética y Legal):** Además de la forja determinista `5→1`, el jugador puede gastar `Runes`/`Essences` en una **tirada con círculo mágico giratorio** para despertar *Relic Traits*, auras y modificadores cosméticos/tácticos (`<= ±10%` techo), siempre con **probabilidades exactas visibles + Pity Counter garantizado** (cumplimiento estricto de Roblox Paid Random Items).
3. **Fricción Cero ("Una Pelea Más") + Corona 3D, Auras y Bounties:** Respawn **`<= 2.5 s`**, **Killstreak Bounties** (racha 3+/5+ activa **corona 3D flotante + aura elemental visible** + multiplicador `1.2x → 1.5x → 2.0x` de `Essences` + recompensa de `Essences + Rune` para quien derroque al líder), **Grimorio Vivo + Auras de Prestigio** en la SafeZone y **Fail-Forward Daily/Weekly Quests** (progresas incluso si pierdes: impactos, parries, reacciones).
4. **Reacciones Elementales en Combate:** `Burn + Wind → Firestorm`, `Wet/Freeze + Lightning → Superconduct`, `Freeze + Heavy → Shatter`, `Wet/Ice + Fire → Vapor Burst` (recompensa la creatividad de builds Mix-and-Match con bonus acotado `<= +25%`).
5. **Eventos Emergentes cada 6–8 min + Fallback PvPvE + Party Co-Play:** Campana rúnica + cambio de clima (`Blood Moon`, `Astral Eclipse`, `Arcane Storm`, `Rune Rain`) con **World Bosses cooperativos** (*Elemental Guardian* / *Blood Moon Boss*, recompensa por **contribución de daño** anti-robo), **Lluvia de Runas / Meteoros** (`Intermediate`/`Master Rune`), hordas de *Elemental Golems* y *Mana Anomaly Crystals* para servidores pequeños, más **Escuadrones (`Party/Squad`)** sin fuego amigo con `+15% Essences` para impulsar *Intentional Co-Play Days* en RFY.

---

## 5. Catálogo de Lanzamiento (V1) y Cadencia LiveOps Quincenal
- **3 Starter Elements (aprobados por el Dueño — elegibles con `100 Basic Runes`):** **`Fire`**, **`Water`**, **`Wind`**.
- **4th Base Element (aprobado — desbloqueable con `Basic Runes`):** **`Lightning`**.
- **2 V1 Fusions *(propuesta arquitectónica pendiente de confirmación final de nombres por el Dueño)*:**
  1. **Bifurcated Showcase (`Water + Wind` + `Intermediate Rune`):** Path A **`Ice`** *(Tactical/Control)* **OR** Path B **`Mist`** *(Kinetic/Illusion)*.
  2. **High-Impact Fusion (`Water + Lightning` + `Intermediate Rune`):** **`Storm`** *(Area/Tempest)* *(con opción de futura bifurcación en LiveOps)*.
- **Update 1 (Semana 2 — LiveOps RFY):** Llegada del 5.º Base **`Earth`** + primera fusión **Magitec** (`Fire + Lightning` → **`Plasma`**) + primer evento de temporada.
- **Progresión No Lineal ("Sensación de Protagonista"):** Inspirada en *Elden Ring* y *Hunter x Hunter*: no existe un único camino lineal obligatorio. Combinar hechizos mixtos, ramas de maestría, stats con *Soft-Cap* y fusiones bifurcadas permite que cada jugador cree un estilo único.
- **Estrategia de Crecimiento y Monetización Controlada (`kb/wiki/estrategia-crecimiento-roblox.md`):**
  - Optimizada para RFY 28 días (metas D1 ≥ 16%, D7 ≥ 6%).
  - **Modelo híbrido con ventaja de aceleración / P2W ligero y controlado (aprobado por el Dueño):** además de cosméticos (auras, círculos, títulos), *Gamepasses* de QoL (slots de loadout, forja más ágil) y *Gifting*, se permiten aceleradores y ventajas ligeras de progresión/conveniencia (boosts de `Essences`/Maestría, suerte adicional de Runas, acceso anticipado a elementos nuevos), **protegiendo siempre un techo sano**: ningún pago rompe la envolvente `±10%` de combate ni vuelve injusto el Ranked `1v1`/`2v2`, evitando caída de retención D7/D30.

---

## 6. Pipeline Técnico de Producción (Acordado)
- **Código (`src/` + Rojo + Lune + Selene + StyLua):** 100% Luau `--!strict` en inglés, texto in-game 100% inglés (`AGENTS.md §3.5`), lógica pura en `src/Shared/Logic/`, combate Server-Authoritative (`ADR-006`), Input IAS (`ADR-005`), Persistencia híbrida `ProfileStore + wrapper` (`ADR-005`).
- **Studio MCP (`ADR-001` / `AGENTS.md §3.4`):** solo `Workspace`, `Lighting`, `SoundService`, prefabs `ReplicatedStorage/Assets/VFX`, playtest y `screen_capture`. Prohibido editar scripts vía MCP.
- **Antigravity Pro + Blender MCP (`.agents/skills/blender-roblox-pipeline/SKILL.md`):** modelos 3D optimizados (`<= 5k–20k tris`, escala `0.28 m/stud`), **marcos 2D esculpidos 9-Slice por render ortográfico** (Barras Reliquia y Ranuras), círculos mágicos vectoriales/procedurales `1024×1024`, Mesh VFX y animaciones IK R15 (1 pista por FBX). ForgeGUI/IA Style Lock se reserva solo para volumen alto de iconos (`50+`).
- **UI/UX Híbrida Esculpida:** Luau (`UITheme` + `UIAnimator` + `ScreenScaler`, 3 capas, movimiento simple) + overlays PNG 9-Slice esculpidos de `AssetManifest` (remates laterales, divisiones `25/50/75%`, cresta elemental, `HP / MaxHP`).

---

## 7. Pendientes Exclusivos del Dueño (No Bloquean M3)
1. Subir los 6 PNGs aprobados de UI v1.1 (`assets_src/exports/`) a Roblox Creator Dashboard antes de **M4** para registrar sus `rbxassetid://` reales en `AssetManifest.luau`.
2. Confirmar o ajustar los nombres sugeridos de las 2 Fusiones V1 (`Ice`/`Mist` y `Storm`) antes de **M6**.
3. Aprobar el primer icono maestro en ForgeGUI (Style Lock tipo *Hades*) antes de producir el lote completo en **M8**.
