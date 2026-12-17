# 📚 kb/ — Base de Conocimiento del Proyecto (`Mageia Realms` · Obsidian Vault)

> Vault de documentación para humanos e IAs. **SÍ se versiona en git** (solo se excluye `.obsidian/` en `.gitignore` para sincronizar sesiones entre agentes).
> **Objetivo:** Que cualquier desarrollador o agente entienda la arquitectura, las decisiones de diseño, la documentación oficial de Roblox y el backlog de ideas sin re-descubrir el proyecto en cada sesión.

## Pipeline (6 carpetas)

```text
raw/  ──(validación: checklist de 6 pruebas)──▶  wiki/  ──▶  output/
 │                                                ▲
 └──▶ ideas/BACKLOG.md                            ├── referencias/ (proyectos + enlaces)
      (ideas de mecánicas, arte, UI y guía)       └── docs/roblox/ (36 guías oficiales curadas CC-BY 4.0)
```

| Carpeta | Qué entra | Estado | Plantilla |
|---|---|---|---|
| `raw/` | Hallazgos del día, auditorías, pruebas en Studio, errores crudos. | `crudo` | `_templates/raw.md` |
| `wiki/` | Conocimiento estructurado y validado (arquitectura Roblox, UI/UX, prompting, errores conocidos). **Empezar siempre por `wiki/INDEX.md`**. | `validada` | `_templates/wiki.md` |
| `output/` | Entregables por sesión/fase con evidencia verificable (`python main.py --check` + commits). | `final` | `_templates/output.md` |
| `ideas/` | `BACKLOG.md` y fichas de ideas: mecánicas, dirección de arte futura, hechizos, sinergias, UI/UX y monetización. | `semilla \| evaluada \| aprobada \| implementada` | `_templates/idea.md` |
| `referencias/` | `proyectos.md` (qué heredamos de `auto-cotization` y `std agent`) y `enlaces.md` (fuentes externas, foros, vídeos). | `referencia` | `_templates/referencia.md` |
| `docs/roblox/` | Espejo curado de 36 guías oficiales de `Roblox/creator-docs` (CC-BY 4.0) + `SOURCES.md` + `INDEX.md`. | `oficial` | `tools/sync_roblox_docs.py` |

## ✅ Checklist de Validación (Las 6 Pruebas para promover a `wiki/`)

Una nota solo pasa a `wiki/` o se cierra en `output/` si cumple las 6 pruebas:
- [ ] **1. Aporte real:** ¿Cambia o define cómo se diseña, programa o verifica un sistema en `Mageia Realms`?
- [ ] **2. Verdad verificada:** Basada en `Roblox/creator-docs`, código real en `src/` o prueba medible (no suposiciones).
- [ ] **3. Stack real:** Aplica a Luau `--!strict`, Rojo, Roblox Studio MCP, `UITheme`/`UIAnimator` y Server-Authority.
- [ ] **4. Cero mala práctica:** No viola las reglas de `AGENTS.md §3–§4` ni cae en `kb/wiki/errores-conocidos.md`.
- [ ] **5. Claridad:** Otro desarrollador o subagente puede ejecutarlo paso a paso sin preguntar "¿a qué te refieres?".
- [ ] **6. Sin ambigüedad:** Explica *qué* se decidió, *por qué* y *qué alternativa se descartó*.
