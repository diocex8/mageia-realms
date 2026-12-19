---
id: M5
titulo: "Persistencia (ProfileStore Session-Lock), Economía Dual (Essences + 4 Runes), Rune Forge + Relic Trait Roll y Quests"
estado: backlog
depende_de: ["M4"]
---

# M5 — Persistencia, Economía Dual, `Rune Forge` + `Relic Trait Roll` y Quests *Fail-Forward*

> **Fuentes:** `docs/GDD.md §3 y §4.3`, `kb/ideas/BACKLOG.md` (`IDEA-122`), `ADR-005` (`ProfileStore + wrapper`).

## Entregables Código (`src/` — OpenCode)
- [ ] `src/Server/PlayerDataService.luau`: `ProfileStore` con Session-Locking, reintentos exponenciales (`pcall`), migración de esquema (incluyendo **Build Presets / Loadouts** de 5 hechizos, colección de **Auras/Traits**, historial de **Pity** y Maestría), guardado en `PlayerRemoving` y `game:BindToClose()`.
- [ ] **Economía Dual + Drops Físicos en Arena (`IDEA-008`, 100% inglés in-game):** `Essences` + `4 Tiered Runes` (`Basic Rune`, `Intermediate Rune`, `Master Rune`, `Arcane Rune`) + **Drops coleccionables en el mapa** (cristales de maná y runas al derrotar rivales o eventos) con validación de distancia/anti-AFK/anti-farm en servidor.
- [ ] **`Rune Forge` (`src/Server/RuneForgeService.luau` + UI):**
  - Forja determinista **`5 → 1`** (ninguna runa baja queda inútil, sumidero anti-inflación).
  - **`Relic Trait Roll` (tirada ética tipo *Megabonk*):** círculo mágico giratorio para despertar *Relic Traits* y **variantes de Aura** dentro del techo `<= ±10%`, con **probabilidades exactas visibles en UI + Pity Counter garantizado** (cumplimiento estricto Roblox Paid Random Items).
- [ ] **Retención diaria (`Fail-Forward Daily/Weekly Quests` + `Login Streaks`):** misiones que avanzan incluso perdiendo (daño infligido, parries, reacciones, hechizos lanzados) + dock lateral limpio (`GRIMOIRE`, `ALTAR`, `SHOP`) y contadores de `Essences`/`Runes`.

## Criterio de Listo
- Tests puros en Lune para `5 → 1`, probabilidades y Pity Counter, resistencia a desconexión/duplicación de monedas, Sub-test 2 anti-exploit 100% verde y Play Solo consola `null`.
