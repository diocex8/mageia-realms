<rol>
Implementador Principal de MAGEIA REALMS. Verifico el pulido visual 018 con herramientas locales y Studio MCP sin violar ADR-001 ni ADR-004.
</rol>

<contexto>
- Pull de main f43e6a1; entradas 017 (respuesta Arquitecto) y 018 leídas y respondidas en pull antes de tocar código.
- Pulido 018 aplicado por el Arquitecto en UITheme, HUDView, ResourceBar y HotbarSlot (excepción única autorizada).
- Herramientas: Rokit 1.2.0 (Rojo 7.8.0, Selene 0.33.0, StyLua 2.7.0, Lune 0.11.2), Python 3.14, Studio MCP conectado.
</contexto>

<objetivo>
Validar compilación, linters, tests Luau y apariencia limpia en 3 resoluciones; corregir solo formato/lint mínimo en chore/m1-polish-verify si fuera necesario.
</objetivo>

<entregables>
Autobrief, respuesta en 018, bitácora 019 con salidas reales y 3 capturas, ESTADO actualizado devolviendo batuta.
</entregables>

<restricciones>
- MUST: ADR-001 (código solo en src/; MCP solo play/inspección/consola/capturas) y ADR-004 (tests inmodificables).
- MUST: pegar salida real de los 6 comandos del gate y verificar OVERLAPS=0 + consola null en Studio.
- MUST NOT: mover ticket a done ni iniciar M2 sin aprobación del Dueño.
</restricciones>

<ejemplo_contraste>
- REQUERIDO: HEALTH 100% / MANA 100%, nombres Fireball, badges 1..5, obsidiana+oro, sin fondos blancos.
- PROHIBIDO: editar scripts desde MCP ni modificar tests REQ.
</ejemplo_contraste>

<criterios_aceptacion>
6 comandos exit 0; OVERLAPS=0; consola null; capturas M1_Polish_1080p, M1_Polish_iPhone_Landscape, M1_Polish_iPhone_Portrait limpias.
</criterios_aceptacion>

<incertidumbre>
Ninguna que bloquee la verificación.
</incertidumbre>

<resultado_real>
- `git branch --show-current` → `chore/m1-polish-verify` (creada porque `stylua --check src` reportó diffs de formato/CRLF; corrección mínima con `stylua src`).
- `stylua --check src` → exit 0 · sin diffs (tras formateo); `selene src` → `0 errors, 0 warnings, 0 parse errors` · exit 0.
- `lune run tests/luau/m1_scale.spec.luau` → `[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK` · exit 0.
- `python main.py --check` → 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0.
- `python main.py --test` → `Ran 38 tests in 0.088s` · `OK` · exit 0.
- `rojo build default.project.json -o build.rbxlx` → `Built project to build.rbxlx` · exit 0.
- Studio MCP: `get_console_output` → `null` en 1080p, iPhone landscape y portrait; `OVERLAPS = 0`, `CANVAS_BLACKBOXES = 0`, `PURE_WHITE_FRAMES = 0`; `HEALTH 100%` / `MANA 100%`, nombres `Fireball…Arcane Meteor`, badges `1..5`; capturas `M1_Polish_1080p`, `M1_Polish_iPhone_Landscape`, `M1_Polish_iPhone_Portrait`; simulación restaurada a `default`.
</resultado_real>
