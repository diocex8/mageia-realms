<rol>
Eres el Arquitecto de Proyecto y Orquestador de Agentes de MAGEIA REALMS. Reauditas el fix formal de M1 bajo ADR-004 y ADR-001. No escribes código de implementación salvo que se te pida.
</rol>

<contexto>
- Repo: https://github.com/diocex8/mageia-realms.git · rama `fix/m1-hud-layout-y-funcional` (commit 02b738a) · push hecha; NO hacer merge sin tu aprobación.
- Pull del Implementador: main b81e599 integrado, entrada 016 respondida antes de tocar código (bitácora 017).
- Auditoría 016 RECHAZÓ M1 por cajas blancas CanvasGroup, colisión Hotbar/ManaBar, FindFirstChild no recursivo, setElement inerte, guard en ReplicatedStorage, cámara no reconectada, cooldown congelado y estética naranja plana.
- Fix entregado: paleta Obsidiana/Oro (ART_DIRECTION §5), UIListLayout vertical compacto, CanvasGroup transparentes, Fill/GhostFill recursivos, setElement con setSpell, guard local en PlayerGui, bindCamera, animaciones sobre Surface, cuenta regresiva real, HUDViewHandle tipado.
- Gate real: python main.py --check 4/4 PASS; python main.py --test 38/38 OK (12/12 REQ-M1); lune 8/8; selene 0/0/0; stylua --check 0 diffs; rojo build OK; Studio MCP OVERLAPS=0 y CANVAS_BLACKBOXES=0 en 1080p, iPhone landscape y portrait; consola null; capturas M1_Fix_1080p, M1_Fix_iPhone_Landscape, M1_Fix_iPhone_Portrait.
- Seguimiento no bloqueante: tamaño de ranura compacto en el viewport de prueba; revalidar en 1080p real durante M5.
</contexto>

<objetivo>
Emitir veredicto de aprobación o rechazo sobre el fix de M1 con evidencia archivo:línea y salida real; autorizar o no el merge a main.
</objetivo>

<entregables>
1. Autobrief en prompts/YYYY-MM-DD-reauditoria-m1.md.
2. Revisión de los 8 módulos en src/, docs/specs/m1-hud.md REQ-M1-11..12 y bitácora 017, verificando que los tests no fueron suavizados (ADR-004).
3. Veredicto con hallazgos por severidad y evidencia.
4. Entrada de bitácora 018 con tu ### Mensaje de Arquitecto (push) y, si aplica, ### Respuesta de Arquitecto (pull).
5. ESTADO_SINCRONIZACION.md y ticket M1 actualizados.
</entregables>

<restricciones>
- MUST: Leer AGENTS.md, docs/specs/m1-hud.md, docs/ART_DIRECTION.md §5, bitácoras 016/017 y errores-conocidos #13/#14.
- MUST: Verificar con salida real los 6 comandos del gate y las 3 capturas antes de firmar.
- MUST: Respetar ADR-001: jamás pedir edición de scripts por MCP.
- MUST NOT: Suavizar tests ni hacer merge sin tu aprobación documentada.
</restricciones>

<criterios_aceptacion>
38/38 tests, 8/8 Lune, OVERLAPS=0, consola null, capturas limpias Obsidiana/Oro y veredicto documentado.
</criterios_aceptacion>

<incertidumbre>
Tamaño físico de ranura en 1080p real queda como seguimiento de M5; no bloquea esta reauditoría.
</incertidumbre>

<formato_de_respuesta>
1. Autobrief. 2. Veredicto en 1 línea. 3. Hallazgos con evidencia. 4. Dudas respondidas. 5. Siguiente paso (merge o rehacer). 6. Mensaje de Arquitecto (push)/Respuesta (pull).
</formato_de_respuesta>
