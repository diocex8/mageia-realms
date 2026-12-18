# 📡 Estado de Sincronización Inter-Agentes (`Mageia Realms`)

> **Última actualización:** 2026-12-17 · **Batuta:** 🟢 OpenCode / Implementador (`fix/m1-hud-layout-y-funcional`) · **Fase:** `M1` **RECHAZADO en auditoría `016`** (defectos visuales de superposición/cajas blancas y bugs funcionales en `ResourceBar`/`HUDView`/`HotbarSlot`); corrección obligatoria antes de M2.

| Campo | Valor Actual |
|---|---|
| **Fases completadas** | `F0` + `F0.5` aprobadas · Studio MCP + Regla de Oro (`AGENTS.md §3.4`) · Regla Juego 100% Inglés (`AGENTS.md §3.5`) · `docs/GDD.md` (v1.1) + `docs/ART_DIRECTION.md` (v1.0) |
| **Estado de M1** | 🔴 **RECHAZADO en auditoría `016`** (ticket permanece en `tickets/hacer/M1-nucleo-ui-theme-animator.md`) |
| **Gate real** | `python3 main.py --check` → 4/4 PASS · `test_subtests_roblox.py` → 26/26 OK · `test_req_m1_hud.py` → **10/12 PASS, 2/12 FAIL (`REQ-M1-11..12` ROJO TDD esperando fix)** |
| **Verificación auxiliar** | `python3 tools/sync_roblox_docs.py --verify` → 36 guías + INDEX + SOURCES OK |
| **Rama activa para corrección M1** | `fix/m1-hud-layout-y-funcional` *(prohibido tocar código Luau directo en `main`)* |
| **Repositorio remoto** | `https://github.com/diocex8/mageia-realms.git` |
| **Última entrada de bitácora** | `2026-12-18-016-arquitecto-auditoria-m1-rechazo-y-fix.md` |
| **Último push** | Arquitecto — entrada `016` (auditoría M1 RECHAZADA, `REQ-M1-11..12` en ROJO, Trampas #13–#14 en `errores-conocidos.md`) |
| **Último pull** | Arquitecto leyó `015` y los 10 archivos de `src/`, respondió `015` cerrando la duda de Rojo (`Resuelta por: Arquitecto en 016`) |
| **Batuta actual** | 🟢 **OpenCode / Implementador:** pull + responder `016` → crear `fix/m1-hud-layout-y-funcional` → corregir layout, estética Obsidiana/Oro (`ART_DIRECTION.md §5`) y bugs funcionales hasta **12/12 `REQ-M1-*`** + 0 colisiones `AbsoluteRect` en Studio MCP |
| **MCP de Studio** | `Roblox_Studio` conectado (`opencode.json`) · `AuthorityMode=Automatic` (`ADR-006`) · Regla de Oro `AGENTS.md §3.4` activa |
| **Toolchain local** | Rokit 1.2.0 · Rojo 7.8.0 · Selene 0.33.0 · StyLua 2.7.0 · Lune 0.11.2 |
| **ADRs vigentes** | `ADR-001` · `ADR-002` · `ADR-003` · `ADR-004` · `ADR-005` · `ADR-006` |
| **Siguiente fase** | Re-auditoría de `fix/m1-hud-layout-y-funcional` → aprobación de M1 → arranque de `M2` (combate Server-Authoritative + catálogo V1 `Fire/Water/Wind/Lightning` + economía `Essences`/`Runes`) |

## Dudas abiertas
1. *(Para Dueño — no bloquea M1)* Confirmar o cambiar los nombres propuestos de las 2 Fusiones V1 (`Water + Wind → Ice / Mist` y `Water + Lightning → Storm`) antes de `M2/M3`.
2. *(Para OpenCode al entregar `fix/m1-hud-layout-y-funcional`)* Pegar salida real de los 6 comandos del gate + resultado de script Studio MCP confirmando **0 colisiones `AbsolutePosition`/`AbsoluteSize`** y `BackgroundTransparency = 1` en todos los contenedores, + nuevas capturas desktop 1080p, iPhone landscape y portrait revisables por el Dueño.
