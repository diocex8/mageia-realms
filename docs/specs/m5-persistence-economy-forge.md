# Spec M5 — Persistencia (`ProfileStore` Session-Lock), Economía Dual, Drops, `Rune Forge` + `Relic Trait Roll` y Quests *Fail-Forward*

> **Fase:** `M5` · **Ticket:** `tickets/hacer/M5-persistencia-economia-forge-y-quests.md` · **Rama de implementación:** `feat/m5-persistence-economy-forge`
> **ADRs vigentes:** `ADR-001` (Rojo único dueño de `src/`), `ADR-002` (UI 100% por `UITheme`/`UIAnimator`), `ADR-004` (tests inmutables en estado ROJO previo), `ADR-005` (Persistencia Híbrida `ProfileStore` + wrapper propio `PlayerDataService` + `ProfileSchema`), `ADR-006` (lógica pura testeable en Lune).
> **Idioma in-game (`AGENTS.md §3.5`):** 100% inglés en UI, monedas (`Essences`, `Basic`, `Intermediate`, `Master`, `Arcane`), botones (`GRIMOIRE`, `ALTAR`, `SHOP`, `FORGE 5→1`, `RELIC ROLL`) y etiquetas de probabilidades/Pity.

---

## 1. Requisitos Verificables (`REQ-M5-01` .. `REQ-M5-10`)

### `REQ-M5-01` — `src/Shared/Logic/ProfileSchema.luau` (Pura en Lune, `ADR-005`)
- `--!strict`, `table.freeze`, **cero** `game:GetService`.
- Expone `SCHEMA_VERSION = 1` y funciones:
  - `ProfileSchema.createDefault()` → retorna perfil inicial completo:
    - `SchemaVersion = 1`
    - `Essences = 100` (Pack inicial `GDD §3.1`)
    - `Runes = { Basic = 100, Intermediate = 0, Master = 0, Arcane = 0 }` (4 Tiered Runes)
    - `UnlockedElements = { Fire = true }`
    - `BuildPresets = { ActiveSlot = 1, Slots = { { Name = "Preset 1", Spells = { "Fire_1", "Fire_2", "Fire_3", "Fire_4", "Fire_5" } } } }`
    - `Traits = {}`, `EquippedTrait = ""`, `Auras = {}`, `EquippedAura = ""`
    - `PityCounter = 0`
    - `Mastery = { Fire = 1 }`
    - `Quests = { Daily = {}, Weekly = {} }`
    - `LoginStreak = { Days = 1, LastClaimDay = 0 }`
  - `ProfileSchema.migrate(raw: any)` → normaliza perfiles `nil`, parciales o corruptos a esquema `v1` válido sin lanzar error (reemplaza `NaN`/negativos por defaults seguros).
  - `ProfileSchema.validateCurrencyDelta(current: number, delta: number): (boolean, number)` → rechaza `NaN`, `±math.huge`, tipos inválidos o saldos negativos resultantes (`current + delta < 0`), devolviendo `(true, newBalance)` o `(false, current)`.

### `REQ-M5-02` — `src/Shared/Logic/EconomyForgeMath.luau` (Pura en Lune)
- `--!strict`, `table.freeze`, **cero** `game:GetService`.
- Constantes exportadas:
  - `RUNE_TIERS = { "Basic", "Intermediate", "Master", "Arcane" }`
  - `FORGE_COST = 5` (forja determinista `5 → 1`, sumidero anti-inflación)
  - `PITY_GUARANTEE_THRESHOLD = 10` (garantía `Mythic` al alcanzar 10 tiradas)
  - `MAX_TRAIT_POWER_DELTA = 0.10` (techo duro `±10%` en combate)
  - `RELIC_ROLL_ODDS = { Common = 0.55, Rare = 0.30, Epic = 0.12, Mythic = 0.03 }` (suman `1.0`, obligatorias para transparencia Roblox Paid Random Items)
- Funciones exportadas:
  - `EconomyForgeMath.canAfford(balance: number, cost: number): boolean` (anti-`NaN`, rechaza `cost < 0` o `balance < cost`).
  - `EconomyForgeMath.computeForgeUpgrade(runeCount: number, craftAmount: number): (boolean, number, number)` → `(ok, remainingSource, craftedTarget)` bajo `5 → 1`; rechaza `NaN`, no enteros, `craftAmount <= 0` o runas insuficientes.
  - `EconomyForgeMath.rollRelicTrait(unitRoll: number, pityCount: number)` → retorna `{ Rarity: string, TraitId: string, AuraId: string, PowerDelta: number, NextPity: number }`:
    - Si `pityCount + 1 >= PITY_GUARANTEE_THRESHOLD`, garantiza `Rarity = "Mythic"` y `NextPity = 0`.
    - En cualquier resultado: `math.abs(PowerDelta) <= MAX_TRAIT_POWER_DELTA` (`0.10`).
    - Si sale `Mythic`, `NextPity = 0`; en otro caso `NextPity = math.max(0, math.floor(pityCount)) + 1`.
  - `EconomyForgeMath.computeQuestProgress(current: number, delta: number, target: number): (number, boolean)` → **Fail-Forward** monotónico (nunca decrece, ignora `delta <= 0`/`NaN`, `math.clamp` en `[0, target]`, retorna `(progress, progress >= target)`).
  - `EconomyForgeMath.computeLoginStreakReward(streakDays: number): { Essences: number, BasicRunes: number }` → curva acotada de días `1..7` (nunca negativa ni infinita).
  - `EconomyForgeMath.computeAfkRewardScale(recentActions: number, maxPerMinute: number): number` → factor `[0..1]` que cae a `0` al alcanzar el techo por minuto (anti-AFK / anti-farm).

### `REQ-M5-03` — `src/Server/PlayerDataService.luau` (Persistencia Híbrida `ADR-005`)
- `--!strict`, `table.freeze`, `<= 220` líneas, `<= 30` líneas/función, `<= 4` params.
- Wrapper propio compatible con **ProfileStore** + **Session-Locking** (`DataStoreService` + `UpdateAsync` con sello `JobId`/timestamp y reintentos exponenciales en `pcall`; si Studio API Services está desactivado en pruebas locales, degrada limpio a sesión en memoria sin errores en consola, manteniendo estado explícito).
- Modo **fail-closed**: `PlayerDataService.isLoaded(player)` impide sobreescribir o mutar perfiles que no hayan cargado correctamente.
- Usa `ProfileSchema.createDefault`, `ProfileSchema.migrate` y `ProfileSchema.validateCurrencyDelta`.
- API pública: `init()`, `getProfile(player)`, `isLoaded(player)`, `addEssences(player, delta)`, `addRunes(player, tier, delta)`, `saveBuildPreset(player, slotIndex, spells)`, `syncClient(player)` (emite `EconomyStateSync`).
- Guardado seguro en `Players.PlayerRemoving` y `game:BindToClose()`, limpieza de conexiones en `script.Destroying`.
- **Prohibido:** `TweenService`, `ParticleEmitter`, `InvokeClient`, `SetAsync` por evento individual.

### `REQ-M5-04` — `src/Server/ArenaDropService.luau` (Drops Físicos en Arena — `IDEA-008`)
- `--!strict`, `table.freeze`, `<= 220` líneas.
- Gestiona drops físicos autoritativos en `Workspace/Drops` (`Essences`, `ManaCrystal`, `BasicRune`) con expiración automática (TTL) al derrotar rivales o durante eventos.
- Expone `init()`, `spawnDrop(dropType, amount, position)` y atiende `DropPickupRequest` con validación estricta: `typeof`, anti-`NaN`, rate-limit por `UserId`, distancia real al `HumanoidRootPart` (`<= MAX_PICKUP_DISTANCE`), eliminación atómica anti-duplicado y escala anti-AFK (`EconomyForgeMath.computeAfkRewardScale`).
- Otorga monedas únicamente vía `PlayerDataService` (nunca `DataStoreService` directo).
- Limpieza en `PlayerRemoving` y `script.Destroying`. Sin `TweenService`, `ParticleEmitter` ni `InvokeClient`.

### `REQ-M5-05` — `src/Server/RuneForgeService.luau` (`Rune Forge 5→1` + `Relic Trait Roll` — `IDEA-122`)
- `--!strict`, `table.freeze`, `<= 220` líneas.
- Atiende `RuneForgeRequest` (conversión `5 → 1` entre `Basic → Intermediate → Master → Arcane`) y `RelicRollRequest` (tirada ética con coste en `Essences`, `EconomyForgeMath.rollRelicTrait`, actualización de `PityCounter`, guardado de `Traits`/`Auras` y techo `±10%`).
- Validación anti-exploit completa (`typeof`, anti-`NaN`, rate-limit por `UserId`, verificación `PlayerDataService.isLoaded(player)`).
- Sincroniza estado actualizado con `PlayerDataService.syncClient(player)`.
- Limpieza en `PlayerRemoving` y `script.Destroying`. Sin `TweenService`, `ParticleEmitter` ni `InvokeClient`.

### `REQ-M5-06` — `src/Server/QuestService.luau` (Quests *Fail-Forward* + *Login Streaks*)
- `--!strict`, `table.freeze`, `<= 220` líneas.
- Define misiones `Daily` y `Weekly` *Fail-Forward* (daño infligido, hechizos lanzados, parries/defensas, reacciones elementales — progresan incluso perdiendo).
- Expone `init()`, `recordAction(player, actionType, amount)` (usa `EconomyForgeMath.computeQuestProgress` + `computeAfkRewardScale`) y atiende `QuestClaimRequest` (reclamo autoritativo anti-doble-claim de misiones completadas y `LoginStreak` diario vía `computeLoginStreakReward`).
- Emite `QuestStateSync` al cliente y acredita recompensas únicamente vía `PlayerDataService`.
- Limpieza en `PlayerRemoving` y `script.Destroying`. Sin `TweenService`, `ParticleEmitter` ni `InvokeClient`.

### `REQ-M5-07` — `src/Client/UI/EconomyDockView.luau` (Dock Lateral + Contadores de Economía)
- `--!strict`, `table.freeze`, `<= 220` líneas.
- 100% inglés in-game: botones laterales limpios **`GRIMOIRE`**, **`ALTAR`**, **`SHOP`** + contadores reactivos de **`Essences`** y los 4 grados de **`Runes`** (`Basic`, `Intermediate`, `Master`, `Arcane`).
- Consume exclusivamente `UITheme` y `UIAnimator.bindInteractiveButton` (cero `Color3.fromRGB`/`Enum.Font` literales).
- Escucha `EconomyStateSync` para actualizar saldos en vivo. Expone `mount(screenGui, onOpenForge)` y `destroy()` conectado a `.Destroying`.

### `REQ-M5-08` — `src/Client/UI/RuneForgeModal.luau` (Modal `Rune Forge` + `Relic Trait Roll` ToS)
- `--!strict`, `table.freeze`, `<= 220` líneas.
- Modal `CanvasGroup` con apertura controlada (`UIAnimator.openModal` / cierre limpio) y botones `UIAnimator.bindInteractiveButton`:
  - Acción **`FORGE 5→1`** → dispara `RuneForgeRequest`.
  - Acción **`RELIC ROLL`** → dispara `RelicRollRequest`.
- **Cumplimiento estricto Roblox Paid Random Items:** muestra en pantalla las probabilidades exactas desde `EconomyForgeMath.RELIC_ROLL_ODDS` (`Common`, `Rare`, `Epic`, `Mythic`) y el **Pity Counter** en vivo (`Pity: X / 10`).
- 100% inglés in-game, cero colores/fuentes hardcodeados, `.Destroying`.

### `REQ-M5-09` — Cableado en `Init.server.luau` / `Init.client.luau` + Gate Completo (`Sub-tests 1–3`)
- `src/Server/Init.server.luau` crea vía `ensureRemote` los **6 remotos nuevos** (total **15 remotos**):
  - `EconomyStateSync` (`RemoteEvent`)
  - `RuneForgeRequest` (`RemoteEvent`)
  - `RelicRollRequest` (`RemoteEvent`)
  - `DropPickupRequest` (`RemoteEvent`)
  - `QuestStateSync` (`RemoteEvent`)
  - `QuestClaimRequest` (`RemoteEvent`)
  e inicializa `PlayerDataService`, `ArenaDropService`, `RuneForgeService` y `QuestService`.
- `src/Client/Init.client.luau` monta `EconomyDockView` y `RuneForgeModal` preservando el guard idempotente `MageiaRealmsHUD`.
- Los 10 módulos de M5 superan `auditar_estricto_y_contratos`, `auditar_seguridad` y `auditar_legibilidad` con 0 errores.

### `REQ-M5-10` — Suite Lune Ejecutable (`tests/luau/m5_economy.spec.luau`)
- Presente, `--!strict`, valida `ProfileSchema` y `EconomyForgeMath` con 10 aserciones deterministas (`lune run tests/luau/m5_economy.spec.luau`).

---

## 2. Criterio de Aceptación Global M5
1. `stylua --check src` → `0 diffs` · `selene src` → `0 errors / 0 warnings / 0 parse errors`.
2. `lune` M1 (`8/8`) + M2 (`10/10`) + M3 (`10/10`) + M4 (`10/10`) + M5 (`10/10`) = **`48/48`**.
3. `python main.py --check` → `4/4 [PASS]` · `python main.py --test` → **`78/78 OK`**.
4. `rojo build default.project.json -o build.rbxlx` → `EXIT 0`.
5. Play Solo en Roblox Studio MCP: consola vacía (`0` errores), `15` remotos en `ReplicatedStorage/Remotes`, `EconomyDockView` montado sin cajas blancas y sin errores aunque API Services esté deshabilitado en Studio local.
