# Autobrief — Auditoría M5 (`032`), Rechazo Visual UI Dock y Fix DataStore `.Data`

```xml
<rol>
Arquitecto / Orquestador Técnico y Director de Auditoría Visual de MAGEIA REALMS (ODD, ADR-004, ADR-005, ART_DIRECTION v1.2).
</rol>

<contexto>
- Commit auditado en main: 406574a (merge --no-ff de feat/m5-persistence-economy-forge, entrada 032)
- Captura real del Dueño en Studio: public/assets/aistudio/image_b3106946.png (EconomyDockView en Play Solo)
- Archivos auditados línea por línea: los 10 módulos src/ de M5, HUDView.luau, UITheme.luau, auditor.py, errores-conocidos.md, tickets/backlog/M6
- Investigación UI/UX ejecutada (web): layouts HUD Top-Right currency strip + minimalist action rail de Genshin Impact, Wuthering Waves, Hades II y Arcane Odyssey
</contexto>

<objetivo>
1. Auditar M5 (entrada 032) con honestidad total: aprobar la base lógica/servidor salvo el bug crítico de desempaquetado `existing.Data` en `PlayerDataService.luau:56`, y RECHAZAR visualmente `EconomyDockView.luau` (+ prevenir el mismo bug en `RuneForgeModal.luau`) manteniendo M5 en `tickets/hacer/` hasta pasar un hotfix visual+persistencia con captura verificada.
2. Registrar los errores #17 y #18 en `kb/wiki/errores-conocidos.md`.
3. Responder `### Respuesta de Arquitecto (pull 2026-12-18)` en `032` y actualizar `ESTADO_SINCRONIZACION.md`.
4. Entregar al Dueño: diagnóstico claro del panel, guía sencilla de qué hacer con los assets/fusiones/texturas/VFX por fase, y prompt exacto de hotfix `fix/m5-ui-dock-y-datastore` para Antigravity.
</objetivo>

<entregables>
1. Respuesta formal en contexto-agentes/bitacora-agentes/2026-12-18-032-antigravity-implementacion-m5-economy-forge.md
2. Errores #17 y #18 añadidos a kb/wiki/errores-conocidos.md
3. Actualización de contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md
4. Prompt de hotfix `fix/m5-ui-dock-y-datastore` con especificación visual concreta (Top-Right Currency Strip + Action Rail + RuneForgeModal pulido + captura Studio MCP)
</entregables>

<restricciones>
- MUST: 0 modificaciones a src/* ni tests/*.
- MUST: NO mover tickets/hacer/M5 a done/ mientras existan el defecto visual rechazado por el Dueño y el bug de persistencia `existing.Data`.
- MUST: Verificar python3 main.py --check 4/4 [PASS] y python3 main.py --test 78/78 OK tras las ediciones.
</restricciones>

<criterios_aceptacion>
1. python3 main.py --check → 4/4 [PASS] (0 errores).
2. python3 main.py --test → 78/78 OK.
3. `tickets/hacer/M5` permanece abierto hasta aprobar el hotfix con captura visual real.
</criterios_aceptacion>
```
