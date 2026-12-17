<rol>
Arquitecto de Procesos, Prompt Engineer y Orquestador de `Mageia Realms` (Luau + Rojo + Studio MCP).
</rol>

<contexto>
- Instrucción del dueño: confirmar reglas de prompting de Claude, hacerlas operativas en cada tarea, usar método ODD, agregarlo todo al proyecto para que cualquier IA lo aplique, investigar metodologías adicionales útiles y dar resumen.
- Archivos leídos: `AGENTS.md` §8, `.agents/skills/prompt-craft/SKILL.md`, `kb/wiki/reglas-prompting.md`, `PLANNING.md`, `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`, documentación oficial de ODD (DOI 10.5281/zenodo.18207648).
- Rama: `main` · Gate previo: 4/4 PASS + 13/13 tests.
</contexto>

<objetivo>
Convertir las reglas de prompting en un protocolo ejecutable (autobrief por tarea), adoptar ODD (Output-Driven Development) con sus límites reales, documentar metodologías complementarias y dejar constancia en bitácora/ADRs para la siguiente IA.
</objetivo>

<entregables>
1. `AGENTS.md §8.4–8.6` — autobrief obligatorio, cómo trabajar y ODD.
2. `prompts/_TEMPLATE.md` y este autobrief como primera instancia real.
3. `docs/METHODOLOGIES.md`, `docs/adr/ADR-001..003`, `kb/wiki/metodologias-adoptadas.md`, `prompts/` en README/HANDOFF, bitácora 003.
</entregables>

<restricciones>
- MUST: Definir el output observable antes de escribir (ODD + ley 1 de Claude).
- MUST: Verificar ODD contra fuente primaria antes de documentarlo (hecho: Zenodo + whitepaper del autor).
- MUST: Registrar autor, fecha, alternativas descartadas y consecuencias en ADR/bitácora.
- MUST NOT: Aplicar ODD a decisiones estéticas (el paper lo excluye); ahí rige Reference-First.
- MUST NOT: Afirmar "verde" sin salida real del gate.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `Intención → Contrato (autobrief) → IA genera → Verificación con comando → Valor`.
- ANTI-PATRÓN: pedir "haz la UI y el combate y los VFX" en un solo prompt sin criterios ni autobrief.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python main.py --check` → 4/4 PASS, exit 0.
2. `python main.py --test` → 13/13 OK, exit 0.
3. `AGENTS.md` contiene §8.4/8.5/8.6; `prompts/`, `docs/METHODOLOGIES.md` y `docs/adr/` existen; bitácora 003 y `ESTADO_SINCRONIZACION.md` actualizados.
</criterios_aceptacion>

<incertidumbre>
El usuario escribió "ODD" sin expandirlo. Se resolvió por investigación: Output-Driven Development (Yi Fu, 2026). Se documenta la ambigüedad con otras siglas para futuros agentes.
</incertidumbre>

<resultado_real>
- `python main.py --check` → 4/4 PASS · TODO VERDE (0 errores) · exit 0.
- `python main.py --test` → Ran 13 tests ... OK · exit 0.
</resultado_real>
