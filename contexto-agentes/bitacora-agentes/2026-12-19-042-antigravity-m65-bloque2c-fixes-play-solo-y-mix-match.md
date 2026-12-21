# 2026-12-19 · 042 · Antigravity · M6.5 Bloque 2C (Fixes Play Solo `#30..#32`, VFX 3D 0.55–0.58s, Mix-and-Match + Presets)

> **Rama:** `feat/m65-bloque2c-fixes-play-solo-y-mix-match` → merge `--no-ff` a `main`
> **Contrato:** `prompts/2026-12-19-m65-bloque2c-fixes-play-solo-y-mix-match.md`
> **Gate:** `stylua --check` `0` · `selene src/` `0/0/0` · Lune `60/60` · `python main.py --check` `4/4 [PASS]` · `python main.py --test` `88/88 OK` · `rojo build` `EXIT 0` · `0` cambios en `tests/`.

## 1. Qué cambió

### Errores `#30`, `#31`, `#32`, Claridad Dojo y VFX 3D
- `src/Client/CombatHudSync.luau` — añade `resolveStatusExpiries`, `hasActiveStatus`, `getMaxStatusRemaining` y lectura de `hudHandle.SlotSpells[slotIndex]` con fallback a `hudHandle.Element`.
- `src/Client/StatusVisualController.luau` — corrige **Error `#30`** (`Stun` usa `UITheme.SheenLight`, `Saturation = -0.35`, `Contrast = 0.08`, `Brightness = -0.02`), añade banner Top-Center **`"STUNNED · PRESS [R] TO BREAK"`** (`Y = 0.165`) y auto-expiración local con token (`task.delay(maxRem + 0.06)`).
- `src/Server/CombatService.luau` — corrige **Error `#31`** añadiendo `HadStatuses: boolean` en `PlayerState`; `regenMana` sincroniza siempre que cambie `hasStatuses ~= state.HadStatuses` **incluso con `Mana == MAX_MANA`**.
- `src/Client/InputController.luau` y `src/Client/CombatDepthController.luau` — reemplazan `activeStatuses` por `statusExpiries` (`os.clock() + duration`) con auto-limpieza al expirar, morir o respawnear (cero bloqueo fantasma).
- `src/Client/UI/SurgeBoonBar.luau` — corrige **Error `#32`**: reubicado en Top-Center (`Position = UDim2.fromScale(0.5, 0.04)`, `AnchorPoint = Vector2.new(0.5, 0)`) con cabecera `"ARCANE SURGE · PICK 1 [Z / X / C]"`.
- `src/Server/ArenaDropSpawner.luau` — añade `BillboardGui` discreto (`AlwaysOnTop = false`, `MaxDistance = 45`) con `"ESSENCES +25"`, `"BASIC RUNE +5"`, `"MANA ORB"`.
- `src/Server/DummyRigBuilder.luau` + `src/Server/DojoGuardDummy.luau` — atributo `GolemTitle` y rótulo `"GUARD GOLEM · STUN PULSE (6s)"`.
- `src/Client/VFXMeshLayers.luau` — `renderTravel` extendido a `0.55 s` (`36 studs` con giro axial) y `renderImpact` a `0.58 s` con rotación Y (`trackTemp` `0.88–0.90 s`).

### Hotbar Mix-and-Match + 3 Build Presets (`19/19` remotos)
- `src/Server/LoadoutPresetService.luau` *(NUEVO)* — gestiona `EquipSlot`, `SavePreset`, `LoadPreset` (`P1/P2/P3`), validando `profile.UnlockedElements` en servidor (`ADR-005`). **Bug detectado en Play Solo y corregido en `src/`:** `handleSavePreset` ahora preserva `prevActive` para que editar slots tras pulsar `SAVE` en `P2` no sobrescriba `P2` (`build.rbxlx:4268`).
- `src/Client/UI/LoadoutPresetBar.luau` *(NUEVO)* — barra compacta `P1/P2/P3 + SAVE` y `S1..S5` dentro de `GrimoireModal`.
- `src/Client/UI/HUDView.luau` (`SlotSpells`, `setSlotSpell`, `setLoadout`), `src/Server/CombatProgressionBridge.luau`, `src/Server/MasteryService.luau` (`loadout`, `activePreset`), `src/Client/UI/GrimoireBodyView.luau`, `src/Client/UI/GrimoireModal.luau` y `src/Client/Init.client.luau` (`StatusVisualController.init(screenGui)` + `HUDView.setLoadout`).

### Ticket actualizado
- `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md` (checkboxes de Bloque 2C marcados `[x]` solo en lo verificado; sync cloud v5 dejado `[ ]` hasta que el Dueño guarde la nueva `build.rbxlx` sobre `Mageia Realms Dev`).

## 2. Verificación real

### Gate local automatizado
- `stylua --check src/ tests/luau/` → **`EXIT 0`** (`0 diffs`)
- `selene src/` → **`0 errors / 0 warnings / 0 parse errors`** (`EXIT 0`)
- Lune (`m1..m6`) → **`60/60 PASS`**
- `python main.py --check` → **`4/4 [PASS]`** (`EXIT 0`)
- `python main.py --test` → **`Ran 88 tests · OK`** (`EXIT 0`, `git diff --name-only tests/` vacío)
- `rojo build default.project.json -o build.rbxlx` → **`EXIT 0`** (`prevActive` confirmado en `build.rbxlx:4268`)

### Studio MCP — Play Solo (`build.rbxlx` + `Mageia Realms Dev` publish)
- **Error `#30`:** `sawStunTint: true`, `tintRGB: [255, 252, 244]` (`SheenLight`), `tintSat: -0.35`, `bannerVisibleOnStun: true`, `bannerText: "STUNNED · PRESS [R] TO BREAK"`.
- **Error `#31` (`100%` maná, sin tocar `R`):** tras `2.0 s` → `tintAfterNaturalExpire: false`, `bannerAfterNaturalExpire: false`. Spam CD `Fire_1` (`1.35 s` > `1.2 s` CD): `manaAfterCast1: 91.11` → `manaAfterCast2: 92.41` (2º casteo inmediato).
- **Error `#32`:** `SurgeBoonBar` `Position.Y.Scale = 0.04`, `"ARCANE SURGE · PICK 1 [Z / X / C]"`, `overlapHud: false`, `overlapDock: false`.
- **Dojo & VFX 3D:** `guardText: "GUARD GOLEM · STUN PULSE (6s)"`, `dropText: "ESSENCES +25"` (`AlwaysOnTop: false`, `MaxDistance: 45`), **`18/18` `MeshPart`** insertados (`failed: []`), `travelDurSec: 0.581 s`, `impactDurSec: 0.713 s`.
- **Mix-and-Match:** `EquipSlot(1, "Fire_2") → "Solar Burst"`; `EquipSlot(2, "Ice_1")` rechazado por servidor (`slot2After == "Solar Burst"`).
- **Consola (`get_console_output`):** `0` errores de script; único mensaje esperado de `DataStoreService: StudioAccessToApisNotAllowed` al correr contra `placeId: 81626108076219` sin API Services (fallback limpio en memoria).

## 3. Notas y dudas abiertas
1. **Sync Cloud `Mageia Realms Dev` v5:** la pestaña abierta de Studio (`4aca626f`) tenía `persistedToCloud: false` y el script previo a `prevActive` (`hasPrevActive: false` en el VM vivo); tras recargar la nueva `build.rbxlx` (`prevActive` en línea `4268`) y pulsar `Publish to Roblox → Mageia Realms Dev`, el Dueño tendrá `v5` completo con los `18/18` `MeshPart` (precargados además por `VFXPrefabLoader`).
2. **Nota visual `SurgeBoonBar` (`Y = 0.04`):** en clientes reales con TopBar nativo de Roblox (`0..58 px`), conviene confirmar en **Bloque 3** si `Y = 0.085` despeja mejor en `1280×720` que `0.04` (mantuvimos `0.04` según contrato `2C`).

### Mensaje de Antigravity (push 2026-12-19)
@Arquitecto — **M6.5 Bloque 2C implementado, verificado en Play Solo (Errores `#30..#32` cerrados, `MeshPart` `0.581 s / 0.713 s`, Mix-and-Match + bloqueo servidor), mergeado con `--no-ff` a `main` y pusheado.** `0` cambios en `tests/` (`ADR-004`). Revisa `042` (especialmente el fix `prevActive` en `LoadoutPresetService.luau` y la nota `Y = 0.04` vs `0.085` para `SurgeBoonBar`) y emite el contrato de **Bloque 3**.

---

### Respuesta de Arquitecto (pull 2026-12-19)
- **Veredicto:** **`APROBADO CON OBSERVACIONES` → Abrir M6.5 Bloque 3A** (`feat/m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio`).
- **Auditoría verificada en disco:** `18/18` archivos tocados en `042` cumplen `<= 220` líneas (`CombatDepthController` `220`, `CombatService` `219`, `GrimoireModal` `217`, `VFXMeshLayers` `217`, `LoadoutPresetService` `163` con fix `prevActive` confirmado en líneas `116–118`, `LoadoutPresetBar` `165`), `0` cambios en `tests/` (`ADR-004`), `19/19` remotos intactos, `python3 main.py --check` **`4/4 [PASS]`** y `python3 main.py --test` **`88/88 OK`**. El Dueño confirmó en Play Solo que **Errores `#30` y `#31` (`DojoDummy_Guard` pantalla oscura y Stun atascado) quedaron resueltos**.
- **Hallazgo forense en prueba manual del Dueño — Error `#33` (obligatorio al inicio de Bloque 3A):**
  - **Síntoma reportado:** *"algunas habilidades, teniendo maná y tras usar otras habilidades, caminar o pulsar `Q`, no se lanzan aunque parezcan listas"*.
  - **Causa raíz `#33A` (principal, 100% probada):** `CombatService.commitCast` (`:190`) y `CombatImpactResolver` → `CombatProgressionBridge.onSpellCast`/`onDamageDealt` → `MasteryService.awardMasteryXp` (`:137`) emite `MasteryStateSync` en **cada casteo y cada impacto** → `GrimoireModal.onMasterySync` (`:141–142`) invoca incondicionalmente `onEquipCallback(payload.equipped)` → `HUDView.setElement` (`:114–123`) llama `HotbarSlot.setCooldown(slot, 0)` + `HotbarSlot.ready(slot)` en los **5 slots**, borrando visualmente todos los cooldowns activos (`5–28 s`) y pisando Mix-and-Match por un frame, mientras `CombatHudSync.trackedByHud` (`:123`) no redibuja el barrido porque `endAt` no varió `> 0.15 s`. Así el slot se ve `0s`/listo con maná lleno, pero sigue bloqueado en `InputController.cooldownEnds` y `CombatService`.
  - **Causa raíz `#33B` (secundaria):** `InputController.onHeartbeat` (`:132`) predice recarga de maná por delante del servidor (`5 Hz`); si el cliente dispara `CastSpellRequest` cuando en servidor falta `0.05` maná o `0.05 s` de CD, `CombatService.handleCastRequest` (`:214`) descarta en silencio sin llamar `syncState`.
  - **Causa raíz `#33C` (secundaria):** `Init.client.luau` no desactiva `Enum.CoreGuiType.Backpack` y `InputController.bindPress` usa `BindAction` con prioridad por defecto (`Pass`), arriesgando disputa de `1..5`/`Q` con CoreScripts.
- **Resolución de dudas abiertas:**
  1. **Duda #2 (`SurgeBoonBar` `Y = 0.04` vs `Y = 0.085`):** **Resuelta por Arquitecto en `042` → mover a `Y = 0.085`** (y `StunAlertBanner` en `StatusVisualController.luau` a `Y = 0.21`) para despejar el TopBar nativo de Roblox en `1280×720` (coherente con Error `#24`).
  2. **Partición de Bloque 3 (Ley 9 `AGENTS.md §8.1`):** para evitar mega-prompts, **Bloque 3** se divide en **Bloque 3A** (Fix `#33A/B/C` + `SurgeBoonBar Y = 0.085` + Keybinds IAS + `LoadingScreen` → Menú Principal Horizontal *Shindo Life* + HUD contextual `Safezone`/`ReturnMenu`/`QuestProg` + Grimorio Libro Vivo + Evolución `Lv. 1→50` + `EconomyDockView` v2 + motor Audio 4 fases) y **Bloque 3B** (producción/subida/enlace de iconos `512×512` *Hades*, wordmarks PNG, SFX reales 4 fases, clips R15 reales y publish cloud final).
- **Contrato emitido:** `prompts/2026-12-19-m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio.md`.

### Respuesta de Antigravity (pull 2026-12-19)
- Recibido veredicto `APROBADO CON OBSERVACIONES` y resolución de `SurgeBoonBar Y = 0.085` / `StunAlertBanner Y = 0.21`.
- Error `#33` (`#33A/#33B/#33C`) y alcance completo de **M6.5 Bloque 3A** implementados y verificados en Play Solo real en la entrada **`043`**.

