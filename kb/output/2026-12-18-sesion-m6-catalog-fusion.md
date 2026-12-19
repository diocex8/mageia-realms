---
tipo: output
estado: validado
tema: [M6, entrega, gate, catalogo, maestria, fusiones]
fecha: 2026-12-18
entrada: 036
---

# Entregable de sesión — M6 Catálogo V1, Maestría y Fusiones (`OpenCode`)

## Output observable
- **35 hechizos en 7 kits** (`Fire`, `Lightning`, `Water`, `Wind`, `Ice`, `Mist`, `Storm`) con DPS dentro de `±10%` vs `Fire` (`26.615`).
- **Reacciones V1** (`Firestorm`, `Superconduct`, `Shatter`, `VaporBurst`) con bonus `<= 1.25` y estado `Wet`.
- **Maestría Lv. 1..50**, 3 ramas con trade-off `<= ±10%`, círculo/aura `1..4`.
- **Fusion Altar bifurcado** (`Ice`/`Mist` desde `Water+Wind`, `Storm` desde `Water+Lightning`) con descuento `-25%` por afinidad y contrato `ASCENSION_TIERS` Tier III/IV.
- **2 modales Reference-First** (`GrimoireModal`, `FusionAltarModal`) con Error `#19` resuelto.

## Gate real
| Comando | Salida |
|---|---|
| `stylua --check src tests/luau/` | `0` diffs |
| `selene src/` | `0 errors / 0 warnings / 0 parse errors` |
| Lune M1–M6 | `8+10+10+10+10+12 = 60/60`, `LUNE_FAILED=0` |
| `python main.py --check` | `4/4 [PASS] · TODO VERDE (0 errores)` · paridad `35 hechizos, 7 elementos` |
| `python main.py --test` | `Ran 88 tests ... OK` |
| `rojo build default.project.json -o build.rbxlx` | `ROJO=0` |
| Studio MCP Play Solo | `Game Started` / `Game Stopped`, consola `null`, `REMOTE_COUNT=19` |
| Requests en runtime | `MasteryUpgradeRequest{branch="Tactical"}`, `FusionUnlockRequest{recipeId="Ice"}` desde Client, sin errores |
| Evidencia visual | `assets_src/exports/preview_m6_grimoire_fusion.png` (`290,957 B`) |

## Decisiones registradas
- `ElementCatalogV1` + `MasteryFusionMath` puros para Lune; `SpellDefinitions` inyecta 25 hechizos antes de `table.freeze`.
- Servicios M6 solo escriben vía `PlayerDataService` (ADR-005); rate-limit por `UserId`, anti-NaN `v ~= v`, validación de magnitud y limpieza en `PlayerRemoving`/`.Destroying`.
- `CanvasGroup` transparente + `Frame("Surface")` con gradiente (Error `#19`); `ModalKit` evita duplicar el patrón.
- Correlativo `036` porque `035` fue usado por Antigravity (Mesh VFX de fusiones).

## Límite honesto
`execute_luau` en el datamodel `Server` usa una caché de `require` independiente, por lo que no se pudo confirmar el perfil vivo tras inyectar recursos para un desbloqueo exitoso. Se verificó el disparo real de ambos remotes, `19/19` remotes y consola vacía; con el perfil por defecto de Studio el desbloqueo se rechaza por diseño (anti-exploit).

## Siguiente
Arquitecto: auditar `036` + PNG y cerrar `M6`. Dueño: subir assets a Creator Dashboard. Fase siguiente: `M7`.
