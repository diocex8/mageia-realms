# ADR-004 — Feature Acceptance Gate (Tests por Requerimientos) y Política de Rehacer

- **Estado:** Aceptada · **Fecha:** 2026-12-17 · **Autor:** Arquitecto / Orquestador · **Aprueba:** Dueño

## Contexto
Durante la auditoría post-F0 (`kb/raw/2026-12-17-auditoria-arquitectura-f0.md`) se detectó que `python main.py --check` devolvía `4/4 PASS` pese a contener fallas críticas (un crash en `Init.client.luau`, bypass con `math.huge`/`Vector3.zero` en `SpellRequestService.luau`, `UIAnimator.luau` violando `UI_UX_GUIDE.md §4` y un conteo de líneas de función roto ante `if/end`). Además, el Dueño requiere que **cada feature nueva tenga tests explícitos basados en requerimientos acordados**, y que si no cumple algún requerimiento, **el feature se rechaza y se rehace**.

## Decisión
1. **Contrato de Requerimientos antes del código (ODD + BDD-lite):**
   - Cada feature o sub-fase comienza con una especificación corta en `docs/specs/<fase>-<feature>.md` donde cada requerimiento tiene un ID único (`REQ-<FASE>-<NN>`), criterio Given/When/Then y métrica verificable (ej. `REQ-M1-03: target táctil >= 48px`).
2. **Suite de Aceptación dedicada por feature (TDD estricto):**
   - El Arquitecto (o el Implementador bajo contrato del Arquitecto) crea `tests/test_req_<fase>_<feature>.py` (gate estático/contractual en Python) y, para lógica pura de combate/escalado, `tests/luau/<feature>.spec.luau` (ejecutable en Lune cuando el binario esté instalado).
   - La suite **debe correr en ROJO** antes de implementar el feature para demostrar que valida algo real.
3. **Política de Rechazo y Rehacer (Zero-Compromise Gate):**
   - Ningún test `REQ-*` puede suavizarse ni comentarse para "hacer pasar" una entrega.
   - Si al revisar la entrega falla **1 solo requerimiento `REQ-*`**, un Sub-test de seguridad/legibilidad o una regla anti-UI genérica, el veredicto es **RECHAZADO**: el feature se corrige o se rehace completo en la rama antes de permitir merge a `main`.
4. **Convención de Idioma en Juego, Código y Documentación *(enmienda 2026-12-17 aprobada por el Dueño)*:**
   - **Juego completo visible al jugador (100% Inglés — obligatorio):** Todo texto en UI/HUD (`Health`, `Mana`, `Insufficient Mana`), menús, tooltips, nombres de elementos, hechizos, monedas (`Essences`, `Basic/Intermediate/Master/Arcane Rune`), modos y tienda se escribe exclusivamente en **inglés**.
   - **Código Luau (archivos, tipos, funciones, propiedades y variables):** **Inglés** (`camelCase` para funciones/variables, `PascalCase` para tipos/módulos/propiedades de catálogo) para evitar desajustes entre agentes y alinear con la API de Roblox.
   - **Comentarios breves, documentación, KB, tickets y bitácora:** **Español**.
5. **Blindaje de `auditor.py` (Fase F0.5):**
   - Corregir parser de bloques `function..end` con pila de bloques (`if/for/while/do/function` vs `end`), revisar TODOS los `OnServerEvent:Connect`, exigir anti-`NaN` + magnitud finita + rate-limit, verificar paridad real entre `SpellDefinitions`/`UITheme`/`ElementVFXProfile`/`AssetManifest`, `table.freeze` en catálogos `Shared`, detección de `Color3.*` / `Font.*` / `UDim2.fromOffset` en vistas UI y limpieza `.Destroying`.

## Alternativas descartadas
1. **Mantener solo `test_subtests_roblox.py` genérico:** insuficiente; no garantiza que una feature cumpla los requerimientos funcionales acordados con el Dueño.
2. **Evaluar cumplimiento solo por revisión visual manual en Studio:** subjetivo, lento y propenso a regresiones cuando otro agente toca el código.

## Consecuencias
- **Positivo:** Cada feature tiene contrato trazable, tests propios imposibles de burlar silenciosamente y criterio objetivo para aprobar o rehacer.
- **Costo:** 10–15 minutos extra al inicio de cada feature para redactar `REQ-*` y pruebas rojas; se compensa evitando retrabajo acumulado en M3–M6.
