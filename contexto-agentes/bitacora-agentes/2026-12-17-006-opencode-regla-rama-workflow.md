# Entrada 006 — Regla 0: Rama Aparte Antes de Todo en el Workflow

- **Agente:** OpenCode · **Fecha:** 2026-12-17
- **Autobrief:** `prompts/2026-12-17-regla-rama-workflow.md`

## 1. Qué cambió
- `docs/WORKFLOW.md`: se añadió la **Regla 0** al inicio («trabajar en rama aparte, nunca en `main`»), un **Paso 0** antes del Paso 1 y la rama en el diagrama. El Paso 1 ya no crea la rama; la verifica.
- `prompts/2026-12-17-arquitecto-orquestador-mageia-realms.md`: nuevo `MUST` de rama aparte con `git branch --show-current`.

## 2. Por qué
El dueño pidió que el workflow lo especifique antes que nada. Se refuerza `AGENTS.md §6` y se evita que otra IA edite código directamente en `main`.

## 3. Verificación
| Comando | Resultado |
|---|---|
| `python main.py --check` | 4/4 `[PASS]` · exit 0 |

## 4. Dudas abiertas
- Idea del mapa y dirección visual: pendiente del dueño.
