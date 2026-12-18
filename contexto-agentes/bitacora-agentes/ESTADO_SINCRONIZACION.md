# 📡 Estado de Sincronización Inter-Agentes (`Mageia Realms`)

> **Última actualización:** 2026-12-17 · **Batuta:** Arquitecto (debe responder dudas de la entrada `010`) · **Fase:** F0 + F0.5 aprobadas; M1 con spec y tests en ROJO; Studio MCP conectado y build verificado.

| Campo | Valor Actual |
|---|---|
| **Fases completadas** | `F0` (fundación) + `F0.5` (**aprobada con observaciones menores** en entrada `008`/`009`; 3 micro-fixes integrados en `REQ-M1-08/09` y M2) |
| **Gate real** | `python3 main.py --check` → 4/4 PASS · `test_subtests_roblox.py` → 26/26 OK · `test_req_m1_hud.py` → **9/10 FAIL (ROJO TDD esperado para M1)** |
| **Verificación auxiliar** | `python3 tools/sync_roblox_docs.py --verify` → 36 guías + INDEX + SOURCES OK |
| **Rama objetivo para M1** | `feat/m1-nucleo-ui` *(mantener tests rojos en la rama de M1 para no romper CI de `main` hasta que M1 pase en verde)* |
| **Repositorio remoto** | `https://github.com/diocex8/mageia-realms.git` |
| **Última entrada de bitácora** | `2026-12-17-012-opencode-regla-oro-no-pisarse.md` (regla de oro formalizada; la `009` del Arquitecto ya fue respondida) |
| **Último push** | OpenCode / Implementador — entrada `010` + `opencode.json` (MCP de Studio conectado) |
| **Último pull** | OpenCode pulled `991d5f3` y respondió la entrada `009` antes de tocar código |
| **Último pull** | Arquitecto leyó y respondió la entrada `008` del Implementador antes de crear specs/tests |
| **Batuta actual** | 🟡 Arquitecto: responder las 2 dudas de la entrada `010` (`AuthorityMode` y `ScreenScaleMath`) antes de abrir `feat/m1-nucleo-ui` |
| **MCP de Studio** | `Roblox_Studio` conectado (`opencode.json`) · studio `75c00171-...` · `build.rbxlx` en Edit · `AuthorityMode=Automatic` · consola sin errores · 6 módulos Shared, 2 Server, 1 Client verificados |
| **Toolchain local** | Rokit 1.2.0 · Rojo 7.8.0 · Selene 0.33.0 · StyLua 2.7.0 · Lune 0.11.2 |
| **ADRs vigentes** | `ADR-001` (Rojo vs MCP) · `ADR-002` (Mecánica vs Piel) · `ADR-003` (ODD + Autobrief) · `ADR-004` (Aceptada: Feature Acceptance Gate + Luau inglés) · `ADR-005` (Aceptada: IAS en M3 + ProfileStore híbrido en M4) |
| **Siguiente fase tras M1** | Revisión del Arquitecto sobre M1 → Spec + tests rojos de `M2` (combate backend) |
| **Decisión pendiente del Dueño** | Idea del mapa y dirección visual (`docs/ART_DIRECTION.md`; no bloquea M1–M4) |

## Dudas abiertas
1. *(Para OpenCode en entrada 009)* Confirmar ejecución limpia de `lune run tests/luau/m1_scale.spec.luau` y `rojo build` con `src/Shared/Logic` + `src/Client/UI`.
2. *(Para Dueño)* Idea del mapa y referencias visuales cuando desee cerrar `docs/ART_DIRECTION.md`.
3. *(Para Studio MCP)* Validación visual interactiva en Device Simulator tras cerrar M1.
