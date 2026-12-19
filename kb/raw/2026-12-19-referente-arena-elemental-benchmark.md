# Benchmark de Diseño — Género Arena Elemental (`Mageia Realms`)

> **Fecha:** 2026-12-19 · **Origen:** Análisis conceptual y estructural de patrones del género arena elemental (referencia revisada externamente por el Dueño).
> **Cumplimiento legal:** Este documento **NO** contiene código, IDs de assets, mallas, scripts ni capturas de terceros. Ningún archivo `.rbxl` de `referencia/` entra en Git (`.gitignore`). Todo lo descrito son patrones arquitectónicos y de diseño redactados desde cero para inspirar decisiones originales de *Mageia Realms*.

---

## 1. Arquitectura Cliente / Servidor y Por Qué un Volcado Cliente Nunca Ejecuta
- En Roblox, `ServerScriptService` y `ServerStorage` nunca se replican al cliente; por eso una copia cliente siempre carece de la lógica autoritativa (combate, desbloqueo, economía, oleadas, persistencia).
- **Patrón estructural observado:**
  - Contratos de red separados por responsabilidad: casteo/cooldown/bloqueo, progreso/perfil, desbloqueo de elementos y hechizos, menú/modos, misiones, party/invitaciones, recompensas diarias, VFX y notificaciones.
  - **Nota de seguridad para *Mageia Realms*:** el género antiguo abusaba de `RemoteFunction` para acciones críticas (`cast`, `unlock`, `party`, `daily`) y valores sueltos replicados; en *Mageia Realms* mantenemos **`RemoteEvent` + `UnreliableRemoteEvent` autoritativos**, rate-limit por `UserId`, validación `typeof`/`NaN` y **cero** `RemoteFunction:InvokeClient` (`ADR-004`, Sub-test 2).

## 2. Patrones de Combate, Movilidad y *Game Feel*
| Sistema observado en el género | Qué mejora la sensación | Aplicación original en *Mageia Realms* |
|---|---|---|
| **Módulos de utilidad centralizados (`Util` / `Effect`)** | Separa `CameraShaker`, `Tween`, `Raycast`, `Region`, `Notification`, `RichText`, `Signal` y librerías reutilizables de efectos (`SmokeExplosion`, `GroundSmash`, `TrailExplosion`, `Vortex`, `Wind`, `FireExplosion`, `Aura`) sin duplicar código por hechizo. | Consolidar `VFXMeshLayers.luau` + crear librerías de recetas reutilizables por familia (ej. `GroundCrater`, `ShockwaveRing`, `VortexFunnel`, `EnergyAura`) para los 35 hechizos. |
| **Control de animación separado por rig + pool de clips** | Un controlador dedicado carga clips por carpeta/estado (`idle`, `walk`, `run`, `jump`, `fall`, `climb`, `swim`, más **>100 clips de combate/casteo** separados por acción). | Mantener `CharacterAnimationController.luau` híbrido (`AssetManifest.Animations` R15 + fallback `Motor6D`), preparando carpetas de clips propios por elemento/familia (ligero, pesado, dash, ultimate, guardia, evasive). |
| **Estado de `Lighting` reactivo al combate** | Además de `Sky`, `BloomEffect` y `ColorGradingEffect`, usar un `ColorCorrectionEffect` dedicado para estados alterados (ej. intoxicación/veneno/mareo/congelación/furia). | Añadir un segundo `ColorCorrectionEffect` sutil controlado en cliente (solo al sufrir `Freeze`, `Burn` grave, `Stun` o activar `Ultimate`) distinto del flash de impacto de `0.05 s`. |
| **Replicación de daño y barras de mundo** | Prefabs mínimos de `BillboardGui` para números flotantes (`DamagePart`) y `SurfaceGui`/`BillboardGui` de vida sobre enemigos/aliados (`TeamBillboard`, `HealthBar`). | Evolucionar `DmgAnchor` en `VFXMeshLayers.luau` para soportar colores por tipo (`Normal`, `Crit`, `Reaction`, `Heal`, `Dot`) y mostrar `TeamBillboard` en `M7` (2v2 / Party). |
| **Indicador de `Safezone` + `ReturnMenu` controlado** | Aviso explícito cuando el jugador entra/sale de zona segura y botón dedicado para volver al menú solo fuera de combate. | Encaja 1:1 con `IDEA-131` (Menú Principal Horizontal tipo *Shindo Life*): mostrar badge `SAFE ZONE` discreto y habilitar `RETURN TO MENU` solo allí o sin combate activo. |

## 3. HUD, UI y Flujo de Pantallas
- **Separación clara en capas `ScreenGui`:**
  1. **`Splashscreen` / `Welcome`:** bienvenida inicial y banner de victoria (`Winner`) separado del HUD.
  2. **`Menu`:** selección de modo y mapa (`MenuPackages`: `GameModes` + `Maps`), botón `Mute`, regalos/daily (`Gift`), tooltips separados para elementos desbloqueados vs bloqueados (`LockedTooltip`) y aviso de nivel (`HighLevel`).
  3. **`Main` (HUD de combate + modales):** `SkillsBar` + `SelectSlot` (mix-and-match), `Tooltip` contextual, `Book` (Grimorio), `Character` (stats/nivel), `Shop`, `QuestProg` (progreso de misión compacto en pantalla), notificaciones de moneda (`NotifyShard`/`NotifyDiamond` flotantes al ganar), `Safezone` y `ReturnMenu`.
  4. **`Party`:** botones ligeros (`CreateParty`, `InviteParty`), `MembersFrame` e `Invitation` modal pequeño.
  5. **`Round` (modo oleadas):** contador mínimo de `wave`, `alive_enemies`, `alive_players` y `intermission_seconds_left` alimentado por estado replicado.
- **Lección anti-deuda:** evitar duplicar pantallas heredadas (`oldMain` junto a `Main`); en *Mageia Realms* mantenemos una única fuente de verdad por pantalla (`ModalKit` + exclusión mutua).

## 4. Audio Granular por Fase (Factor Clave de Calidad)
- El referente usa **una librería masiva de SFX cortos agrupados por familia elemental y fase** (ej. para un solo elemento `Solar`: `WindupRelease`, `PassingFire`, `Swoosh`, `UnderBoom`, `UltExplos`; para `Fire/Water/Wind/Lightning/Rock`: `Charge`, `Cast`, `Woosh`, `Hit1..3`, `MiniExplosion`, `GroundCrash`, `FallingSound`, `Flip` de libro).
- **Aplicación directa para *Mageia Realms*:** ampliar `ElementVFXProfile` / `AssetManifest.Audio` para distinguir al menos **4 slots sonoros por elemento** (`Charge/Windup`, `Release/Swoosh`, `Travel/Loop`, `Impact/Explosion`) + SFX transversales de UI (`BookFlip`, `CoinGain`, `LevelUp`, `Parry`, `Hit1..3`), aplicando variación aleatoria `PlaybackSpeed ±8%` (`ArcaneFlowMath.computePitch`).

## 5. Modo PvE / Oleadas y Rejugabilidad
- Además de la arena PvP, el género incluye un modo **Supervivencia por Oleadas** usando carpeta replicada de estado de ronda (`wave`, `alive_players`, `alive_enemies`, `intermission_seconds_left`, `seconds_running`, `game_running`) y un roster variado de arquetipos enemigos (básico rápido, tanque lento, explosivo/ranged, sombra veloz, espectro/ghost, caballero pesado y jefe `BOSS`).
- **Oportunidad para *Mageia Realms* (`M7` PvPvE):** reutilizar `TrainingDummyService` / `DummyRigBuilder` como base de rigs enemigos estilizados para oleadas rápidas en `Free Arena` o eventos de jefe en el mapa, multiplicando retención (RFY 28 días) cuando el servidor tiene pocos jugadores.

## 6. Ideas Priorizadas para el Arquitecto (`Bloque 2B`, `Bloque 3`, `M7`)
1. **Biblioteca de recetas VFX reutilizables** (`ShockwaveRing`, `VortexFunnel`, `GroundCrater`, `AuraPulse`) dentro de `VFXMeshLayers.luau` + pre-inserción de los 18 prefabs `MeshPart` en `Mageia Realms Dev`.
2. **`Audio` granular por 4 fases + `BookFlip` / `CurrencyGain` / `Parry`:** clave para que el juego se sienta AAA antes de `M8`.
3. **Números de daño semánticos + Pop-up de Reacción Elemental (`"SHATTER!"`, `"VAPOR BURST!"`, `"SUPERCONDUCT!"`, `"FIRESTORM!"`).**
4. **Telegrafía de Ultimate (`Slot 5`) con anillo de suelo creciente** durante `Windup`.
5. **Dummy Defensivo en Dojo** (pulso `Stun` telegrafiado cada `6 s` para practicar `Evasive R` y `Guard/Parry F`).
6. **`Lighting` reactivo por estado alterado** (segundo `ColorCorrectionEffect` sutil para `Freeze`/`Burn`/`Stun`).
7. **Badge `SAFE ZONE` + `RETURN TO MENU` contextual + `QuestProg` compacto en pantalla** (alineado con `IDEA-131` del Menú Horizontal).
8. **`LockedTooltip` vs `Tooltip` normal en `GrimoireModal` + notificaciones flotantes al ganar `Essences`/`Runes`.**
9. **Esqueleto de `Party` ligera y modo `Wave Survival` / Jefe PvE** para `M7` (mantiene vivo el server con pocos jugadores).
10. **Regla anti-duplicidad:** jamás mantener vistas antiguas (`oldMain`) junto a las nuevas ni usar `RemoteFunction` para inputs rápidos de combate.
