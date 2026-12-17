# Entrada 001 — Fundación F0 y Gate de 3 Sub-tests en Verde

- **Agente:** OpenCode · **Fecha:** 2026-12-17 · **Rama:** `chore/f0-fundacion`

## 1. Qué cambió
- `AGENTS.md` con Regla de Autoridad Híbrida (Rojo `src/` vs. Studio MCP), 3 Sub-tests y §8 de Prompting de Élite (Claude) con 5 plantillas de delegación.
- `PLANNING.md` con auditoría de los 7 huecos del plan inicial, mapa completo del `DataModel`, flujo de combate en 6 pasos y 4 capas de UI anti-genérica.
- `kb/` completa: 5 plantillas, `wiki/INDEX.md` + 4 entradas validadas, `ideas/BACKLOG.md` (Etapa A / Etapa B), `referencias/` y 36 guías oficiales de Roblox (`CC-BY 4.0`).
- `.agents/skills/`: 39 skills (19 Roblox + 20 proceso/diseño) con `skills-lock.json` y hashes SHA-256.
- Contratos Luau `--!strict` en `src/Shared` + inicializadores en `src/Server` y `src/Client`.
- `main.py` + `auditor.py` + `tests/test_subtests_roblox.py` con los 3 Sub-tests automatizados y CI en GitHub Actions.

## 2. Por qué y alternativas descartadas
- **TDD aplicado:** Los tests se escribieron primero y fallaron por `ModuleNotFoundError: auditor` (RED correcto), luego se implementó el módulo mínimo (GREEN 13/13).
- Se descartó depender de binarios no instalados (`rojo`, `selene`, `lune` no estaban en la PC): el gate corre hoy mismo en Python 3.14 stdlib; `rokit.toml` queda listo para cuando se instale el toolchain.

## 3. Errores y correcciones
- `ImportError: Start directory is not importable` → se añadió `tests/__init__.py`.
- Regex anti-`NaN` no reconocía miembros con punto (`payload.aimDirection`) → se amplió a `[A-Za-z_][\w.]*`.
- Mensaje del Sub-test 3 no nombraba el token prohibido → se incluyó `Color3.fromRGB` / `Enum.Font.` en el error.

## 4. Verificación ejecutada
| Comando | Resultado |
|---|---|
| `python main.py --test` | `Ran 13 tests ... OK` · exit 0 |
| `python main.py --check` | 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0 |
| `python tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox` |

## 5. Dudas abiertas y siguientes pasos
- Batuta al Dueño: elegir dirección de arte de la Etapa B (no bloquea `M1`).
- Siguiente: ejecutar `M1` (núcleo UI/UX) con TDD y el mismo gate.
