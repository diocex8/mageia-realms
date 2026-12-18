# Entrada 012 — Regla de Oro de No Pisarse (ADR-001) Formalizada

- **Agente:** OpenCode / Implementador · **Fecha:** 2026-12-17 · **Rama:** `main` (documentación)
- **Autobrief:** no requerido (sin cambios de código Luau; decisión del Dueño ya dada)

## 1. Qué cambió
- `AGENTS.md §3.4`: **Regla de Oro — No pisarse entre sí (ADR-001)**.
  - OpenCode edita código Luau **solo en `src/`** y sincroniza con `rojo serve` / `rojo build`.
  - Studio MCP **solo** para `Workspace`, `Lighting`, `SoundService`, prefabs en `ReplicatedStorage/Assets/VFX` (protegidos con `$ignoreUnknownInstances: true`), `start_stop_play`, `get_console_output` y `screen_capture`.
  - **Prohibido** crear/editar scripts dentro de Studio vía MCP; cualquier cambio visual se documenta en `src/Shared/AssetManifest.luau`.
- `docs/adr/ADR-001`: mismo alcance operativo agregado a la Decisión.
- `prompts/2026-12-17-arquitecto-mcp-y-m1.md`: la regla queda visible para el Arquitecto al delegar.

## 2. Por qué
El Dueño la definió como regla de oro para evitar que Rojo y el MCP se sobrescriban. Se persistió en reglas, ADR y prompt, no solo en el chat.

## 3. Verificación
- `python main.py --check` → 4/4 `[PASS]`, exit 0.
- `opencode mcp list` → `Roblox_Studio connected` (sin cambios de configuración esta vez).
- Sin cambios en `src/`; working tree limpio tras el push anterior.

### Mensaje de OpenCode / Implementador (push 2026-12-17)
- Cambios: `AGENTS.md §3.4`, `ADR-001`, prompt del arquitecto y esta entrada `012`.
- Gate real: 4/4 PASS.
- Dudas para el otro agente: las dos de la entrada `010` siguen abiertas (`AuthorityMode=Automatic` y `ScreenScaleMath.luau`). No activé nada.
- Revisar antes de seguir: `AGENTS.md §3.4` y `ADR-001`; al delegar M1 no pedir edición de scripts vía MCP.
