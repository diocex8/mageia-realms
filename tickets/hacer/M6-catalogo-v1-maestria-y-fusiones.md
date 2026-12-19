---
id: M6
titulo: "Catálogo Elemental V1 (4 Base + 2 Fusiones Bifurcadas), Reacciones V1, Árbol de Maestría (3 Ramas) y Fusion Altar"
estado: en_progreso
depende_de: ["M5"]
spec: "docs/specs/m6-catalog-mastery-fusion.md"
tests_adr004: "tests/test_req_m6_catalog.py"
lune_spec: "tests/luau/m6_catalog_mastery.spec.luau"
reabierto_en: "2026-12-19 (faltan SelectElementRequest real, XP/Ramas en combate, Mix-and-Match/Presets/IAS, Altar reactivo, Libro del Grimorio, evolución Lv. 1→50, tipografía arcana e iconos)"
---

# M6 — Catálogo Elemental V1, Reacciones V1, Árbol de Maestría y `Fusion Altar` — `EN PROGRESO`

> **Fuentes:** `docs/specs/m6-catalog-mastery-fusion.md` (`REQ-M6-01..10`), `docs/GDD.md §3.1, §4 y §5`, `docs/ART_DIRECTION.md §5.5 y §6`, `docs/UI_UX_GUIDE.md §10`.
> **Estado 2026-12-19:** Catálogo de 35 hechizos, 18/18 Mesh VFX Blender y tests `REQ-M6-01..10` verdes, pero reabierta hasta completar la integración real y eliminar el aspecto de plantilla en Grimorio y Altar.

## Entregables Base (Completados en `035`/`036`)
- [x] **REQ-M6-01:** `Types.luau` (`7` elementos + `"Wet"`), `ElementCatalogV1.luau` puro (`25` nuevos hechizos → `35` totales dentro de `±10%` DPS vs `Fire`).
- [x] **REQ-M6-02:** Paridad 100% de los 7 elementos en `UITheme.luau` + `ElementVFXProfile.luau` + claves en `AssetManifest.luau`.
- [x] **REQ-M6-03:** `MasteryFusionMath.luau` puro (`Lv. 1..50`, 3 ramas `<= ±10%`, Círculo/Aura `1..4`, `Ice`/`Mist`/`Storm` + `-25%` afinidad + `ASCENSION_TIERS`).
- [x] **REQ-M6-04:** Reacciones V1 en `CombatRules.luau` (`Firestorm`, `Superconduct`, `Shatter`, `VaporBurst` `<= 1.25`) + `"Wet"` en `StatusEffectService.luau`.
- [x] **REQ-M6-05 y REQ-M6-06:** `MasteryService.luau` y `FusionService.luau` autoritativos.
- [x] **REQ-M6-07 a REQ-M6-10:** base de `GrimoireModal.luau`, `GrimoireBodyView.luau`, `FusionAltarModal.luau`, `19/19` remotes y `m6_catalog_mastery.spec.luau` (`12/12` → `60/60` Lune).
- [x] **6 Mesh VFX de Fusión en Blender (`035`):** `ice_shard_cluster.fbx`, `ice_frost_ring.fbx`, `mist_veil_ribbon.fbx`, `storm_cyclone_funnel.fbx`, `storm_thunder_ring.fbx`, `storm_bolt_trident.fbx` + `preview_vfx_fusions_v1.png`.

## Pendientes Reales para Cierre Definitivo (Reapertura 2026-12-19)
- [x] **Autoridad real de `SelectElementRequest`:** `CombatProgressionBridge.luau` valida `profile.UnlockedElements`, persiste elemento equipado, bloquea `Ice`/`Mist`/`Storm` hasta desbloquearlos y muestra `[LOCKED]` + `LockedTooltip` en `GrimoireModal` *(verificado en Play Solo `041`)*.
- [ ] **Hotbar Mix-and-Match + 3 Build Presets + Keybinds IAS (`ADR-005`):** mezclar hechizos de distintos elementos desbloqueados en los 5 slots, guardar/cargar 3 presets y remapear teclas (bloqueando `W/A/S/D/Space/Shift/Esc`).
- [x] **XP de Maestría real en combate:** `CombatProgressionBridge` invoca `MasteryService.awardMasteryXp()` en impactos/casteos válidos y aplica bonos de rama + `Relic Trait` (`±10%` techo) en `CombatService` *(verificado `MasteryStateSync` en Play Solo `041`)*.
- [x] **`FusionAltarModal` conectado al perfil real:** barras de progreso leyendo `MasteryStateSync` real, feedback de error/éxito y refresco inmediato al desbloquear *(verificado en `041`)*.
- [ ] **Animación de Libro Vivo del Grimorio (`IDEA-132`):** al abrir el Grimorio o desbloquear un elemento, animar un libro arcano abriéndose con efecto distinto por cada uno de los 7 elementos + gancho preparado para futuras **Estrellas / Sellos Constelación** (por forma y color, inspiración *Black Clover*, 100% propio).
- [ ] **Evolución Visual de Nivel (`Lv. 1 → 50` — `IDEA-133`):** 5 escalones visuales de poder (`Initiate 1–10` → `Adept 11–24` → `Archmage 25–39` → `Sovereign 40–49` → `Celestial 50`) transformando marco, cresta, ornamentos y brillo.
- [ ] **Rediseño Anti-Plantilla de Grimorio y Altar (`IDEA-134`):**
  - **Tipografía arcana dibujada / wordmarks PNG** para `ARCANE GRIMOIRE` y `FUSION ALTAR`.
  - Espaciado real (`UIPadding` + gaps) en la lista de los 7 elementos (hoy están pegados) y tarjetas de ramas.
  - **Iconografía 100% personalizada (0 rombos `◆`):** **7 Logos Elementales**, **3 Emblemas esculpidos** (`Offensive`, `Tactical`, `Kinetic`) e **iconos de los 5 hechizos** dentro de `Spell Kit Preview`.

## Criterio de Listo (Gate Definitivo)
- [ ] Todos los checkboxes en `[x]` + Grimorio/Altar integrados dentro del Menú Principal Horizontal sin look de plantilla y gate completo 100% verde.
