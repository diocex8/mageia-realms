# MAGEIA REALMS — Arena de Combate Elemental en Roblox (Luau `--!strict` · Rojo · Studio MCP)

> **Propósito:** Desarrollar un juego de combate mágico y arenas elementales inspirado en las mecánicas y el *game feel* de *Elemental Battlegrounds*, construido con arquitectura **Server-Authoritative**, **UI 100% programática y animada en Luau** (`UITheme` + `UIAnimator`), **VFX/SFX desacoplados por perfil** y una dirección de arte modular para evolucionar de una réplica técnica de estudio a una obra con identidad visual propia.

---

## Principios Fundamentales del Proyecto

1. **OpenCode Go Plus + Roblox Studio MCP como motor principal:** Todo el código (`*.luau`) se escribe bajo `--!strict` en `src/` (sincronizado con Rojo y auditado por Git). El servidor MCP nativo de Roblox Studio se usa para inspeccionar el `DataModel`, ensamblar `Workspace`/`Lighting`/`SoundService` y probar en vivo.
2. **ForgeGUI exclusivamente como fábrica de sprites:** Nunca se le piden pantallas completas a ForgeGUI. Solo genera iconos puntuales con fondo transparente (hechizos, emblemas elementales, divisas) tras buscar primero con `library_search`.
3. **Desacoplamiento Mecánica vs. Identidad Visual (`Mechanics`  separated from `Skin`):**
   - **Etapa A (Réplica Técnica de Mecánicas):** Reproducir el *timing*, *hitstun*, *cooldowns*, proyectiles, combos y fluidez del referente usando tokens semánticos (`ElementId`, `SpellId`).
   - **Etapa B (Identidad Visual Propia):** Cambiar paleta, tipografía, ángulos de marcos, shaders de `UIGradient`, perfiles de partículas y audio desde `UITheme.luau` y `ElementVFXProfile.luau` sin reescribir una sola línea del motor de combate.
4. **Cero UI Genérica de IA:** Prohibidos los rectángulos negros semitransparentes estáticos. Todo componente consume tokens de `UITheme.luau` y microinteracciones simples (un tween + un SFX por botón) de `UIAnimator.luau`.

---

## Mapa Rápido del Repositorio

| Ruta | Qué contiene |
|---|---|
| `AGENTS.md` | Contrato obligatorio para IAs: reglas de código, seguridad Roblox, 3 Sub-tests, protocolo de skills y **Guía de Prompting de Élite (Claude) + Plantillas de Orquestador**. |
| `PLANNING.md` | Arquitectura maestra del juego: mapa del `DataModel`, relación entre componentes, UI/UX, red, DataStore, VFX/Audio y fases `F0`–`M6`. |
| `HANDOFF.md` | Manual operativo: conexión de Roblox Studio MCP, reglas de autoridad Rojo vs. Studio, catálogo de prompts y comandos de verificación. |
| `docs/` | `ROLES.md` (8 roles/gates), `WORKFLOW.md` (flujo paso a paso), `TESTING.md` (matriz y 3 Sub-tests), `ART_DIRECTION.md` (marco de dirección de arte), `UI_UX_GUIDE.md` (anti-plantillas IA, capas, movimiento simple, accesibilidad), `METHODOLOGIES.md` (métodos adoptados), `adr/` (decisiones con autor y alternativas). |
| `prompts/` | `_TEMPLATE.md` + un **autobrief por tarea** (`YYYY-MM-DD-tema.md`), obligatorio según `AGENTS.md §8.4`. |
| `kb/` | Base de conocimiento Obsidian (`raw/`, `wiki/`, `output/`, `ideas/BACKLOG.md`, `referencias/`, `docs/roblox/` con 35 guías oficiales curadas). |
| `tickets/` | Tablero `backlog/ → hacer/ → done/` por fases. |
| `contexto-agentes/bitacora-agentes/` | Bitácora numerada y `ESTADO_SINCRONIZACION.md` para co-trabajo Orquestador ↔ Implementador. |
| `.agents/skills/` | 32 skills instaladas (Roblox Luau, UI, VFX, Networking, DataStores, Security, MCP, Clean Code, Prompt Craft, UI/UX Pro Max). |
| `src/` | Código fuente Luau (`Shared/`, `Server/`, `Client/`) mapeado por `default.project.json`. |
| `tests/` | Suite de pruebas y auditoría automatizada de los 3 Sub-tests (`python main.py --check`). |
