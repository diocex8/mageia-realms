# HANDOFF — Manual de Operación, Flujo Rojo + Studio MCP y Catálogo de Prompts (`Mageia Realms`)

> **Propósito:** Que cualquier desarrollador o agente (OpenCode, Gemini 4 Neon, Claude, subagentes) pueda retomar el proyecto en menos de 2 minutos sin adivinar cómo se sincroniza el código, cómo se valida el gate ni cómo se piden tareas nuevas.

---

## 1. Comandos Rápidos del Proyecto

| Acción | Comando Exacto | Qué verifica |
|---|---|---|
| **Ejecutar Gate Completo (3 Sub-tests)** | `python main.py --check` | Sub-test 1 (Contratos Luau `--!strict`), Sub-test 2 (Seguridad Anti-Exploit Server), Sub-test 3 (Legibilidad Humana + Anti-UI Genérica) + integridad de `kb/` y `tickets/`. |
| **Correr Suite de Tests Unitarios** | `python main.py --test` | Ejecuta toda la batería de pruebas de `tests/` con salida detallada. |
| **Sincronizar Docs Oficiales de Roblox** | `python tools/sync_roblox_docs.py --verify` | Verifica las 36 guías oficiales curadas en `kb/docs/roblox/` y su registro en `SOURCES.md`. |
| **Toolchain (Rokit 1.2.0)** | `& "$env:USERPROFILE\.rokit\bin\rojo.exe" build default.project.json -o build.rbxlx` | Compila el place Luau (Rojo 7.8.0). |
| **Lint Luau** | `& "$env:USERPROFILE\.rokit\bin\selene.exe" src` | Selene 0.33.0: 0 errores / 0 warnings. |
| **Formato Luau** | `& "$env:USERPROFILE\.rokit\bin\stylua.exe" --check src` | StyLua 2.7.0: sin diffs de formato. |
| **Lune** | `& "$env:USERPROFILE\.rokit\bin\lune.exe" --version` | Lune 0.11.2 instalado para specs futuras. |
| **Construir Place de Roblox (cuando Rojo esté activo)** | `rojo build default.project.json -o build.rbxlx` | Empaqueta `src/Shared`, `src/Server` y `src/Client` en un archivo `.rbxlx` listo para abrir en Roblox Studio. |

---

## 2. Cómo Operar Rojo + Roblox Studio MCP sin Conflictos

1. **Activar el MCP Nativo en Roblox Studio:**
   - Abrir Roblox Studio → pestaña **Assistant / Plugins** → **Manage MCP Servers** → activar **Enable Studio as MCP server**.
2. **Regla de Oro de Sincronización (`AGENTS.md §3`):**
   - **NUNCA escribas código Luau definitivo solo dentro de Studio.** Todo script se crea o edita en `src/Shared/`, `src/Server/` o `src/Client/` dentro de este repositorio Git.
   - Usa el MCP de Roblox Studio para:
     - Inspeccionar la jerarquía viva del `Workspace`, `Lighting` y `PlayerGui`.
     - Crear o ajustar efectos visuales (`ParticleEmitter`, `Beam`, `Trail`, `Atmosphere`, `BlurEffect`) en `ReplicatedStorage/Assets/VFX` o `Lighting`.
     - Ejecutar scripts de diagnóstico rápido en la barra de comandos de Studio y leer la consola de salida (`Output`).

---

## 3. Flujo con ForgeGUI (Ahorro Máximo de Créditos y Style Lock)

1. **Lo que NUNCA se pide a ForgeGUI:** Pantallas completas, menús enteros, barras de vida o scripts Luau. Eso produce interfaces estáticas con aspecto genérico y gasta créditos innecesariamente.
2. **Lo que SÍ se pide a ForgeGUI (en Etapa B / M5):**
   - Primero: buscar en el catálogo gratuito (`library_search`) si ya existe un sprite base para prototipar en Etapa A.
   - Segundo: cuando hayamos cerrado la dirección de arte en `docs/ART_DIRECTION.md`, generar **únicamente iconos de hechizos y emblemas elementales con fondo transparente (`PNG 512x512`)** usando una imagen de referencia (*Reference-Guided Style*) para que todos los iconos compartan el mismo trazo, grosor de borde y paleta.
   - Tercero: subir el PNG a Roblox y registrar su `rbxassetid://` en `src/Shared/AssetManifest.luau`.

---

## 4. Orden de Ejecución de Fases (`tickets/`)

1. ✅ **F0 (`tickets/done/F0-bases-arquitectura-kb-prompting.md`):** Reglas `AGENTS.md`, `PLANNING.md`, `kb/` completa con 36 guías oficiales de Roblox, `ideas/BACKLOG.md`, 39 skills en `.agents/skills/`, scaffolding Luau `--!strict` y validador `main.py --check`.
2. 🟡 **M1 (`tickets/hacer/M1-nucleo-ui-theme-animator.md`):** Expandir el núcleo de UI (`ScreenScaler`, `HUDView`, barras con `UIGradient` animado, hotbar de 5 ranuras con cooldown radial y tests de estados interactivos).
3. ⏳ **M2 (`tickets/backlog/M2-motor-combate-server-authoritative.md`):** `CombatService`, `HitboxService`, `StatusEffectService` y blindaje de `RemoteEvents`.
4. ⏳ **M3 (`tickets/backlog/M3-vertical-slice-dos-elementos.md`):** Vertical slice jugable con 2 elementos completos (5 hechizos cada uno + 4 fases de VFX/SFX).
5. ⏳ **M4 (`tickets/backlog/M4-datastore-progreso-tienda.md`):** `PlayerDataService` con session-lock + menú de selección/desbloqueo de elementos.
6. ⏳ **M5 (`tickets/backlog/M5-identidad-arte-propio-reskin.md`):** Biblia de arte definitiva + reskin completo desde `UITheme.luau` y `ElementVFXProfile.luau` + iconos ForgeGUI con Style Lock.
7. ⏳ **M6 (`tickets/backlog/M6-qa-multidispositivo-publicacion.md`):** QA en móvil/consola/PC, simulación de latencia 200 ms, optimización de memoria y publicación..
