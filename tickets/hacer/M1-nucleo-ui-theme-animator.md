---
id: M1
titulo: "Núcleo UI/UX Estructural: ScreenScaleMath, ScreenScaler, ResourceBar, HotbarSlot y HUDView"
estado: en_progreso
depende_de: ["F0", "F0.5"]
spec: "docs/specs/m1-hud.md"
tests_aceptacion:
  - "tests/test_req_m1_hud.py"
  - "tests/luau/m1_scale.spec.luau"
reabierto_en: "2026-12-19 (faltan iconos reales, skins 9-Slice enlazados y pulido móvil portrait)"
---

# M1 — Núcleo UI/UX Anti-Genérico (`ScreenScaler` + `ResourceBar` + `HotbarSlot` + `HUDView`) — `EN PROGRESO`

> **Contrato completo:** `docs/specs/m1-hud.md` (`REQ-M1-01` .. `REQ-M1-12`).
> **Política ADR-004:** Cumplida al 100% — 0 tests modificados o suavizados.
> **Estado 2026-12-19:** Base técnica y tests `REQ-M1-01..12` en verde, pero reabierta por decisión del Dueño hasta cerrar integración visual real y pulido definitivo.

## Entregables Base (Completados)
- [x] `src/Shared/Logic/ScreenScaleMath.luau` (lógica pura sin `game:GetService`, base `1920×1080`, clamp `[0.55, 1.35]`, targets táctiles ≥ `48 px`).
- [x] `src/Client/UI/ScreenScaler.luau` (`DeviceSafeInsets`, `UIScale` reactivo a `ViewportSize` y `CurrentCamera`, limpieza `.Destroying`).
- [x] **[FIX `REQ-M1-11` + Pulido `018`]** Cero cajas blancas, `UIListLayout` vertical sin doble escalado ni superposición, paleta limpia Obsidiana + Oro Celestial (`ART_DIRECTION.md §5`), `ResourceBar` con `Track`/`Sheen`/`GhostFill`/`100%`, `HotbarSlot` con relieve/nombre/`setSpell`.
- [x] **[FIX `REQ-M1-12`]** Guard local en `PlayerGui`, reconexión `ViewportSize` en `ScreenScaler`, `UIAnimator` dirigido a `Surface`, cuenta regresiva segura `cooldownTokens` y `export type HUDViewHandle`.
- [x] **Fixes de combate/HUD (2026-12-18):** Recarga líquida de maná + `RegenEdge` cian, Vida congelada en `0%` al morir y reset limpio al reaparecer, barrido de cooldown deduplicado (Error `#29`) con `SpellName` atenuado durante CD.

## Pendientes Reales para Cierre Definitivo (Reapertura 2026-12-19)
- [ ] **HUD Health/Mana 1:1 (Compuesto 3 Partes — reemplaza 9-Slice roto):** Medallón Octogonal (`ScaleType.Fit`, `ClipsDescendants = false`) + 2 barras apiladas (`HEALTH` `"562 / 720"` + `GhostFill`, `MANA` `"320 / 500"`), cabeceras externas, End-Caps `ScaleType.Fit` (PROHIBIDO `ScaleType.Slice`) y divisores dorados `25/50/75%` vía `MagitecKit.luau`.
- [ ] **Iconos personalizados de hechizos en la Hotbar:** reemplazar el texto temporal (`Fireball`, `Solar Burst`, etc.) por los 35 iconos `512×512 PNG` transparentes (Style Lock *Hades*) en `AssetManifest.Icons`.
- [ ] **Tipografía arcana coherente en `UITheme.luau` (`ARCH-03`):** sustituir `BuilderSans` en `FontDisplay` por tipografía arcana (`Cinzel`/`Fondamento`) + wordmarks donde corresponda (`IDEA-134`).
- [ ] **Margen inferior móvil Portrait:** ajustar posición de `HUDView` en móvil (`844×390` y portrait) para 0 solapes con el thumbstick nativo de Roblox.
- [ ] **Slot visual de movilidad (`Mana-Step Q`) y avisos discretos de defensa (`F PARRY · R EVASIVE`)** integrados limpiamente junto a la Hotbar sin ruido.

## Criterio de Listo (Gate Definitivo)
1. Todos los checkboxes anteriores en `[x]` + `python main.py --check` (`4/4 PASS`), `python main.py --test`, `lune`, `selene`, `stylua --check`, `rojo build` y Play Solo verificado en PC + Móvil Portrait sin errores.
