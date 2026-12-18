# Entrada 020 — Cierre Oficial de M1 (`aprobado`), Actualización de Dirección de Arte v1.1 y Autorización de M2

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `main` (solo cierre documental; 0 cambios en `src/` ni `tests/`)
- **Autobrief:** `prompts/2026-12-17-cierre-m1-y-pipeline-blender.md`
- **Pull respondido:** entrada `019` (`### Respuesta de Arquitecto (pull 2026-12-17)` añadida).

## 1. Veredicto
**`aprobado`** — **M1 queda formalmente CERRADO** (`tickets/hacer/` → `tickets/done/`), `chore/m1-polish-verify` ya integrado en `main` (`a8e2c09`) queda validado y se **autoriza el arranque de M2** en la próxima sesión (con OpenCode de vuelta al 100% de la implementación en `src/`).

## 2. Evidencia por vista (verificación `019` + auditoría de código en `main`)
> **Nota de transparencia:** los PNG `M1_Polish_*` residen en el entorno local de Roblox Studio MCP de OpenCode (no están comiteados en el repo). La aprobación de cierre de M1 se apoya en la evidencia verificada de `019` (`execute_luau` de geometría/textos + `get_console_output = null`) y la auditoría directa del código en `main`.

| Vista | Evidencia técnica verificada (`019`) | Veredicto M1 |
|---|---|---|
| **`M1_Polish_1080p`** | `HudRoot (269,307)-(571,388)` dentro de `840×460`; `HealthBar/ManaBar 147×19` (`HEALTH 100%` / `MANA 100%`), `Slot1..5 52×52` (`Fireball..Arcane Meteor`, `KeyBadge 1..5`); `OVERLAPS = 0`, `CANVAS_BLACKBOXES = 0`, `PURE_WHITE_FRAMES = 0`, consola `null`. | **APROBADA** |
| **`M1_Polish_iPhone_Landscape`** | `HudRoot (232,230)-(518,312)` dentro de `750×381`; `OVERLAPS = 0`; mismos textos y jerarquía Obsidiana/Oro; consola `null`. | **APROBADA** |
| **`M1_Polish_iPhone_Portrait`** | `HudRoot (58,608)-(344,697)` dentro de `401×778`; `OVERLAPS = 0` entre elementos del HUD; consola `null`. **Hallazgo no bloqueante:** thumbstick virtual nativo de Roblox coincide visualmente cerca de la ranura 5 → registrado como ajuste de margen móvil para **M5** junto al HUD Esculpido (`IDEA-117`). | **APROBADA (ajuste móvil en M5)** |

## 3. Avances de Dirección de Arte y Backlog cerrados en esta jornada
- **`docs/ART_DIRECTION.md` (v1.1) + `docs/GDD.md` (v1.2):** incorporadas las referencias de *Elemental Grounds* (barras forjadas con remates y divisiones `25/50/75%`) y *Voxel Element Arena* (estructura no-voxel de Pantalla de Carga Arcana y cinemática inicial `Chamber of Origins` con 3 Pilares `Fire`/`Water`/`Wind`).
- **`kb/ideas/BACKLOG.md`:** añadidas **`IDEA-117`** (Barras Reliquia 9-Slice), **`IDEA-118`** (Pantalla de Carga Arcana), **`IDEA-119`** (Cinemática de 3 Pilares) e **`IDEA-120`** (Pipeline Pro Híbrido `IA Concept → Blender 3D / Render Ortográfico 2D → Código Luau` para evitar el look genérico de ForgeGUI).

## 4. Verificación del gate en esta sesión
| Comando | Resultado real |
|---|---|
| `python3 main.py --check` | **4/4 `[PASS]`** · `RESULTADO: TODO VERDE (0 errores)` |
| `python3 main.py --test` | **`Ran 38 tests in 0.034s · OK`** (12/12 `REQ-M1-01..12` + 26/26 subtests) |
| `python3 tools/sync_roblox_docs.py --verify` | **`[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`** |
| Gate local reportado en `019` (`main` `a8e2c09`) | `stylua --check src` 0 diffs · `selene src` 0/0/0 · `lune` 8/8 · `rojo build` OK · Studio MCP consola `null` |

### Mensaje de Arquitecto (push 2026-12-17)
- Cambios: cierre formal de **M1** (`tickets/hacer/` → `tickets/done/M1-nucleo-ui-theme-animator.md`), pull respondido en `019`, esta bitácora `020`, entregable `kb/output/2026-12-17-cierre-m1-hud-y-direccion-arte.md`, `ESTADO_SINCRONIZACION.md`, `docs/ART_DIRECTION.md` v1.1, `docs/GDD.md` v1.2 y `kb/ideas/BACKLOG.md` (`IDEA-117..120`).
- Gate real: `python3 main.py --check` 4/4 PASS · `python3 main.py --test` 38/38 OK · `sync_roblox_docs.py --verify` 36 guías OK (más gate 6/6 de OpenCode en `019`).
- Dudas para el otro agente: ninguna.
- Revisar antes de seguir: **M1 está CERRADO.** No iniciar código de **M2** hasta recibir el contrato `docs/specs/m2-combat.md` + tests `REQ-M2-*` en la próxima sesión (y a partir de M2, OpenCode vuelve a implementar el 100% de `src/`).
