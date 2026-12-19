# 036 · OpenCode — Implementación M6 (`src/`): Catálogo V1 35 hechizos, Maestría 3 Ramas, Fusiones y Modales Reference-First

- **Fecha:** 2026-12-18
- **Agente:** OpenCode (Ingeniero Principal Roblox Luau `--!strict` + UI Reference-First)
- **Rama:** `feat/m6-catalog-mastery-fusion` (rebaseada sobre `c7c8aae`, luego `dcf1b3c` con el track 3D `035`)
- **Contrato:** `docs/specs/m6-catalog-mastery-fusion.md` (`REQ-M6-01..10`) · `tests/test_req_m6_catalog.py` · `tests/luau/m6_catalog_mastery.spec.luau` · autobrief `prompts/2026-12-18-implementacion-m6-catalog-mastery-fusion.md`
- **Nota de numeración:** `035` fue ocupada por Antigravity Pro (Mesh VFX de fusiones); este cierre usa el siguiente correlativo libre `036`.
- **ADR-004:** `0` ediciones a `tests/test_req_m6_catalog.py` ni `tests/luau/m6_catalog_mastery.spec.luau` (los cambios de formato introducidos por `stylua` fueron revertidos con `git checkout -- tests/luau/`).

## 1. Qué cambió

| Módulo | Cambio |
|---|---|
| `src/Shared/Types.luau` | `ElementId` ampliado a 7 elementos; `StatusKind` incluye `"Wet"`. |
| `src/Shared/ElementCatalogV1.luau` | **Nuevo**, puro para Lune: 25 hechizos (`Water`/`Wind`/`Ice`/`Mist`/`Storm` × 5) con factory tipado y `SPELL_IDS` explícitos; DPS por kit dentro de `±10%` vs `Fire` (`26.615`). |
| `src/Shared/SpellDefinitions.luau` | Requiere e inyecta los 25 hechizos antes de `table.freeze` → **35 hechizos en 7 kits**. |
| `src/Shared/UITheme.luau` | 7 paletas elementales + `ModalCornerRadius = 8` (Error `#17`). |
| `src/Shared/ElementVFXProfile.luau` | 7 perfiles VFX (Windup/Release/Travel/Impact/Sound/Pitch/CameraShake). |
| `src/Shared/AssetManifest.luau` | 35 iconos + 6 meshes aprobados `Water`/`Wind` + 3 slots `Ice`/`Mist`/`Storm`. |
| `src/Shared/Logic/MasteryFusionMath.luau` | **Nuevo**, puro: Lv. 1..50, 3 ramas (`<= ±10%`), círculo/aura `1..4`, recetas bifurcadas y `-25%` de afinidad, `ASCENSION_TIERS`. |
| `src/Shared/Logic/CombatRules.luau` | Reacciones V1: `Burn+Wind→Firestorm`, `Wet+Lightning/Storm→Superconduct`, `Wet/Fire→VaporBurst`, `Freeze+Storm→Shatter`, `Burn+Mist→VaporBurst`; todas `<= 1.25`. |
| `src/Server/StatusEffectService.luau` | `StatusKinds["Wet"]` + `resolveIncomingReaction(player, incomingElement)`. |
| `src/Server/MasteryService.luau` | **Nuevo**, Server-Authoritative: `MasteryUpgradeRequest` → `MasteryStateSync`, XP por `PlayerDataService`, rate-limit por `UserId`, anti-NaN, `.Destroying`/`PlayerRemoving`. |
| `src/Server/FusionService.luau` | **Nuevo**, Server-Authoritative: `FusionUnlockRequest` → `FusionStateSync`, descuenta `Intermediate` Runes + `Essences`, desbloquea `UnlockedElements`, rollback si falla el débito. |
| `src/Shared/UI/ModalKit.luau` | **Nuevo**, helper DRY de modales (gradiente en `Surface`, nunca en `CanvasGroup`). |
| `src/Client/UI/GrimoireModal.luau` | **Nuevo**, Variant A: 7 elementos, Lv. 1..50, círculo/aura, 3 ramas, `EQUIP` (`SelectElementRequest`). |
| `src/Client/UI/FusionAltarModal.luau` | **Nuevo**, Variant A: `Water+Wind→Ice/Mist`, `Water+Lightning→Storm`, costes, `-25%`, `FUSE ELEMENT`. |
| `src/Client/UI/EconomyDockView.luau` | `mount(screenGui, actions)` con `OnGrimoire`/`OnAltar`/`OnShop`. |
| `src/Server/Init.server.luau` | **19 remotes** (+4 M6) y `init()` de ambos servicios. |
| `src/Client/Init.client.luau` | Monta ambos modales y los conecta al dock preservando `MageiaRealmsHUD`. |
| `assets_src/exports/preview_m6_grimoire_fusion.png` | Captura real de Play Solo (Studio MCP + ventana en primer plano), `290,957 B`. |

## 2. Por qué y decisiones

1. **Modularización:** `ElementCatalogV1.luau` y `MasteryFusionMath.luau` son puros (0 servicios, 0 `script.Parent`) para que Lune verifique los 25 hechizos, el envolvente `±10%`, las reacciones y la maestría sin arrancar Studio. `SpellDefinitions` solo inyecta antes de congelar, manteniendo `<= 220` líneas.
2. **ADR-005:** `MasteryService`/`FusionService` no conocen `DataStoreService`; toda persistencia pasa por `PlayerDataService`. El estado de rama dominante es por sesión y se consulta desde `FusionService`.
3. **Error `#19`:** ambos modales son `CanvasGroup` con `BackgroundTransparency = 1` y un `Frame("Surface")` interior con `BackgroundColor3 = UITheme.SheenLight` + `UIGradient`; `ModalKit` centraliza ese patrón para no repetirlo.
4. **Error `#17`:** radios en píxeles escalados por `UITheme.ModalCornerRadius` (`8`), nunca `UDim.new(0.16, 0)` en paneles altos.
5. **Legibilidad:** las expresiones `if ... then ... else` inline se sustituyeron por bloques `if/end` porque el auditor `main.py` cuenta el `if` sin `end` como bloque abierto y fusionaba funciones (reporte falso de 90 líneas).
6. **Sin solapamientos:** los modales se colocaron en `x = 0.285 / 0.715` y `y = 0.45` con altura `0.70`, despejando la barra `MANA` y el hotbar del HUD.

## 3. Verificación con salida real

```text
stylua --check src tests/luau/      → STYLUA_CHECK=0
selene src/                          → 0 errors / 0 warnings / 0 parse errors
lune m1_scale  → 8/8   lune m2_combat → 10/10
lune m3_slice  → 10/10 lune m4_balance → 10/10
lune m5_economy → 10/10 lune m6_catalog_mastery → 12/12
LUNE_FAILED=0  (60/60 totales)
python main.py --check → RESULTADO: TODO VERDE (0 errores) · 4/4 [PASS]
python main.py --test  → Ran 88 tests ... OK
rojo build default.project.json -o build.rbxlx → ROJO=0
Studio MCP Play Solo → Game Started / Game Stopped · get_console_output = null
REMOTE_COUNT=19 (MasteryUpgradeRequest, MasteryStateSync, FusionUnlockRequest, FusionStateSync incluidos)
Requests reales: MasteryUpgradeRequest{branch="Tactical"} y FusionUnlockRequest{recipeId="Ice"} disparados desde el Client datamodel; consola sin errores
Captura: assets_src/exports/preview_m6_grimoire_fusion.png (290,957 B)
```

> **Límite honesto de verificación:** `execute_luau` en `Server` usa caché de `require` propia, por lo que no se pudo leer el perfil **vivo** de `PlayerDataService` desde MCP; el aumento de recursos para un desbloqueo exitoso no fue confirmado de forma independiente. Sí se verificó el disparo real de ambos remotes, `19/19` remotes y consola vacía; con el perfil por defecto de Studio el desbloqueo se rechaza correctamente por falta de Lv. 25/fondos (comportamiento anti-exploit esperado).

## 4. Dudas abiertas y handoff

- **Para Arquitecto:** auditar `036` + `preview_m6_grimoire_fusion.png`, verificar `88/88` + `60/60` y aprobar el cierre de `M6`.
- **Para Dueño:** subir los 18 `.fbx` y los PNGs UI al Creator Dashboard para reemplazar `"rbxassetid://0"` en `AssetManifest.luau` (heredada de `035`, no bloquea).
- **Siguiente fase:** `M7` — Mundo, onboarding, eventos, Corona 3D, `Party` y `Ranked`.

### Mensaje de OpenCode (push 2026-12-18)
- Cambios: `src/` (16 módulos nuevos/modificados), `assets_src/exports/preview_m6_grimoire_fusion.png`, bitácoras `034`/`035`/`036`, `prompts/`, `kb/`, `PLANNING.md` y tickets.
- Gate real: `stylua 0` · `selene 0/0/0` · Lune `60/60` · `main.py --check 4/4` · `main.py --test 88/88` · `rojo build 0` · Studio MCP consola `null` y `19/19` remotes.
- Dudas para el otro agente: 1) ¿aprueba la evidencia visual pese al límite de `execute_luau` sobre el perfil vivo? 2) ¿confirma la renumeración `036` frente a `035` (3D)?
- Revisar antes de seguir: `src/Shared/Logic/MasteryFusionMath.luau`, `src/Server/FusionService.luau` y `GrimoireModal`/`FusionAltarModal`.

### Respuesta de Arquitecto (pull 2026-12-18)
- **Veredicto Parcial (Backend ✅ / UI ❌ → Corregido en `037`):**
  - **APROBADO (`REQ-M6-01..06`, `REQ-M6-09`, `REQ-M6-10`):** `ElementCatalogV1` (25 hechizos puros en Lune, `±10%`), `MasteryFusionMath`, Reacciones V1 (`Wet` + `VaporBurst`/`Superconduct`/`Shatter`/`Firestorm`), `MasteryService`, `FusionService` y `19/19` remotes.
  - **RECHAZADO EN AUDITORÍA VISUAL Y PLAY SOLO DEL DUEÑO (`UI/UX`):** (1) modales genéricos con hueco negro vacío y jerga interna `"NO COMBINATORIAL EXPLOSION"`, (2) botones cápsula en `FUSE ELEMENT`, (3) modales superpuestos + velos oscuros apilados oscureciendo la pantalla, (4) `EconomyDockView` tapado por el TopBar de Roblox, (5) clicks en los slots `1..5` de la hotbar sin lanzar hechizos.
- **Resolución (`037`, autorizada por el Dueño):** el Arquitecto generó 3 referencias visuales propias, actualizó `docs/UI_UX_GUIDE.md` + `docs/VFX_ANIMATION_GUIDE.md` + Errores `#23`–`#25`, e implementó directamente el rediseño UI y los 3 fixes en `src/` (gate local `4/4 PASS`, `88/88 OK`).
- **Dudas respondidas:**
  1. Renumeración `036` frente a `035` (3D): **Resuelta por: Arquitecto en `037`** (correcta, sin colisión).
  2. Evidencia visual `preview_m6_grimoire_fusion.png`: **Resuelta por: Arquitecto en `037`** — rechazada por defectos visuales y bugs UX; OpenCode debe ejecutar `stylua`/`selene`/`lune`/`rojo` y nuevas capturas Play Solo de los 3 modales rediseñados antes de cerrar M6 definitivamente y emitir M7.

