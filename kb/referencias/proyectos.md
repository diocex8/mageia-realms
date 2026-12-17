---
tipo: referencia
estado: validada
origen: "C:\\Users\\USER\\Desktop\\TRABAJOS DIOCEBAR\\programacion\\auto-cotization y std agent"
creado: 2026-12-06
---

# Mapa de Herencia desde `auto-cotization` y `std agent` hacia `Mageia Realms`

> Documenta exactamente qué reglas, estructuras y patrones de los proyectos anteriores del dueño se adoptaron en `Mageia Realms` y cómo se adaptaron al ecosistema Roblox Studio / Luau.

| Pieza en `auto-cotization` / `std agent` | Cómo se adopta en `Mageia Realms` | Archivo en `Mageia Realms` |
|---|---|---|
| **`AGENTS.md` (Optimización de tokens, protocolo de skills, reglas de desarrollo)** | Copiado y adaptado a Luau `--!strict`, autoridad híbrida Rojo + Studio MCP y reglas UI/UX anti-genéricas. | `AGENTS.md` |
| **Regla de Oro: Los 3 Sub-tests Obligatorios (`std agent/AGENTS.md §3`)** | • **Sub-test 1:** Contratos Luau `--!strict`, `SpellDefinitions`, `UITheme` y casos borde.<br>• **Sub-test 2:** Seguridad Roblox Anti-Exploit (Server-Authoritative, validación `OnServerEvent`, cero `InvokeClient`).<br>• **Sub-test 3:** Legibilidad Humana AST (≤ 220 líneas/archivo, ≤ 30 líneas/función, ≤ 4 params) + Anti-UI Genérica. | `AGENTS.md §4` y `main.py` (`--check` / `--test`) |
| **Prompting de Élite de Claude (`std agent/AGENTS.md §8` + `prompt-craft/SKILL.md`)** | Copiado e integrado con 5 plantillas específicas de delegación para Roblox (UI/UX, Combate Server, VFX/Audio en 4 fases, ForgeGUI Style Lock y Revisión). | `AGENTS.md §8`, `.agents/skills/prompt-craft/SKILL.md`, `kb/wiki/reglas-prompting.md` |
| **Sistema de Memoria `kb/` (`raw/ → wiki/ → output/` + checklist de 6 pruebas)** | Copiado íntegro y ampliado con `kb/ideas/BACKLOG.md`, `kb/referencias/` y `kb/docs/roblox/` (35 guías oficiales curadas). | `kb/README.md` y subcarpetas |
| **Tablero de Ejecución `tickets/` (`backlog/ → hacer/ → done/`)** | Copiado con 1 ticket por fase (`F0`, `M1`–`M6`) y criterio de aceptación verificable. | `tickets/README.md` |
| **Bitácora Inter-Agentes (`contexto-agentes/bitacora-agentes/`)** | Copiada con `PROTOCOLO.md`, `ESTADO_SINCRONIZACION.md` y entradas numeradas para co-trabajo Orquestador ↔ Implementador. | `contexto-agentes/bitacora-agentes/` |
| **Gate universal sin dependencias pesadas (`main.py` + `package.json`)** | En vez de depender de binarios no instalados, `python main.py --check` ejecuta la auditoría estática y los tests unitarios con Python 3.14 stdlib en `< 1s`. | `main.py`, `package.json`, `tests/` |
