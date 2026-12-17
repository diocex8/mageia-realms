# MAGEIA REALMS Foundation (F0) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Construir la infraestructura fundacional completa de `Mageia Realms` (contrato `AGENTS.md` con reglas de prompting de Claude, `PLANNING.md`, `kb/` con 36 guías oficiales de Roblox e ideas organizadas, 39 skills en `.agents/skills/`, contratos base en Luau `--!strict` y validador automatizado de los 3 Sub-tests en `main.py`).

**Architecture:** Repositorio híbrido Rojo (`src/Shared`, `src/Server`, `src/Client`) + Roblox Studio MCP con separación estricta entre mecánicas (`SpellDefinitions`) y presentación (`UITheme`, `UIAnimator`, `ElementVFXProfile`), auditado por un corredor en Python 3.14 (`main.py --check` / `--test`) que verifica los 3 Sub-tests en `< 1s`.

**Tech Stack:** Luau (`--!strict`), Rojo (`default.project.json`), Rokit/Selene/StyLua configs, Python 3.14 stdlib (validador AST y runner de los 3 Sub-tests), Obsidian KB (`kb/`).

**Spec:** `docs/superpowers/specs/2026-12-06-Mageia Realms-foundation-design.md`

## Global Constraints
- Todo archivo `.luau` debe iniciar con `--!strict`, tener `<= 220` líneas, funciones `<= 30` líneas y `<= 4` parámetros.
- Prohibido `RemoteFunction:InvokeClient`, y prohibido usar `Color3.fromRGB` o `Enum.Font` fuera de `UITheme.luau` y `ElementVFXProfile.luau`.
- Todo cambio debe pasar `python main.py --check` y `python main.py --test` con código de salida `0`.

## Review Focus
1. Conflicto Rojo vs. Studio MCP resuelto por regla de autoridad en `AGENTS.md §3`.
2. Payloads `NaN` o tipos falsos en `OnServerEvent` bloqueados y verificados por el Sub-test 2.
3. Acoplamiento de colores/fuentes en vistas o combate bloqueado por el Sub-test 3.
4. Paridad entre elementos de `SpellDefinitions.luau`, `UITheme.luau` y `ElementVFXProfile.luau` verificada por el Sub-test 1.
5. Sincronización offline verificable de las 36 guías oficiales de Roblox (`python tools/sync_roblox_docs.py --verify`).

---

### Task 1: Contrato del Proyecto, Reglas de Prompting (Claude) y Documentación Maestra (`F0.1`)
- [x] **Step 1:** Crear `.gitignore`, `README.md`, `AGENTS.md`, `PLANNING.md` y `HANDOFF.md`.
- [x] **Step 2:** Crear `docs/ROLES.md`, `docs/WORKFLOW.md`, `docs/TESTING.md` y `docs/ART_DIRECTION.md`.

### Task 2: Sistema de Base de Conocimiento (`kb/`), Ideas y Referencias (`F0.2`)
- [x] **Step 1:** Crear `kb/README.md`, plantillas en `kb/_templates/` y `kb/wiki/INDEX.md`.
- [x] **Step 2:** Crear `kb/wiki/reglas-prompting.md`, `kb/wiki/errores-conocidos.md`, `kb/wiki/arquitectura-roblox-datamodel.md`, `kb/wiki/sistema-ui-ux-antigenerico.md`, `kb/ideas/BACKLOG.md` y `kb/referencias/`.

### Task 3: Espejo Curado de 36 Guías Oficiales de Roblox (`F0.3`)
- [x] **Step 1:** Implementar y ejecutar `tools/sync_roblox_docs.py` descargando las 36 guías desde `Roblox/creator-docs` y generando `kb/docs/roblox/INDEX.md` + `SOURCES.md`.

### Task 4: Instalación y Bloqueo de 39 Skills (`F0.4`)
- [x] **Step 1:** Implementar `.agents/skills/prompt-craft/SKILL.md` y ejecutar `tools/sync_skills.py` generando `skills-lock.json`.

### Task 5: Contratos Base en Luau `--!strict`, Tablero `tickets/`, Bitácora y Gate de 3 Sub-tests (`F0.5`)
- [x] **Step 1:** Crear `default.project.json`, `rokit.toml`, `selene.toml`, `stylua.toml`, `.luaurc` y `.github/workflows/ci.yml`.
- [x] **Step 2:** Implementar contratos y módulos base en `src/Shared/`, `src/Server/` y `src/Client/`.
- [x] **Step 3:** Implementar `main.py` y `tests/test_subtests_roblox.py` para auditar los 3 Sub-tests y verificar salida 100% verde.
