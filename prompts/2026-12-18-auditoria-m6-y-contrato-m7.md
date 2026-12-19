<rol>
Arquitecto / Orquestador de `Mageia Realms`: auditor técnico y visual de la Fase `M6`, dueño de los contratos ODD/TDD y de la suites inmutables (`ADR-004`). No implementes `src/`: verifica, decide y emite el siguiente contrato.
</rol>

<contexto>
- Proyecto: `Mageia Realms` — Arena Elemental Server-Authoritative (Luau `--!strict` + Rojo + Studio MCP).
- Estado Git: `main` en `35bde2d` (merge `--no-ff` de `feat/m6-catalog-mastery-fusion`, `a29ae64`) y track 3D `feat/m6-vfx-fusions-blender` ya integrado en `dcf1b3c`.
- Contrato cerrado a auditar: `docs/specs/m6-catalog-mastery-fusion.md` (`REQ-M6-01..10`), suites inmutables `tests/test_req_m6_catalog.py` y `tests/luau/m6_catalog_mastery.spec.luau`.
- Bitácoras a auditar: `contexto-agentes/bitacora-agentes/2026-12-18-035-antigravity-vfx-fusions-meshes.md` (6 Mesh VFX `Ice`/`Mist` ×3 + `Storm` ×3) y `2026-12-18-036-opencode-implementacion-m6-catalog-fusion.md` (`src/` M6).
- Evidencia visual: `assets_src/exports/preview_m6_grimoire_fusion.png` (`290,957 B`, ambos modales en Play Solo) y `assets_src/exports/vfx/preview_vfx_fusions_v1.png` (`1600×900`, B&W vs color).
- Fuentes vivas: `PLANNING.md` (v2.2, `F0→M9`, M6 marcado `DONE`), `docs/GDD.md` v1.3, `docs/ART_DIRECTION.md` v1.2, `kb/ideas/BACKLOG.md` (hasta `IDEA-130`), `kb/wiki/errores-conocidos.md` (`#17`–`#22`), `ESTADO_SINCRONIZACION.md`.
- Servicios DataModel involucrados: `ReplicatedStorage/Shared` y `Remotes` (19), `ServerScriptService/Server` (`MasteryService`, `FusionService`), `StarterPlayerScripts/Client/UI` (`GrimoireModal`, `FusionAltarModal`, `ModalKit`, `EconomyDockView`), `assets_src/` (Blender 3.6 LTS).
- Salida real del gate reportada por el implementador (recontrástala tú):

```text
stylua --check src tests/luau/       → 0 diffs
selene src/                          → 0 errors / 0 warnings / 0 parse errors
Lune M1..M6                          → 8+10+10+10+10+12 = 60/60
python main.py --check               → 4/4 [PASS] · Paridad OK: 35 hechizos, 7 elementos, 4 catálogos congelados
python main.py --test                → Ran 88 tests ... OK
rojo build default.project.json      → 0 errores
Studio MCP Play Solo                 → consola null · REMOTE_COUNT=19 · requests M6 disparados desde Client
```

- Límite honesto declarado en `036`: `execute_luau` en `Server` usa caché de `require` propia, por lo que no se pudo leer el perfil vivo de `PlayerDataService` para confirmar un desbloqueo **exitoso**; sí se verificó rechazo correcto con el perfil por defecto, 19 remotes y consola vacía.
- Numeración: `035` fue usada por Antigravity (3D); el cierre `src/` se documentó en `036`.
</contexto>

<objetivo>
Auditar `035` + `036` y dejar `M6` formalmente `CERRADO` (ticket en `tickets/done/`, `kb/output/` y `ESTADO_SINCRONIZACION.md` actualizados), emitiendo a continuación el contrato ODD/TDD de `M7` en estado ROJO con suites ejecutables que fallen por ausencia de implementación, no por errores de sintaxis.
</objetivo>

<entregables>
1. `contexto-agentes/bitacora-agentes/2026-12-18-NNN-arquitecto-auditoria-m6-y-contrato-m7.md` con: veredicto por `REQ-M6-01..10`, respuesta de pull en `035` y `036` (dudas marcadas `Resuelta por: ...`), salida real de los comandos y decisiones con alternativas descartadas.
2. `kb/output/2026-12-18-auditoria-m6-y-contrato-m7.md` (acta de cierre de M6 + delegates de M7).
3. `docs/specs/m7-world-onboarding-events-social.md`: contrato ODD con `REQ-M7-01..10`, outputs observables, presupuestos numéricos y ADRs aplicables (`M7`: *Continental Valley*, `Chamber of Origins` 3 Pilares, onboarding < 30 s, eventos cada 6–8 min + World Bosses por contribución de daño, Corona 3D de racha, `Party/Squad` `+15% Essences`, Ranked `1v1/2v2` sin Surge Boons ni P2W).
4. `tests/test_req_m7_world.py` y `tests/luau/m7_world.spec.luau` — ROJO esperado (`9–10 FAIL` por módulos ausentes; los tests de presencia de spec/suite pueden pasar).
5. `tickets/backlog/M7-...md` → `tickets/hacer/` con `spec`, `tests_adr004`, `lune_spec` y entregables `src/` + `assets_src/` separados.
6. `PLANNING.md` y `ESTADO_SINCRONIZACION.md` actualizados: `M6 DONE` y batuta 🟠 hacia implementadores de `M7`.
</entregables>

<restricciones>
- MUST: auditar con comandos reales y pegar la salida; no aceptar "debería estar verde" ni el reporte del implementador como evidencia.
- MUST: `ADR-004` — las suites M6 son inmutables; si un test falla, se corrige `src/`, nunca se suaviza el test. Como autor de M7, escribe sus tests ANTES de que exista la implementación y guárdalos en ROJO.
- MUST: `AGENTS.md §5.5` — Auditoría de Cobertura de Fase antes de abrir M7: contrastar el ticket contra `GDD.md`, `ART_DIRECTION.md`, `PLANNING.md` y `kb/ideas/BACKLOG.md` (`IDEA-123`, `IDEA-125`, `IDEA-127`, `IDEA-128`); si falta algo acordado, actualiza el ticket/roadmap en el mismo turno.
- MUST: `ADR-001` — el código Luau vive en `src/`; USA Studio MCP solo para Play Solo, consola, `execute_luau` de inspección y `screen_capture`. Prohibido crear/editar scripts dentro del DataModel vía MCP.
- MUST: `ADR-004` idioma — todo texto in-game 100% inglés; documentación y bitácoras en español.
- MUST: respeta los hallazgos `#17`–`#22` del wiki: gradiente en `Frame("Surface")` nunca bajo `CanvasGroup`, radios de modal en píxeles, `existing.Data`, IDs literales en catálogos, bloques `if/end` (no inline), y el límite de `screen_capture` sin archivo en disco.
- MUST: revisar la duda abierta `#4` de `ESTADO_SINCRONIZACION.md` y pronunciarte: ¿aceptas la evidencia visual pese al límite de `execute_luau` sobre el perfil vivo? Márcala resuelta solo si tú (no el implementador) la cierras.
- SHOULD: verificar en Studio MCP que los 19 remotes existen y que `MasteryStateSync`/`FusionStateSync` entregan payloads válidos; si no puedes confirmar el desbloqueo exitoso por la caché de `require`, declara el límite en vez de inferir éxito.
- MUST NOT: editar `src/*.luau`, `tests/test_req_m6_catalog.py`, `tests/luau/m6_catalog_mastery.spec.luau` ni assets 3D en esta auditoría.
- MUST NOT: usar `TweenService`/`ParticleEmitter` en servidor, `InvokeClient`, `DataStoreService` fuera de `PlayerDataService`, ni `Color3`/`Enum.Font`/`UDim2.fromOffset` literales en UI.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO (M7): `Workspace` con zonas de spawn/Dojo y prefabs bajo `ReplicatedStorage/Assets/VFX` documentados en `src/Shared/AssetManifest.luau`; eventos de mundo calculados en servidor y replicados por `UnreliableRemoteEvent` a `VFXController`/`AudioController` en cliente; modales y HUD con `UITheme` + `UIAnimator.bindInteractiveButton`.
- ANTI-PATRÓN PROHIBIDO: lógica de eventos o boss en `LocalScript` decidiendo recompensas; `RemoteFunction:InvokeClient` para pedir estado al cliente; `CanvasGroup` con `UIGradient` hijo directo (caja negra, Error `#19`); recompensas por `Touched` en partes con network ownership del cliente.
</ejemplo_contraste>

<criterios_aceptacion>
1. Veredicto explícito por cada `REQ-M6-01..10` con archivo/ruta y salida real que lo respalda; `M6 → DONE` con ticket, `kb/output` y `ESTADO_SINCRONIZACION` coherentes.
2. Contrato M7 en ROJO verificable: `python main.py --test` muestra los fallos esperados y `python main.py --check` sigue en `4/4 [PASS]`; ejecuta `lune run tests/luau/m7_world.spec.luau` y pega el error de módulo ausente.
3. Auditoría de Cobertura de Fase documentada: cada sistema de M7 citado en `GDD.md`/`ART_DIRECTION.md`/`BACKLOG.md` aparece en el ticket o se explica su diferimiento.
4. Reporte final en este orden: Qué cambió → Por qué → Alternativas descartadas → Salida real del gate → Dudas abiertas y quién debe resolverlas.
5. Dudas resueltas marcadas `Resuelta por: <agente> en <entrada>`; las que sigan abiertas permanecen con su dueño (Dueño/Arquitecto/implementador), sin cierre unilateral.
</criterios_aceptacion>

<incertidumbre>
- Si `GDD.md` o `ART_DIRECTION.md` no definen un número/umbral para M7 (p. ej. duración de eventos, tamano de squad, TTK de bosses), detente y pregúntalo al Dueño o decláralo como supuesto explícito en el contrato; no inventes valores mágicos.
- Los nombres de las fusiones V1 (`Ice`/`Mist`/`Storm`) ya están ratificados en el contrato M6; no los reabras salvo petición del Dueño.
- La subida de los 18 `.fbx` y PNGs al Creator Dashboard sigue pendiente del Dueño (`rbxassetid://0` en `AssetManifest.luau`); no bloquea el cierre de M6 pero debe quedar registrada.
</incertidumbre>
