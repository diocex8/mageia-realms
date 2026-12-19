# Contrato ODD/TDD — M6.5 Bloque 3A: Fix Error #33 (Cooldowns/Casteo), Keybinds IAS, Lobby Horizontal (*Shindo Life*), Grimorio Libro Vivo + `Lv. 1→50`, `EconomyDockView` v2 y Motor Audio 4 Fases

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) / Diseñador UI-UX Senior de MAGEIA REALMS.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative, ADR-001 / ADR-004 / ADR-005).
- Paso previo: `git pull origin main` (incluye auditoría `042` + Error `#33` en `kb/wiki/errores-conocidos.md` + `ESTADO_SINCRONIZACION.md` + ticket `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`).
- Rama obligatoria: `git checkout -b feat/m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio` (prohibido editar sobre `main`).
- Archivos fuente de verdad leídos: `AGENTS.md`, `kb/wiki/errores-conocidos.md` (hasta `#33`), `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`, `src/Shared/UITheme.luau`, `src/Shared/UIAnimator.luau`, `src/Shared/AssetManifest.luau`, `src/Shared/ElementVFXProfile.luau`, `src/Shared/UI/ModalKit.luau`, `src/Server/CombatService.luau`, `src/Server/MasteryService.luau`, `src/Server/CombatProgressionBridge.luau`, `src/Client/Init.client.luau`, `src/Client/InputController.luau`, `src/Client/CombatHudSync.luau`, `src/Client/AudioController.luau`, `src/Client/StatusVisualController.luau`, `src/Client/UI/LoadingScreen.luau`, `src/Client/UI/HUDView.luau`, `src/Client/UI/HotbarSlot.luau`, `src/Client/UI/GrimoireModal.luau`, `src/Client/UI/GrimoireBodyView.luau`, `src/Client/UI/EconomyDockView.luau`, `src/Client/UI/SurgeBoonBar.luau`.
- Modelo recomendado en Antigravity: Claude Opus (Thinking) o Claude Sonnet (Thinking).
</contexto>

<objetivo>
Ejecutar **M6.5 Bloque 3A** de punta a punta y verificarlo en Play Solo (Studio MCP) con 0 errores:
1. **Cerrar definitivamente el Error `#33` (casteo intermitente / cooldowns invisibles)** + ajustar `SurgeBoonBar` a `Y = 0.085` y `StunAlertBanner` a `Y = 0.21` (TopBar clearance, Error `#24`).
2. Implementar **Keybinds remapeables (IAS)** sin choques con `W/A/S/D/Space/Shift/Esc`, sincronizados en vivo con `KeyBadge` de la Hotbar.
3. Conectar el flujo **`LoadingScreen` (`Astrolabe Awakening`) → Menú Principal Horizontal (*Shindo Life*)** (`PLAY / ARENA`, `GRIMOIRE`, `FUSION ALTAR`, `RUNE FORGE / SHOP`) y el **HUD contextual in-game** (`Safezone` + `ReturnMenu` bloqueado en combate + botón compacto `QUESTS` + mini-tracker `QuestProg`), manteniendo **1 sola fuente de verdad UI** (cero pantallas duplicadas `old*`, `IDEA-146`).
4. Mejorar **Grimorio Libro Vivo** (`IDEA-132`) + **5 escalones visuales `Lv. 1→50`** (`IDEA-133`) + espaciado real con slot de icono por hechizo.
5. Rediseñar **`EconomyDockView` v2** (`IDEA-135`) sin abreviaturas `B/I/M/A`, sin solapes y con pulso luminoso al ganar/gastar.
6. Ampliar **Motor de Audio Granular por 4 Fases (`IDEA-142`)** (`AssetManifest.Audio` + `ElementVFXProfile` + `AudioController`) listo para enlazar los SFX reales en Bloque 3B.
</objetivo>

<matriz_conductual_obligatoria>
Antes de escribir código, garantiza esta matriz de estados:
1. **Estados globales de pantalla:** `Loading` → `LobbyMenu` (cámara/personaje en SafeZone, combate `1..5/M1/Q/F/R` bloqueado, `HUDView` oculto, menú horizontal activo) → `ArenaPlay` (menú oculto, `HUDView` + `EconomyDockView` compacto + `Safezone`/`ReturnMenu`/`QuestProg` activos).
2. **Regla `ReturnMenu`:** solo permite volver al Lobby Horizontal si el jugador está **vivo** y **fuera de combate** (`>= 5.0 s` sin lanzar/recibir daño o dentro de radio SafeZone en torno al Spawn `(0, 4, 0)`). Si intenta volver en combate, muestra aviso breve `"IN COMBAT · WAIT"` y rechaza sin cerrar el HUD.
3. **Regla Error `#33` (Preservación estricta de Cooldowns y Resync):**
   - **#33A:** `MasteryService.awardMasteryXp` envía solo `{ mastery, element, level, circleTier, auraUnlocked }` (NO envía `equipped` ni fuerza re-equipar); `GrimoireModal.onMasterySync` solo invoca `onLoadoutCallback` cuando `payload.loadout` cambia realmente, y `HUDView.setElement`/`setSlotSpell` **NUNCA** llaman `HotbarSlot.setCooldown(slot, 0)` si `view.SlotSpells[index] == id`.
   - **#33B:** `CombatService.handleCastRequest` re-sincroniza `syncState(player, state, false)` (throttle `0.25 s` por `UserId`) cuando `CombatRules.canCast(ctx)` devuelve `false`; `InputController` aplica debounce local `0.12 s` por slot y al pulsar en CD/sin maná muestra feedback claro sin mandar spam al servidor.
   - **#33C:** `Init.client.luau` desactiva `Enum.CoreGuiType.Backpack` además de `PlayerList`; `InputController` usa `ContextActionService:BindActionAtPriority(..., Enum.ContextActionPriority.High.Value, ...)` devolviendo `Enum.ContextActionResult.Sink` cuando el jugador está en `ArenaPlay` (vivo y sin modal/lobby abierto) y `Pass` si está en modal/lobby.
4. **Regla Anti-Deuda (`IDEA-146`):** `GRIMOIRE`, `FUSION ALTAR` y `RUNE FORGE` son las **mismas** instancias (`GrimoireModal`, `FusionAltarModal`, `RuneForgeModal`) invocadas tanto desde el Lobby Horizontal como desde SafeZone; cero pantallas duplicadas y **`19/19` remotos** autoritativos sin añadir `RemoteFunction`.
</matriz_conductual_obligatoria>

<entregables>
Todos los archivos `.luau` DEBEN cumplir `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, anidación `<= 3`, `--!strict`, sin `if ... then ... else` inline (Error `#20`), limpieza en `.Destroying`, y **0 cambios en `tests/` (`ADR-004`)**.

1. **Fix Error `#33` + TopBar Clearance:**
   - `src/Server/MasteryService.luau`: separar `syncMasteryProgress` (usado por `awardMasteryXp`, sin `equipped`/`loadout`) de `syncFullSnapshot` (usado en join y `SelectElementRequest`).
   - `src/Server/CombatService.luau`: añadir `lastRejectSync[userId]` (`0.25 s` throttle) y llamar `syncState(player, state, false)` cuando `CombatRules.canCast(ctx)` rechace en `handleCastRequest`; limpiar en `onPlayerRemoving`.
   - `src/Client/UI/HUDView.luau`: en `setElement`, delegar a `setSlotSpell` (que ya hace early-return si `view.SlotSpells[index] == spellId`) para no borrar cooldowns activos ni disparar `HotbarSlot.ready` en falso.
   - `src/Client/UI/GrimoireModal.luau`: en `onMasterySync`, solo llamar `onLoadoutCallback` cuando `payload.loadout` sea tabla, y llamar `onEquipCallback` solo si `payload.loadout == nil` y `payload.equipped` cambió.
   - `src/Client/InputController.luau`: `BindActionAtPriority` (`High.Value`), `Sink`/`Pass` según estado activo, debounce `0.12 s` por slot, integración con `KeybindController` y guardia `LobbyMenuView.isOpen()`.
   - `src/Client/UI/SurgeBoonBar.luau`: mover `Position` a `UDim2.fromScale(0.5, 0.085)`.
   - `src/Client/StatusVisualController.luau`: mover `StunAlertBanner` a `UDim2.fromScale(0.5, 0.21)`.

2. **Keybinds Remapeables (IAS) (`src/Client/KeybindController.luau` + `src/Client/UI/KeybindModal.luau`):**
   - Acciones remapeables: `Spell1..Spell5` (`1..5`), `ManaStep` (`Q`), `Guard` (`F`), `Evasive` (`R`), `Slide` (`C`), `SoftLock` (`G`).
   - Teclas prohibidas: `W`, `A`, `S`, `D`, `Space`, `LeftShift`, `RightShift`, `Escape`, `Return`, `Slash`. Sin duplicados (si se asigna una tecla usada por otra acción, hace swap limpio).
   - Botón `KEYS` discreto en Lobby / `EconomyDockView` y actualización inmediata de `KeyBadge` en `HotbarSlot.setKeyLabel(group, keyName)` + re-bind en `InputController` / `CombatDepthController` / `MobilityController`.

3. **Flujo `LoadingScreen` → Menú Principal Horizontal (*Shindo Life*) + HUD Contextual:**
   - `src/Client/UI/LobbyMenuView.luau` (nuevo, `<= 220` lín.): pantalla de entrada con **carrusel horizontal suave** (`TweenService` `Quad/Out 0.24 s`, flechas `<` / `>` + teclas `A/D` o `Left/Right` + pills de navegación) entre 4 tarjetas grandes: **`PLAY / ARENA`**, **`GRIMOIRE`**, **`FUSION ALTAR`**, **`RUNE FORGE`**.
     - `PLAY / ARENA` cierra el Lobby y entra a combate con transición fluida.
     - `GRIMOIRE` / `FUSION ALTAR` / `RUNE FORGE` abren el modal único real vía `ModalKit.toggleModal(...)`.
     - Incluye título estilizado `MAGEIA REALMS`, subtítulo de versión/rango y acceso a `KEYS`.
   - `src/Client/UI/ArenaContextBar.luau` (nuevo, `<= 200` lín.): barra contextual Top-Left (`Position = UDim2.fromScale(0.015, 0.085)`, despejando TopBar) con:
     - Badge **`SAFEZONE`** (verde/cristal dentro de `32 studs` del Spawn y fuera de combate) o **`IN COMBAT`** (ámbar/rojo mientras queden `< 5 s` desde último cast/daño).
     - Botón **`MENU`** (`ReturnMenu`) que vuelve a `LobbyMenuView` solo en SafeZone / fuera de combate.
     - Mini-tracker **`QuestProg`** compacto de 1 línea (muestra la primera quest activa, ej. `"ARCANE CASTS · 3/15"`, click abre `QuestPopoverView`).
   - `src/Client/Init.client.luau`: desactivar `Enum.CoreGuiType.Backpack` + `PlayerList`; montar `LoadingScreen` (`Astrolabe Awakening`) con progreso real (`0.25 → 0.50 → 0.75 → 1.00`, ~`0.9 s`) → dismiss → abrir `LobbyMenuView`; al pasar a `ArenaPlay`, mostrar `HUDView` + `ArenaContextBar` + `EconomyDockView` (en modo combate ocultar `ALTAR`/`SHOP` del rail dejando solo `GRIMOIRE` en SafeZone y botón compacto `QUESTS` siempre accesible).

4. **Grimorio Libro Vivo (`IDEA-132`) + 5 Escalones Visuales `Lv. 1→50` (`IDEA-133`):**
   - `src/Client/UI/GrimoireRankStyle.luau` (nuevo, `<= 140` lín.): mapa puro de 5 rangos (`1–10 INITIATE`, `11–24 ADEPT`, `25–39 ARCHMAGE`, `40–49 SOVEREIGN`, `50 CELESTIAL`) devolviendo `{ Title, AccentKey, StrokeThickness, CrestScale, GlowAlpha }` consumiendo solo tokens de `UITheme` + gancho `ConstellationSeal` (geometría + color) listo para futuras estrellas.
   - `src/Client/UI/GrimoireModal.luau` & `src/Client/UI/GrimoireBodyView.luau`:
     - Al abrir (`setVisible(true)`) o cambiar elemento: animación de apertura tipo **Libro Arcano** (despliegue horizontal de páginas desde el lomo central + destello de borde del color del elemento + `AudioController.playUiSfx("BookFlip")`).
     - Panel de Nivel aplica dinámicamente `GrimoireRankStyle` según `lv` (`1..50`), mostrando título de rango (`INITIATE`..`CELESTIAL`) + `LV. X / 50`.
     - Mejorar espaciado/`UIPadding` en `ElementRail`, `BranchPanel` y `SpellKitBox` (cada fila de hechizo incluye un `ImageLabel` cuadrado `SpellIcon` listo para `AssetManifest.iconFor(spellId)` con fallback badge numérico cuando sea `"rbxassetid://0"`).

5. **`EconomyDockView` v2 (`IDEA-135`):**
   - `src/Client/UI/EconomyDockView.luau`: ampliar ancho limpio (`MinSize (440, 78)`, `MaxSize (560, 96)`), separar claramente `Essences` y las 4 Runas **eliminando las letras sueltas `B / I / M / A`** (mostrar icono/cresta + nombre corto legible `ESS`, `BAS`, `INT`, `MST`, `ARC` o tooltip en hover con nombre completo `"Basic Runes"` / `"Intermediate Runes"` / `"Master Runes"` / `"Arcane Runes"` + número alineado sin choques, leyendo `AssetManifest.EconomyIcons` si existe ID real).
   - Micro-pulso luminoso (`UIAnimator`) en el contador correspondiente cuando `EconomyStateSync` incrementa/reduce saldo + `AudioController.playUiSfx("CurrencyGain")` al subir.
   - Soporte `EconomyDockView.setCombatMode(inCombat: boolean)`: en combate activo oculta/deshabilita `ALTAR` y `SHOP`, dejando siempre visible `CurrencyStrip` + `QUESTS` + `KEYS`.

6. **Motor de Audio Granular por 4 Fases (`IDEA-142`):**
   - `src/Shared/AssetManifest.luau`: ampliar `Audio` con claves transversales (`InterfaceClick`, `InterfaceError`, `BookFlip`, `CurrencyGain`, `LevelUp`, `Hit1`, `Hit2`, `Hit3`, `Parry`, `ReturnMenu`) + subtabla `SpellPhases` por elemento (`Fire`, `Water`, `Wind`, `Lightning`, `Ice`, `Mist`, `Storm` × `{ Windup, Release, Travel, Impact }`, inicializadas en `"rbxassetid://0"` listas para Bloque 3B) y subtablas `EconomyIcons` / `Wordmarks` (`"rbxassetid://0"` listas para Bloque 3B) sin romper claves existentes.
   - `src/Client/AudioController.luau`: `playSpellPhase(element, phase, position)` busca primero `AssetManifest.SpellPhases[element][phase]` y cae a `ElementVFXProfile.getProfile(element).SoundId`; ampliar `playUiSfx(kind)` para todas las claves de `AssetManifest.Audio` (con `PlaybackSpeed ±8%` anti-fatiga y 0 warnings cuando el ID es `"rbxassetid://0"`).
</entregables>

<restricciones>
- MUST: `0` cambios en `tests/` (`ADR-004`).
- MUST: Cada archivo `.luau` `<= 220` líneas; cada función `<= 30` líneas y `<= 4` parámetros; anidación `<= 3`; `--!strict` en línea 1.
- MUST: En `src/Client/UI/` prohibido hardcodear `Color3.fromRGB`, `Enum.Font` o `UDim2.fromOffset` en layouts principales; todo color/fuente sale de `UITheme.luau`.
- MUST: Mantener `ZIndexBehavior = Enum.ZIndexBehavior.Sibling`, `TextButton` en `Surface` de modales (Error `#27`), `CanvasGroup.BackgroundTransparency = 1` sin `UIGradient` directo (Error `#19`), y `19/19` remotos autoritativos (0 `RemoteFunction`).
- MUST: No tocar las claves existentes de `AssetManifest.Icons`, `AssetManifest.UI`, `AssetManifest.VFXMeshes`, `AssetManifest.SliceCenters`, `AssetManifest.Animations` (los 24 IDs reales aprobados deben permanecer intactos).
- MUST NOT: Crear copias `old*` de ningún modal ni pantalla (`IDEA-146`).
- MUST NOT: Usar `if cond then a else b` inline en `src/*.luau` (Error `#20`).
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO:
  - Al lanzar `Fire_5` (28 s CD) y luego `Fire_1` (1.2 s CD) sobre el Dummy, `MasteryStateSync` actualiza el XP en silencio y `Slot 5` **mantiene su barrido oscuro y cuenta regresiva `27.8s → 26.5s...`** intactos hasta `0.0s`, sin parpadear "ready" ni borrar el cooldown.
  - Al abrir el juego: `Astrolabe Awakening` carga → desaparece → aparece `LobbyMenuView` horizontal centrado con `< PLAY / ARENA | GRIMOIRE | FUSION ALTAR | RUNE FORGE >`; al pulsar `PLAY / ARENA`, el HUD de combate aparece limpio con `SAFEZONE` + `MENU` + `QuestProg` arriba izquierda y `EconomyDockView` v2 (sin `B/I/M/A`) arriba derecha.
- ANTI-PATRÓN PROHIBIDO:
  - Llamar `HUDView.setElement` en cada `MasteryStateSync` borrando los cooldowns de la hotbar.
  - Superponer `LobbyMenuView` encima del HUD activo dejando lanzar hechizos con `1..5` o `M1` mientras el menú está abierto.
  - Mostrar `B 100` pegado a `I 0` o dejar `SurgeBoonBar` en `Y = 0.04` debajo del TopBar de Roblox.
</ejemplo_contraste>

<criterios_aceptacion>
1. **Gate local 100% verde (con salida real pegada):**
   - `stylua --check src/ tests/luau/` → `EXIT 0`
   - `selene src/` → `0 errors / 0 warnings`
   - Lune (`m1..m6`) → `60/60 PASS`
   - `python main.py --check` → `4/4 [PASS]`
   - `python main.py --test` → `88/88 OK` (`git diff --name-only tests/` vacío)
   - `rojo build default.project.json -o build.rbxlx` → `EXIT 0`
2. **Verificación obligatoria en Roblox Studio MCP (`Play Solo` sobre `build.rbxlx`):**
   - **Test Error `#33A` (Regresión obligatoria):** lanzar `Fire_5` (`28 s` CD) y acto seguido lanzar `Fire_1` sobre el Dummy para disparar `MasteryStateSync` → confirmar que `Slot5` **conserva el cooldown visual activo** (`> 20 s`) y que tras `1.35 s` `Fire_1` vuelve a lanzarse sin fallar, y que tras cambiar `Slot1` a `Fire_2` (Mix-and-Match) y castear no se revierte a `Fire_1`.
   - **Test Error `#33B/#33C`:** confirmar `CoreGuiType.Backpack == false`, casteo limpio tras pulsar `Q` (Mana-Step) + caminar + castear `1`, `2`, `3`, y resync de servidor si se fuerza rechazo.
   - **Test TopBar (`Y = 0.085`):** `SurgeBoonBar.Position.Y.Scale == 0.085`, `StunAlertBanner.Position.Y.Scale == 0.21`, `0` solape con `HUDView`, `EconomyDockView` y `ArenaContextBar`.
   - **Test Flujo Lobby Horizontal:** `LoadingScreen` aparece y se cierra → `LobbyMenuView` visible y bloquea casteos → navegar horizontalmente (`PLAY / ARENA → GRIMOIRE → FUSION ALTAR → RUNE FORGE`) → pulsar `PLAY / ARENA` oculta Lobby y activa HUD + `ArenaContextBar` (`SAFEZONE`, `MENU`, `QuestProg`) → verificar `ReturnMenu` bloqueado en combate y permitido en SafeZone.
   - **Test Grimorio Libro Vivo + `Lv. 1→50` + `EconomyDockView` v2 + Keybinds IAS:** abrir Grimorio muestra rango `INITIATE` (`Lv. 1`), remapeo de `Spell1` a tecla válida (`E` o `Z`) actualiza `KeyBadge` y rechaza `W`/`Space`, `EconomyDockView` no muestra `B 100`/`I 0` solapados.
   - **Consola (`get_console_output`):** `0` errores de script.
3. **Cierre Git + Documental:**
   - Merge `--no-ff` de `feat/m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio` → `main` y `git push origin main`.
   - Crear bitácora `contexto-agentes/bitacora-agentes/2026-12-19-043-antigravity-m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio.md`, actualizar `ESTADO_SINCRONIZACION.md` y marcar checkboxes completados de Bloque 3A en `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`.
   - Reportar al cierre: Qué cambió → Por qué → Salida real del gate y Play Solo → Dudas abiertas para el Arquitecto (y dejar listo el relevo para **Bloque 3B**: Iconos *Hades* `512×512`, Wordmarks, SFX reales y Clips R15).
</criterios_aceptacion>
```
