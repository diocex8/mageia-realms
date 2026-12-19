# Entregable de Cierre — Fase M2: Motor de Combate Server-Authoritative (`Mageia Realms`)

- **Fecha de cierre:** 2026-12-18
- **Ticket cerrado:** `tickets/done/M2-motor-combate-server-authoritative.md`
- **Bitácoras de referencia:** `021` (contrato), `022` (auditoría y fix de 7 bugs), `024` (gate local + Studio MCP), `025` (cierre formal y apertura M3)

## 1. Módulos entregados y congelados en `main`
- `src/Shared/Logic/CombatRules.luau` (`127L`, puro en Lune, `table.freeze`): `canCast`, `computeManaRegen`, `computeDiminishingReturn` (`100% → 50% → Inmune 4s` en ventana `8s`), `resolveParry` (`<= 0.28s` reflejo daño 0; guardia `0.45x`), `resolveReaction` (`Firestorm`, `Superconduct`, `Shatter` `<= 1.25x`).
- `src/Server/StatusEffectService.luau` (`153L`): DR persistente desacoplado de estado activo, `burnToken` exclusivo para `Burn` DoT, `Stun`, `Freeze`, `Knockback` y limpieza en `PlayerRemoving` + `.Destroying`.
- `src/Server/HitboxService.luau` (`114L`): `OverlapParams` + `RaycastParams`, exclusión completa del lanzador (`IsDescendantOf`), centro AoE proyectado en dirección de mira acotado por `Range`.
- `src/Server/CombatService.luau` (`208L`): inicialización diferida de remotos (0 deadlock), validación anti-exploit/anti-DoS (`#castId <= 64`, `BasePart` strict), `KnockbackForce`, inmunidad a daño/estados en parry perfecto, `CombatStateSync:FireClient`, `ReplicateSpellVFX:FireAllClients`, 0 VFX/Tween en servidor.
- `src/Server/Init.server.luau` (`33L`): creación determinista de los 4 remotos sin 2-arg `Instance.new`, arranque `CombatService.init()` + `SpellRequestService.connect(CombatService.handleCastRequest)`.

## 2. Evidencia del Gate 6/6 + Studio MCP (`024`)
| Gate | Resultado verificado |
|---|---|
| `stylua --check src` | `EXIT 0` (0 diffs) |
| `selene src` | `0 errors / 0 warnings / 0 parse errors` |
| `lune run tests/luau/m1_scale.spec.luau` | `8/8 PASS` |
| `lune run tests/luau/m2_combat.spec.luau` | `10/10 PASS` |
| `rojo build default.project.json -o build.rbxlx` | `EXIT 0` |
| Play Solo Studio MCP | Consola `null`, `MageiaServerReady = true`, 4 remotos (`CastSpellRequest`, `CombatStateSync`, `ReplicateSpellVFX`, `SelectElementRequest`) |
| `python main.py --check` / `--test` | `4/4 [PASS]` · `48/48 OK` (ADR-004 respetado al 100%) |

## 3. Paralelo aprobado en el mismo ciclo (`Piloto UI v1.1`)
- Aprobado `assets_src/exports/preview_hud_mockup.png` v1.1 (`relic_bar_frame_9slice.png` con `SliceCenter = Rect.new(142, 84, 882, 172)` 100% hueco `max_alpha=0`, `relic_bar_divider_tick.png` `32×128`, `relic_crest_medallion.png` `256×256`, Pantalla de Carga original `Astrolabe Awakening` v1.2, `0` `*.blend1`, `48` skills limpias).

## 4. Siguiente fase autorizada
- **M3 — Vertical Slice Jugable + *Game Feel* (*Arcane Flow*, `Fire`+`Lightning` en 4 fases VFX/Audio, *Arcane Surge Boons* + Mesh VFX en Blender 3.6 LTS).**
