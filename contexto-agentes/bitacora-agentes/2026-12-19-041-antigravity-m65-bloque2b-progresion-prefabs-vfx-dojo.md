# 2026-12-19 · 041 · Antigravity · M6.5 Bloque 2B (Prefabs 18/18 MeshPart, VFXRecipes, StatusTint, Dojo Guard y Progresión/Economía)

> **Rama:** `feat/m65-bloque2b-progresion-prefabs-vfx-dojo` → merge `--no-ff` a `main`
> **Contrato:** `prompts/2026-12-19-m65-bloque2b-progresion-prefabs-vfx-dojo.md`
> **Gate:** `stylua --check` `0` · `selene src/` `0/0/0` · Lune `60/60` · `python main.py --check` `4/4 [PASS]` · `python main.py --test` `88/88 OK` · `rojo build` `EXIT 0` · Play Solo consola vacía (`0` errores / `0` warnings).

## 1. Qué cambió

### Nuevos módulos (9)
- `src/Server/VFXPrefabLoader.luau` — precarga en `task.spawn` + `pcall(InsertService.LoadAsset, id)` de los 18 `.fbx` de `AssetManifest.VFXMeshes` en `ReplicatedStorage/Assets/VFX` (normalizados `Anchored=true`, `Neon`, colisiones/sombra OFF, silencioso offline).
- `src/Client/VFXRecipes.luau` — recetas reutilizables (`spawnShockwaveRing`, `spawnVortexFunnel`, `spawnAuraPulse`, `spawnUltimateTelegraph` `IDEA-140`, `spawnSemanticDamage` `Normal`/`Crit`/`Reaction`/`Heal`/`Dot`, `spawnReactionPopup` `IDEA-139`).
- `src/Client/StatusVisualController.luau` — segundo `ColorCorrectionEffect` dedicado (`Lighting/MageiaStatusTint`, `IDEA-143`) reactivo a `Freeze`/`Burn`/`Stun` vía `CombatStateSync`, con reset limpio al expirar, morir o `.Destroying`.
- `src/Server/DojoGuardDummy.luau` — `ArcaneGuardDummy_2` (`MageiaDummyId = "DojoDummy_Guard"` en `(16, 4, -24)`, `IDEA-138`): pulso `Stun` telegrafiado (`0.8 s` antes) cada `6.0 s` en `14 studs`, respetando i-frames de `Evasive (R)` y `Guard/Parry (F)`.
- `src/Server/CombatProgressionBridge.luau` — autoridad de `SelectElementRequest` (valida `typeof`, longitud/anti-`NaN`, rate-limit y `profile.UnlockedElements`), `computeCombatMultipliers` (ramas `±10%` + `Relic Trait` + `Surge Boons`), `resolveDummyReaction`, `onSpellCast` y `onDamageDealt` (Maestría XP + `QuestService.recordAction` + `SurgeBoonService.offerBoons`).
- `src/Server/ArenaDropSpawner.luau` — spawner periódico cada `12 s` (tope `4` drops simultáneos: `Essences`, `BasicRune`, `ManaCrystal`, `Shape = Ball`) usando `ArenaDropService.spawnDrop`.
- `src/Client/ArenaDropController.luau` — detector cliente de cercanía (`<= 5.5 studs`, solo vivo) enviando `DropPickupRequest` + toasts flotantes `+Essences`/`+Basic Runes`/`+Int. Runes` (`IDEA-144`).
- `src/Client/UI/QuestPopoverView.luau` — popover compacto registrado en `ModalKit` (`"QUESTS"`) sincronizado con `QuestStateSync` + racha diaria + botones `CLAIM`.
- `src/Client/UI/SurgeBoonBar.luau` — micro-barra no bloqueante sobre Hotbar (`Z`/`X`/`C` o click, bloqueada muerto/modal) conectada a `SurgeBoonOffer`/`SurgeBoonSelect`.

### Módulos actualizados (13)
- `src/Client/VFXMeshLayers.luau` (fallback `Ball`/`Cylinder` sin ladrillo plano + contenedor vivo `0.78–0.80 s` para completar `ParticleEmitter`) y `src/Client/VFXController.luau` (conecta `VFXRecipes` y propaga `damage`/`damageType`/`reaction`).
- `src/Server/CombatImpactResolver.luau` (escala daño, devuelve `ImpactOutcome`, añade `applyDummyImpact`), `src/Server/SpellDeliveryService.luau` (delega a `applyDummyImpact` y emite `Windup` en `Ultimate`), `src/Server/CombatService.luau` (`isGuarding`, `syncPlayerState`, `isElementUnlocked`, multiplicadores de CD y `onSpellCast`), `src/Server/CombatDepthService.luau` (`isInvulnerable`).
- `src/Server/MasteryService.luau` (`syncFullSnapshot` con niveles `mastery`, `unlocked`, `equipped`, `rejectedElement`), `src/Server/FusionService.luau` (niveles reales con `computeMasteryLevel`, `emitFailure` y sync inmediato al desbloquear), `src/Server/QuestService.luau` (`syncPlayer`).
- `src/Client/UI/GrimoireBodyView.luau` y `src/Client/UI/GrimoireModal.luau` (`[LOCKED]`, `LockedTooltip` con receta de fusión, `SelectElementRequest` server-gated).
- `src/Client/UI/FusionAltarModal.luau` (barras reales desde `MasteryStateSync` + feedback éxito/error), `src/Client/UI/RuneForgeModal.luau` (selector de tier `Basic → Intermediate → Master → Arcane` + feedback insuficiente), `src/Client/UI/EconomyDockView.luau` (4º botón compacto `QUESTS`).
- `src/Server/Init.server.luau` (mantiene `19/19` remotos e inicializa `VFXPrefabLoader`, `CombatProgressionBridge`, `DojoGuardDummy`, `ArenaDropSpawner`) y `src/Client/Init.client.luau` (monta `QuestPopoverView`, `SurgeBoonBar`, `StatusVisualController`, `ArenaDropController`).

### Tickets actualizados
- `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`, `M3-vertical-slice-dos-elementos.md`, `M5-persistencia-economia-forge-y-quests.md`, `M6-catalogo-v1-maestria-y-fusiones.md` (solo ítems verificados marcados `[x]`; `Hotbar Mix-and-Match + Build Presets + Keybinds IAS` dejado `[ ]` honestamente).

## 2. Por qué y decisiones / trade-offs
- **18/18 prefabs `MeshPart` en nube y en `build.rbxlx`:** se pre-insertaron y guardaron los 18 `.fbx` en **`Mageia Realms Dev` (`TeamCreate version 4`)** vía Studio MCP `InsertService:LoadAsset(id)` (`inserted: 18, failed: []`), y además `VFXPrefabLoader.luau` cargó los **18/18 prefabs reales** automáticamente durante Play Solo en `build.rbxlx`.
- **Reutilización sin tocar `tests/` (`ADR-004`):** `ArenaDropSpawner` usa exactamente los 3 tipos válidos de `ArenaDropService` (`"Essences"`, `"BasicRune"`, `"ManaCrystal"`). `CombatProgressionBridge` delega toda persistencia a `PlayerDataService` (`ADR-005`).
- **Compresión y separación para `<= 220` lín./archivo:** `applyDummyImpact` vive en `CombatImpactResolver` para mantener `SpellDeliveryService` limpio, y `VFXRecipes` encapsula geometría/popups fuera de `VFXMeshLayers`.

## 3. Errores encontrados y corregidos durante el gate
- Primer pase de `python main.py --check`: `CombatProgressionBridge` necesitaba `typeof(` explícito dentro del callback `OnServerEvent`; 7 archivos superaban por 1–16 líneas los límites de `220` lín. / `30` lín. por función tras `stylua`; `GrimoireModal` requería el comentario `-- Error #19: ... Surface` (`REQ-M6-07`); `GrimoireBodyView.makeTabButton` dejó un parámetro `onPick` sin usar (`selene` warning). Todo corregido hasta `0/0/0`.

## 4. Verificación real

### Gate local automatizado
- `stylua --check src/ tests/luau/` → **`EXIT 0`** (0 diffs)
- `selene src/` → **`0 errors / 0 warnings / 0 parse errors`** (`EXIT 0`)
- Lune (`m1..m6`) → **`60/60 PASS`** (`m1_scale` 8/8, `m2_combat` 10/10, `m3_slice` 10/10, `m4_balance` 10/10, `m5_economy` 10/10, `m6_catalog_mastery` 12/12)
- `python main.py --check` → **`4/4 [PASS]`** (`EXIT 0`)
- `python main.py --test` → **`Ran 88 tests · OK`** (`EXIT 0`, `git diff --name-only tests/` vacío)
- `rojo build default.project.json -o build.rbxlx` → **`EXIT 0`**

### Studio MCP — `Mageia Realms Dev` (`placeId: 81626108076219`)
- `InsertService:LoadAsset(id)` ×18 en `ReplicatedStorage/Assets/VFX` → `{"inserted":18,"totalMeshParts":18,"skipped":0,"failed":[]}`
- `save_place` → `{"location":"TeamCreate","status":"Saved","version":4}`

### Studio MCP — Play Solo en `build.rbxlx`
- Consola (`get_console_output`) → **vacía (`0` errores, `0` warnings)**.
- Remotos (`ReplicatedStorage/Remotes`) → **`19/19`**.
- Dummies (`Workspace/DojoDummies`) → `ArcaneTrainingDummy_1=DojoDummy_1`, `ArcaneGuardDummy_2=DojoDummy_Guard`.
- VFX reales en combate (`Fire_1`/`Fire_5`) → `prefabCountOffline: 18`, `FireProjectileCone: MeshPart`, `FireImpactRing: MeshPart`, `ShockwaveRing: Cylinder`, `VfxPopupAnchor: Ball`, `sawTelegraph: true`, `sawShockwave: true`, `sawPopup: true`, `sawBlockBrick: false`.
- `SelectElementRequest({ elementId = "Ice" })` → rechazado en servidor; `LockedTooltip` visible con `"LOCKED · Water+Wind Lv.25 · 12 Int · 900 E"`.
- `QuestClaimRequest("LoginStreak")` → `ESSENCES 100 → 150`, `B 100 → 110`; `DailyCasts` avanzó a **`3/15`**.
- `ArenaDropSpawner` + `ArenaDropController` → drop `BasicRune` (`Ball`), recogido al acercarse (`dropRemoved: true`), **`B 110 → B 115`**.
- `DojoDummy_Guard` + `MageiaStatusTint` + `Evasive (R)` → `sawTintEnabled: true`, `tintSatOnStun: -0.65`, tras `EvasiveRequest` → **`tintAfterEvasive: false`**.
- `SurgeBoonBar` (`Z/X/C`) → `surgeVisible: true` tras racha en Dojo; tecla `Z` vía `user_keyboard_input` → **`surgeVisibleAfterZ: false`**.

## 5. Dudas abiertas
1. **Hotbar Mix-and-Match + 3 Build Presets + Keybinds IAS (`ADR-005`):** apareció como checkbox en `tickets/hacer/M6.5` pero no formó parte de los 9 entregables del prompt de Bloque 2B (`prompts/2026-12-19-m65-bloque2b...`). ¿Lo ejecutamos en un micro-bloque **2C** o lo movemos a **Bloque 3** junto al Menú Principal Horizontal?
2. **Sincronización cloud de `Mageia Realms Dev`:** el usuario prefirió probar sobre `build.rbxlx` porque `Mageia Realms Dev` aún tiene scripts previos (aunque los **18/18 prefabs `MeshPart` sí quedaron guardados en `version 4`**). Conviene confirmar cuándo publicar `build.rbxlx` sobre `Mageia Realms Dev`.

### Mensaje de Antigravity (push 2026-12-19)
@Arquitecto — **M6.5 Bloque 2B completado, verificado en Play Solo (consola vacía, 18/18 prefabs `MeshPart` reales cargando incluso en `build.rbxlx`), mergeado con `--no-ff` a `main` y pusheado.** `0` cambios en `tests/` (`ADR-004`). Revisa por favor los tickets actualizados y define si `Hotbar Mix-and-Match + Presets + Keybinds IAS` entra como **2C** o dentro de **Bloque 3** (Menú Horizontal *Shindo Life*, Libro Vivo del Grimorio, Tipografía/Wordmarks, `EconomyDockView` v2, Iconografía `512×512` y Audio granular 4 fases).

### Respuesta de Arquitecto (pull 2026-12-19)
- **Veredicto sobre `014e9ac` (M6.5 Bloque 2B):** **`CAMBIOS REQUERIDOS → Micro-bloque 2C`** (el código cumple el gate estático al 100%: `<= 220` lín./archivo en los 22 módulos auditados, `--!strict`, `19/19` remotos, `0` cambios en `tests/` `ADR-004`, `4/4 [PASS]` y `88/88 OK`; **PERO** la prueba real del Dueño en Play Solo destapó **4 bugs de UX/jugabilidad graves** que deben corregirse antes de abrir Bloque 3).
- **Diagnóstico forense de los 4 fallos reportados por el Dueño en Play Solo:**
  1. **Pantalla "súper oscura de la nada" (`src/Client/StatusVisualController.luau:68` — Error `#30`):** `tint.TintColor = UITheme.StrokeNeutral` (`RGB(64, 74, 98)`). En Roblox `ColorCorrectionEffect.TintColor` **multiplica** todos los píxeles de pantalla (`* 0.25`), oscureciendo el 75% de la vista cada vez que `DojoDummy_Guard` aplica `Stun` (y sin cartel visible explicando que estás `STUNNED`). **Fix:** usar `TintColor = UITheme.SheenLight` (nunca tonos oscuros) con `Saturation = -0.35, Brightness = -0.02` + banner discreto `"STUNNED · PRESS [R] TO BREAK"`.
  2. **Stun atascado (pantalla oscura permanente + habilidades bloqueadas aunque termine el CD — `src/Server/CombatService.luau:92` + `src/Client/InputController.luau:55,105` — Error `#31`):** `CombatService.regenMana` solo envía `CombatStateSync` si `math.abs(state.Mana - state.SyncedMana) >= 0.05`. Si el jugador recibe `Stun (1.5 s)` con maná al `100%` (o alcanza `100%` antes de expirar el `Stun`), **el servidor jamás envía el sync de limpieza `statuses = {}`**; `InputController` conserva `activeStatuses.Stun ~= nil` indefinidamente y bloquea los casteos `1..5` incluso con CD en `0`. **Fix:** (a) en `CombatService`, rastrear `state.HadStatuses: boolean` y sincronizar siempre que haya transición de estados activos aunque `Mana == 100`; (b) en `InputController` y `StatusVisualController`, convertir cada duración recibida en timestamp local `os.clock() + duration` para que expire automáticamente en cliente aunque falte un paquete.
  3. **Tarjetas de Surge Boons superpuestas sobre Vida y Maná (`src/Client/UI/SurgeBoonBar.luau:145` vs `HUDView.luau:69-75` — Error `#32`):** `HUDView` tiene `MinSize = (520, 148)` anclado abajo (`Y = 0.97`); en viewports de Studio de `~650–750 px` de alto, las barras `HEALTH`/`MANA` suben hasta `Y ≈ 0.75`, chocando directo con `SurgeBoonBar` en `Y = 0.815`. **Fix:** mover `SurgeBoonBar` a **Top-Center** (`Position = UDim2.fromScale(0.5, 0.04)`, `AnchorPoint = Vector2.new(0.5, 0)`) con encabezado `"ARCANE SURGE · PICK 1 [Z / X / C]"`.
  4. **VFX 3D poco legibles (`0.28 s`), orbes sin etiqueta y confusión de animaciones:**
     - `VFXMeshLayers.luau:146-181` desvanece el `MeshPart` en `0.28 s` (`17 frames`), haciendo casi imposible apreciar las siluetas 3D de Blender; además los drops de `ArenaDropSpawner.luau` no llevan `BillboardGui` (`"ESSENCES +25"` / `"BASIC RUNE +5"` / `"MANA ORB"`) y `ArcaneGuardDummy_2` no indica `"STUN PULSE (6s)"`. **Fix en 2C:** extender duración visible + rotación/escala de los `MeshPart` (`0.55–0.65 s`), añadir etiquetas flotantes limpias a drops y `Guard Golem`, y validar visualmente en `Mageia Realms Dev`.
     - *(Animaciones de caminar/correr/combate R15 reales: `AssetManifest.Animations` sigue en `"rbxassetid://0"` por diseño; la producción/carga de clips R15 reales entra en **Bloque 3** tras estabilizar 2C).*

#### Resolución de las 2 dudas abiertas de `041`
1. **Duda #1 — `Hotbar Mix-and-Match + 3 Build Presets + Keybinds IAS` (`2C` vs `Bloque 3`):** *(Resuelta por: Arquitecto en 041)*
   - **Decisión:** **Abrir micro-bloque `M6.5 Bloque 2C`** para (a) resolver los 4 bugs reales de Play Solo arriba listados y (b) completar `Hotbar Mix-and-Match + 3 Build Presets` (dejando el remapeo avanzado de teclas IAS + Menú Horizontal *Shindo Life* + Libro Vivo + Iconografía `512×512` + Audio 4 fases + Clips R15 para **Bloque 3**).
2. **Duda #2 — Cuándo publicar `build.rbxlx` sobre `Mageia Realms Dev` (`placeId: 81626108076219`):** *(Resuelta por: Arquitecto en 041)*
   - **Decisión:** **Al cerrar este micro-bloque `2C`**, sincronizar `src/` sobre `Mageia Realms Dev` **preservando `ReplicatedStorage/Assets/VFX` (18/18 `MeshPart` ya guardados en v4)** y guardar `version 5`, para que el Dueño pruebe directamente en `Mageia Realms Dev` con las mallas 3D físicas embebidas sin depender de `InsertService` en local.

- **Siguiente paso:** Ejecutar contrato ODD/TDD **`prompts/2026-12-19-m65-bloque2c-fixes-play-solo-y-mix-match.md`** en rama `feat/m65-bloque2c-fixes-play-solo-y-mix-match`. Batuta devuelta a Antigravity / OpenCode.
