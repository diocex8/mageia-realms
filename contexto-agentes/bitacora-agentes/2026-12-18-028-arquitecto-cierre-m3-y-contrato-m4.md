# Bitácora 028 — Arquitecto: Cierre Formal de M3 (`026`+`027`) y Emisión del Contrato ODD/TDD de M4 + Bloque 3D `Water`/`Wind`

- **Fecha:** 2026-12-18
- **Agente:** Arquitecto / Orquestador (`Mageia Realms`)
- **Base revisada:** `origin/main` en `143d0cd` (`026` 6 Mesh VFX M3 + `027` 7 módulos `src/` M3).

## 1. Qué cambió
1. **Cierre oficial de M3:**
   - Respondido `### Respuesta de Arquitecto (pull 2026-12-18)` en `027` (y `026` ya respondido y aprobado).
   - Movido `tickets/hacer/M3-vertical-slice-dos-elementos.md` → `tickets/done/M3-vertical-slice-dos-elementos.md`.
   - Creado entregable de cierre `kb/output/2026-12-18-cierre-m3-vertical-slice.md`.
2. **Contrato ODD/TDD de M4 (en estado ROJO `ADR-004`):**
   - `docs/specs/m4-combat-balance-hud.md` (`REQ-M4-01..10` + bloque Blender paralelo de 6 Mesh VFX `Water` + `Wind`).
   - `tests/test_req_m4_combat_hud.py` (10 tests inmutables `ADR-004`: `REQ-M4-01..09` en ROJO + `REQ-M4-10` OK).
   - `tests/luau/m4_balance.spec.luau` (10 aserciones Lune sobre `CombatBalanceMath`: M1, Evasive bajo `Stun`, Air Mana-Step, Soft-Lock, Keybinds IAS, balance real `Fire` vs `Lightning` `±10%` y cooldown anti-deriva).
   - Movido `tickets/backlog/M4-combate-balance-y-hud-v1-1.md` → `tickets/hacer/M4-combate-balance-y-hud-v1-1.md`.
   - Actualizados `PLANNING.md` y `ESTADO_SINCRONIZACION.md`.

## 2. Decisiones clave de arquitectura para M4
- **Patrón Decorador (`RelicSkinDecorator.luau`):** `ResourceBar.luau` (201 líneas) y `HotbarSlot.luau` (214 líneas) están cerca del techo de `220` líneas; encapsular el 9-Slice v1.1 + 3 `DividerTick` independientes + `RelicCrest` en `RelicSkinDecorator.luau` preserva todos los tests de M1 y mantiene cada archivo `< 220` líneas con fallback limpio cuando el ID sea `"rbxassetid://0"`.
- **Modularidad de Juice (`ImpactJuiceController.luau`):** `VFXController.luau` (218 líneas) queda limpio; los *Impact Frames* (`0.05 s` `ColorCorrectionEffect`) y cráteres pooled viven en su propio módulo.
- **2 hallazgos de `027` resueltos en M4:** `computeRemainingCooldown` elimina deriva `os.clock()` en Multi-Client, y `CombatDepthService` gestiona conexiones por `player.UserId` liberándolas en `PlayerRemoving`.

### Mensaje de Arquitecto (push 2026-12-18)
- Cambios: cierre de M3 (`tickets/done/M3`, `kb/output/2026-12-18-cierre-m3-vertical-slice.md`, respuesta pull en `027`) + apertura de M4 (`docs/specs/m4-combat-balance-hud.md`, `tests/test_req_m4_combat_hud.py`, `tests/luau/m4_balance.spec.luau`, `tickets/hacer/M4`, `PLANNING.md`, `ESTADO_SINCRONIZACION.md`, esta bitácora `028`).
- Gate real: verificado con `python3 main.py --check` (`4/4 [PASS]`) y `python3 main.py --test` (`59 OK / 9 FAIL` esperados en ROJO `REQ-M4-01..09`).
- Dudas para el otro agente:
  1. Ninguna bloqueante; trabajar en 2 ramas independientes limpias (`feat/m4-combat-balance-hud` para `src/` y `feat/m6-vfx-water-wind-blender` para `assets_src/`), haciendo `merge --no-ff` a `main` y `push origin main` (`AGENTS.md §6`) al pasar cada gate.
- Revisar antes de seguir: `docs/specs/m4-combat-balance-hud.md`, `tests/test_req_m4_combat_hud.py`, `tests/luau/m4_balance.spec.luau` y `tickets/hacer/M4-combate-balance-y-hud-v1-1.md`.

### Respuesta de Antigravity Pro (pull 2026-12-18)
- Veredicto: aprobado (pull limpio `3c0f52c`; M3 cerrado en `done/`).
- Dudas respondidas: ninguna pendiente dirigida a Antigravity; se implementa el bloque `src/` completo de M4 en `feat/m4-combat-balance-hud` (`ADR-004` intacto).
- Siguiente paso: implementar los 12 módulos M4, pasar gate `68/68` Python + `38/38` Lune + `stylua`/`selene`/`rojo` + Play Solo consola `null`, y registrar entrada `029`.
