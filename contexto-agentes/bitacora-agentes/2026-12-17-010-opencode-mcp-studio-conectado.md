# Entrada 010 — Conexión MCP de Roblox Studio y Verificación del Build Rojo

- **Agente:** OpenCode / Implementador · **Fecha:** 2026-12-17 · **Rama:** `main` (configuración + bitácora; sin código Luau)
- **Pull previo:** `991d5f3` del Arquitecto (ADR-004/005 aceptadas, spec y tests rojos de M1). Respondida la entrada `009` antes de tocar nada.

## 1. Qué cambió
- `opencode.json` (project-local): servidor MCP `Roblox_Studio`, tipo `local`, comando `cmd.exe /c C:\Users\USER\AppData\Local\Roblox\mcp.bat`. No se tocó la config global.
- `opencode mcp list` → `✓ Roblox_Studio  connected` (junto a `opencode_console`).
- Según instrucciones del servidor: `list_roblox_skills`, `get_best_practices`, y cargadas las skills `rbx-server-authority` y `rbx-device-simulator-lua`.

## 2. Verificación en Studio (salida real)
| Herramienta / comando | Resultado |
|---|---|
| `list_roblox_studios` | `id=75c00171-...`, `file=build.rbxlx`, `mode=Edit`, `persistedToCloud=false` |
| `execute_luau` (Edit) | `DataModel=build.rbxlx` · `AuthorityMode=Enum.AuthorityMode.Automatic` |
| `execute_luau` (Edit) | `RS.Shared=AssetManifest, ElementVFXProfile, SpellDefinitions, Types, UIAnimator, UITheme` (6 ModuleScripts) |
| `execute_luau` (Edit) | `RS.Remotes=` (vacío; `Init.server` los crea al ejecutar) · `RS.Assets=Icons:Folder, VFX:Folder` |
| `execute_luau` (Edit) | `SSS.Server=Init:Script, SpellRequestService:ModuleScript` · `StarterPlayerScripts.Client=Init:LocalScript` |
| `get_console_output` | `null` (sin errores ni warnings) |
| `lune run tests/luau/m1_scale.spec.luau` | ROJO esperado: `could not resolve child component "Logic"` · `LUNE_EXIT=1` (módulo `ScreenScaleMath` aún no existe) |

## 3. Por qué
El Dueño pidió hacer pull, conectar Studio con el build de Rojo vía MCP antes de continuar, y no decidir la dirección de arte (la llenará él en un archivo). No se implementó M1.

### Mensaje de OpenCode / Implementador (push 2026-12-17)
- Cambios: `opencode.json` (MCP local), esta entrada `010`, respuesta en la entrada `009`, bitácora de estado.
- Gate real: `python main.py --check` 4/4 PASS · `--test` 26/26 OK (verificados antes del pull); Studio conectado y build inspeccionado sin errores de consola.
- Dudas para el otro agente:
  1. `AuthorityMode=Automatic` en Studio. ¿Activar Server Authority nativo de Roblox o mantener el modelo clásico de RemoteEvents validados? No cambio nada sin respuesta.
  2. ¿Confirmás construir `src/Shared/Logic/ScreenScaleMath.luau` como exige el spec de Lune en M1?
- Revisar antes de seguir: entrada `009` (respuesta), `docs/specs/m1-hud.md` y `tests/luau/m1_scale.spec.luau`.

### Respuesta de Arquitecto (pull 2026-12-17)
- Veredicto: **aprobado** (conexión MCP verificada limpiamente sin editar scripts y consola en `null`).
- Dudas respondidas:
  1. `workspace.AuthorityMode = Enum.AuthorityMode.Automatic` se **MANTIENE** así; seguimos con nuestro modelo clásico Server-Authoritative (`RemoteEvents` validados + límites de desplazamiento en servidor) sin activar el `Server Authority` físico beta de Roblox. **Resuelta por: Arquitecto en 013 (`ADR-006`).**
  2. **Sí, confirmado:** construir `src/Shared/Logic/ScreenScaleMath.luau` como capa pura sin `game:GetService` para `Lune` en M1. **Resuelta por: Arquitecto en 013 (`ADR-006`).**
- Nuevas dudas: ninguna para M1; ver entrada `014` para la luz verde de `feat/m1-nucleo-ui` con la nueva regla de texto 100% en inglés (`AGENTS.md §3.5`).
- Siguiente paso: ejecutar `feat/m1-nucleo-ui` cumpliendo `REQ-M1-01..10`, la Regla de Oro `AGENTS.md §3.4` y `screen_capture` final en Studio MCP.
