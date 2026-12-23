# `2026-12-22-051` — Antigravity — M7 Fase 1: Combate Data-Driven (7 Movesets Únicos), Fix Animaciones, FSM/Block/Parry y QA Play Solo

## 1. Qué cambió
- **37 módulos Luau (`--!strict`)** actualizados/creados en `src/Shared` (9), `src/Server` (11) y `src/Client` (17): `ElementRegistry`, `MovesetConfig`, `CombatStateMachine` (8 estados), `InputBuffer` (`0.15 s`), `CombatRules.resolveDefense`, `CombatStateService`, `CombatDefenseHelper`, `SpellPatternExecutor`, `HitboxService` (`queryBox`/`querySpherecast`, `0 .Touched`), `AnimationTrackCache`, `CharacterAnimationController` (`Looped=false`, `stopAction`, `stopLoop`, `bindImpactMarker`), `CombatCameraController` (Trauma Shake rotacional sin drift), `InputDefenseController` (`F` exclusivo Block/Parry), `InputCastHelper`, `SoftLockHelper`, `VFXMetaResolver`, `ClientHealthBinder`, `ClientCombatState`, `MouseAimResolver` (Shift-Lock limpio).
- **2 nuevas specs Lune:** `tests/luau/m7_moveset_parity.spec.luau`, `tests/luau/m7_state_machine.spec.luau`.
- **Docs split (sin tocar `tests/test_*.py`):** `docs/HUD_LOADING_GUIDE.md`, `docs/VFX_M7_STANDARD.md`.
- **Place sincronizada y guardada:** `Mageia Realms Dev` **`v33`** (incluyendo sincronización de contenedores padre Rojo `ServerScriptService.Server` y `StarterPlayerScripts.Client`).
- **Memoria y QA:** `kb/wiki/errores-conocidos.md` (`#56`), `kb/raw/2026-12-22-m7-fase1-bug-hunt.md`, `kb/output/2026-12-22-sesion-m7-fase1.md`, `PLANNING.md`, `ESTADO_SINCRONIZACION.md` y 4 capturas `1280×720` en `assets_src/exports/qa_m7_f1/`.

## 2. Por qué y alternativas descartadas
- Separar `ElementRegistry` + `MovesetConfig` elimina el clonado `"M1_Hit" -> Fire` y garantiza 7 identidades reales (4 hits M1 + 5 arquetipos tácticos) verificables en Lune sin Studio.
- Mover `bindImpactMarker` y `freezeAnimator` a `AnimationTrackCache` permitió restaurar `stopAction()` y `stopLoop()` en `CharacterAnimationController` manteniendo `194 <= 220` líneas.
- Se descartó mutar módulos vía `require()` en `execute_luau` tras comprobar que corre en una VM aislada; todo QA live usó Remotes reales.

## 3. Errores encontrados y corregidos en Play Solo (4 bugs reales)
1. `MobilityController:54` → `AnimController.stopAction()` nil (añadido).
2. `LobbyCameraController:152,164` → `CharacterAnimationController.stopLoop()` nil (añadido).
3. `ServerScriptService.Server` (`Script` contenedor Rojo) tenía código M6.5 viejo → bloqueaba `Server.Init` y dejaba sin crear `BlockStateRequest` (`19` vs `20` remotes). Sincronizado a `3096` B.
4. `StarterPlayerScripts.Client` (`LocalScript` contenedor Rojo) tenía código M6.5 viejo (`7270` B). Sincronizado a `6190` B.

Registrados en `kb/wiki/errores-conocidos.md` como **`#56`**.

## 4. Verificación con salida real
- `stylua --check src tests/luau` → `EXIT 0`
- `selene src` → `0 errors, 0 warnings, 0 parse errors`
- `python main.py --check` → `4/4 [PASS]` (`35 hechizos, 7 elementos, 4 catálogos congelados`)
- `python main.py --check-arch` → `5/5 [PASS]`
- `python main.py --test` → `99/99 OK` (`Ran 99 tests in 1.035s`)
- `python main.py --check-rules` → `23/23 PASS (100.0%)` (`INICIO 7/7`, `MEDIO 11/11`, `FINAL 5/5`)
- `lune run tests/luau/*.spec.luau` → `10/10 PASS`
- `rojo build -o build.rbxlx` → `EXIT 0`
- **Play Solo live Tests A–D:** `Fire` (`8/10/12/18`), `Wind` (`6/8/10/15`), `Water` (`7/9/11/16`), `Ice` (`9/11/13/19`); `Fire_4`/`Wind_4`/`Water_4` `Looped=false` `Action4` finalizan limpios; Block `F` `Action3` + `5` slots visibles + `BLOCKED` `2.4` + `GUARD BREAK!` `21.042` (`MageiaGuardActive: true -> false`); `Ice_1` 3 proyectiles, `Wind_1` 2 crecientes, `Water_3` 2 pulsos; estrés/respawn/fuzz `0` errores Lua.

## 5. Dudas abiertas y observaciones para siguientes fases
1. **Aprobación para arrancar M7 Fase 2** (Movilidad PvP 8-Dir `LinearVelocity`, Stamina, Side/Back/Front-Dash, Dash-Attack, Evasive y ajustes de encadenamiento M1→M1 en `CombatStateMachine`).
2. Ajustar en **Fase 4** el margen superior del título `ARCANE SURGE · PICK 1 [Z / X / C]` respecto a sus tarjetas.
3. Reemplazar los 2 Flipbooks `4×4` con warning CDN (`138296677020630`, `111836961189798`) y el audio Layered `< 7 kHz` en **Fase 3**.

### Mensaje de Antigravity (push)
M7 Fase 1 quedó implementada, depurada en Play Solo vivo (`4` bugs reales corregidos), verificada al `100%` en todos los gates (`99/99`, `10/10` Lune, `23/23` reglas, `selene=0`, `stylua=0`, `rojo=0`), guardada en `Mageia Realms Dev v33` y mergeada a `origin/main`. Quedo en espera de luz verde del Dueño para iniciar **M7 Fase 2**.
