---
tipo: raw
estado: crudo
tema: [fundacion, f0, gate, tdd, roblox]
fuente: "Sesión 2026-12-17 — Implementación de la Tarea 5 del plan F0"
creado: 2026-12-17
validado: null
---

# Hallazgos de la Fundación F0 (Gate en Verde)

## Idea / hallazgo
El gate de los 3 Sub-tests puede ejecutarse sin instalar Rokit/Selene/Lune usando Python 3.14 stdlib + un escáner AST-lite sobre `src/*.luau`. Esto permite que cada agente valide regresiones en < 1s en Windows.

## Contexto
Se verificó en la PC: Git 2.53, Node v24.16, Python 3.14.2 y Roblox Studio presentes; `rokit`/`rojo`/`selene`/`lune` NO instalados.

## Detalle paso a paso
1. RED: tests importan `auditor` → `ModuleNotFoundError` (fallo esperado).
2. GREEN: `auditor.py` con 4 verificadores + `main.py` CLI.
3. Corrección de 2 fallos: `tests/__init__.py` y regex anti-NaN con puntos.
4. `python main.py --test` → 13/13 OK · `python main.py --check` → 4/4 PASS.

## Relación con el proyecto
Afecta a `main.py`, `auditor.py`, `tests/` y a todas las fases M1–M6 (gate obligatorio antes de merge).

## Siguiente paso
Promover el patrón "gate Python sin dependencias" a [[wiki/errores-conocidos]] y ejecutar `M1`.
