# Benchmark de Diseño — Género Arena Elemental (`Mageia Realms`)

> **Fecha:** 2026-12-19 · **Origen:** Análisis conceptual de patrones del género arena elemental (referencia de estudio revisada externamente por el Dueño: *Elemental Battlegrounds*, PlaceId `566399244`).
> **Cumplimiento legal:** Este documento **NO** contiene código, IDs de assets, mallas, scripts ni capturas de terceros. El archivo `referencia/*.rbxl` permanece **fuera de Git** (`.gitignore`). Todo lo aquí descrito son patrones de diseño redactados desde cero para inspirar decisiones originales de *Mageia Realms*.

---

## 1. Arquitectura y Separación Cliente / Servidor (por qué un `.rbxl` cliente nunca sirve)
- En cualquier experiencia publicada en Roblox, `ServerScriptService` y `ServerStorage` nunca se replican al cliente.
- En juegos de arena elemental modernos, la **autoridad real vive 100% en el servidor**: validación de maná, cooldowns, estados alterados (`Burn`/`Stun`/`Freeze`), daño, hitboxes espaciales y economía.
- El cliente solo envía intención (`{ spellId, aimDirection, castId }`) y renderiza animaciones, VFX (`Trail`/`Beam`/`ParticleEmitter`), `CameraShake` y HUD reactivo — exactamente el patrón ya adoptado por *Mageia Realms*.

## 2. Mecánicas de Combate y Sensación (*Game Feel*)
| Patrón del género | Qué aporta al jugador | Cómo aplicarlo de forma original en *Mageia Realms* |
|---|---|---|
| **Kit de 5 hechizos con roles fijos** | Curva de aprendizaje instantánea: el jugador sabe sin leer qué tecla es proyectil, área, movilidad, defensa o definitiva. | Mantener nuestros 5 slots claros (`1` Proyectil rápido, `2` AoE/Burst, `3` Dash/Movilidad, `4` Escudo/Guardia `F`, `5` Ultimate) y añadir **Mix-and-Match** en Bloque 2B. |
| **Casteo en movimiento (ligeros/medios) vs anclaje breve (Ultimate)** | Evita que el combate se sienta robótico o lento; la pausa dramática solo aparece en Ultimates para crear *counterplay*. | Ya implementado en `SpellDeliveryService.luau` (`Slots 1..4` libres, `Slot 5` anclaje `<= 0.45 s`). |
| **Ruptura de Stun / Evasive con i-frames** | Impide combos infinitos frustrantes y premia timing defensivo. | Ya implementado en `CombatDepthService.luau` (`R`, `12 s` CD, `0.45 s` i-frames). Añadir feedback visual de onda cian/oro + sonido seco en cada uso. |
| **Indicador flotante de daño + Hitstop + CameraShake atenuado** | Confirma impacto incluso en peleas caóticas de 4+ magos. | Ya añadido `DmgAnchor` flotante + `PointLight` + `CameraShake` en `VFXMeshLayers.luau` / `VFXController.luau`. Pulir con tamaño mayor en crits y reacciones elementales (`Firestorm`, `Superconduct`, `Shatter`). |
| **Reacciones elementales visibles y legibles** | Incentiva experimentar y mezclar kits (ej. mojar + rayo, congelar + fuego). | Conectar el nombre de la reacción (`"SHATTER!"`, `"VAPOR BURST!"`) en `BillboardGui` flotante + flash cromático del color de la reacción. |
| **Dummies con feedback instantáneo** | Permite practicar combos y medir DPS sin esperar matchmaking. | Nuestro `ArcaneTrainingDummy_1` Gólem Arcano ya actualiza `GolemStatusBillboard` + `DojoDebugOverlay` (`F3`). En Bloque 2B/M7 añadir 2 Dummies más (uno móvil y uno que aplica `Stun` periódico para practicar `R` Evasive). |

## 3. HUD, UI y Ergonomía de Arena
- **HUD inferior centrado y despejado:** barras horizontales finas de `HEALTH` y `MANA` sobre los 5 slots compactos `1..5`, usando contraste alto y bordes metálicos sutiles en vez de marcos 3D pesados que reduzcan la legibilidad del texto. *(Validado hoy en Bloque 2A con `RelicSkinDecorator` nativo).*
- **Separación estricta Lobby/Menú vs Arena PvP:** durante el combate desaparecen menús pesados (Grimorio, Altar, Tienda); solo quedan barras, hotbar, indicador compacto de `QUESTS` y retorno seguro fuera de combate (ver `IDEA-131` *Menú Principal Horizontal*).
- **Iconos con silueta instantánea + tecla visible:** cada slot muestra número de tecla en esquina superior, color elemental de borde/barra inferior, barrido de cooldown limpio y nombre atenuado (o icono `512×512` estilo *Hades* en Bloque 3).
- **Evitar colisión con CoreGui:** ocultar `PlayerList` nativa (`Tab`) en arena para que jamás invada la esquina superior derecha ni capture teclas de combate; usar `LeftAlt` / `G` / `MouseButton3` / `ButtonR3` para Soft-Lock.
- **Retroalimentación de economía no intrusiva:** contadores claros sin abreviaturas crípticas (`B/I/M/A` → logos propios + números con espacio generoso + flash al ganar/gastar en Bloque 3).

## 4. Elementos, Fusiones y Progresión
- **Árbol claro Base → Fusión → Ascensión:** comenzar con pocos elementos base muy distintos en silueta/ritmo (`Fire`, `Water`, `Wind`, `Lightning`) y premiar maestría dual desbloqueando fusiones (`Ice`, `Mist`, `Storm`), manteniendo la **paridad estricta de poder** (`±10%` TTK) para que las fusiones sean más expresivas, no *pay-to-win*.
- **Lectura visual de nivel/maestría:** mostrar el rango del elemento con cambios sutiles en el marco del Grimorio y constelaciones/sellos geométricos propios (`IDEA-132`, `IDEA-133`), evitando texto largo.
- **Drops físicos en arena + racha diaria:** orbes/fragmentos con luz vertical breve en el terreno invitan a moverse y controlar el centro del mapa (con escala anti-AFK ya preparada en `ArenaDropService.luau`).
- **Misiones *Fail-Forward*:** objetivos que progresan por jugar (lanzar hechizos, acertar combos, activar reacciones) con botón compacto `QUESTS` dentro de la partida.

## 5. Ideas Nuevas Recomendadas para el Arquitecto (`M6.5` Bloque 2B/3 y `M7`)
1. **Dummy de Práctica Defensiva (en Dojo):** segundo Gólem que emite un pulso `Stun` telegrafiado cada `6 s` para que el jugador practique `Evasive (R)` y `Guard/Parry (F)` en solitario.
2. **Pop-up de Reacción Elemental:** texto flotante estilizado + micro-ring al detonar `Firestorm`/`Superconduct`/`Shatter`/`VaporBurst` sobre Dummies o rivales.
3. **Telegrafía de Ultimate con anillo en suelo:** antes de detonar `Slot 5` (`Arcane Meteor`, `Storm Verdict`), proyectar un decal/anillo creciente en el suelo durante `Windup` que avise exactamente el radio al rival.
4. **Control de audio espacial + variación de pitch:** al integrar SFX reales, usar `PlaybackSpeed ±8%` (ya preparado en `ArcaneFlowMath.computePitch`) y sonido metálico seco para parry perfecto.
5. **Pre-carga de prefabs `MeshPart` en lugar publicado (`Mageia Realms Dev`):** insertar los 18 `.fbx` (`Approved` en `038`) en `ReplicatedStorage/Assets/VFX` para pasar del fallback geométrico actual a las mallas 3D reales en `VFXMeshLayers.luau` sin latencia de red.
