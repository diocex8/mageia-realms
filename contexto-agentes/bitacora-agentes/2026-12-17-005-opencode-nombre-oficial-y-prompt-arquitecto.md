# Entrada 005 — Nombre Oficial Mageia Realms y Prompt del Arquitecto/Orquestador

- **Agente:** OpenCode · **Fecha:** 2026-12-17 · **Rama:** `chore/rename-mageia-realms`
- **Autobrief:** `prompts/2026-12-17-arquitecto-orquestador-mageia-realms.md`

## 1. Qué cambió
- El dueño confirmó que el juego se llama **Mageia Realms**. Se propagó el nombre por documentos activos, contratos, configs, gate, KB y bitácoras históricas (estas últimas ahora reflejan el nombre oficial; el codename queda registrado aquí).
- Ajustes técnicos: `package.json` → `mageia-realms`, `default.project.json` → `MageiaRealms`, User-Agents y `skills-lock.json` sin espacios.
- Prompt completo de **Arquitecto/Orquestador** guardado en `prompts/2026-12-17-arquitecto-orquestador-mageia-realms.md`: rol, contexto total del proyecto, ODD, 10 leyes de Claude, fases, escalabilidad, casos, anti-genérico, incertidumbre y formato de respuesta.

## 2. Por qué y alternativas
- Un nombre único evita que otra IA interprete que `robloxcito` y `Mageia Realms` son proyectos distintos.
- El prompt se guarda en el repo (no solo en el chat) para que el siguiente agente lo lea como fuente de verdad.

## 3. Verificación
| Comando | Resultado |
|---|---|
| `python main.py --check` | 4/4 `[PASS]` · exit 0 |
| `python main.py --test` | 13/13 OK · exit 0 |
| `git ls-remote origin` | `refs/heads/main` apuntando al commit de F0 y metodologías |

## 4. Dudas abiertas
- Idea del mapa y dirección visual: **pendiente del dueño**.
- Rokit/Rojo: pendiente de instalación para validación visual en Studio.
