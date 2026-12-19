---
id: M6
titulo: "Catálogo Elemental V1 (4 Base + 2 Fusiones Bifurcadas), Árbol de Maestría (3 Ramas) y Fusion Altar"
estado: backlog
depende_de: ["M5"]
---

# M6 — Catálogo Elemental V1, Árbol de Maestría (3 Ramas) y `Fusion Altar`

> **Fuentes:** `docs/GDD.md §4 y §5`, `docs/ART_DIRECTION.md §1 y §6`.
> **Pendiente del Dueño antes de abrir M6:** confirmar o ajustar los nombres finales de las 2 Fusiones V1 (`Water+Wind → Ice / Mist` y `Water+Lightning → Storm`).

## Entregables Código (`src/` — OpenCode)
- [ ] **Expansión 100% Data-Driven del Catálogo V1 (~30 hechizos) + Reacciones Elementales (`IDEA-103`):**
  - 4 Elementos Base: **`Fire`**, **`Water`**, **`Wind`**, **`Lightning`** (5 hechizos cada uno).
  - 2 Fusiones V1 (techo duro de 3 Tiers, 0 explosión combinatoria): **`Water + Wind → Ice` (Path A) / `Mist` (Path B)** y **`Water + Lightning → Storm`**.
  - **Reacciones V1 activas en `StatusEffectService`:** `Burn + Wind → Firestorm`, `Wet/Freeze + Lightning → Superconduct`, `Freeze + Heavy → Shatter`, `Wet/Ice + Fire → Vapor Burst` (bonus acotado `<= +25%`).
  - Envolvente de balance verificada en tests: ningún Tier II/III rompe `±10%` de poder neto frente a los elementos base.
- [ ] **Árbol de Maestría (`MasteryService` + `GrimoireModal` + Prestigio Visual `IDEA-126`):** `Mastery Lv. 1 → 50` con 3 ramas con *trade-off* real (`Offensive`, `Tactical`, `Kinetic`), **evolución visual progresiva del círculo mágico**, **Grimorio Vivo flotante** en SafeZone y **Auras de Maestría** desbloqueables por hito.
- [ ] **`Fusion Altar` (`FusionService` + UI + contrato Tier III/IV):** desbloqueo con `Intermediate Runes` + afinidad/descuento según rama dominante (sin bloquear al jugador de elegir el otro camino) + arquitectura lista para **Ascensiones / Evoluciones Magitec** (`Master Rune` / `Arcane Rune`) en LiveOps.

## Entregables Arte 3D (`assets_src/` — Antigravity Pro + Blender 3.6 LTS)
- [ ] **Paquete Mesh VFX V1 restante (`<= 2,500` tris/mesh, 0 ngons, 0 `*.blend1`):** `Water`, `Wind`, `Ice`/`Mist` y `Storm`, con siluetas distinguibles en blanco y negro (`docs/ART_DIRECTION.md §6.1`).

## Criterio de Listo
- Paridad 100% en `SpellDefinitions` / `ElementVFXProfile` / `AssetManifest`, balance `±10%` en verde, `Fusion Altar` + `Mastery Tree` probados en Play Solo y hojas de silueta Blender aprobadas.
