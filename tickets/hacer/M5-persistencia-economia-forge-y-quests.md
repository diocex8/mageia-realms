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
- [ ] **`ArenaDropService` jugable en mapa:** spawner periódico de cristales/runas sobre la arena + detector cliente de recogida → `DropPickupRequest` sumando `Essences`/`Runes`/curación en tiempo real.
- [ ] **`RuneForgeModal` multi-tier + feedback + cero rombos `◆`:** selector de tier (`Basic → Intermediate → Master → Arcane`), aviso claro si faltan runas/essences, **wordmark de tipografía arcana** y **4 Crestas de Rareza personalizadas** (`Common`, `Rare`, `Epic`, `Mythic`) + logos de las 4 Runas.
- [ ] **`QuestService` conectado al combate + botón compacto de `QUESTS` en la UI in-game:** invocar `QuestService.recordAction()` al castear, dañar y disparar reacciones + botón compacto directamente en la UI al entrar al juego para ver/reclamar misiones diarias/semanales y racha diaria (sin ocupar sección en el Menú Principal).
- [ ] **Rediseño completo de `EconomyDockView` (`IDEA-135`):** despegar contadores (`B 100` hoy choca con `I 0`), quitar abreviaturas crípticas (`B/I/M/A`), usar **5 logos esculpidos propios** (`Essences` + `Basic`/`Intermediate`/`Master`/`Arcane Rune`), tooltips claros y micro-efectos de brillo al ganar/gastar.

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + Drops recogibles, Forja multi-tier con feedback, Quests reclamables desde botón in-game, `EconomyDockView` espaciado con logos reales y gate 100% verde.
