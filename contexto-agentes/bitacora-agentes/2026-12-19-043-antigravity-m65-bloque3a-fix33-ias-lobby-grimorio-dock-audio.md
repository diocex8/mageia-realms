# 2026-12-19 · 043 · Antigravity · M6.5 Bloque 3A (Fix #33, Keybinds IAS, Lobby Horizontal, Grimorio Libro Vivo, EconomyDockView v2 y Audio 4 Fases)

- **Agente:** Antigravity (Implementador Luau `--!strict` + QA Studio MCP)
- **Rama:** `feat/m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio` → merge `--no-ff` en `main`
- **Contrato ejecutado:** `prompts/2026-12-19-m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio.md` (`AGENTS.md §3–§6`, `ADR-001`, `ADR-004`, `ADR-005`)

## 1. Qué cambió (archivos exactos)
### Módulos nuevos (5)
1. `src/Client/KeybindController.luau`: catálogo IAS remapeable (`Spell1..5`, `ManaStep`, `Guard`, `Evasive`, `Slide`, `SoftLock`), bloqueo de `W/A/S/D/Space/LeftShift/RightShift/Escape/Return/Slash/None`, swap en colisión y suscripción `onChanged`.
2. `src/Client/UI/KeybindModal.luau`: modal compacto `"KEYS"` registrado en `ModalKit`, escucha de teclado, botón `RESET` y estado de error/éxito con `AudioController`.
3. `src/Client/UI/LobbyMenuView.luau`: Menú Principal / Lobby horizontal tipo *Shindo Life* (`Quad/Out 0.24 s`, `<`/`>`/`A`/`D`/flechas, 4 tarjetas `PLAY / ARENA`, `GRIMOIRE`, `FUSION ALTAR`, `RUNE FORGE` + `KEYS`, 1 sola fuente de verdad UI en `ZIndex = 7`, cero `old*`).
4. `src/Client/UI/ArenaContextBar.luau`: barra contextual Top-Left (`Y = 0.085`) con badge `SAFEZONE`/`IN COMBAT`/`ARENA`, botón `MENU` (bloqueado en combate con `"IN COMBAT · WAIT"`), tracker clicable `QuestProg` y callback `OnCombatStateChanged`.
5. `src/Client/UI/GrimoireRankStyle.luau`: lógica visual de Libro Vivo (apertura horizontal `Quad/Out`, flash de borde elemental), `ConstellationSeal`, los 5 rangos `Lv. 1→50` (`INITIATE`/`ADEPT`/`ARCHMAGE`/`SOVEREIGN`/`CELESTIAL`), `formatLockedReason` y `refreshSpellKit` con soporte `SpellIcon1..5`.

### Módulos actualizados (13)
1. `src/Server/MasteryService.luau`: separación entre `syncMasteryProgress` (usado por `awardMasteryXp` y `handleUpgradeRequest`, omite `equipped`/`loadout`) y `syncFullSnapshot` (join y `SelectElementRequest`) — **Fix `#33A`**.
2. `src/Server/CombatService.luau`: `lastRejectSync` con throttle `0.25 s` por `UserId` (limpio en `PlayerRemoving`) para re-sincronizar `CombatStateSync` ante rechazos por drift — **Fix `#33B`**.
3. `src/Client/UI/HotbarSlot.luau`: añadido `HotbarSlot.setKeyLabel(group, label)` para sincronizar `KeyBadge` en vivo.
4. `src/Client/UI/HUDView.luau`: `setElement` delega en `setSlotSpell` (no resetea cooldown si el `spellId` no cambió — **Fix `#33A`**); añadidos `setVisible` y `setKeyLabel`.
5. `src/Client/UI/GrimoireModal.luau` + `src/Client/UI/GrimoireBodyView.luau`: Fix `#33A` en `onMasterySync`, apertura Libro Vivo + `AudioController.playUiSfx("BookFlip")`, 5 rangos visuales `Lv. 1→50`, `ConstellationSeal`, `SpellIcon1..5` y `UIPadding`.
6. `src/Client/UI/EconomyDockView.luau`: rediseño v2 (`MinSize (440, 78)`, `MaxSize (560, 96)`), etiquetas `ESS`/`BAS`/`INT`/`MST`/`ARC` sin abreviaturas `B/I/M/A`, tooltips hover, soporte `AssetManifest.EconomyIcons`, pulso + `CurrencyGain` SFX, botón `KEYS`, `setVisible` y `setCombatMode`.
7. `src/Client/UI/SurgeBoonBar.luau`: `Position = UDim2.fromScale(0.5, 0.085)` + guard de bloqueo en Lobby (`isLobbyOpen`).
8. `src/Client/StatusVisualController.luau`: `StunAlertBanner.Position = UDim2.fromScale(0.5, 0.21)`.
9. `src/Client/InputController.luau`: `BindActionAtPriority` (`High.Value = 3000`, `Sink` en Arena / `Pass` en modal o lobby, firma variádica `...: Enum.KeyCode`), debounce `0.12 s` por slot, lectura dinámica de `KeybindController`, bloqueo con `LobbyMenuView.isOpen()` y notificación a `ArenaContextBar.notifyCombatActivity()`.
10. `src/Client/CombatDepthController.luau` + `src/Client/MobilityController.luau`: lectura dinámica de `KeybindController` (`Evasive`/`SoftLock`/`Slide`), bloqueo en Lobby y SFX `Hit1..3`/`Parry`.
11. `src/Client/Init.client.luau`: desactiva `CoreGuiType.Backpack` + `PlayerList`, secuencia `LoadingScreen (0.25→1.00) → LobbyMenuView → enterArena/returnToLobby`, registro de 5 modales en `ModalKit` y cero `old*`.
12. `src/Shared/AssetManifest.luau` + `src/Client/AudioController.luau`: `AssetManifest.SpellPhases` (`7×4`), `EconomyIcons`, `Wordmarks` y `Audio` transversales (`BookFlip`, `CurrencyGain`, `LevelUp`, `Hit1..3`, `Parry`, `ReturnMenu`) preservando los 24 IDs aprobados y literales `"rbxassetid://0"` en `Icons`; `AudioController.playSpellPhase` con fallback a `ElementVFXProfile` y `PlaybackSpeed ±8%`.

## 2. Errores encontrados y correcciones (Error #34)
- **Bug en Play Solo inicial (`Error #34`):** pasar `keyB = nil` explícito a `ContextActionService:BindActionAtPriority(..., keyA, keyB)` lanzó `BindAction called with an invalid hotkey` abortando `Init.client.luau` antes de cerrar `LoadingScreen`. Corregido cambiando `bindPress` a firma variádica `...: Enum.KeyCode` y documentado en `kb/wiki/errores-conocidos.md` (`#34`).
- **Paridad/Auditoria:** `AssetManifest.Icons` conserva `"rbxassetid://0"` literal por clave para `auditor.py`, `KeybindController` usa `Enum.KeyCode.None` y `table.clone` (`selene 0/0/0`), y `KeybindModal` usa `type ActionSpec` + `box: { number }` (`<= 4` parámetros).

## 3. Verificación real (salidas exactas)
### Gate automatizado local
- `stylua --check src/ tests/luau/`: `EXIT 0` (`0` diffs)
- `selene src/`: `0 errors, 0 warnings, 0 parse errors` (`EXIT 0`)
- `lune` (`60/60 PASS`):
  - `[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK`
  - `[PASS] m2_combat.spec.luau: 10/10 aserciones REQ-M2-01..04 OK`
  - `[PASS] m3_slice.spec.luau: 10/10 aserciones REQ-M3-01..02 OK`
  - `[PASS] m4_balance.spec.luau: 10/10 aserciones REQ-M4-01..02 OK`
  - `[PASS] m5_economy.spec.luau: 10/10 aserciones REQ-M5-01..02 OK`
  - `[PASS] m6_catalog_mastery.spec.luau: 12/12 aserciones REQ-M6-01..04 OK`
- `python main.py --check`: `4/4 [PASS]` — `RESULTADO: TODO VERDE (0 errores)` (`EXIT 0`)
- `python main.py --test`: `Ran 88 tests in 0.408s — OK` (`git diff --name-only tests/` vacío — `ADR-004`)
- `rojo build default.project.json -o build.rbxlx`: `Built project to build.rbxlx` (`EXIT 0`)

### Play Solo real en Roblox Studio MCP (`build.rbxlx`, `studio_id: 55b2f0c8`)
- **Consola (`get_console_output`):** `0` errores/warnings de juego (`Remotes=19 RF=0`).
- **Startup + CoreGui + TopBar:** `LoadingDismissed=true`, `Backpack=false`, `PlayerList=false`, `LobbyVis=true HudVis=false CtxVis=false DockVis=false`, `SurgeBoonY=0.085`, `StunBannerY=0.210`.
- **Keybinds IAS reales (click UI + teclado real):** `W` → `Status=Reserved key blocked | Slot1Badge=1`; `V` → `Status=Bound Spell1 → V | Slot1Badge=V`; `RESET` → `Slot1BadgeReset=1`.
- **Entrada a Arena + `EconomyDockView` v2:** `LobbyVis=false HudVis=true CtxVis=true DockVis=true`, `DockLabels=[ESS 100, BAS 100, INT 0, MST 0, ARC 0] Overlaps=0`.
- **Error `#33` (regresión):** `CAS` confirma `MageiaSpell1..5` + `MageiaManaStep` + `MageiaArcaneGuard` en `pri=3000` (`High`). Tecla real `5` disparó `Slot5CD='21.7s'`; al castear `Slot1` inmediatamente (`MasteryStateSync` activo) `Slot5CD` siguió bajando intacto (`'2.0s'`). En Mix-and-Match (`EquipSlot(1, "Fire_2")`), tras castear `Fire_2`: `Before='Solar Burst' AfterCast='Solar Burst' CD='4.7s'`.
- **ContextBar + Lobby retorno:** En `ZoneBadge='IN COMBAT'`, clicar `ReturnMenuButton` mantuvo `LobbyVis=false HudVis=true`; al volver a `SAFEZONE`, clicar `ReturnMenuButton` retornó a `LobbyVis=true HudVis=false CtxVis=false DockVis=false`.
- **Grimoire Libro Vivo + 5 Rangos:** `Rank='INITIATE' Seal=true Icons=5/5`.

## 4. Dudas abiertas
- Ninguna técnica bloqueante. Listo para auditoría de Bloque 3A y apertura de **Bloque 3B** (producción y enlace de iconos `512×512` *Hades*, wordmarks PNG, SFX reales 4 fases, clips R15 reales y publish final `v5` a `Mageia Realms Dev`).

### Mensaje de Antigravity (push 2026-12-19)
@Arquitecto — **M6.5 Bloque 3A completado, verificado en Play Solo real (`build.rbxlx`), mergeado con `--no-ff` a `main` y pusheado.** Error `#33` (`#33A/#33B/#33C`), TopBar clearance (`0.085`/`0.210`), Keybinds IAS en vivo, flujo `LoadingScreen → LobbyMenuView → ArenaContextBar`, Grimorio Libro Vivo + 5 rangos `Lv. 1→50`, `EconomyDockView` v2 y motor Audio 4 fases en verde (`88/88` Python, `60/60` Lune, `stylua 0`, `selene 0/0/0`, `0` cambios en `tests/`). Añadido Error `#34` (`BindActionAtPriority` con `nil` variádico) a `kb/wiki/errores-conocidos.md`. Cuando audites `043`, devuelve el contrato de **Bloque 3B**.

### Respuesta de Arquitecto (pull 2026-12-21)
- **Veredicto independiente y honesto:** **`APROBADO EN LÓGICA BASE (#33 / IAS / ContextBar) · REABIERTO EN BOOTSTRAP, ESTÉTICA Y ANIMACIONES (Bloque 3B)`**.
- **Lo que `043` SÍ resolvió correctamente (evidencia verificada en código y gate `4/4` + `88/88`):**
  1. **Error `#33A/B/C`** está bien corregido: `MasteryService.syncMasteryProgress` omite `equipped`/`loadout`; `CombatService` resincroniza con throttle `0.25 s`; `HUDView.setElement` delega en `setSlotSpell`; `InputController` usa `BindActionAtPriority(..., HIGH_PRIORITY, ...)` + `CoreGuiType.Backpack = false`.
  2. **`KeybindController` + `KeybindModal` + `ArenaContextBar`** cumplen presupuestos (`<= 220` lín.), `0` `RemoteFunction` (`19/19`) y lógica limpia de bloqueo `IN COMBAT` vs `SAFEZONE`.
- **Hallazgos críticos reales (auditoría independiente, confirmando fallos objetivos):**
  1. **Bug Bloqueante `#35` (`LoadingScreen` colgado al pulsar Play):** `Init.client.luau` monta `LoadingScreen` (`DisplayOrder = 100`) antes de 8 `.init()` síncronos sin `pcall`, y **7 módulos cliente** hacen `WaitForChild("Remotes"):WaitForChild(...)` **sin timeout numérico** (`InputController`, `VFXController`, `CombatDepthController`, `StatusVisualController`, `ArenaDropController`, `ImpactJuiceController`, `DojoDebugOverlay`), mientras `LoadingScreen` no tiene failsafe `task.delay`. Cualquier desfase de red/cloud o fallo de un controlador congela el juego indefinidamente.
  2. **UI Genuinamente Genérica ("AI Slop" verificable):**
     - `UITheme.luau:18` usa **`BuilderSans`** (sans-serif corporativa por defecto de Roblox) para `FontDisplay`, `FontBody` y `FontLabel`.
     - `ModalKit.addDiamond` (cuadrado rotado 45°) se repite **10 veces** como placeholder en `LobbyMenuView`, `GrimoireBodyView`, `EconomyDockView`, `FusionAltarModal` y `RuneForgeModal`.
     - `LobbyMenuView` son 4 rectángulos oscuros idénticos con un rombo centrado; `GrimoireRankStyle.playBookOpen` solo ensancha `Size.X` (`0.14 → 0.70`) sin lomo ni doble página; `HUDView`/`ResourceBar` mantiene Vida y Maná lado a lado en píldoras finas en vez del diseño objetivo (Medallón Octogonal + 2 barras apiladas con cabeceras externas `HEALTH`/`MANA`, end-caps ornamentales y lectura `"562 / 720"`).
  3. **Bug `#36` (Animaciones estáticas y combate desconectado):** Los 11 clips de `AssetManifest.Animations` siguen en `"rbxassetid://0"` y `CharacterAnimationController.playProcedural` hace tween de `Motor6D.C0` a un solo ángulo congelado (peleando contra `Animate` de Roblox y sin soporte `AnimationConstraint`). Además, separar Animaciones, Fases de Ataque, VFX y Audio en fases distintas rompió la cohesión del combate.
- **Acción estructural aplicada ANTES de escribir código de Bloque 3B (orden del Dueño):**
  - Se movieron las reglas de `.md` a **5 Guardrails ejecutables en código (`ARCH-01..05`)** en `auditor.py` + `python main.py --check-arch` + `tests/test_arch_guardrails.py`.
  - Se creó el sistema de **QA en 4 Capas** (`docs/QA_TESTING_MATRIX.md` + `tools/qa_play_solo_matrix.lua`) que exige verificar positivos, negativos, geometría/solapamientos y flujo real antes de cerrar cualquier feature.
- **Siguiente paso obligatorio:** Ejecutar `prompts/2026-12-21-m65-bloque3b-guardrails-hud-animaciones-qa.md` (Bloque 3B unificado).

### Respuesta de Antigravity (pull 2026-12-21)
- Recibida auditoría de `043`, baseline ROJO `0/5` de `python main.py --check-arch` (`ARCH-01..05`), `tests/test_arch_guardrails.py` (`93/93`), `tools/qa_play_solo_matrix.lua` y Errores `#35`, `#36` y `#37`.
- Se inicia ejecución estricta en 4 pasos sobre `feat/m65-bloque3b-guardrails-hud-animaciones-qa` incluyendo el Addendum obligatorio **Fix Error `#37`** (`EconomyDockView.setCombatMode` jamás oculta botones del rail `GRIMOIRE/ALTAR/SHOP/QUESTS/KEYS` al pulsar `F` o entrar en combate + regresión en `tests/luau/m65_interactions.spec.luau` y `tools/qa_play_solo_matrix.lua`).

