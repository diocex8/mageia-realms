---
id: M7
titulo: "Mundo (Continental Valley + Dojo), Onboarding (Chamber of Origins 3 Pilares), Eventos y Modos (PvPvE + Ranked 1v1/2v2)"
estado: backlog
depende_de: ["M6"]
---

# M7 — Mundo (*Continental Valley*), Onboarding (`Chamber of Origins`), Eventos y Modos (`PvPvE` / `Ranked`)

> **Fuentes:** `docs/GDD.md §1, §2, §3.1 y §4.3`, `docs/ART_DIRECTION.md §3, §4 y §5.4`, `kb/wiki/estrategia-crecimiento-roblox.md`, `kb/ideas/BACKLOG.md` (`IDEA-107`, `IDEA-119`, `IDEA-123`, `IDEA-125`, `IDEA-127`, `IDEA-128`).

## Entregables Mundo 3D (`assets_src/` + Studio MCP — Antigravity Pro / Blender + OpenCode)
- [ ] **Mapa Central (*Continental Valley*) + *3D Spatial Playground* (`IDEA-128`):** 80% fantasía arcana natural luminosa + 20% `Magitec` separado geográficamente (`Ancient Celestial` en Dojo/Templos + `Runic Industrial` en enclave dedicado), **Arcane Dojo & Sanctuary** (SafeZone central con líneas de visión 360° hacia landmarks y senderos rúnicos), **plataformas de impulso rúnico (jump pads)**, verticalidad en templos y pilares periféricos destruibles.
- [ ] **Cinemática de Bienvenida `Chamber of Origins` (3 Pilares — `< 30 s` al primer hechizo):**
  - 3 Pilares esculpidos en Blender (`FIRE`, `WATER`, `WIND`) con círculos mágicos 3D giratorios.
  - `AwakeningController` + reclamo único validado en servidor (`PlayerDataService`), entregando Starter Element + `100 Essences`, seguido de un **Cristal de Práctica** con recompensa inmediata y **protección anti-spawnkill hasta Lv. 5** (opcional/salible).

## Entregables Eventos Emergentes, Bosses, Corona, Social y Modos (`src/` — OpenCode)
- [ ] **Ciclo Dinámico + Eventos Emergentes cada 6–8 min (`WorldEventService` + `Lighting` + campana rúnica — `IDEA-107`, `IDEA-123`):**
  - Ciclo `Radiant Day` → `Golden Dusk` → `Starlit Arcane Night` (`BloomEffect <= 0.35`).
  - **Eventos mayores y climas elementales:** **`Blood Moon`**, **`Astral Eclipse`**, **`Arcane Storm`** y **`Arcane Rain`** (potencian afinidades elementales y transforman el cielo con `TweenService`).
  - **World Bosses cooperativos (*Elemental Guardian* / *Blood Moon Boss*):** combate abierto en el Valle con **recompensas proporcionales por contribución de daño** (cero robo de último golpe; todos los participantes cobran `Essences` y `Runes`).
  - **Lluvia de Runas / Meteoros de Maná (`Rune Rain`):** caída anunciada de cofres/cristales disputados con `Intermediate Rune` / `Master Rune` en templos del Valle.
  - **Fallback PvPvE permanente para servidores pequeños:** hordas de *Elemental Golems* y *Mana Anomaly Crystals* destruibles para que siempre haya acción tipo *Megabonk* incluso con 1 solo jugador.
- [ ] **Corona 3D de Racha, Aura de Líder y Bounties (`BountyService` — `IDEA-125`):** racha de `3+`/`5+` eliminaciones activa **corona 3D flotante + aura elemental visible**, multiplicador progresivo de `Essences` (`1.2x → 1.5x → 2.0x`) y **Bounty de `Essences + Rune`** para quien derrote al líder.
- [ ] **Sistema Social `Party / Squad` Co-Play (`PartyService` — `IDEA-127`, señal RFY):** invitar amigos a escuadrón sin fuego amigo, **`+15% Essences` en grupo**, cola conjunta a `2v2` y coordinación contra *World Bosses*.
- [ ] **Colas `Ranked 1v1 / 2v2`:** arenas tácticas (`80%` suelo firme + pilares destruibles que se regeneran cada `20 s`, `20%` estructura focal destruible), **stats igualados** y **`Arcane Surge Boons` desactivados** por completo.

## Criterio de Listo
- Nuevo jugador entra, elige pilar en `< 30 s`, rompe el Cristal de Práctica y combate sin errores; eventos de 6–8 min (Boss por contribución, Rune Rain, clima, Golems), Corona 3D/Bounties y Party `+15%` verificados en servidor; Ranked con 0 ventajas de stats/Surge Boons; consola `null`.
