# Autobrief — Implementación M6 (Catálogo V1, Maestría y Fusiones)

> Contrato operativo según `AGENTS.md §8.4`. No es decorativo: define lo verificable.

## ROL
Ingeniero Principal Roblox Luau (`--!strict`) + Diseñador UI Reference-First de `Mageia Realms`.

## CONTEXTO (archivos leídos)
- `AGENTS.md`, `docs/specs/m6-catalog-mastery-fusion.md` (`REQ-M6-01..10`), `tickets/hacer/M6-catalogo-v1-maestria-y-fusiones.md`.
- Suites inmutables: `tests/test_req_m6_catalog.py` (310 L), `tests/luau/m6_catalog_mastery.spec.luau` (160 L, 12 aserciones).
- `kb/wiki/errores-conocidos.md` `#17` (CornerRadius en paneles), `#18` (unwrap `existing.Data`), `#19` (`UIGradient` bajo `CanvasGroup` → usar `Frame("Surface")`).
- Auditor: `auditor.py` (220 L/archivo, 30 L/función, 4 parámetros, anti-`Color3` fuera de tokens, anti-`fromOffset` en UI, anti-NaN + `magnitude` + rate-limit por archivo servidor, paridad de 4 catálogos).
- Patrones existentes: `SpellDefinitions`, `CombatRules`, `StatusEffectService`, `PlayerDataService`, `UIAnimator`, `RuneForgeModal` (Variant A aprobada), `EconomyDockView`, `Init.server/client`.
- Estado Git: rama `feat/m6-catalog-mastery-fusion` rebaseada sobre `origin/main@c7c8aae` (contrato M6). `git pull` inicial falló por red transitoria; `git fetch` posterior funcionó.

## OBJETIVO (output observable)
M6 completo con gate 100% verde (`88/88` Python, `60/60` Lune, `stylua`, `selene`, `rojo build`) y evidencia visual real `assets_src/exports/preview_m6_grimoire_fusion.png` (ambos modales sin cajas blancas ni solapamientos, consola Studio vacía, `19/19` remotes).

## ENTREGABLES
1. `Types`, `ElementCatalogV1` (25 hechizos puros para Lune, DPS en `±10%` vs `26.615`), `SpellDefinitions` (35 hechizos).
2. `UITheme`, `ElementVFXProfile`, `AssetManifest` (7 elementos, 35 iconos, 6 meshes `Water`/`Wind` + 3 slots fusión).
3. `MasteryFusionMath` (puro, `canUnlockFusion(recipeId, context)`, 3 ramas, círculo/aura, `-25%` afinidad).
4. `CombatRules` + `StatusEffectService` (`Wet`, Reacciones V1 `<= 1.25`, `resolveIncomingReaction`).
5. `MasteryService` + `FusionService` (Server-Authoritative, ADR-005, anti-NaN, rate-limit, limpieza).
6. `GrimoireModal` + `FusionAltarModal` (100% inglés, tokens, Error `#19`).
7. `Init.server` (19 remotes) + `Init.client` + cableado `EconomyDockView`.
8. bitácora `035`, captura real, tickets/kb/PLANNING actualizados.

## RESTRICCIONES
- MUST: `--!strict` primera línea; `<=220` líneas/archivo; funciones `<=30` líneas y `<=4` parámetros tras `stylua`.
- MUST: `git checkout main && git merge --no-ff feat/m6-catalog-mastery-fusion && git push origin main` al terminar en verde (AGENTS §6).
- MUST: `ADR-004` — **0 ediciones** a `tests/test_req_m6_catalog.py` ni `tests/luau/m6_catalog_mastery.spec.luau`.
- MUST: `ADR-005` — 0 `DataStoreService` fuera de `PlayerDataService`.
- MUST NOT: `TweenService`/`ParticleEmitter` en `src/Server/`; `InvokeClient`; `UIGradient` directo bajo `CanvasGroup`; `Color3` literal y `UDim2.fromOffset` en `Client/UI`.

## EJEMPLO_CONTRASTE (UI)
- PATRÓN: `CanvasGroup.BackgroundTransparency = 1` → `Frame("Surface")` con `BackgroundColor3 = UITheme.SheenLight` + `UIGradient` + `UIStroke` + `UITextSizeConstraint`; botón vía `UIAnimator.bindInteractiveButton`.
- ANTI-PATRÓN: `CanvasGroup` con `UIGradient` hijo directo ( multiplica descendientes → caja negra, Error `#19`); `Color3.fromRGB` suelto; `UDim2.fromOffset(400,300)`.

## PLAN NUMERADO (skills: brainstorming → writing-plans → TDD → dominio → verificación)
1. Verificar ROJO de las suites M6 (TDD, sin tocar tests).
2. Contratos puros + catálogo (`Types`, `ElementCatalogV1`, `SpellDefinitions`, `MasteryFusionMath`).
3. Paridad (`UITheme`, `ElementVFXProfile`, `AssetManifest`).
4. Reacciones y estado `Wet` (`CombatRules`, `StatusEffectService`).
5. Servicios servidor (`MasteryService`, `FusionService`) + bootstrap `Init.server`.
6. UI Reference-First (`GrimoireModal`, `FusionAltarModal`) + `EconomyDockView`/`Init.client`.
7. Gate completo (`stylua`, `selene`, Lune `60/60`, `main.py --check` 4/4, `--test` 88/88, `rojo build`).
8. Play Solo Studio MCP (consola vacía, 19 remotes, requests reales) + captura `preview_m6_grimoire_fusion.png`.
9. Cierre documental (bitácora `035`, `kb/`, `PLANNING`, ticket → `done/`, `ESTADO_SINCRONIZACION`) + merge `--no-ff` y push.

## CRITERIOS DE ACEPTACIÓN (salida real requerida)
1. `stylua --check src/ tests/luau/` 0 diffs · `selene src/` 0/0/0 · 6 suites Lune `60/60`.
2. `python main.py --check` 4/4 PASS · `python main.py --test` 88/88 OK · `rojo build` exit 0.
3. Studio MCP: `0` errores, `19/19` remotes, `MasteryUpgradeRequest`/`FusionUnlockRequest` ejecutados en runtime, PNG guardada.

## INCERTIDUMBRE
- Los nombres de fusiones ya están ratificados en el contrato (`Ice`/`Mist`/`Storm`): no inventar variantes.
- Si falta un token en `UITheme` o una definición en el catálogo, detenerse y preguntar; no inventar valores mágicos.
