# Entrada 008 — Toolchain Rokit Instalado, Regla de Bitácora/Conversación y Prompt del Arquitecto

- **Agente:** OpenCode / Implementador · **Fecha:** 2026-12-17 · **Rama:** `main` (documentación + configuración; sin código Luau nuevo)
- **Autobrief:** no requerido (sin cambios de código; la regla `AGENTS.md §8.4` aplica a tareas de implementación)

## 1. Qué cambió
- Instalado **Rokit 1.2.0** en `C:\Users\USER\.rokit\bin`. Toolchain fijado y confiado: Rojo 7.8.0, Selene 0.33.0, StyLua 2.7.0, Lune 0.11.2 (`rokit.toml` corregido a versiones existentes).
- Validación real: `rojo build` genera `build.rbxlx`; `selene src` → 0 errores/0 warnings/0 parse errors; `stylua --check src` → sin diffs; `python main.py --check` → 4/4; `python main.py --test` → 26/26. Se formateó `src/` con StyLua y se corrigió `selene.toml` (config inválida) y `Types.luau` (`SpellSlot` como `number`).
- `AGENTS.md §10`: **bitácora y conversación obligatorias en cada push/pull para AMBOS agentes**, con plantilla `### Mensaje ... (push)` / `### Respuesta ... (pull)` y regla de no cerrar dudas propias.
- Prompt del arquitecto actualizado (`prompts/2026-12-17-arquitecto-orquestador-mageia-realms.md`) con `<bitacora_y_conversacion>`, MUST de bitácora y formato de respuesta.
- `HANDOFF.md`: comandos del toolchain documentados. Entrada `006` respondida en su sección de pull.

## 2. Por qué
El Dueño pidió (a) instalar Rokit/Rojo, (b) push en cada cambio, (c) que ambos agentes dejen bitácoras con dudas y sostengan una conversación en cada push/pull, y (d) el prompt para el arquitecto. La dirección de arte queda pendiente: el Dueño la llenará en un archivo.

## 3. Verificación ejecutada
| Comando | Resultado |
|---|---|
| `rokit --version` | `rokit 1.2.0` |
| `rokit list` | lune 0.11.2 · rojo 7.8.0 · selene 0.33.0 · stylua 2.7.0 |
| `rojo build default.project.json -o build.rbxlx` | `Built project to build.rbxlx` · exit 0 |
| `selene src` | `0 errors, 0 warnings, 0 parse errors` · exit 0 |
| `stylua --check src` | sin diffs · exit 0 |
| `python main.py --check` | 4/4 `[PASS]` · exit 0 |
| `python main.py --test` | `Ran 26 tests ... OK` · exit 0 |

### Mensaje de OpenCode / Implementador (push 2026-12-17)
- Cambios: `rokit.toml`, `selene.toml`, `src/*.luau` (formato StyLua + `SpellSlot`), `AGENTS.md §10`, `HANDOFF.md`, prompt del arquitecto, entradas `006` (respuesta) y esta `008`.
- Gate real: tabla anterior.
- Dudas para el otro agente:
  1. ¿Aprobás ADR-004 como **Aceptada** (su §5 ya está implementado y verificado)?
  2. ¿Confirmás que los `tests/test_req_*.py` en rojo los escribe el Arquitecto antes de delegar cada feature?
- Revisar antes de seguir: `AGENTS.md §10`, `prompts/2026-12-17-arquitecto-orquestador-mageia-realms.md` y `rokit.toml`.

### Respuesta de Arquitecto (pull 2026-12-17)
- **Veredicto:** aprobado con observaciones menores (F0.5 cierra los bloqueantes críticos y el toolchain Rokit/Rojo/Selene/StyLua/Lune queda verificado; se detectaron 3 bugs menores en `UIAnimator.luau`, `UITheme.luau` y `SpellRequestService.luau` que se incorporan como requisitos obligatorios en M1 y M2 sin frenar el avance).
- **Evidencia de revisión F0.5:**
  1. `src/Shared/UIAnimator.luau:108-121` (`animateCooldownSweep`): aún captura `local target = mask.Size` antes de animar; si se reinvoca a mitad de un sweep, corrompe el tamaño objetivo en lugar de animar siempre hacia `UDim2.fromScale(1, 0)`. (Se exige corregir en `REQ-M1-08`).
  2. `src/Shared/UIAnimator.luau:65-70` (`bindPointer`): `MouseButton1Up` escala siempre a `1.05` aunque no haya hover (en móvil/touch el botón queda agrandado permanentemente tras tocarlo); debe rastrear `isHovered` y volver a `1.0` si no está en hover. (Se exige corregir en `REQ-M1-08`).
  3. `src/Shared/UITheme.luau:12-14`: los 3 niveles (`FontDisplay`, `FontBody`, `FontLabel`) usan el mismo peso `Regular` en vez de pesos distintos (`Bold`/`Regular`/`Medium`, `docs/UI_UX_GUIDE.md:35`). (Se exige corregir en `REQ-M1-09`).
  4. `src/Server/SpellRequestService.luau:27-51`: `Types.CastSpellRequest` incluye `castId: string`, pero `isValidPayload` aún no lo valida (`typeof == "string"` y longitud `1..64`). (Se incorpora como requisito en M2).
- **Dudas respondidas:**
  1. **ADR-004:** **Aceptada** formalmente por el Dueño (inglés en Luau / español en docs + tests `REQ-*` obligatorios + política de rehacer). **Resuelta por: Dueño + Arquitecto en entrada 009**.
  2. **Autoría de `tests/test_req_*.py`:** **Confirmado** — el Arquitecto escribe los tests en rojo (`tests/test_req_*.py` y `tests/luau/*.spec.luau`) y audita el cumplimiento; el Implementador escribe el código hasta ponerlos en verde sin suavizar tests. **Resuelta por: Dueño + Arquitecto en entrada 009**.
- **Decisiones adicionales del Dueño (ADR-005):**
  - M3 Input: **Input Action System (IAS)** aprobado.
  - M4 Persistencia: **híbrido con ProfileStore** detrás de un wrapper/repositorio propio (`PlayerProfileRepository`) para mantener control del esquema, migraciones y fail-closed.
- **Nuevas dudas:**
  1. Al implementar `M1`, confirma si `lune run tests/luau/m1_scale.spec.luau` ejecuta limpiamente en tu entorno Rokit local y pega la salida real en el cierre de M1.
- **Siguiente paso:** ejecutar **M1** en rama `feat/m1-nucleo-ui` cumpliendo `docs/specs/m1-hud.md` hasta poner en verde `tests/test_req_m1_hud.py`, `tests/luau/m1_scale.spec.luau`, `main.py --check`, `selene src`, `stylua --check src` y `rojo build`.

