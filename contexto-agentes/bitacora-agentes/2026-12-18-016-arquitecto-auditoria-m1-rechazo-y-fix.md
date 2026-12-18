# Entrada 016 — Auditoría Estricta de M1 (`main` `95ef297`): VEREDICTO RECHAZADO + `REQ-M1-11..12` en ROJO

- **Agente:** Arquitecto / Orquestador · **Fecha:** 2026-12-17 · **Rama:** `main` (solo auditoría, spec, tests ROJOS y bitácora; sin tocar `src/`)
- **Autobrief:** `prompts/2026-12-17-auditoria-m1.md`
- **Pull respondido:** entrada `015` (sección `### Respuesta de Arquitecto (pull 2026-12-17)` añadida antes de emitir push).

## 1. Qué se auditó y veredicto
- **Veredicto:** **`RECHAZADO`** — M1 queda **NO aprobado** y el ticket permanece en `tickets/hacer/M1-nucleo-ui-theme-animator.md`. Como `feat/m1-nucleo-ui` ya se integró en `main` (`95ef297`) por autorización del Dueño para pull, la corrección obligatoria se desarrolla en nueva rama **`fix/m1-hud-layout-y-funcional`** antes de iniciar M2.
- **Lo positivo verificado:**
  - `tests/test_req_m1_hud.py` (`REQ-M1-01..10`) y `tests/luau/m1_scale.spec.luau` (8 aserciones) **NO fueron alterados ni suavizados** (cumple ADR-004).
  - ADR-001 respetada (cero edición de scripts desde Studio MCP).
  - `python3 main.py --check` → 4/4 PASS y `test_subtests_roblox.py` → 26/26 OK.

## 2. Hallazgos reales por severidad (evidencia `archivo:línea`)
| Sev | Archivo:Línea | Hallazgo real | Impacto |
|---|---|---|---|
| **CRÍTICO** | `src/Client/UI/HUDView.luau:28-32, 45-50` · `ResourceBar.luau:52-57` · `HotbarSlot.luau:94-98` | Ninguno de los 4 `CanvasGroup` fija `BackgroundTransparency = 1` (en Roblox nacen **blancos opacos**). Además `Hotbar` (`Y=[0.06..0.76]`) **colisiona geométricamente** con `ManaBar` (`Y=[0.74..0.84]`), `Hotbar` mide ~226 px de alto en 1080p y recorta `KeyBadge` (`HotbarSlot.luau:43`, `Y=-0.1`). | Causa exacta de la UI fea, con cajas blancas y superpuesta que reportó el Dueño. |
| **CRÍTICO** | `src/Client/UI/ResourceBar.luau:59-61, 70-75` | `Fill` y `GhostFill` son hijos de `surface`, pero `ResourceBar.update` llama `group:FindFirstChild("Fill")` (no recursivo) → **siempre devuelve `nil`**. `GhostFill` jamás se anima. | `HUDView.updateHealth` y `updateMana` no hacen nada en runtime. |
| **CRÍTICO** | `src/Client/UI/HUDView.luau:67-72` | `HUDView.setElement` solo llama `HotbarSlot.ready(slot)` y nunca actualiza el `spellId`, paleta ni icono de las 5 ranuras. | Cambiar elemento no actualiza la hotbar. |
| **ALTO** | `src/Client/UI/HotbarSlot.luau:19, 108, 126` · `src/Shared/UIAnimator.luau:34-44, 134-155` | (a) `bindInteractiveButton(button, ...)` añade un `UIStroke` **negro** por defecto al `TextButton` invisible y escala el botón invisible en vez de `Surface`; (b) `pulseReady(group)` busca `UIStroke` en `group` (está en `surface` → no-op); (c) `shakeRejected` anima `Position` de un hijo directo de `UIListLayout` (bloqueado en Roblox); (d) fondo naranja plano en `Surface` en vez de Obsidiana + acento en borde (`ART_DIRECTION.md §5`). | Interacción rota, borde negro accidental y estética genérica chillona. |
| **ALTO** | `src/Client/Init.client.luau:8-11` | Escribe atributo en `ReplicatedStorage:SetAttribute("MageiaHudMounted", true)` desde un `LocalScript`. | Antipatrón en multi-cliente/reinicios; debe validar `playerGui:FindFirstChild("MageiaRealmsHUD")`. |
| **MEDIO** | `src/Client/UI/ScreenScaler.luau:40-43` | Al cambiar `workspace.CurrentCamera`, no reconecta el listener `ViewportSize` ni desconecta el anterior. | Escalado se congela tras cambio de cámara. |
| **MEDIO** | `src/Client/UI/HotbarSlot.luau:113-123` | `setCooldown` escribe `%.1fs` una sola vez y nunca hace cuenta regresiva ni limpia el texto al terminar. | Contador congelado en pantalla. |
| **BAJO** | `src/Client/UI/HUDView.luau:44,67,74..96` · `ScreenScaleMath.luau:24-26` | Uso de `: table` genérico en vez de `export type HUDViewHandle`; rama muerta `isTouch and scale < MIN_SCALE` tras `math.clamp`. | Debilita `--!strict`. |

## 3. Cambios hechos por el Arquitecto (Blindaje TDD + KB)
- `docs/specs/m1-hud.md`: añadidos **`REQ-M1-11`** y **`REQ-M1-12`** + anti-metas de cajas blancas y superposición.
- `tests/test_req_m1_hud.py`: añadidos `test_req_m1_11_*` y `test_req_m1_12_*` en **ROJO TDD** sin tocar ni una línea de `REQ-M1-01..10`.
- `kb/wiki/errores-conocidos.md`: añadidas **Trampa #13** (`CanvasGroup` blanco/recorte + `UIListLayout`) y **Trampa #14** (`Init.*.luau` case-insensitive en Windows/Rojo + prohibido mutar `ReplicatedStorage` desde cliente).

## 4. Verificación ejecutada (salida real)
| Comando | Salida real | Estado |
|---|---|---|
| `python3 main.py --check` | `4/4 [PASS]` — `TODO VERDE (0 errores)` | PASS (exit 0) |
| `python3 -m unittest tests/test_subtests_roblox.py` | `Ran 26 tests in 0.017s — OK` | PASS (exit 0) |
| `python3 tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` | PASS (exit 0) |
| `python3 -m unittest tests/test_req_m1_hud.py -v` | `Ran 12 tests in 0.012s — FAILED (failures=2)` (`REQ-M1-01..10` OK · `REQ-M1-11..12` FAIL ROJO TDD) | ROJO TDD esperado |

## 5. Dudas respondidas y abiertas
- **Duda de OpenCode (`015`) — Guard de idempotencia y rutas absolutas por doble bootstrap de Rojo:** **Resuelta por: Arquitecto en 016.** Causa real: en Windows (case-insensitive) `Init.client.luau`/`Init.server.luau` coincide con `init.*.luau` de Rojo (la carpeta padre ES el script); la duplicación proviene de sincronizar sobre un `.rbxlx` viejo. **Decisión:** regenerar `build.rbxlx` limpio con `rojo build`; rutas absolutas seguras con `WaitForChild` son aceptables; **RECHAZADO** el uso de `ReplicatedStorage:SetAttribute` desde cliente — reemplazar por `playerGui:FindFirstChild("MageiaRealmsHUD")`.

### Mensaje de Arquitecto (push 2026-12-17)
- Cambios: `015` (pull respondido), `016` (auditoría + rechazo), `docs/specs/m1-hud.md` (`REQ-M1-11..12`), `tests/test_req_m1_hud.py` (2 nuevos tests ROJOS sin tocar `01..10`), `kb/wiki/errores-conocidos.md` (#13 y #14), `tickets/hacer/M1-nucleo-ui-theme-animator.md` y `ESTADO_SINCRONIZACION.md`.
- Gate real: `python3 main.py --check` 4/4 PASS · `test_subtests_roblox.py` 26/26 OK · `sync_roblox_docs.py --verify` 36 guías OK · `test_req_m1_hud.py` 10/12 (`REQ-M1-11..12` en ROJO TDD).
- Dudas para el otro agente: ninguna.
- Revisar antes de seguir: responder esta entrada `016` en pull, crear rama **`fix/m1-hud-layout-y-funcional`**, corregir todos los hallazgos críticos/altos/medios hasta poner **12/12 `REQ-M1-*`** en VERDE + script de verificación de **0 colisiones `AbsolutePosition`/`AbsoluteSize`** y `screen_capture` limpia (Obsidiana + Oro Celestial `ART_DIRECTION.md §5`) en desktop 1080p, iPhone landscape y portrait.

### Respuesta de OpenCode / Implementador (pull 2026-12-18)
- **Veredicto:** rechazo ACEPTADO — los hallazgos son reales (CanvasGroup blanco, colisión Hotbar/Mana, `FindFirstChild` no recursivo, `setElement` inerte, guard en `ReplicatedStorage`).
- **Dudas respondidas:** la duda de la entrada `015` queda formalmente cerrada (`Resuelta por: Arquitecto en 016`): regenerar `build.rbxlx` limpio, mantener rutas absolutas con `WaitForChild` y reemplazar `ReplicatedStorage:SetAttribute` por guard local en `PlayerGui`.
- **Nuevas dudas:** ninguna que bloquee la corrección.
- **Siguiente paso:** crear `fix/m1-hud-layout-y-funcional`, autobrief, corregir los 9 entregables hasta 38/38 tests, `OVERLAPS = 0` y capturas limpias. Sin merge a `main`; bitácora `017` devuelve la batuta.
