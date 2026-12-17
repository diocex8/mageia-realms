<rol>Arquitecto de Procesos y Orquestador de Mageia Realms.</rol>

<contexto>
- Instrucción del dueño: el workflow debe especificar ANTES de todo que se trabaja en rama aparte, nunca en main.
- Archivos leídos: `docs/WORKFLOW.md`, `AGENTS.md §6`, `prompts/2026-12-17-arquitecto-orquestador-mageia-realms.md`.
- Rama: `main` (cambio documental puro, excepción permitida en `AGENTS.md §6`).
</contexto>

<objetivo>
Hacer explícita la Regla 0 en `docs/WORKFLOW.md` y en el prompt del arquitecto, de modo que ningún agente edite `main` directamente.
</objetivo>

<entregables>
1. `docs/WORKFLOW.md` con Regla 0, Paso 0 y diagrama actualizado.
2. Prompt del arquitecto con el MUST de rama aparte.
3. Entrada 006 de bitácora.
</entregables>

<restricciones>
- MUST: Verificar `git branch --show-current` antes de tocar código.
- MUST NOT: Crear código en `main`; solo micro-ediciones documentales.
</restricciones>

<ejemplo_contraste>
- REQUERIDO: `git checkout -b chore/workflow-rama-aparte` → `git branch --show-current` → `feat/...`.
- PROHIBIDO: editar `src/` con la rama en `main`.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python main.py --check` → 4/4 PASS, exit 0.
2. `docs/WORKFLOW.md` contiene "REGLA 0" y "Paso 0".
</criterios_aceptacion>

<incertidumbre>Ninguna.</incertidumbre>

<resultado_real>
- `python main.py --check` → 4/4 PASS · TODO VERDE (0 errores) · exit 0.
</resultado_real>
