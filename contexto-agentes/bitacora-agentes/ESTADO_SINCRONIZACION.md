# 📡 Estado de Sincronización Inter-Agentes (`Mageia Realms`)

> **Última actualización:** 2026-12-18 · **Fase Activa:** 🟡 **`M6.5` — Pulido e Integración Jugable M1–M6** (`tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`) antes de iniciar `M7` · **3D V1 (`18/18` Mesh VFX):** ✅ **COMPLETO Y APROBADO (`026`/`031`/`035`)**.

| Campo | Valor Actual |
|---|---|
| **Fases base (`src/` + tests)** | `F0` + `F0.5` + `M1`..`M6` con arquitectura y tests verdes (`88/88` Python, `60/60` Lune), pero con huecos reales de integración jugable/gráfica consolidados en **`M6.5`**. |
| **Fixes de cierre hoy (18-Dic)** | `default.project.json` con `Baseplate` `512×512` + `SpawnLocation`; `ModalKit` (`ClickShield` + `Surface` `TextButton`) + `RuneForgeModal` migrado a `ModalKit.createShell` (0 click-through en Shop ni esquinas); recarga de Maná 5 Hz + animación líquida; bloqueo total de combate/recarga en estado muerto y reset en respawn; **barrido de cooldown deduplicado + `serverNow` + `SpellName` atenuado** (0 saltos cada `0.20 s`). |
| **Dirección UI/Lobby aprobada (18-Dic)** | Documentadas `IDEA-131..135` en `BACKLOG.md`, `ART_DIRECTION.md §5.5`, `UI_UX_GUIDE.md §10`, `GDD.md §3.1`, `PLANNING.md` y tickets `M6.5`/`M8`: **Menú Principal Horizontal tipo *Shindo Life*** (separado del PvP), **Libro Vivo del Grimorio** (animación elemental + futuras Estrellas/Sellos por forma y color), **evolución visual de nivel `Lv. 1→50`**, **tipografía arcana dibujada**, **iconografía 100% personalizada** (0 rombos `◆`) y **rediseño espaciado de `EconomyDockView`**. |
| **Mesh VFX V1 (`18/18`)** | ✅ **COMPLETO Y APROBADO (`026`/`031`/`035`)** — pendientes de subir a Roblox Creator Dashboard (`AssetManifest.luau`). |
| **Errores Conocidos** | `kb/wiki/errores-conocidos.md` actualizado hasta **`#29`** (`ClickShield`/`TextButton`, estado muerto/respawn, barrido de cooldown deduplicado). |
| **Gate actual en disco** | `python3 main.py --check` **`4/4 [PASS]`** · `python3 main.py --test` **`88/88 OK`**. |
| **Plan para retomar mañana** | Ejecutar **`M6.5`** por bloques verificables: (1) Movilidad real (`M1`, `Evasive`, `Air Mana-Step`, `Slide`, `Dash`, `Soft-Lock`) + Dummy físico/Dojo, (2) Progresión conectada (`SelectElementRequest`, Mix-and-Match, XP/Ramas Maestría, Drops, Quests, Surge Boons), (3) **Refactor UI/Lobby Horizontal tipo *Shindo Life*** + Libro del Grimorio + niveles escalables + tipografía arcana + Economy Dock espaciado + iconos/VFX/SFX reales (`AssetManifest`). Luego **`M7`** y **`M8`**. |

## Pendientes del Dueño
1. Subir los **6 PNGs UI v1.1** (`assets_src/exports/`) y los **18 `.fbx` VFX V1** (`assets_src/exports/vfx/`) + SFX elegidos a Roblox Creator Dashboard para reemplazar `"rbxassetid://0"` en `AssetManifest.luau`.
2. Aprobar el **icono maestro Style Lock *Hades*** y la **tipografía/wordmark arcana** al llegar al Bloque 3 de `M6.5` para generar todo el set (7 elementos, 35 hechizos, 3 ramas, 4 rarezas, 5 monedas).
3. Validar en Play Solo el fix de cooldown + Baseplate + modales antes de arrancar el Bloque 1 de `M6.5`.
