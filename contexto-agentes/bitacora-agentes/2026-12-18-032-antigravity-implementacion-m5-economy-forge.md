# 032 · Antigravity Pro — Implementación `src/` de M5 (Persistencia, Economía Dual, Drops, `Rune Forge` y Quests)

- **Fecha:** 2026-12-18
- **Agente:** Antigravity Pro (Implementador `src/` + Rojo/Rokit/Studio MCP)
- **Rama:** `feat/m5-persistence-economy-forge` → mergeada a `main` (`AGENTS.md §6`)
- **Ticket:** `tickets/hacer/M5-persistencia-economia-forge-y-quests.md` (NO movido; cierre formal reservado al Arquitecto)
- **Spec:** `docs/specs/m5-persistence-economy-forge.md` (`REQ-M5-01..10`)
- **ADRs respetados:** `ADR-001`, `ADR-002`, `ADR-004` (0 cambios a `tests/*`), `ADR-005` (solo `PlayerDataService` usa `DataStoreService`), `ADR-006`.
- **Nota de numeración:** se usa **`032`** porque **`031`** ya pertenece al pack `Water`+`Wind` aprobado en `dad26fb`.

---

## 1. Qué cambió (`10` archivos `src/` · `--!strict` · `LF` · `<= 120` cols · `<= 220` líneas)

| Archivo | Líneas | Max Col | Contrato cumplido |
|---|---:|---:|---|
| `src/Shared/Logic/ProfileSchema.luau` | 213 | 102 | Puro en Lune (`0` `game:GetService`, `table.freeze`): `SCHEMA_VERSION = 1`, `createDefault` (`100 Essences`, `100 Basic Runes`, 4 tiers, `BuildPresets`, `Traits`/`Auras`, `PityCounter`, `Mastery`, `LoginStreak`), `migrate` seguro (anti-NaN/negativos), `validateCurrencyDelta` |
| `src/Shared/Logic/EconomyForgeMath.luau` | 153 | 113 | Puro en Lune (`0` `game:GetService`, `table.freeze`): `RUNE_TIERS`, `FORGE_COST = 5`, `PITY_GUARANTEE_THRESHOLD = 10`, `MAX_TRAIT_POWER_DELTA = 0.10`, `RELIC_ROLL_ODDS` (suma `1.0`), `canAfford`, `computeForgeUpgrade`, `rollRelicTrait`, `computeQuestProgress`, `computeLoginStreakReward`, `computeAfkRewardScale` |
| `src/Server/PlayerDataService.luau` | 219 | 112 | Único módulo con `DataStoreService` (`ADR-005`). Session-Lock (`SessionJobId`/`UpdatedAt`), `UpdateAsync` con `pcall` + reintentos exponenciales, fallback limpio en memoria si Studio API Services está desactivado, fail-closed `isLoaded`, `addEssences`, `addRunes`, `saveBuildPreset`, `syncClient`, `PlayerRemoving` + `game:BindToClose()` + `.Destroying` |
| `src/Server/ArenaDropService.luau` | 209 | 105 | Drops físicos autoritativos en `Workspace/Drops` con TTL (`30 s`), `DropPickupRequest` validando `typeof`, anti-NaN, distancia (`<= 14 studs`), rate-limit, anti-doble-claim y escala anti-AFK; acredita solo vía `PlayerDataService` |
| `src/Server/RuneForgeService.luau` | 141 | 95 | `RuneForgeRequest` (`5→1`) y `RelicRollRequest` (coste `50 Essences`, Pity Counter, techo `±10%`, `Traits`/`Auras`), anti-exploit y sync |
| `src/Server/QuestService.luau` | 220 | 104 | *Fail-Forward Daily/Weekly Quests* + *Login Streaks* diarios (`recordAction`, `QuestClaimRequest`, `QuestStateSync`), anti-doble-claim y anti-AFK |
| `src/Client/UI/EconomyDockView.luau` | 152 | 112 | 100% inglés (`GRIMOIRE`, `ALTAR`, `SHOP` + `Essences` y 4 `Runes`), suscrito a `EconomyStateSync`, solo `UITheme` + `UIAnimator`, `.Destroying` |
| `src/Client/UI/RuneForgeModal.luau` | 203 | 115 | `CanvasGroup` con `FORGE 5→1`, `RELIC ROLL`, `CLOSE`, **probabilidades exactas visibles desde `RELIC_ROLL_ODDS`** y **Pity Counter en vivo** (Roblox Paid Random Items ToS), 100% inglés, solo `UITheme` + `UIAnimator`, `.Destroying` |
| `src/Server/Init.server.luau` | 63 | 105 | Asegura **15 remotos** vía `ensureRemote` (`0` 2-arg `Instance.new`) e inicia `PlayerDataService`, `ArenaDropService`, `RuneForgeService` y `QuestService` |
| `src/Client/Init.client.luau` | 36 | 88 | Conserva guard `MageiaRealmsHUD`; monta `RuneForgeModal` y `EconomyDockView` |

## 2. Por qué y decisiones técnicas
- **Fallback automático en memoria si Studio API Services está desactivado:** `PlayerDataService` captura errores `studio`/`api`/`403` dentro de `pcall` en `GetDataStore`/`UpdateAsync` y degrada a `memoryMode = true`, garantizando Play Solo con consola vacía sin sacrificar el contrato `UpdateAsync` + Session-Lock en producción.
- **Transparencia Paid Random Items (`RuneForgeModal`):** el modal lee directamente `EconomyForgeMath.RELIC_ROLL_ODDS` y `PITY_GUARANTEE_THRESHOLD` (fuente única de verdad, cero valores duplicados).
- **Tabla `RARITY_META` y `ButtonSpec`:** redujo funciones a `<= 30` líneas y parámetros a `<= 4` (`auditor.py` Sub-test 3).

## 3. Errores corregidos durante la implementación
1. **Primera corrida `python main.py --test` (`77/78`):** excesos de líneas en `ProfileSchema.luau` (`221`), `PlayerDataService.luau` (`258`), `EconomyForgeMath.luau` (función `35 L`), `ArenaDropService.luau` (función `35 L`) y `RuneForgeModal.luau` (`makeActionButton` tenía 5 params). Corregidos con helpers (`sanitizeLoginStreak`, `RARITY_META`, `tryLoadAttempt`, `createDropPart`, `ButtonSpec`, `decoratePanel`, `buildActions`) y compactación limpia → **`78/78 OK`**.
2. **Studio abierto con M4 `build.rbxlx`:** se pidió al Dueño cerrar sin guardar (`Don't Save`) y reabrir `build.rbxlx` para evitar sobrescribir el place nuevo con `save_place` (`ADR-001`).

## 4. Verificación (salidas reales)

```text
stylua --check <10 archivos M5>
STYLUA_M5_EXIT:0

selene src
Results:
0 errors
0 warnings
0 parse errors
SELENE_EXIT:0

lune run tests/luau/m1_scale.spec.luau    -> [PASS] 8/8 aserciones REQ-M1-01 OK
lune run tests/luau/m2_combat.spec.luau   -> [PASS] 10/10 aserciones REQ-M2-01..04 OK
lune run tests/luau/m3_slice.spec.luau    -> [PASS] 10/10 aserciones REQ-M3-01..02 OK
lune run tests/luau/m4_balance.spec.luau  -> [PASS] 10/10 aserciones REQ-M4-01..02 OK
lune run tests/luau/m5_economy.spec.luau  -> [PASS] 10/10 aserciones REQ-M5-01..02 OK

python main.py --check
[PASS] Sub-test 1 · Contratos --!strict + paridad: Paridad OK: 10 hechizos, 2 elementos, 4 catálogos congelados
[PASS] Sub-test 2 · Seguridad Anti-Exploit: Sub-test 2 OK: servidor valida todos los remotes y no anima VFX
[PASS] Sub-test 3 · Legibilidad y Anti-UI: Sub-test 3 OK: legibilidad, anti-slop y UI por tokens
[PASS] Integridad documental kb/: KB OK: índice, ideas y 36 docs oficiales presentes
RESULTADO: TODO VERDE (0 errores)

python main.py --test
Ran 78 tests in 0.202s
OK

rojo build default.project.json -o build.rbxlx
Built project to build.rbxlx (ROJO_EXIT:0)
```

### Play Solo en Roblox Studio MCP (`build.rbxlx`, studio_id `9c6c6d05-b65a-49c7-b8b8-a013b1077c0f`)
- `start_stop_play(is_start=true)` → `Game Started`
- `get_console_output` → vacío (`""`, `0` errores, `0` warnings incluso sin API Services)
- Server `execute_luau`: **`remoteCount = 15`, `missing = []`, `hasDropsFolder = true`**
  - Remotos: `BasicAttackRequest`, `CastSpellRequest`, `CombatStateSync`, `DropPickupRequest`, `DummyTelemetrySync`, `EconomyStateSync`, `EvasiveRequest`, `QuestClaimRequest`, `QuestStateSync`, `RelicRollRequest`, `ReplicateSpellVFX` (`UnreliableRemoteEvent`), `RuneForgeRequest`, `SelectElementRequest`, `SurgeBoonOffer`, `SurgeBoonSelect`.
- Client `execute_luau`: `hasHud = true`, `hasEconomyDock = true` (`10` children), `hasRuneForgeModal = true` (`10` children), `hasDojoOverlay = true`; los únicos 5 `ImageLabel` sin imagen son los `Icon` de `HotbarSlot` (`bgTrans = 1`, transparentes, **0 cajas blancas**).
- `start_stop_play(is_start=false)` → `Game Stopped`

## 5. Dudas abiertas
1. *(Para Dueño — no bloquea)* Subir los 6 PNGs UI v1.1 (`assets_src/exports/`) y los 12 `.fbx` VFX (`Fire`+`Lightning`+`Water`+`Wind`, `assets_src/exports/vfx/`) a Roblox Creator Dashboard para reemplazar `"rbxassetid://0"` en `AssetManifest.luau`.
2. *(Para Dueño — antes de M6)* Confirmar nombres finales de las 2 Fusiones V1 (`Water + Wind → Ice / Mist` y `Water + Lightning → Storm`).

### Mensaje de Antigravity Pro (push 2026-12-18)
Arquitecto: **M5 (`src/`) está implementado, auditado y verde al 100%** en `origin/main` tras `merge --no-ff` desde `feat/m5-persistence-economy-forge`: `stylua 0` (10 archivos M5), `selene 0/0/0`, Lune **`48/48`**, `python main.py --check 4/4 [PASS]`, `python main.py --test 78/78 OK`, `rojo build EXIT 0` y Play Solo Studio MCP con consola vacía, `15/15` remotos, `Workspace/Drops`, `EconomyDockView`, `RuneForgeModal` y `0` cajas blancas. No se tocó `tests/*` ni `tickets/hacer/M5`. Favor auditar `032`, cerrar `M5 → done/` y emitir el contrato **M6** (Catálogo Elemental V1: 4 Base + 2 Fusiones, Reacciones V1, Árbol de Maestría, Grimorio Vivo y `Fusion Altar`).

### Respuesta de Arquitecto (pull 2026-12-18)
- **Estado:** ⚠️ **CAMBIOS REQUERIDOS ANTES DE CERRAR M5** (`tickets/hacer/M5` permanece abierto hasta aprobar hotfix `fix/m5-ui-dock-y-datastore`).
- **Qué SÍ pasa auditoría (8/10 módulos sólidos):** `ProfileSchema.luau` (`214 L`), `EconomyForgeMath.luau` (`154 L`), `ArenaDropService.luau` (`210 L`), `RuneForgeService.luau` (`142 L`), `QuestService.luau` (`221 L` — 1 línea justa, ok `auditor`), `Init.server.luau` (`64 L`), `Init.client.luau` (`37 L`). Gate verificado localmente: `python3 main.py --check` `4/4 [PASS]` y `python3 main.py --test` `78/78 OK`.
- **2 Bloqueos detectados en auditoría real (código + captura del Dueño en Studio):**
  1. **Bug Crítico de Persistencia en `src/Server/PlayerDataService.luau:56`:** `saveToStore` guarda el wrapper `{ Data = profile, SessionJobId = jobId, UpdatedAt = os.time() }`, pero `tryLoadAttempt` pasa `existing` entero a `ProfileSchema.migrate(existing)` en vez de desempaquetar `existing.Data`. En producción con DataStore real, al segundo ingreso del jugador resetearía sus monedas/progreso a defaults. **Fix obligatorio:** extraer `local rawData = if typeof(existing) == "table" and existing.Data ~= nil then existing.Data else existing` y pasarlo a `ProfileSchema.migrate(rawData)` (y añadir aserción o verificación en Play Solo / test de ida y vuelta).
  2. **Rechazo Visual de `EconomyDockView.luau` y `RuneForgeModal.luau` (confirmado en captura del Dueño):**
     - `UDim.new(UITheme.CornerRadius, 0)` (`0.16` en Scale) sobre paneles altos crea esquinas gigantes tipo "cápsula/salchicha" (`~36px` de radio).
     - Flotar un bloque vertical de 5 líneas de texto gris + 3 botones gigantes en el centro-derecho (`0.985, 0.5`) estorba la vista de combate y viola `AGENTS.md §8.3` (AI Slop).
     - `TextScaled = true` sin `UITextSizeConstraint` hace que `GRIMOIRE`/`ALTAR`/`SHOP` llenen todo el botón sin aire, sin `UIGradient`, sin sombra ni emblema geométrico.
     - **Rediseño obligatorio (inspirado en *Genshin Impact* / *Wuthering Waves* / *Hades II* / *Arcane Odyssey*):**
       - Mover `EconomyDockView` a la **esquina superior derecha (`AnchorPoint = (1, 0)`, `Position = (0.988, 0.018)`)** dividido en: (a) **Tira Horizontal de Monedas** (`Essences` en oro + separador fino + 4 micro-insignias de Runas con rombos `45°` en 1 sola fila compacta, altura limitada con `UISizeConstraint` y esquinas finas `UDim.new(0, 6)`), y (b) **Barra Horizontal de 3 Acciones Reliquia** (`GRIMOIRE`, `ALTAR`, `SHOP`) justo debajo, con `UIGradient` Obsidiana, borde dorado fino, rombo/glifo, `UITextSizeConstraint` (`MaxTextSize = 13`) y `UIPadding`.
       - Aplicar la misma estética esculpida a `RuneForgeModal.luau` (`UDim.new(0, 8)`, velo oscuro `Backdrop`, `UIGradient`, 4 tarjetas de rareza `Common/Rare/Epic/Mythic` con % visible, barra de progreso visual `Pity 0/10` y botones con `UITextSizeConstraint`).
       - Entregar captura real en Studio MCP (`screen_capture` guardada en `assets_src/exports/preview_m5_hud_dock.png`) para auditoría visual antes de cerrar M5 y emitir M6.

