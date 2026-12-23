# Guía de Diseño de Audio Layered SFX y Mezcla (`Mageia Realms` · M7)

> **Propósito:** Eliminar sonidos estridentes, repetitivos o con *clipping*, estableciendo un estándar profesional de **Layered SFX (3 capas cálidas)**, espacialización 3D y mezcla controlada mediante `SoundGroup` en Roblox Studio.

---

## 1. Arquitectura Obligatoria: Layered SFX (3 Capas Cálidas)

Ningún impacto, hechizo o dash puede consistir en un tono senoidal puro ni en ruido blanco sin filtrar. Todo SFX de combate se diseña combinando **3 capas con presupuesto frecuencial limpio (`< 7 kHz` dominante, roll-off suave arriba de `8 kHz`)**:

| Capa | Banda Frecuencial | Rol Sensorial | Regla Anti-Fatiga |
|---|---|---|---|
| **1. Sub-Bass Punch** | `45 – 110 Hz` | Da peso físico y contundencia al golpe, dash o explosión. | Envolvente corta (`40–180 ms`), caída exponencial limpia sin *click* DC. |
| **2. Textura Elemental Media** | `220 – 2,200 Hz` | Identifica al instante el elemento (crepitación, oleaje, viento, arco, hielo, bruma, trueno). | Evitar picos resonantes estrechos (`Q > 6`) entre `2.5–4.5 kHz` (zona de fatiga auditiva humana). |
| **3. Transient / Whoosh Controlado** | `2,200 – 6,200 Hz` | Define el inicio del ataque, el corte en el aire o el brillo de un *Parry*. | Filtro paso-bajos suave (`< 7 kHz`) salvo micro-transients de `Perfect Parry` (`< 9 kHz`, `<= 80 ms`). |

---

## 2. Reglas de Reproducción, Espacialización y `SoundGroup` (`ARCH-08`)

1. **Routing 100% obligatorio a `SoundGroup`:** todo `Sound` instanciado en `AudioController.luau` debe asignar `sound.SoundGroup` apuntando a la jerarquía de `SoundService/Master`:
   - `SFX_Combat`: hechizos, M1, impactos, dashes, block, parry, guard-break (con compresor suave / EQ cálido para evitar *clipping*).
   - `SFX_UI`: clicks de botones, apertura de modales, notificaciones de quests/forge.
   - `Ambience`: atmósfera del escenario.
   - `Music`: tema de lobby/arena.
2. **Variación de Pitch anti-fatiga:** todo sonido repetible (M1, cast, impacto, dash) aplica `PlaybackSpeed = Random(0.92, 1.08)`.
3. **Atenuación 3D realista:** todo sonido de combate en el mundo usa `RollOffMode = Enum.RollOffMode.InverseTapered`, `RollOffMinDistance = 12`, `RollOffMaxDistance = 140`.
4. **Límite de Voces Simultáneas y Cooldown (Anti-Clipping):**
   - Tope máximo simultáneo: **`Combat <= 8`** voces activas, **`UI <= 4`** voces activas (al superar el tope, recicla la voz más antigua).
   - Cooldown mínimo de repetición por mismo `soundKey`: **`>= 0.045 s`** (evita faseo metálico cuando 4 enemigos reciben un AoE en el mismo frame).

---

## 3. Firma Sonora por Elemento y Mecánica Táctica

| Categoría / Elemento | Textura Sonora Distintiva |
|---|---|
| **Fire** | Sub-thump cálido + crepitar de brasas filtrado + soplido de ignición grave. |
| **Water** | Presión hidráulica grave + salpicadura fluida media + látigo húmedo suave. |
| **Wind** | Corte aerodinámico rápido (whoosh limpio) + silbido suave de baja resonancia. |
| **Lightning** | Snap eléctrico seco y preciso + crujido de arco breve (sin zumbido prolongado molesto). |
| **Ice** | Impacto cristalino sólido + fractura vítrea controlada + viento helado suave. |
| **Mist** | Pulso etéreo amortiguado + susurro de vapor suave + eco breve. |
| **Storm** | Doble ataque: ráfaga de viento + retumbo de trueno profundo. |
| **Block** | Golpe sordo amortiguado contra barrera arcana (sin agudos estridentes). |
| **Perfect Parry** | *Clang* cristalino/metálico brillante e inconfundible + destello armónico corto. |
| **Guard-Break** | Rotura dramática de escudo/cristal + caída de sub-bass grave. |
| **Front / Side Dash** | Impulso aerodinámico corto (Side más agudo/ligero, Front más profundo/pesado). |
