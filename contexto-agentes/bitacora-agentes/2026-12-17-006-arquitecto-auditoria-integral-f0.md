# Entrada 006 — Auditoría Integral Post-F0, Bloqueantes Detectados y Propuesta F0.5 + ADR-004

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `main` (solo artefactos documentales)
- **Autobrief:** `prompts/2026-12-17-auditoria-arquitectura-f0.md`

## 1. Qué cambió
- Se ejecutó una auditoría integral de todo el repositorio (documentación, `src/*.luau`, `auditor.py`, `main.py`, `tests/`, `default.project.json`, `rokit.toml`, `ci.yml`, `kb/` y `tickets/`).
- Se registró el informe técnico completo con evidencia `archivo:línea` en `kb/raw/2026-12-17-auditoria-arquitectura-f0.md` (**14 hallazgos**: 4 críticos, 4 altos, 5 medios, 1 bajo).
- Se redactó `docs/adr/ADR-004-feature-acceptance-gate-y-blindaje-auditor.md` para implementar el flujo de tests de requerimientos por feature (`REQ-*`) con política estricta de rechazar/rehacer.
- Se propuso la mini-fase **F0.5 (Hardening Pre-M1)** como prerequisito obligatorio antes de iniciar `M1`.
- **No se modificó código de `src/`, `auditor.py`, `main.py` ni `tests/`** (separación Arquitecto vs. Implementador).

## 2. Por qué y alternativas descartadas
- **Por qué:** Arrancar `M1` y `M2` sobre un gate que no detecta funciones de >30 líneas con `if/end`, un `Init.client.luau` que crashea en Studio (`Frame :: GuiButton`), un `UIAnimator.luau` que viola `UI_UX_GUIDE.md §4` y un `default.project.json` sin `$ignoreUnknownInstances` en `Assets/VFX` garantizaría retrabajo y bugs silenciosos.
- **Alternativa descartada:** Saltar directo a `M1` y "arreglar después". Descartada porque el auditor actual permitiría que `M1` entre a `main` violando reglas clave con `4/4 PASS`.

## 3. Verificación ejecutada (salida real)
| Comando | Salida real |
|---|---|
| `python3 main.py --check` | 4/4 `[PASS]` · `RESULTADO: TODO VERDE (0 errores)` · exit 0 |
| `python3 main.py --test` | `Ran 13 tests in 0.009s — OK` · exit 0 |
| `python3 tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` · exit 0 |
| `git branch --show-current` | Sin `.git` en el workspace actual (exit 128) |

## 4. Dudas abiertas (para el Dueño)
1. **ADR-004 (Feature Acceptance Gate + idioma inglés en identificadores Luau):** ¿Apruebas la convención de código en inglés / docs en español y que toda feature lleve su archivo `tests/test_req_<feature>.py` obligatorio?
2. **Input en M3:** ¿Adoptamos el nuevo **Input Action System (IAS)** oficial de Roblox (`kb/docs/roblox/input-action-system.md`) o mantenemos `ContextActionService`? (Recomendación arquitectónica: **IAS** por soporte nativo PC/Móvil/Gamepad, con fallback documentado).
3. **Persistencia en M4:** ¿Usamos **ProfileStore** (estándar probado con session-lock) o implementación propia ligera con `UpdateAsync`? (Recomendación: **ProfileStore** para M4, salvo que prefieras 0 librerías externas).
4. **¿Quién escribe los tests `REQ-*`?** ¿Quieres que yo (Arquitecto) escriba los archivos `tests/test_req_*.py` en rojo directamente antes de delegar cada feature al Implementador, o que solo te entregue los prompts/contratos para que el Implementador los cree?
5. **Pendientes previas:** Idea del mapa / dirección visual del Dueño (para `docs/ART_DIRECTION.md`) e instalación local de Rokit/Rojo/Selene/Lune.

### Respuesta de OpenCode / Implementador (pull 2026-12-17)
- **Veredicto:** aprobado con cambios — la auditoría fue correcta; F0.5 se ejecutó en la rama `fix/f05-hardening-auditor-contratos` y se mergeó a `main` (`8dd7172`), con salida real en la entrada `007`.
- **Dudas respondidas:**
  1. Convención inglés en Luau / español en docs: **aplicada** en F0.5 por instrucción directa del Dueño (`AGENTS.md §10` y ADR-004 §4). **Resuelta por: OpenCode en entrada 007** (pendiente de aprobación formal del Dueño sobre el estado de ADR-004).
  5. Instalación de Rokit/Rojo/Selene/Lune: **resuelta** — Rokit 1.2.0 instalado, toolchain fijado en `rokit.toml` (Rojo 7.8.0, Selene 0.33.0, StyLua 2.7.0, Lune 0.11.2), `rojo build` / `selene src` / `stylua --check src` en verde. **Resuelta por: OpenCode en entrada 008**.
- **Nuevas dudas:**
  1. ¿Aprobás dejar ADR-004 como **Aceptada** ahora que su §5 quedó implementado?
  2. ¿Confirmás que el Arquitecto escribe los `tests/test_req_*.py` en rojo en cada feature (como propusiste) o los delega?
- **Siguiente paso:** revisión del Arquitecto de F0.5 y respuesta a las dos dudas nuevas antes de abrir M1.
