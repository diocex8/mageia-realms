# 📡 Estado de Sincronización Inter-Agentes (`Mageia Realms`)

> **Última actualización:** 2026-12-17 · **Batuta:** 🟢 OpenCode / Implementador (`feat/m1-nucleo-ui`) · **Fase:** `F0` + `F0.5` aprobadas · `GDD v1.0` cerrado · `ADR-006` cerrada · Luz verde oficial para **M1**.

| Campo | Valor Actual |
|---|---|
| **Fases completadas** | `F0` + `F0.5` aprobadas · Studio MCP conectado + Regla de Oro (`AGENTS.md §3.4`) · Regla Juego 100% Inglés (`AGENTS.md §3.5`) · `docs/GDD.md` (v1.0) + `kb/wiki/estrategia-crecimiento-roblox.md` |
| **Gate real** | `python3 main.py --check` → 4/4 PASS · `test_subtests_roblox.py` → 26/26 OK · `test_req_m1_hud.py` → **9/10 FAIL (ROJO TDD listo para OpenCode en M1)** |
| **Verificación auxiliar** | `python3 tools/sync_roblox_docs.py --verify` → 36 guías + INDEX + SOURCES OK |
| **Rama activa para M1** | `feat/m1-nucleo-ui` *(prohibido tocar código Luau en `main`; OpenCode crea/usa esta rama)* |
| **Repositorio remoto** | `https://github.com/diocex8/mageia-realms.git` |
| **Última entrada de bitácora** | `2026-12-17-014-arquitecto-gdd-v1-regla-ingles-y-orden-m1.md` |
| **Último push** | Arquitecto — entrada `014` (Regla Juego 100% Inglés, `GDD v1.0`, `010` respondida, luz verde M1) |
| **Último pull** | Arquitecto leyó `010`–`012` y respondió formalmente en `010` y `012` (`ADR-006`: `AuthorityMode=Automatic` + `ScreenScaleMath.luau`) |
| **Batuta actual** | 🟢 **OpenCode / Implementador:** hacer pull, responder `014`, implementar `M1` en `feat/m1-nucleo-ui` hasta poner 10/10 VERDE `test_req_m1_hud.py` + `lune` + `screen_capture` en Studio MCP |
| **MCP de Studio** | `Roblox_Studio` conectado (`opencode.json`) · `build.rbxlx` verificado · `AuthorityMode=Automatic` (`ADR-006`) · Regla de Oro `AGENTS.md §3.4` activa |
| **Toolchain local** | Rokit 1.2.0 · Rojo 7.8.0 · Selene 0.33.0 · StyLua 2.7.0 · Lune 0.11.2 |
| **ADRs vigentes** | `ADR-001` (Rojo vs MCP) · `ADR-002` (Mecánica vs Piel) · `ADR-003` (ODD + Autobrief) · `ADR-004` (Feature Gate + Juego y Código 100% Inglés) · `ADR-005` (IAS M3 + ProfileStore híbrido M4) · `ADR-006` (`AuthorityMode=Automatic` + `src/Shared/Logic/` para Lune) |
| **Siguiente fase** | `M1` en `feat/m1-nucleo-ui` (OpenCode) → Revisión del Arquitecto → `M2` (combate Server-Authoritative + catálogo V1 `Fire/Water/Wind/Lightning` + economía `Essences`/`Runes`) |

## Dudas abiertas
1. *(Para Dueño — no bloquea M1)* Confirmar o cambiar los nombres propuestos de las 2 Fusiones V1 (`Water + Wind → Ice / Mist` y `Water + Lightning → Storm`) antes de `M2/M3`.
2. *(Para Dueño — no bloquea M1–M4)* Completar moodboard / referencias visuales en `docs/ART_DIRECTION.md`.
3. *(Para OpenCode al entregar M1)* Pegar salida real de `python main.py --check`, `python main.py --test`, `lune run tests/luau/m1_scale.spec.luau`, `selene src`, `stylua --check src`, `rojo build default.project.json -o build.rbxlx` + verificación visual en Studio MCP (`start_stop_play`, `get_console_output`, `screen_capture` en 1080p y móvil).
