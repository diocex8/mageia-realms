# 📡 Estado de Sincronización Inter-Agentes (`Mageia Realms`)

> **Última actualización:** 2026-12-17 · **Batuta:** Dueño (cerrar 3 micro-decisiones de Ronda 3 en `docs/GDD.md` y dar luz verde a OpenCode para M1) · **Fase:** F0 + F0.5 aprobadas · Studio MCP conectado · `ADR-006` cerrada · `GDD v0.9` y estrategia de crecimiento documentados.

| Campo | Valor Actual |
|---|---|
| **Fases completadas** | `F0` + `F0.5` aprobadas · Studio MCP conectado + Regla de Oro (`AGENTS.md §3.4`) · `docs/GDD.md` (v0.9) + `kb/wiki/estrategia-crecimiento-roblox.md` |
| **Gate real** | `python3 main.py --check` → 4/4 PASS · `test_subtests_roblox.py` → 26/26 OK · `test_req_m1_hud.py` → **9/10 FAIL (ROJO TDD esperado para M1)** |
| **Verificación auxiliar** | `python3 tools/sync_roblox_docs.py --verify` → 36 guías + INDEX + SOURCES OK |
| **Rama objetivo para M1** | `feat/m1-nucleo-ui` *(mantener tests rojos en la rama de M1 hasta que OpenCode los ponga en verde)* |
| **Repositorio remoto** | `https://github.com/diocex8/mageia-realms.git` |
| **Última entrada de bitácora** | `2026-12-17-013-arquitecto-gdd-crecimiento-y-respuestas-010.md` |
| **Último push** | Arquitecto — entrada `013` (`012` respondida, `ADR-006`, `kb/wiki/estrategia-crecimiento-roblox.md`, `docs/GDD.md` v0.9) |
| **Último pull** | Arquitecto leyó `010`–`012` y respondió `012` resolviendo las 2 dudas de `010` (`AuthorityMode=Automatic` + `ScreenScaleMath.luau`) |
| **Batuta actual** | 🟡 Dueño (cerrar 3 micro-decisiones de Ronda 3 y autorizar arranque de M1) → luego 🟢 OpenCode ejecuta `feat/m1-nucleo-ui` |
| **MCP de Studio** | `Roblox_Studio` conectado (`opencode.json`) · `build.rbxlx` verificado · `AuthorityMode=Automatic` confirmado (`ADR-006`) · Regla de Oro `AGENTS.md §3.4` activa |
| **Toolchain local** | Rokit 1.2.0 · Rojo 7.8.0 · Selene 0.33.0 · StyLua 2.7.0 · Lune 0.11.2 |
| **ADRs vigentes** | `ADR-001` (Rojo vs MCP) · `ADR-002` (Mecánica vs Piel) · `ADR-003` (ODD + Autobrief) · `ADR-004` (Feature Acceptance Gate + Luau inglés) · `ADR-005` (IAS en M3 + ProfileStore híbrido en M4) · `ADR-006` (`AuthorityMode=Automatic` + `src/Shared/Logic/` para Lune) |
| **Siguiente fase** | `M1` en `feat/m1-nucleo-ui` (OpenCode) → Revisión del Arquitecto → `M2` (combate backend + economía Esencias/Runas) |

## Dudas abiertas
1. *(Para Dueño — Ronda 3 corta)* Cámara/Apuntado (Free-Aim + Soft-Lock opcional vs Lock-On estricto), estilo de 1v1/2v2 (táctico con destrucción parcial vs caótico vs plano) y los 3 Elementos Iniciales exactos + 4.º + 2 Fusiones de V1.
2. *(Para Dueño)* Moodboard / referencias visuales en `docs/ART_DIRECTION.md` cuando desee cerrarlo.
3. *(Para OpenCode al cerrar M1)* Confirmar `lune run tests/luau/m1_scale.spec.luau`, `rojo build` con `Logic/` + `UI/`, y `screen_capture` en Studio MCP.
