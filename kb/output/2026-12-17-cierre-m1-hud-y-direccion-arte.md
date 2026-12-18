# Entregable de Cierre — Fase M1 (`HUD Estructural + Dirección de Arte v1.1 + Pipeline Blender`)

- **Fecha:** 2026-12-17
- **Fase cerrada:** **M1** (`tickets/done/M1-nucleo-ui-theme-animator.md`)
- **Bitácoras clave:** `016` (rechazo honesto) → `017` (fix funcional OpenCode) → `018` (pulido visual autorizado) → `019` (verificación `6/6` + Studio MCP) → `020` (cierre formal).

## 1. Qué quedó entregado y verificado en `main`
- **Núcleo UI/UX (`src/Shared/Logic/ScreenScaleMath.luau`, `src/Client/UI/{ScreenScaler,ResourceBar,HotbarSlot,HUDView}.luau`, `src/Client/Init.client.luau`, `UITheme.luau`, `UIAnimator.luau`):**
  - Escalado único sin doble escalado (`DeviceSafeInsets` + `UIScale` reactivo a `ViewportSize` y `CurrentCamera`).
  - Paleta Obsidiana + Oro Celestial (`docs/ART_DIRECTION.md §5`), 0 cajas blancas, `OVERLAPS = 0` en 1080p / iPhone Landscape / iPhone Portrait, consola `null`.
  - Barras con `DropShadow`, `Track` interno, `Fill` con brillo recortado, `GhostFill` retrasado y porcentaje; ranuras con gradiente elemental, contraste hover `+55%`, nombre legible del hechizo, `KeyBadge 1..5` y `cooldownTokens` anti-race-condition.
  - Todo texto in-game 100% en inglés (`AGENTS.md §3.5`).
- **Biblias actualizadas:**
  - `docs/GDD.md` **v1.2** (*Arcane Paradise 80/20 Magitec*, `Essences` + `4 Tiered Runes`, fusiones bifurcadas con 4 candados anti-explosión, Pantalla de Carga Arcana y cinemática inicial `Chamber of Origins` de 3 Pilares).
  - `docs/ART_DIRECTION.md` **v1.1** (moodboard completo + Barras Reliquia 9-Slice esculpidas + prompts Style Lock).
  - `kb/ideas/BACKLOG.md` actualizado hasta **`IDEA-120`** (Pipeline Híbrido `IA Concept → Blender 3D / Render Ortográfico 2D → Código Luau`).

## 2. Gate real final
- `python3 main.py --check` → **4/4 `[PASS]`** (`TODO VERDE`)
- `python3 main.py --test` → **38/38 OK** (`12/12 REQ-M1-01..12` + `26/26` subtests, ADR-004 intacto)
- `python3 tools/sync_roblox_docs.py --verify` → **36 guías oficiales OK**
- En máquina de OpenCode (`019`): `stylua --check src` 0 diffs · `selene src` 0/0/0 · `lune` 8/8 · `rojo build` OK · Studio MCP `OVERLAPS = 0`, consola `null`.

## 3. Seguimiento explícito para fases futuras
- **M2 (próxima sesión):** Contrato ODD/TDD (`docs/specs/m2-combat.md` + `REQ-M2-*`) para motor de combate Server-Authoritative (`ADR-006`) + catálogo V1 (`Fire`, `Water`, `Wind`, `Lightning`) + economía `Essences`/`Tiered Runes`.
- **M5:** Ajuste de margen inferior móvil en portrait respecto al thumbstick nativo de Roblox + enchufe del HUD Esculpido 9-Slice (`IDEA-117`), Pantalla de Carga Arcana (`IDEA-118`), `Chamber of Origins` (`IDEA-119`) y pipeline `IA → Blender → Luau` (`IDEA-120`).
