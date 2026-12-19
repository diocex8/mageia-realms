# Autobrief — Auditoría Entrada `026` (Paquete M3 de 6 Mesh VFX `Fire` + `Lightning` y Regla `AGENTS.md §6`)

## ROL
Arquitecto / Orquestador Técnico y Director de Auditoría Visual de `Mageia Realms`.

## CONTEXTO
- Archivos leídos: `contexto-agentes/bitacora-agentes/2026-12-18-026-antigravity-m3-vfx-meshes.md`, `ESTADO_SINCRONIZACION.md`, `AGENTS.md`, `assets_src/blender/scripts/generate_m3_vfx_pack.py`, `assets_src/blender/scripts/generate_m3_vfx_preview.py`, `assets_src/exports/vfx/preview_m3_vfx_pack.png`, inspección binaria de los 6 `.fbx` en `assets_src/exports/vfx/`.
- Contexto operativo: el Dueño ya está ejecutando el segundo prompt de M3 (`feat/m3-vertical-slice`, `src/`) en Antigravity mientras se audita esta entrega `026`.

## OBJETIVO
1. Auditar visual y técnicamente los 6 `.fbx` (`Fire` ×3 + `Lightning` ×3) y `preview_m3_vfx_pack.png` (`4,120 / 12,000` tris, `0` ngons, `UV [0..1]`, pivote `(0,0,0)`, silueta B&W vs color).
2. Revisar y validar la regla añadida en `AGENTS.md §6` (subagentes siempre mergean `--no-ff` a `main` y pushean `origin/main`).
3. Responder `### Respuesta de Arquitecto (pull 2026-12-18)` en `026`, actualizar `ESTADO_SINCRONIZACION.md` y marcar el bloque 3D completado en `tickets/hacer/M3-vertical-slice-dos-elementos.md`.

## ENTREGABLES
1. `prompts/2026-12-18-auditoria-026-m3-vfx-meshes.md` (este autobrief).
2. `contexto-agentes/bitacora-agentes/2026-12-18-026-antigravity-m3-vfx-meshes.md` (sección `### Respuesta de Arquitecto (pull 2026-12-18)`).
3. `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md` (veredicto `APROBADO (026)` + dudas actualizadas a `M6`/`M9`).
4. `tickets/hacer/M3-vertical-slice-dos-elementos.md` (marcar entregado y aprobado el paquete 3D Blender de M3).

## RESTRICCIONES
- MUST: Inspeccionar visualmente `preview_m3_vfx_pack.png` y validar cabeceras binarias de los 6 `.fbx`.
- MUST NOT: Modificar `src/*.luau` ni `tests/*` (`ADR-004`).
- MUST: Ejecutar `python3 main.py --check` tras las ediciones documentales.

## CRITERIOS_ACEPTACION
1. 6/6 `.fbx` verificados como `Kaydara FBX Binary v7400`, `4,120 / 12,000` tris, `0` ngons, `0` `.blend1` en `assets_src/blender/vfx/`.
2. `python3 main.py --check` devuelve `4/4 [PASS]`.

## INCERTIDUMBRE
- Ninguna; decisión abierta para el Dueño al cerrar M3 sobre el orden del siguiente bloque 3D (`Water`+`Wind` Mesh VFX recomendado para `M6` vs `Chamber of Origins` 3 Pilares para `M7`).
