---
id: M5
titulo: "Persistencia (ProfileStore Session-Lock), Economía Dual (Essences + 4 Runes), Drops, Rune Forge + Relic Trait Roll y Quests"
estado: en_progreso
depende_de: ["M4"]
spec: "docs/specs/m5-persistence-economy-forge.md"
tests_aceptacion:
  - "tests/test_req_m5_economy.py"
  - "tests/luau/m5_economy.spec.luau"
reabierto_en: "2026-12-19 (faltan spawner/recogida Drops, RuneForge multi-tier + feedback + iconos, QuestService conectado + botón QUESTS in-game y rediseño EconomyDockView)"
---

# M5 — Persistencia, Economía Dual, Drops en Arena, `Rune Forge` y Quests — `EN PROGRESO`

> **Contrato completo:** `docs/specs/m5-persistence-economy-forge.md` (`REQ-M5-01` .. `REQ-M5-10`).
> **Política ADR-004:** Cumplida al 100% (`0` ediciones a `tests/*`).
> **Estado 2026-12-19:** Servicios backend y tests `REQ-M5-01..10` verdes, reabierta para conectar Drops físicos, Quests jugables con botón in-game, selector multi-tier en Shop y rediseño anti-plantilla de `EconomyDockView` y `RuneForgeModal`.

## Entregables Base (Completados)
- [x] `src/Shared/Logic/ProfileSchema.luau` + `src/Shared/Logic/EconomyForgeMath.luau` (puros en Lune).
- [x] `src/Server/PlayerDataService.luau` (Session-Lock, `UpdateAsync`, unwrap `existing.Data`, `BindToClose`).
- [x] `src/Server/ArenaDropService.luau`, `src/Server/RuneForgeService.luau`, `src/Server/QuestService.luau`.
- [x] `src/Client/UI/EconomyDockView.luau` + `src/Client/UI/RuneForgeModal.luau` (migrado a `ModalKit.createShell`, 0 click-through).

## Pendientes Reales para Cierre Definitivo (Reapertura 2026-12-19)
- [x] **`ArenaDropService` jugable en mapa:** `ArenaDropSpawner.luau` + `ArenaDropController.luau` + toasts `+Essences`/`+Runes` *(verificado en Play Solo `041`: `BasicRune`, `B 110 → B 115`)*.
- [ ] **`RuneForgeModal` multi-tier + feedback + cero rombos `◆` (`ARCH-02`):** selector de tier y feedback implementados en `041`; falta eliminar `ModalKit.addDiamond` vía `MagitecKit`, **wordmark/tipografía arcana** y **4 Crestas de Rareza personalizadas** (`Common`, `Rare`, `Epic`, `Mythic`) + logos de las 4 Runas.
- [x] **`QuestService` conectado al combate + botón compacto de `QUESTS` en la UI in-game:** `CombatProgressionBridge` llama `QuestService.recordAction()` en casteos/daño/reacciones + `QUESTSButton` y `QuestPopoverView.luau` *(verificado en Play Solo `041`: `LoginStreak` y `DailyCasts 3/15`)*.
- [ ] **Cierre de `EconomyDockView` v2 (`IDEA-135` + Error `#37`):** etiquetas `ESS/BAS/INT/MST/ARC` y `0` solapes resueltos en `043`; falta **Fix `#37`** (NUNCA ocultar `ALTAR`/`SHOP` al pulsar `F` o entrar en combate), eliminar `ModalKit.addDiamond` y enlazar los **5 logos esculpidos propios**.

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + Drops recogibles, Forja multi-tier con feedback, Quests reclamables, `EconomyDockView` siempre visible (`#37`) con logos reales y gate completo (`--check` + `--check-arch`) 100% verde.
