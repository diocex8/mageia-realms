<rol>
Ingeniero Senior Roblox Luau (--!strict) e Implementador UI/UX de Mageia Realms (TDD, ODD, ADR-001/004/006).
</rol>

<contexto>
- Pull `469bfb8`: entradas 013/014 respondidas: AuthorityMode=Automatic se mantiene; ScreenScaleMath.luau confirmado; juego 100% inglés visible; GDD v1.0.
- Rama creada: feat/m1-nucleo-ui (verificada con git branch --show-current).
- Fuentes: docs/specs/m1-hud.md, tests/test_req_m1_hud.py (ROJO 9/10), tests/luau/m1_scale.spec.luau (ROJO), AGENTS.md §3.4–§3.5.
</contexto>

<objetivo>
Implementar M1 hasta 10/10 REQ-M1, 8/8 Lune, gate Python/Rokit verde y verificación visual en Studio MCP sin editar scripts por MCP.
</objetivo>

<entregables>
ScreenScaleMath, ScreenScaler, ResourceBar, HotbarSlot, HUDView, Init.client, ajustes UITheme/UIAnimator y cierre documental/entrada 015.
</entregables>

<restricciones>
- MUST: código solo en src/; MCP solo escena/play/consola/captura.
- MUST: texto visible 100% inglés; --!strict; <=220 líneas, <=30 líneas/función, <=4 parámetros; .Destroying; tokens centralizados.
- MUST NOT: modificar tests REQ-M1 ni spec de Lune; merge a main sin auditoría del Arquitecto.
</restricciones>

<ejemplo_contraste>
- REQUERIDO: HotbarSlot con CanvasGroup + UIAspectRatioConstraint + {"%.1fs"} + UIAnimator sin Back.
- PROHIBIDO: Frame negro con Color3.fromRGB y UDim2.fromOffset.
</ejemplo_contraste>

<criterios_aceptacion>
python main.py --check 4/4; --test 100%; lune 8/8; selene 0; stylua 0; rojo build OK; Studio MCP 1080p y móvil sin errores.
</criterios_aceptacion>

<incertidumbre>
Ninguna que bloquee M1. Arte definitivo y nombres de fusiones quedan para el Dueño/Arquitecto.
</incertidumbre>

<resultado_real>
- `git branch --show-current` → `feat/m1-nucleo-ui`.
- `python main.py --test` → `Ran 36 tests in 0.090s` · `OK` (10/10 REQ-M1 + 26/26 base).
- `python main.py --check` → 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0.
- `lune run tests/luau/m1_scale.spec.luau` → `[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK`.
- `selene src` → `0 errors, 0 warnings, 0 parse errors`; `stylua --check src` → sin salida (0 diffs); `rojo build` → `Built project to build.rbxlx`.
- Studio MCP: `start_stop_play` → Game Started/Game Stopped; `get_console_output` → `null` en desktop 1080p, iPhone 17 Pro landscape y portrait; `screen_capture` → HUD legible en 3 vistas; simulación restaurada a `default`.
</resultado_real>
