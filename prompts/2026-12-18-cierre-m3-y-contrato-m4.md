# Autobrief — Cierre Formal de M3 (`026` + `027`) y Emisión del Contrato ODD/TDD de M4

## ROL
Arquitecto / Orquestador Técnico de `Mageia Realms`.

## CONTEXTO
- Archivos leídos: `contexto-agentes/bitacora-agentes/2026-12-18-026-antigravity-m3-vfx-meshes.md`, `2026-12-18-027-antigravity-implementacion-m3-vertical-slice.md`, los 7 módulos Luau de M3 en `src/`, `src/Shared/AssetManifest.luau`, `src/Shared/SpellDefinitions.luau`, `src/Client/UI/{ResourceBar,HotbarSlot,HUDView}.luau`, `tickets/hacer/M3-vertical-slice-dos-elementos.md`, `tickets/backlog/M4-combate-balance-y-hud-v1-1.md`, `PLANNING.md` v2.2.
- Gate M3 verificado localmente: `python3 main.py --check` (`4/4 [PASS]`), `python3 main.py --test` (`58/58 OK`), más gate Studio/Rokit verificado en `027` (`stylua` 0, `selene` 0/0/0, `lune` `28/28`, `rojo build` 0, Play Solo consola `null`) y pack 3D `026` aprobado (`4,120 / 12,000` tris).

## OBJETIVO
1. Responder `### Respuesta de Arquitecto (pull 2026-12-18)` en `027` y cerrar formalmente **M3** (`tickets/hacer/M3` → `tickets/done/M3` + entregable `kb/output/2026-12-18-cierre-m3-vertical-slice.md`).
2. Emitir el contrato ODD/TDD completo de **M4** (`docs/specs/m4-combat-balance-hud.md`, `tests/test_req_m4_combat_hud.py` en estado ROJO ADR-004, `tests/luau/m4_balance.spec.luau`), mover `tickets/backlog/M4` → `tickets/hacer/M4`, actualizar `PLANNING.md`, `ESTADO_SINCRONIZACION.md` y registrar bitácora `028`.
3. Entregar al Dueño los 2 prompts listos de la nueva iteración: (1) Código `src/` de **M4** (`feat/m4-combat-balance-hud`) y (2) Bloque 3D Blender paralelo de **6 Mesh VFX `Water` + `Wind`** (`feat/m6-vfx-water-wind-blender`).

## ENTREGABLES
1. `contexto-agentes/bitacora-agentes/2026-12-18-027-antigravity-implementacion-m3-vertical-slice.md` (sección pull).
2. `tickets/done/M3-vertical-slice-dos-elementos.md` + `kb/output/2026-12-18-cierre-m3-vertical-slice.md`.
3. `docs/specs/m4-combat-balance-hud.md` (`REQ-M4-01..10` + bloque Blender `Water`/`Wind`).
4. `tests/test_req_m4_combat_hud.py` + `tests/luau/m4_balance.spec.luau`.
5. `tickets/hacer/M4-combate-balance-y-hud-v1-1.md`, `PLANNING.md`, `ESTADO_SINCRONIZACION.md` y bitácora `028`.

## RESTRICCIONES
- MUST NOT: Editar `src/*.luau` (el Arquitecto define contratos y tests ROJOS; implementadores ejecutan `src/`).
- MUST: Mantener 100% verdes todos los tests M1/M2/M3 (`58/58`) mientras `REQ-M4-01..09` quedan en ROJO TDD y `python3 main.py --check` devuelve `4/4 [PASS]`.
- MUST: Aplicar `AGENTS.md §5.5` (verificar cobertura completa de M4 contra `GDD.md`, `ART_DIRECTION.md`, `BACKLOG.md` y observaciones de `027`).

## CRITERIOS_ACEPTACION
1. `python3 main.py --check` → `4/4 [PASS]`.
2. `python3 main.py --test` → `59 OK` (`58` previos + `REQ-M4-10`) y `9 FAIL` esperados (`REQ-M4-01..09` en ROJO TDD).
3. `tickets/done/` contiene `F0, M1, M2, M3`; `tickets/hacer/` contiene `M4`; `tickets/backlog/` contiene `M5..M9`.

## INCERTIDUMBRE
- El Dueño aún puede subir los 6 PNGs UI v1.1 y 6 `.fbx` VFX M3 a Creator Dashboard en cualquier momento; por eso `RelicSkinDecorator.luau` debe soportar fallback limpio cuando el ID sea `"rbxassetid://0"` sin bloquear M4.
