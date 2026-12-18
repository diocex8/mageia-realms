# GDD — Biblia de Diseño Maestra de `Mageia Realms` (v0.9)

> **Estado:** Consolidación de Rondas 1 y 2 aprobadas por el Dueño · **Fecha:** 2026-12-17
> **Propósito:** Sucesor espiritual moderno de *Elemental Battlegrounds* en Roblox Studio — combate mágico aéreo y espacial con identidad visual propia, progresión profunda pero balanceada y diseño optimizado para el algoritmo de recomendados (28 días) de Roblox.

---

## 1. Identidad Visual y Mundo (*Arcane Paradise 80/20*)
- **80% Base Principal — Fantasía Arcana Natural Luminosa:**
  - Paraísos naturales vibrantes inspirados estructuralmente en mundos de fantasía clásica (*Tate no Yuusha*): islas, templos elementales, ruinas de piedra tallada, cascadas de maná, vegetación viva y cielos de alto contraste (máxima legibilidad en móvil y alto QPTR en miniaturas).
  - Magia expresada mediante **círculos mágicos geométricos**, runas flotantes, barreras translúcidas y Mesh VFX estilizados (Blender).
- **20% Contraste — Enclaves y Elementos Magitec:**
  - Sectores concretos de ciertos mapas (monolitos, observatorios, reliquias perdidas) y elementos raros de origen tecno-arcano aportan contraste sin romper la cohesión del mundo.
- **Estructura de Mapas:**
  - **Mapa Central (estilo EB OG):** SafeZone / Dojo central rodeado por biomas elementales conectados a `< 15s` de movilidad entre sí, con zonas de disputa donde caen **Runas** y eventos dinámicos.
  - **Mapas adicionales seleccionables desde menú** y futuros modos competitivos (`1v1` / `2v2`).
  - *Nota:* El moodboard visual (3–5 referencias concretas) lo cerrará el Dueño directamente en `docs/ART_DIRECTION.md`.

---

## 2. Combate Dinámico ("Arcane Flow") y Hotbar Mixta
- **Hotbar Mix-and-Match (alma de EB OG):**
  - El jugador combina libremente hechizos de **distintos elementos** desbloqueados en sus 5 ranuras.
  - **Teclas personalizables (IAS — `ADR-005`):** por defecto `1–5`, remapeables a letras (`Q, E, R, F, Z, X, C, V`, etc.) con validador que prohíbe teclas reservadas (`W, A, S, D, Space, Shift, Esc, /`) y duplicados.
- **Movimiento Libre — Diferenciador frente a *Battlegrounds* genéricos:**
  - **Casteo en movimiento / aéreo:** hechizos ligeros y medios se lanzan deslizando o en el aire (solo Ultimates/conjuros pesados anclan brevemente).
  - **Mana-Step (impulso aéreo):** doble salto / impulso direccional sobre un micro-círculo rúnico bajo los pies + *Slide/Glide* por pendientes.
  - **Defensa activa:** **Barrera / Parry mágico** (refleja proyectiles o corta ventaja) + **Arcane Break (Evasive)** con cooldown para evitar combos infinitos de ragdoll.
  - **M1 mágico ligero:** ráfaga/golpe básico de 3 tiempos para mantener presión durante cooldowns.
- **Guardias Anti-Abuso (Server-Authoritative):**
  - **Diminishing Returns de Stun/Freeze:** 1.º = 100%, 2.º en `< 8s` = 50%, 3.º = **Inmune 4s** (escudo visual rúnico).
  - **Límite de Ultimate:** máximo **1 Ultimate (Slot 5)** equipada (o cooldown compartido global).
  - **Límites de velocidad/desplazamiento** validados en servidor (`ADR-006`) para evitar exploits de vuelo/teleport.

---

## 3. Economía Dual: `Esencias` y `Runas por Grados`

### 3.1 Pack Inicial (Anti-Bounce Rate — Primeros 60 segundos)
Todo jugador nuevo inicia con:
- **`100 Runas Básicas`** → suficientes para desbloquear **1 de los 3 Elementos Iniciales** a elección inmediata.
- **`100 Esencias`** → suficientes para desbloquear sus **primeros 2 hechizos** y entrar a probar su magia en `< 30s` en la SafeZone/Dojo.

### 3.2 Las 2 Monedas y los 4 Grados de Runas
| Moneda | Cómo se obtiene | Para qué sirve |
|---|---|---|
| **Esencias** *(común)* | Combate (daño, asistencias, kills), Dojo/misiones diarias, Anomalías de Maná, niveles. | Desbloquear hechizos (Slots 1–5) y nodos del **Árbol de Dominio Elemental** + stats de build. |
| **Runa Básica (Grado I)** | Drops en mapa central, misiones diarias, recompensas de nivel, pack inicial (`100`). | Desbloquear **Elementos Base (Tier 1)**. |
| **Runa Intermedia (Grado II)** | Eventos de mapa, cofres de disputa, misiones semanales, **Forja de Runas** (`5 Básicas → 1 Intermedia`). | Desbloquear **Elementos Tier 2** y **Fusiones Básicas**. |
| **Runa Maestra (Grado III)** | Anomalías/Jefes Elementales, rachas/Bounties, ranking/eventos, **Forja** (`5 Intermedias → 1 Maestra`). | Desbloquear **Elementos Raros / Magitec** y **Fusiones Avanzadas / Bifurcadas**. |
| **Runa Arcana (Grado IV)** *(Endgame)* | Eventos mayores, maestría máxima, logros de temporada, **Forja** (`5 Maestras → 1 Arcana`). | Desbloquear **Fusiones Míticas** y **Variaciones Ancestrales**. |

> **Regla anti-frustración:** Toda Runa de grado menor se puede **forjar** hacia el siguiente grado en la SafeZone, por lo que ningún drop queda obsoleto para veteranos.

---

## 4. Progresión RPG, Árbol de Dominio y Fusiones Bifurcadas (Balanceado sin Explosión Combinatoria)

### 4.1 Flujo de Maestría → Evolución / Fusión con 2 Caminos Elegibles
```text
[Elemento Base A (Dominio >= Nv. 25)] + [Elemento Base B (Dominio >= Nv. 25)] + [Runas de Grado II/III]
                                    │
                                    ▼
                 [Ritual de Fusión en el Altar / Grimorio]
                        ┌───────────┴───────────┐
                        ▼                       ▼
              [Camino 1: Especialización A]  [Camino 2: Especialización B]
     (Ej. Agua + Tierra → CRISTAL:           (Ej. Agua + Tierra → NATURALEZA/PANTANO:
      barreras reflectantes, ráfagas)         trampas, drenaje, control de terreno)
```
- **Regla de bifurcación limpia:**
  - Un jugador elige su camino al completar la Fusión (y puede desbloquear el segundo camino después invirtiendo Runas + Esencias adicionales, sin perder nada).
  - **Envolvente de poder balanceada (*Complexity > Raw Stat Inflation*):** las fusiones de grado superior tienen **mecánicas más ricas, sinergias y estética más espectacular**, con un **presupuesto de poder acotado (`±10%` frente a elementos base)** compensado por mayor costo de maná o `Windup` más legible. Así un jugador hábil con Fuego dominado sigue siendo competitivo.

### 4.2 Árbol de Habilidades Compacto por Elemento (3 Ramas) + Stats con Techo Suave
- **Dominio Elemental (Nv. 1 → 50 por elemento):** sube al usar hechizos de ese elemento.
- **Árbol compacto de 3 Ramas de Especialización** (inspirado en *Black Clover* + *Shield Hero*, sin explosión de 30 nodos):
  - **Rama Ofensiva / Presión** *(ej. +velocidad de proyectil o +quemadura, trade-off: -radio o +costo maná)*.
  - **Rama Táctica / Control** *(ej. +área / barrera / reacción elemental, trade-off: +cooldown)*.
  - **Rama Cinética / Movilidad** *(ej. +impulso aéreo / casteo rápido, trade-off: -daño directo)*.
  - Completar una rama desbloquea su **Variación Elemental** (ej. *Fuego → Llama Azul / Llama Solar*, cambio de rasgo + perfil VFX).
- **Stats RPG con Techo Suave (*Soft Cap*):**
  - Base competitiva igualitaria para todos; los puntos de nivel/clase otorgan hasta **`+25%–30%` máximo total** repartible en estilo (Regen de Maná, Velocidad de Casteo, Resistencia, Movilidad).
  - En **Arena Libre** aplican los stats de build; en **1v1/2v2 Ranked** los stats se igualan (solo cuentan builds/ramas y habilidad pura).

---

## 5. Catálogo de Lanzamiento (V1) y Crecimiento Quincenal
- **Lanzamiento V1 (MVP de alta calidad):**
  - **4 Elementos Base** *(3 elegibles con las `100 Runas Básicas` iniciales + 1 desbloqueable rápido)* + **2 Fusiones icónicas** (una de ellas con demostración del sistema de 2 caminos).
  - **Actualizaciones cada 2 semanas (LiveOps):** 1 nueva Fusión, Variación, Elemento Magitec o Evento de Mapa para sostener la ventana de 28 días de Roblox RFY.
- **Estrategia de Crecimiento y Monetización:** detallada en `kb/wiki/estrategia-crecimiento-roblox.md` (metas D1 ≥ 16%, D7 ≥ 6%, sesiones 25–45 min, Gamepasses + Dev Products cosméticos + Regalar Gamepasses, cero P2W tóxico).

---

## 6. Pipeline Técnico de Producción (Acordado)
- **Código (`src/` + Rojo + Lune + Selene + StyLua):** 100% Luau `--!strict` en inglés, lógica pura en `src/Shared/Logic/`, combate Server-Authoritative (`ADR-006`), Input IAS (`ADR-005`), Persistencia híbrida `ProfileStore + wrapper propio` (`ADR-005`).
- **Studio MCP (`ADR-001` / `AGENTS.md §3.4`):** solo `Workspace`, `Lighting`, `SoundService`, prefabs `ReplicatedStorage/Assets/VFX`, playtest y `screen_capture`. Prohibido editar scripts vía MCP.
- **Blender:** Mesh VFX (≤20.000 tris), piezas modulares low-poly destruibles del mapa, animaciones IK de casteo/vuelo/parry (1 pista por FBX).
- **ForgeGUI (Style Lock):** 1 icono maestro aprobado → solo sprites PNG 512×512 transparentes (iconos de hechizos, emblemas, Runas, Esencias, elementos de logo). Nunca pantallas completas.
- **UI/UX:** 100% Luau (`UITheme` + `UIAnimator` + `ScreenScaler`, 3 capas, movimiento simple).

---

## 7. Micro-Decisiones Abiertas para Cerrar el GDD v1.0 (Ronda 3 — Pendientes del Dueño)
1. **[PENDIENTE] Cámara y Apuntado:** Free-Aim + Soft-Lock opcional (con asistencia ligera en móvil/gamepad) vs. Lock-On estricto vs. Free-Aim puro.
2. **[PENDIENTE] Identidad de `1v1` y `2v2`:** Táctico-cinético con cobertura/pilares destruibles regenerables vs. Caótico destructivo total vs. Arena competitiva plana.
3. **[PENDIENTE] Los 3 Elementos Iniciales exactos** (entre los que elige el nuevo con sus `100 Runas Básicas`) y el 4.º elemento + las 2 primeras Fusiones de V1.
