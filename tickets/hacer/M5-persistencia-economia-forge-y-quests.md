---
id: M5
titulo: "Persistencia (ProfileStore Session-Lock), Economía Dual (Essences + 4 Runes), Drops, Rune Forge + Relic Trait Roll y Quests"
estado: hacer
depende_de: ["M4"]
spec: "docs/specs/m5-persistence-economy-forge.md"
tests_aceptacion:
  - "tests/test_req_m5_economy.py"
  - "tests/luau/m5_economy.spec.luau"
---

# M5 — Persistencia, Economía Dual, Drops en Arena, `Rune Forge` + `Relic Trait Roll` y Quests *Fail-Forward*

> **Contrato completo:** `docs/specs/m5-persistence-economy-forge.md` (`REQ-M5-01` .. `REQ-M5-10`).
> **Fuentes:** `docs/GDD.md §3 y §4.3`, `kb/ideas/BACKLOG.md` (`IDEA-008`, `IDEA-122`), `ADR-005` (`ProfileStore + wrapper`).
> **Política ADR-004:** Prohibido modificar o suavizar `tests/test_req_m5_economy.py` o `tests/luau/m5_economy.spec.luau`.

## Entregables Código (`src/` — Rama `feat/m5-persistence-economy-forge`)
- [ ] `src/Shared/Logic/ProfileSchema.luau`: pura en Lune (`SCHEMA_VERSION = 1`, `createDefault` con `100 Essences` + `100 Basic Runes` + 4 Tiered Runes + `BuildPresets` + `Traits`/`Auras` + `PityCounter` + `Mastery` + `LoginStreak`, `migrate` seguro, `validateCurrencyDelta`).
- [ ] `src/Shared/Logic/EconomyForgeMath.luau`: pura en Lune (`RUNE_TIERS`, `FORGE_COST = 5`, `PITY_GUARANTEE_THRESHOLD = 10`, `MAX_TRAIT_POWER_DELTA = 0.10`, `RELIC_ROLL_ODDS`, `canAfford`, `computeForgeUpgrade`, `rollRelicTrait`, `computeQuestProgress`, `computeLoginStreakReward`, `computeAfkRewardScale`).
- [ ] `src/Server/PlayerDataService.luau`: wrapper híbrido `ProfileStore`/Session-Lock (`ADR-005`), `UpdateAsync` con `pcall` + backoff, modo fail-closed (`isLoaded`), guardado en `PlayerRemoving` + `game:BindToClose()`, `addEssences`, `addRunes`, `saveBuildPreset`, `syncClient`.
- [ ] `src/Server/ArenaDropService.luau`: drops físicos en `Workspace/Drops` (`Essences`, `ManaCrystal`, `BasicRune`) con TTL, validación de distancia/anti-doble-claim/anti-AFK en `DropPickupRequest`.
- [ ] `src/Server/RuneForgeService.luau`: forja `5 → 1` (`RuneForgeRequest`) y `Relic Trait Roll` (`RelicRollRequest`) con Pity Counter, techo `±10%` y desbloqueo de Traits/Auras.
- [ ] `src/Server/QuestService.luau`: *Fail-Forward Daily/Weekly Quests* + *Login Streaks* (`recordAction`, `QuestClaimRequest`, `QuestStateSync`).
- [ ] `src/Client/UI/EconomyDockView.luau` + `src/Client/UI/RuneForgeModal.luau`: dock lateral (`GRIMOIRE`, `ALTAR`, `SHOP`) + contadores `Essences`/`4 Runes` + modal con `FORGE 5→1`, `RELIC ROLL`, **probabilidades exactas visibles** y **Pity Counter** (100% inglés in-game, `UITheme`/`UIAnimator`).
- [ ] `src/Server/Init.server.luau` + `src/Client/Init.client.luau`: 15 remotos totales vía `ensureRemote` + montaje preservando `MageiaRealmsHUD`.

## Criterio de Listo (Gate Completo)
- [ ] `stylua --check src` → `0 diffs` · `selene src` → `0/0/0`.
- [ ] `lune` M1..M5 = **`48/48`** (`8+10+10+10+10`).
- [ ] `python main.py --check` → `4/4 [PASS]` · `python main.py --test` → **`78/78 OK`**.
- [ ] `rojo build default.project.json -o build.rbxlx` → exit 0 + Play Solo Studio MCP consola vacía (15 remotos, `EconomyDockView` montado sin cajas blancas).
