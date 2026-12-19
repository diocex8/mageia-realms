---
id: M6
titulo: "Catálogo Elemental V1 (4 Base + 2 Fusiones Bifurcadas), Reacciones V1, Árbol de Maestría (3 Ramas) y Fusion Altar"
estado: done
depende_de: ["M5"]
spec: "docs/specs/m6-catalog-mastery-fusion.md"
tests_adr004: "tests/test_req_m6_catalog.py"
lune_spec: "tests/luau/m6_catalog_mastery.spec.luau"
cerrado_en: "2026-12-18 (bitácoras 035/036 · 88/88 Python · 60/60 Lune · 19/19 remotes)"
---

# M6 — Catálogo Elemental V1, Reacciones V1, Árbol de Maestría (3 Ramas) y `Fusion Altar`

> **Fuentes:** `docs/specs/m6-catalog-mastery-fusion.md` (`REQ-M6-01..10`), `docs/GDD.md §4 y §5`, `docs/ART_DIRECTION.md §1 y §6`, `kb/wiki/errores-conocidos.md` (`#17`–`#19`).
> **3D Base V1 (`Water`/`Wind`):** ✅ **YA APROBADO (`031`)** — 12/12 Mesh VFX de los 4 Elementos Base V1 completados.

## Entregables Código (`src/` — rama `feat/m6-catalog-mastery-fusion`)
- [ ] **REQ-M6-01:** `Types.luau` (`7` elementos + `"Wet"`), `ElementCatalogV1.luau` puro para Lune (`25` nuevos hechizos: `Water`/`Wind`/`Ice`/`Mist`/`Storm` ×5) y fusión en `SpellDefinitions.luau` (`35` hechizos totales dentro de `±10%` DPS vs `Fire`).
- [ ] **REQ-M6-02:** Paridad 100% de los 7 elementos en `UITheme.luau` + `ElementVFXProfile.luau` y 35 iconos + 6 meshes aprobados `Water`/`Wind` + slots fusión en `AssetManifest.luau`.
- [ ] **REQ-M6-03:** `MasteryFusionMath.luau` puro para Lune (`Lv. 1..50`, 3 ramas `Offensive`/`Tactical`/`Kinetic` `<= ±10%`, Círculo/Aura `1..4` `IDEA-126`, fusiones bifurcadas `Ice`/`Mist`/`Storm` + `-25%` afinidad + `ASCENSION_TIERS`).
- [ ] **REQ-M6-04:** Reacciones V1 en `CombatRules.luau` (`Firestorm`, `Superconduct`, `Shatter`, `VaporBurst` `<= 1.25`) + `"Wet"` y `resolveIncomingReaction` en `StatusEffectService.luau`.
- [ ] **REQ-M6-05:** `MasteryService.luau` Server-Authoritative (`MasteryUpgradeRequest`, `MasteryStateSync`, vía `PlayerDataService` — ADR-005).
- [ ] **REQ-M6-06:** `FusionService.luau` Server-Authoritative (`FusionUnlockRequest`, `FusionStateSync`, descuenta `Intermediate` Runes + `Essences` vía `PlayerDataService` — ADR-005).
- [ ] **REQ-M6-07:** `GrimoireModal.luau` Reference-First (`Variant A`, regla Error `#19` `CanvasGroup → Surface`, 100% inglés, 7 elementos, 3 ramas, Aura/Círculo, `EQUIP`).
- [ ] **REQ-M6-08:** `FusionAltarModal.luau` Reference-First (`Variant A`, regla Error `#19`, rutas bifurcadas `Water+Wind → Ice/Mist` y `Water+Lightning → Storm`, descuento `-25%`).
- [ ] **REQ-M6-09:** `Init.server.luau` (`19/19` remotes) + `Init.client.luau` (cableado `GrimoireModal` + `FusionAltarModal` desde `EconomyDockView`) + gate 4/4 verde + captura Studio MCP `assets_src/exports/preview_m6_grimoire_fusion.png`.
- [ ] **REQ-M6-10:** `tests/luau/m6_catalog_mastery.spec.luau` (`12/12` en Lune → **`60/60`** Lune totales).

## Entregables Arte 3D Paralelo (`assets_src/` — rama `feat/m6-vfx-fusions-blender`)
- [ ] **6 Mesh VFX de Fusión (`<= 12,000` tris totales, `<= 2,500`/mesh, `0` ngons, `UV [0..1]`, `0` `*.blend1`):**
  - `Ice` / `Mist` (×3): `ice_shard_cluster.fbx`, `ice_frost_ring.fbx`, `mist_veil_ribbon.fbx`
  - `Storm` (×3): `storm_cyclone_funnel.fbx`, `storm_thunder_ring.fbx`, `storm_bolt_trident.fbx`
- [ ] Limpiar los 3 `*.blend1` residuales en `assets_src/blender/ui/` y entregar hoja comparativa `assets_src/exports/vfx/preview_vfx_fusions_v1.png` (Silueta B&W vs Color).

## Criterio de Listo
- `stylua` 0 diffs, `selene` 0/0/0, Lune **`60/60`**, `python main.py --check` **`4/4 [PASS]`**, `python main.py --test` **`88/88 OK`**, `rojo build` 0 errores, Play Solo consola vacía (`19/19` remotes) + `preview_m6_grimoire_fusion.png` y `preview_vfx_fusions_v1.png` aprobadas.
