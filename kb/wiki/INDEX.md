# 🗂️ INDEX — Wikipedia Interna de `Mageia Realms` (Empezar Siempre Aquí)

> Mapa de todo el conocimiento validado del proyecto **MAGEIA REALMS (Arena de Combate Elemental en Roblox)**.
> **Última entrega:** [[output/2026-12-17-sesion-f0-cierre]] (Fundación F0 completa: auditoría de los 7 huecos del plan, reglas, KB, 36 docs oficiales de Roblox, 39 skills, scaffolding Luau `--!strict` y gate `python main.py --check` 100% verde).
> **Regla obligatoria para IAs (OpenCode, Neon y Subagentes):** Leer este índice, `[[wiki/errores-conocidos]]`, `[[ideas/BACKLOG]]` y el último entregable de `kb/output/` antes de tocar cualquier archivo de código.

## Entradas de Wiki Validadas
- [[wiki/arquitectura-roblox-datamodel]] — Mapa del `DataModel`, autoridad híbrida Rojo vs. Studio MCP, patrón Server-Authoritative con VFX Client-Predicted (`UnreliableRemoteEvent`) y desacoplamiento Mecánica vs. Skin.
- [[wiki/sistema-ui-ux-antigenerico]] — Arquitectura UI/UX de 4 capas en Luau (`UITheme`, `UIAnimator`, `ScreenScaler`, Vistas), uso de `UIScale`, `DeviceSafeInsets`, `CanvasGroup`, movimiento simple y reglas contra el "look genérico de IA".
- [[docs/UI_UX_GUIDE]] (en `docs/`) — Método Reference-First, guías oficiales Roblox DevForum (`uiuxartist` #3074034), señales anti-slop, máximo 3 capas, exclusión mutua `ModalKit`, presupuesto de movimiento y checklist.
- [[docs/VFX_ANIMATION_GUIDE]] (en `docs/`) — Pipeline volumétrico de VFX y animación en 7 capas para Roblox Studio + 18/18 Mesh VFX Blender (sin Unity, basado en `PCqbjtha_6o`), curvas de timing y presupuesto 60 FPS móvil.
- [[wiki/reglas-prompting]] — Las 10 leyes de prompting (guía oficial de Claude/Anthropic), plantillas de Orquestador/Delegador para Roblox (UI, Combate, VFX/Audio, ForgeGUI) y filtro anti-slop.
- [[wiki/metodologias-adoptadas]] — Autobrief obligatorio, ODD (Output-Driven Development), TDD, ADRs, BDD-lite, Reference-First y cadena operativa de una tarea.
- [[wiki/estrategia-crecimiento-roblox]] — Algoritmo RFY (28 días), benchmarks P50/P90/P99 de Roblox, ganchos orgánicos, LiveOps quincenal y monetización sana.
- [[docs/GDD]] (en `docs/`) — Biblia de Diseño Maestra v1.1 (Juego 100% inglés, Valle Continental, Arcane Flow, `Essences` + `Tiered Runes`, Maestría no lineal y Fusiones bifurcadas).
- [[docs/ART_DIRECTION]] (en `docs/`) — Biblia de Dirección de Arte v1.0 (Reference-First: Hollow Knight, Wukong, Shield Hero, SAO, Sekiro, Elden Ring, HxH, Hades; Valle Continental 80/20 Magitec; Ciclo + `Blood Moon`; Siluetas V1 y ForgeGUI Style Lock).
- [[wiki/errores-conocidos]] — Trampas heredadas de `auto-cotization` y `std agent` + trampas específicas de Roblox Studio, Luau, RemoteEvents, UI Scaling y DataStores.

## Documentación Oficial de Roblox (`kb/docs/roblox/`)
- Ver [[docs/roblox/INDEX]] y [[docs/roblox/SOURCES]] — 36 guías oficiales curadas desde `Roblox/creator-docs` (CC-BY 4.0) organizadas por: UI/UX, Scripting/Seguridad, Efectos/VFX, Audio, Animación, Input, DataStores, Studio MCP y Optimización.

## Ideas y Guía Futura del Juego (`kb/ideas/`)
- [[ideas/BACKLOG]] — Sistema central de ideas separadas en **Etapa A (Réplica Técnica de Mecánicas de Elemental Battlegrounds)** y **Etapa B (Giro hacia Identidad Visual, Lore y Mecánicas Propias)**.

## Referencias Cruzadas (`kb/referencias/`)
- [[referencias/proyectos]] — Mapa exacto de reglas e infraestructura heredadas de `auto-cotization` y `std agent`.
- [[referencias/enlaces]] — Fuentes primarias, repositorios de skills, documentación de Roblox y recursos de diseño.
- [[referencias/blender]] — Restricciones verificadas de Blender → Roblox Studio (20.000 triángulos, FBX, huesos, 1 pista por export).
