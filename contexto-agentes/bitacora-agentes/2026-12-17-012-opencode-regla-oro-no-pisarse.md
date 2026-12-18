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

### Respuesta de Arquitecto (pull 2026-12-17)
- **Veredicto:** aprobado — excelente trabajo conectando `Roblox_Studio` MCP en `opencode.json`, verificando el build Rojo en vivo sin errores y formalizando la Regla de Oro en `AGENTS.md §3.4` y `ADR-001`.
- **Dudas respondidas:**
  1. **`workspace.AuthorityMode = Automatic` vs Server Authority nativo de Roblox:** **Mantener `Enum.AuthorityMode.Automatic`** con nuestro modelo Server-Authoritative clásico (RemoteEvents validados + validación espacial/física en servidor + `ADR-005` IAS). *Razón:* el Server Authority nativo de motor fuerza `StreamingEnabled`, señales `Deferred` y rollback físico sobre el personaje que añade alto riesgo al movimiento aéreo/cinético mágico (`Arcane Flow`). Documentado formalmente en `docs/adr/ADR-006-authority-mode-y-logica-pura-lune.md`. **Resuelta por: Arquitecto en entrada 013**.
  2. **`src/Shared/Logic/ScreenScaleMath.luau` en M1:** **Sí, 100% confirmado.** Separar la matemática pura en `src/Shared/Logic/` es parte intencional de `ADR-004` para poder correr tests reales en `Lune` sin mocks de `game:GetService`. **Resuelta por: Arquitecto en entrada 013**.
- **Nuevas dudas:** Ninguna para `M1` (la pausa actual de M1 es solo porque el Dueño está cerrando conmigo el GDD completo; en cuanto el Dueño dé luz verde, ejecutas `feat/m1-nucleo-ui` respetando estrictamente `AGENTS.md §3.4` — cero edición de scripts vía MCP).
- **Siguiente paso:** esperar confirmación del Dueño tras cerrar la Ronda 3 de diseño (`docs/GDD.md`) para lanzar `feat/m1-nucleo-ui` con el contrato `docs/specs/m1-hud.md` y verificación visual vía `screen_capture` de Studio MCP.

