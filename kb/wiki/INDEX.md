# 🗂️ INDEX — Wikipedia Interna de `Mageia Realms` (Empezar Siempre Aquí)

> Mapa de todo el conocimiento validado del proyecto **MAGEIA REALMS (Arena de Combate Elemental en Roblox)**.
> **Estado actual (2026-12-21):** `F0` cerrada · `M1`–`M6` base completos (`93/93` Python, `60/60` Lune, `19/19` remotos) · **`M6.5` Bloque 3B activo** (Guardrails en código `ARCH-01..05`, QA 4 Capas, HUD 1:1 Compuesto 3 Partes y Combate Cohesivo con Flipbooks + Animaciones `PreSimulation`/R15).
> **Regla obligatoria para IAs:** Leer este índice, `[[wiki/errores-conocidos]]` (`#1..#39`), `docs/QA_TESTING_MATRIX.md`, `[[ideas/BACKLOG]]` y `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md` antes de tocar cualquier archivo de código.

## Entradas de Wiki y Guías Validadas
- [[wiki/arquitectura-roblox-datamodel]] — Mapa del `DataModel`, autoridad híbrida Rojo vs. Studio MCP, patrón Server-Authoritative con VFX Client-Predicted (`UnreliableRemoteEvent`) y desacoplamiento Mecánica vs. Skin.
- [[wiki/sistema-ui-ux-antigenerico]] — Arquitectura UI/UX de 4 capas en Luau (`UITheme`, `MagitecKit`, `UIAnimator`, `ScreenScaler`), Compuesto 3 Partes (`ScaleType.Fit` sin 9-slice en remates ornamentales) y reglas anti-slop.
- [[docs/UI_UX_GUIDE]] (en `docs/`) — Método Reference-First, guías oficiales Roblox DevForum (`uiuxartist` #3074034), señales anti-slop, máximo 3 capas, exclusión mutua `ModalKit`, presupuesto de movimiento y checklist.
- [[docs/VFX_ANIMATION_GUIDE]] (en `docs/`) — **v2.0:** Librería Atómica Modular (Flipbooks `4×4`/`8×8` + Meshes low-poly + Beams/Trails + Object Pool real), sincronización `Windup → Active → Travel → Impact`, estándar `PreSimulation` `.Transform` + `AnimationPriority.Action..Action4`.
- [[docs/QA_TESTING_MATRIX]] y [[docs/TESTING]] (en `docs/`) — **Sistema de QA en 4 Capas:** Guardrails en código `ARCH-01..05` (`--check-arch`), matriz Lune positiva/negativa, harness Play Solo `tools/qa_play_solo_matrix.lua` y pruebas E2E.
- [[wiki/reglas-prompting]] — Las 10 leyes de prompting (guía oficial de Claude/Anthropic), plantillas de Orquestador/Delegador para Roblox y filtro anti-slop.
- [[wiki/metodologias-adoptadas]] — Autobrief obligatorio, ODD (Output-Driven Development), TDD, ADRs, BDD-lite y Reference-First.
- [[wiki/estrategia-crecimiento-roblox]] — Algoritmo RFY (28 días), benchmarks P50/P90/P99 de Roblox, ganchos orgánicos, LiveOps quincenal y monetización sana.
- [[docs/GDD]] (en `docs/`) — Biblia de Diseño Maestra v1.3 (Juego 100% inglés, Valle Continental, Arcane Flow, `Essences` + `Tiered Runes`, Maestría no lineal y Fusiones bifurcadas).
- [[docs/ART_DIRECTION]] (en `docs/`) — Biblia de Dirección de Arte v1.2 (Reference-First: Hollow Knight, Wukong, Shield Hero, SAO, Sekiro, Elden Ring, HxH, Hades; Valle Continental 80/20 Magitec; Style Lock *Hades*).
- [[wiki/errores-conocidos]] — Trampas verificadas `#1..#39` (incluye `#35` hang `LoadingScreen`, `#36` `Motor6D.C0` estático, `#37` botones HUD ocultos al pulsar `F`, `#38` proyectil visual desincronizado y `#39` daño instantáneo ignorando `Windup`).

## Documentación Oficial de Roblox (`kb/docs/roblox/`)
- Ver [[docs/roblox/INDEX]] y [[docs/roblox/SOURCES]] — 36 guías oficiales curadas desde `Roblox/creator-docs` (CC-BY 4.0) organizadas por: UI/UX, Scripting/Seguridad, Efectos/VFX, Audio, Animación, Input, DataStores, Studio MCP y Optimización.

## Ideas y Guía Futura del Juego (`kb/ideas/`)
- [[ideas/BACKLOG]] — Sistema central de ideas y evolución del diseño (`IDEA-001..146+`).

## Referencias Cruzadas (`kb/referencias/`)
- [[referencias/proyectos]] — Mapa exacto de reglas e infraestructura heredadas.
- [[referencias/enlaces]] — Fuentes primarias, repositorios de skills, documentación de Roblox y recursos de diseño.
- [[referencias/blender]] — Restricciones verificadas de Blender → Roblox Studio (20.000 triángulos, FBX, huesos, 1 pista por export).
