---
id: M5
titulo: "Persistencia (ProfileStore Session-Lock), Economía Dual (Essences + 4 Runes), Drops, Rune Forge + Relic Trait Roll y Quests"
estado: done
depende_de: ["M4"]
spec: "docs/specs/m5-persistence-economy-forge.md"
tests_aceptacion:
  - "tests/test_req_m5_economy.py"
  - "tests/luau/m5_economy.spec.luau"
cerrado_en: "2026-12-18 (commits 406574a + 096adfd · bitácoras 032/033/034)"
---

# M5 — Persistencia, Economía Dual, Drops en Arena, `Rune Forge` + `Relic Trait Roll` y Quests *Fail-Forward*

> **Contrato completo:** `docs/specs/m5-persistence-economy-forge.md` (`REQ-M5-01` .. `REQ-M5-10`).
> **Fuentes:** `docs/GDD.md §3 y §4.3`, `kb/ideas/BACKLOG.md` (`IDEA-008`, `IDEA-122`), `ADR-005` (`ProfileStore + wrapper`).
> **Política ADR-004:** Cumplida al 100% (`0` ediciones a `tests/*`).

## Entregables Código (`src/` — `feat/m5-persistence-economy-forge` + `fix/m5-ui-dock-y-datastore`)
- [x] `src/Shared/Logic/ProfileSchema.luau`: pura en Lune (`SCHEMA_VERSION = 1`, `createDefault` con `100 Essences` + `100 Basic Runes` + 4 Tiered Runes + `BuildPresets` + `Traits`/`Auras` + `PityCounter` + `Mastery` + `LoginStreak`, `migrate` seguro, `validateCurrencyDelta`).
- [x] `src/Shared/Logic/EconomyForgeMath.luau`: pura en Lune (`RUNE_TIERS`, `FORGE_COST = 5`, `PITY_GUARANTEE_THRESHOLD = 10`, `MAX_TRAIT_POWER_DELTA = 0.10`, `RELIC_ROLL_ODDS`, `canAfford`, `computeForgeUpgrade`, `rollRelicTrait`, `computeQuestProgress`, `computeLoginStreakReward`, `computeAfkRewardScale`).
- [x] `src/Server/PlayerDataService.luau`: wrapper híbrido `ProfileStore`/Session-Lock (`ADR-005`), `UpdateAsync` con `pcall` + backoff + unwrap `existing.Data` verificado en round-trip (`unwrapOk = true`), modo fail-closed (`isLoaded`), guardado en `PlayerRemoving` + `game:BindToClose()`.
- [x] `src/Server/ArenaDropService.luau`: drops físicos en `Workspace/Drops` (`Essences`, `ManaCrystal`, `BasicRune`) con TTL, validación de distancia/anti-doble-claim/anti-AFK en `DropPickupRequest`.
- [x] `src/Server/RuneForgeService.luau`: forja `5 → 1` (`RuneForgeRequest`) y `Relic Trait Roll` (`RelicRollRequest`) con Pity Counter, techo `±10%` y desbloqueo de Traits/Auras.
- [x] `src/Server/QuestService.luau`: *Fail-Forward Daily/Weekly Quests* + *Login Streaks* (`recordAction`, `QuestClaimRequest`, `QuestStateSync`).
- [x] `src/Client/UI/EconomyDockView.luau` + `src/Client/UI/RuneForgeModal.luau`: rediseño Reference-First (`Variant A` Top-Right Twin Relic Bar + modal `CanvasGroup → Surface` con 4 tarjetas de rareza desde `RELIC_ROLL_ODDS`, barra visual de `Pity`, 100% inglés, `preview_m5_hud_dock.png` aprobada).
- [x] `src/Server/Init.server.luau` + `src/Client/Init.client.luau`: 15 remotos totales vía `ensureRemote` + montaje preservando `MageiaRealmsHUD`.

## Criterio de Listo (Gate Completo Verificado en `032`, `033` y `034`)
- [x] `stylua --check` → `0 diffs` · `selene src` → `0/0/0`.
- [x] `lune` M1..M5 = **`48/48`** (`8+10+10+10+10`).
- [x] `python main.py --check` → `4/4 [PASS]` · `python main.py --test` → **`78/78 OK`**.
- [x] `rojo build default.project.json -o build.rbxlx` → exit 0 + Play Solo Studio MCP consola vacía (15 remotos, `FORGE 5→1` probado en vivo, captura `preview_m5_hud_dock.png` aprobada).
