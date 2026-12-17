# ADR-005 — Input Action System (M3) y Persistencia Híbrida sobre ProfileStore (M4)

- **Estado:** Aceptada · **Fecha:** 2026-12-17 · **Autor:** Arquitecto / Orquestador · **Aprueba:** Dueño

## Contexto
Durante la auditoría post-F0 (`AUD-07` y `AUD-10`) se detectaron dos decisiones abiertas de arquitectura para M3 y M4:
1. `PLANNING.md:63` mencionaba `ContextActionService`, mientras `kb/docs/roblox/input-action-system.md` ya documenta el nuevo **Input Action System (IAS)** oficial de Roblox.
2. `M4` requiere persistencia resiliente con session-lock (`DataStoreService`), sin acoplar todo el motor del juego a una librería externa ni reinventar de cero el manejo de bloqueos distribuidos bajo fallos de red.

## Decisión
1. **Entrada multiplataforma en M3 → Input Action System (IAS):**
   - `src/Client/InputController.luau` usará **Input Action System (IAS)** (`InputContext`, `InputAction`, `InputBinding`) como sistema principal para acciones semánticas (`CastSlot1`..`CastSlot5`, `ToggleElementMenu`, `DashAim`) cubriendo teclado, ratón, táctil y gamepad de forma unificada.
   - Se prohíbe mezclar bindings duplicados en `ContextActionService` y `UserInputService` para las mismas acciones de hechizo.
2. **Persistencia en M4 → Enfoque Híbrido (ProfileStore + Wrapper Propio):**
   - El mecanismo de **session-lock, reintentos y `BindToClose`** se delega a **ProfileStore** (estándar probado en Roblox).
   - Toda lógica de negocio del juego vive en nuestro módulo propio `src/Server/PlayerDataService.luau` + `src/Shared/Logic/ProfileSchema.luau` (versión `SchemaVersion`, migraciones explícitas, validación de deltas de `Shards`/XP, modo **fail-closed** si falla la carga y caché en memoria sin `SetAsync` por evento individual).
   - Ningún otro servicio (`CombatService`, `ShardDropService`) importa `ProfileStore` directamente: todos hablan únicamente con la interfaz propia de `PlayerDataService`.

## Alternativas descartadas
1. **`ContextActionService` legacy para todo:** mayor boilerplate para gamepad/táctil y desalineado con la guía oficial `input-action-system.md` ya integrada en la KB.
2. **Session-lock 100% artesanal desde cero con `UpdateAsync`:** alto riesgo de condiciones de carrera sutiles en teleport/rejoin rápido sin aportar valor diferenciador.
3. **Acoplar todo el servidor directo a la API cruda de ProfileStore:** dificultaría testear lógica de progresión en Lune o cambiar de backend si hiciera falta.

## Consecuencias
- **Positivo:** Input limpio multiplataforma desde M3; session-lock blindado en M4 con dominio propio testeable en Lune.
- **Costo:** Mantener la capa adaptadora de `PlayerDataService` delgada (<= 220 líneas, funciones <= 30 líneas) y versionar `ProfileStore` de forma controlada al iniciar M4.
