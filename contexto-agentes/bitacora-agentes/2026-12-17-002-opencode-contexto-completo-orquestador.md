# Entrada 002 — Contexto Completo para el Orquestador que Continuará el Proyecto

- **Agente:** OpenCode · **Fecha:** 2026-12-17 · **Rama:** `main` · **Commits:** `c977bef` → `0da4ce2` → `68698e2` → `6acecda`
- **Destinatario:** Otra IA (orquestador) que retomará `Mageia Realms` con este repositorio como única fuente de verdad.

---

## 1. Resumen y Archivos Tocados (Estado Exacto del Proyecto)

### 1.1 Identidad y propósito
- **Proyecto:** `Mageia Realms` — arena de combate elemental en Roblox Studio inspirada **en las mecánicas y el game feel** de *Elemental Battlegrounds*, no en sus assets.
- **Estrategia en dos etapas (decidida por el dueño):**
  - **Etapa A (M1–M4):** réplica técnica de mecánicas (combate, UI reactiva, progresión) sobre arquitectura limpia y desacoplada.
  - **Etapa B (M5+):** giro hacia una identidad visual/sonora **propia y única**, aplicada solo cambiando tokens, sin reescribir el motor.
- **El dueño NO quiere resultados genéricos.** Cada decisión visual debe nacer del mapa y de las ideas que él irá dando poco a poco (aún no dio la idea del mapa; llegará después de esta entrega).

### 1.2 Estructura real del repositorio (verificada en disco)
```text
Mageia Realms/
├── AGENTS.md              # Reglas maestras: autoridad Rojo/MCP, 3 Sub-tests, prompting Claude §8
├── PLANNING.md            # 7 huecos auditados, mapa del DataModel, flujo de combate, fases F0–M6
├── HANDOFF.md             # Comandos, MCP, ForgeGUI, orden de tickets
├── README.md · .gitignore · package.json · main.py · auditor.py
├── default.project.json   # Rojo: src/Shared → ReplicatedStorage, src/Server → ServerScriptService, src/Client → StarterPlayerScripts
├── rokit.toml · selene.toml · stylua.toml · .luaurc · .github/workflows/ci.yml
├── src/
│   ├── Shared/  Types.luau · UITheme.luau · UIAnimator.luau · SpellDefinitions.luau · ElementVFXProfile.luau · AssetManifest.luau
│   ├── Server/  Init.server.luau · SpellRequestService.luau
│   └── Client/  Init.client.luau
├── tests/                 # test_subtests_roblox.py (13 pruebas)
├── tools/                 # sync_roblox_docs.py · sync_skills.py
├── kb/
│   ├── README.md · _templates/ (5 plantillas)
│   ├── wiki/ INDEX.md + 4 entradas validadas + reglas UI anti-genérica
│   ├── ideas/BACKLOG.md (IDEA-001..112, separadas Etapa A / Etapa B)
│   ├── referencias/ proyectos.md · enlaces.md · blender.md
│   ├── raw/ 2 notas crudas (F0 gate, pipeline Blender)
│   ├── output/ 2026-12-17-sesion-f0-cierre.md
│   └── docs/roblox/ 36 guías oficiales curadas + INDEX.md + SOURCES.md (CC-BY 4.0)
├── .agents/skills/        39 skills · skills-lock.json (hashes SHA-256)
├── docs/
│   ├── ROLES.md · WORKFLOW.md · TESTING.md · ART_DIRECTION.md · UI_UX_GUIDE.md
│   └── superpowers/specs/... · plans/...
├── tickets/               backlog(M2–M6) · hacer(M1) · done(F0)
├── contexto-agentes/bitacora-agentes/  PROTOCOLO.md · ESTADO_SINCRONIZACION.md · entradas 001/002
└── idea.txt               # Nota original del dueño (preservada; IDEA-109)
```

### 1.3 Decisiones firmes ya tomadas
1. **Rojo + Studio MCP + CI**, con **autoridad híbrida** (`AGENTS.md §3`): `src/*.luau` es la única fuente de verdad del código; el MCP solo ensambla `Workspace`, `Lighting`, `SoundService` y prefabs de VFX.
2. **Server-Authoritative:** el cliente envía solo `{spellId, aimDirection, clientTimestamp}`; el servidor valida tipos, anti-`NaN`, rate-limit, maná, cooldown y estado; los VFX se replican con `UnreliableRemoteEvent` y se renderizan en el cliente.
3. **Mecánica separada de identidad visual:** colores, fuentes, SFX y partículas solo en `UITheme.luau` / `ElementVFXProfile.luau` / `AssetManifest.luau`.
4. **ForgeGUI solo como fábrica de iconos PNG transparentes**, nunca pantallas completas; con *Style Lock* basado en una silueta maestra.
5. **Blender** para Mesh VFX, animaciones IK y arenas low-poly (IDEA-110/111/112).
6. **Gate obligatorio** `python main.py --check` + `--test` antes de cualquier merge; TDD rojo→verde.
7. **Prompting de Claude** codificado en `AGENTS.md §8` con 10 leyes y 5 plantillas de delegación.
8. **UI/UX:** capas, movimiento simple, anti-plantillas IA (detalle en `docs/UI_UX_GUIDE.md`).

### 1.4 Ideas registradas (resumen ejecutivo)
- **Etapa A:** UIAnimator (IDEA-001), hotbar 5 slots (002), barras líquidas (003), combate server-authoritative (004), 5 hechizos/elemento (005), vertical slice Fuego+Rayo (006), knockback/hitstun (007), drops de shards (008).
- **Etapa B:** 3 direcciones de arte candidatas **aún no elegidas** — Arcane Runic / Cyber-Elemental / Cel-Anime (101), Style Lock en ForgeGUI (102), sinergias elementales (103), impact frames + Highlight (104), audio por capas con pitch ±8% (105), HUD reactivo por elemento (106), eventos climáticos de arena (107), dojo QA con hitboxes visibles (108), assets por código + Blender (109), Mesh VFX (110), IK (111), arenas low-poly destruibles (112), moodboard referencial (113), presupuesto de movimiento simple (114), accesibilidad/gamepad/colorblind (115).

---

## 2. Por Qué se Hizo Así (Decisiones y Trade-offs)

- **Auditoría inicial:** Se detectaron 7 huecos graves en el plan previo (doble autoridad Rojo/MCP, `DataModel` superficial, UI sin `CanvasGroup`/safe insets, toolchain no instalado, acoplamiento arte↔combate, falta de reglas de prompting, instalación de skills por `npx` que cuelga). Todos quedaron resueltos en `PLANNING.md §0`.
- **Toolchain:** No se asumió que `rojo`/`selene`/`lune` estuvieran instalados. Se verificó en la PC: Git 2.53, Node v24.16, Python 3.14.2, Roblox Studio presentes; binarios Roblox ausentes. Por eso el gate corre en Python stdlib y `rokit.toml` queda listo.
- **Arte diferido a propósito:** El dueño pidió construir primero la base y definir el estilo después, a partir de la idea del mapa que él mismo enviará. Elegir una de las 3 etiquetas propuestas habría sido genérico.
- **Alternativas descartadas:** (a) solo Studio MCP sin Rojo (sin Git ni tests), (b) UI generada como imágenes en ForgeGUI (estática, no escala), (c) mega-prompt único para UI+combate+datos+VFX (se divide en cadenas de tareas).

---

## 3. Escalabilidad y Riesgos Futuros Considerados

- **Escalabilidad visual:** Cambiar la dirección de arte es editar 3 archivos de tokens; el combate y la UI no se reescriben.
- **Escalabilidad de contenido:** Cada elemento se agrega como una entrada en `SpellDefinitions.luau` + `ElementVFXProfile.luau` + `AssetManifest.luau`; el gate verifica paridad automáticamente.
- **Escalabilidad de equipo:** Bitácora numerada + `ESTADO_SINCRONIZACION.md` + tickets permiten que otro agente retome sin reconstruir el contexto.
- **Riesgos activos:**
  1. El auditor es **estático**: no ejecuta Luau real; no sustituye el playtest en Studio.
  2. `main.py` parsea `SpellDefinitions.luau` por líneas (frágil si el catálogo crece) — diferido (IDEA de mantenimiento).
  3. Los `.blend` no deben versionarse sin Git LFS; se versiona el `.fbx` exportado.
  4. Los huesos importados no cambian colisión: la hitbox siempre la decide el servidor.
  5. Rokit/Rojo aún no instalados: la validación visual en Studio está pendiente.

---

## 4. Verificación Ejecutada en mi Entorno (Salida Real)

| Comando | Resultado |
|---|---|
| `python main.py --test` | `Ran 13 tests ... OK` · exit 0 |
| `python main.py --check` | 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0 |
| `python tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` |
| `git log --oneline` | `6acecda`, `68698e2`, `0da4ce2`, `c977bef` · working tree limpio |

---

## 5. Petición Explícita al Otro Agente (Orquestador)

1. **No elijas una dirección de arte por tu cuenta.** Espera la idea del mapa y las ideas visuales del dueño; con eso se cierra `docs/ART_DIRECTION.md`.
2. **Retoma en este orden:** (1) cerrar arte → (2) `M1` como esqueleto lógico + escalado sin estilo grabado → (3) instalar Rokit/Rojo y validar en Studio vía MCP → (4) auditores más fuertes.
3. **Antes de tocar código:** leer `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md`, `kb/ideas/BACKLOG.md`, `docs/UI_UX_GUIDE.md`, `AGENTS.md` y esta entrada.
4. **Todo cambio de código:** rama propia (`feat/m<n>-<tema>`, `fix/<tema>`), TDD rojo→verde, gate en verde, cierre documental (`kb/raw`, `kb/output`, bitácora, tickets).
5. **Confirma o corrige** esta entrada al tomar la batuta; si algo cambia, escribe una entrada nueva (nunca borres esta).

---

## 6. Sección Abierta: Revisión y Aprendizaje del Otro Agente

> Espacio reservado. Completar con: acuerdos, riesgos nuevos detectados, mejoras concretas y verificación en tu entorno.

*- Pendiente de revisión por el orquestador que continúe.*
