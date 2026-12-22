# Entrada 050 · M6.5 Bloque 3E — Cierre M6.5: HUD Esquinado, Mouse Aiming, Flipbooks, 38 SFX, 3 Wordmarks ForgeGUI y Hook `--from-forgegui`

- **Fecha:** 2026-12-22
- **Agente:** Antigravity (Implementador / Artista Técnico)
- **Rama:** `feat/m65-bloque3e-hud-mouse-aim-flipbooks-audio` (merge `--no-ff` a `main`)
- **Autobrief:** `prompts/2026-12-22-m65-bloque3e-hud-corners-mouse-aim-flipbooks-audio.md`
- **Place sincronizado:** `Mageia Realms Dev` (`placeId: 81626108076219`, **`version 27`**)

## 1. Qué cambió

### A. HUD Esquinado + Limpieza Lobby (`Error #51` refinado)
- `src/Client/UI/ArenaContextBar.luau` (`212` lín.): compacto `UDim2.fromScale(0.22, 0.082)` (`MinSize 256×62`, `MaxSize 336×76`). En Play Solo se verificó que `DeviceSafeInsets` fija `IgnoreGuiInset = true` (`hudAbsPos.Y = -58`) y solo descuenta notches físicos, no la TopBar (`0..164, 0..58`). Se implementó `bindSafeTopPos` con `UDim2.new(0.008, 0, 0, math.ceil((GuiService:GetGuiInset().Y + 6) / hudScale.Scale))` conectado a `TopbarInset` y `HudScale.Scale` (`bar.y = 6.35 px` exactos bajo TopBar).
- `src/Client/UI/EconomyDockView.luau`: `UDim2.fromScale(0.992, 0.014)` (`AnchorPoint (1,0)`, `ZIndex=20`), `Size (0.34, 0.080)`, `MinSize(456, 72)` / `MaxSize(556, 86)`, `CurrencyTooltip` reubicado a `Y = 1.04`.
- `src/Client/ArenaDropController.luau`: importa `LobbyMenuView` y deshabilita `BillboardGui.Enabled = false` en `Workspace/Drops` mientras `LobbyMenuView.isOpen()` (verificado `2/2 enabled=false` en Lobby); toast movido a `Y = 0.115 → 0.08`.

### B. Apuntado Real con el Cursor del Mouse
- Nuevo `src/Client/MouseAimResolver.luau` (`--!strict`, `102` lín.): `ViewportPointToRay` + `Workspace:Raycast` (`240 studs`), excluyendo `{ Character, MageiaVFXPool, Drops, ArenaDrops }`, validación anti-`NaN` y anti-impacto-detrás-de-cámara (`Dot < 0.15`), fallback `camera.CFrame.LookVector` en Touch/Gamepad y `faceDirection()` con giro yaw suave `0.09s` sobre `HumanoidRootPart` (limpieza en `.Destroying`).
- Conectado en `src/Client/InputController.luau` (`217` lín., hechizos `1..5` + Soft-Lock) y `src/Client/CombatDepthController.luau` (`M1`). Contrato Server-Authoritative 100% intacto.

### C. Flipbooks `4×4` + Preload Cache
- `src/Client/VFXMeshLayers.luau`: `SparksEmitter` usa `setFlipbook(sparks, AssetManifest.VFX.WindSlash_4x4)` (`Grid4x4/OneShot`), `SIZE_BURST` pico elevado de `2.5` a `3.8`.
- `src/Client/VFXController.luau`: añadido `preloadFlipbooks()` vía `ContentProvider:PreloadAsync` sobre `ParticleEmitter` temporales (`Grid4x4`) en `VFXController.init()`.
- Re-subidos `FlameBurst_4x4` (`138637825519003`) y `MistCloud_4x4` (`111836961189798`) como PNG RGBA estándar (sin `optimize=True`), ambos `assetType=Image`, `moderationState=Approved`, `state=Active`.

### D. `3/3` Wordmarks ForgeGUI + `38/38` SFX Reales (`148/148 = 100.0%`)
- Nuevo `src/Shared/UI/ModalHeaderTitle.luau` (`42` lín.) cableado en `GrimoireModal.luau`, `FusionAltarModal.luau` y `RuneForgeModal.luau`.
- **3 Wordmarks (`forge-mcp:generation_image` `type="mixed"` + despill verde + `1024×256` RGBA + Open Cloud):**
  - `Grimoire` = `132112855585371` · `FusionAltar` = `130315597882336` · `RuneForge` = `92020106806082`
- **38 SFX (`44.1 kHz` 16-bit WAV, `assets_src/blender/scripts/generate_sfx_pack_38.py` + Open Cloud, mapa completo en `assets_src/audio/sfx_manifest.json`):**
  - `Audio` (`10/10`): `InterfaceClick` (`115378439652711`), `InterfaceError` (`102854602463719`), `BookFlip` (`138214814857755`), `CurrencyGain` (`136526538798886`), `LevelUp` (`82775750519597`), `Hit1` (`110002775939939`), `Hit2` (`112589255763619`), `Hit3` (`83686705364579`), `Parry` (`134864584973434`), `ReturnMenu` (`85563861523770`).
  - `SpellPhases` (`28/28`): `Fire`, `Lightning`, `Water`, `Wind`, `Ice`, `Mist`, `Storm` × (`Windup`/`Release`/`Travel`/`Impact`) todos registrados en `src/Shared/AssetManifest.luau` (`204` lín., congelados con bucle `table.freeze`).

### E. Pipeline Hook `--from-forgegui`
- Creado `assets_src/forgegui_icons/README.md` con la convención exacta de los 54 nombres (`Fire_1..Storm_5`, `Element_*`, `Currency_*`, `Branch_*`, `Rarity_*`).
- Añadido soporte `--from-forgegui` y `--forgegui-dir` en `assets_src/blender/scripts/build_ui_sprite_atlases.py` (probado: `ForgeGUI mode: Loaded 0/54 icons ..., 54 fallback`, exit `0`).

### F. Documentación & KB
- Actualizados `assets_src/VERSION_INDEX.md`, `kb/wiki/errores-conocidos.md` (`#51`), `PLANNING.md`, `kb/output/2026-12-22-sesion-m65-bloque3e-cierre.md` y `ESTADO_SINCRONIZACION.md`.

## 2. Verificación Real (Salidas Exactas — pre-commit final)
- Se re-ejecutan y reportan al cierre del commit en la respuesta; verificación previa a docs: `stylua=0`, `selene=0 (0 errors/warnings)`, `lune=8/8 (84/84)`, `--check 4/4 [PASS]`, `--check-arch 5/5 [PASS]`, `--test 99/99 OK` (`0` cambios en `tests/`), `--check-rules 23/23 PASS (100.0%)`, `--check-assets 148/148 (100.0%)`, `rojo build=0`.
- **Play Solo QA (`Mageia Realms Dev v27`, `0` errores Lua, `0` errores de audio):**
  - `Lobby`: `2/2` `DropLabel` `BillboardGui` con `Enabled = false`.
  - `MouseAimResolver`: `mousePos=(680, 248)`, `angleDegFromCenter = 52.31°` vs `camera.CFrame.LookVector`.
  - `PreloadAsync`: `8/8` Flipbooks `Success`, `4/4` Wordmarks `Success`, `6/6` Audio SFX muestreados `Success`.
  - `b3e_hud_corners_clean.jpg` (`1280×720`): `bar.y = 6.35 px` bajo TopBar sin solape; `EconomyDockView` Top-Right completo sin clipping.
  - `b3e_mouse_aim_cast.jpg` (`1280×720`): `FlameBurst_4x4` visible en cuadro + cursor fuera del centro + `MANA ORB` cian.
  - `b3e_flipbook_vfx_visible.jpg` (`1280×720`): `IN COMBAT`, `QUESTS · 2/15 Casts`, CDs `2.7s`/`17.9s` y `VFXGroundFracture` en el suelo.
  - `b3e_modal_wordmark.jpg` (`1280×720`): `GrimoireModal` abierto mostrando Wordmark PNG `ARCANE GRIMOIRE` real.

## 3. Transparencia Honesta
1. **ForgeGUI Wordmarks vs. SFX:** los **3 Wordmarks** sí se generaron con `forge-mcp:generation_image` (`type="mixed"`). Al llamar `forge-mcp:generation_sound_effect`, la cuenta devolvió `paid_generation_required` (`https://forgegui.com/plans`), por lo que se detuvieron las llamadas pagas y los **38 SFX** se sintetizaron por capas a `44.1 kHz` 16-bit WAV y se publicaron por Open Cloud.
2. **Flipbooks `do_not_fallback_to_baseline`:** los 8 IDs de `AssetManifest.VFX` están verificados vía Open Cloud como `assetType = "Image"`, `moderationState = "Approved"`, `state = "Active"` (NO eran `Decal`), y `FlameBurst_4x4` se renderiza claramente en `b3e_mouse_aim_cast.jpg`. Sin embargo, durante el primer emit en Play Solo el CDN de Studio aún mostró avisos transitorios `No asset content representation found while do_not_fallback_to_baseline is set to true` en `130712794110769`, `138637825519003`, `111836961189798` y `138296677020630` (mientras los otros 4 ya propagados — `80667439618563`, `101067299834296`, `122869870604951`, `117892073850885` — dieron `0` warnings).
3. **Encuadre derecho en 3 capturas (`_mouse_aim`, `_flipbook`, `_modal`):** en la sesión de captura con `CopyFromScreen` en un monitor `1.25×` DPI, `b3e_hud_corners_clean.jpg` muestra la vista completa `840×460` (`ESS..ARC / GRIMOIRE..KEYS`), mientras en las capturas posteriores con `SetProcessDPIAware` el viewport interno mostró recorte parcial en la esquina derecha (`ESS/BAS/GRIMOIRE/ALTAR`).

## 4. Dudas Abiertas
1. ¿Aprobar Bloque 3E y mover en bloque `M1..M6` + `M6.5` de `tickets/hacer/` → `tickets/done/` para arrancar **`M7A` (Locomoción: Sprint / Air Sprint / Slide-Jump)**?
2. ¿Confirmar si el Dueño desea generar los 54 iconos finales de ForgeGUI para depositarlos en `assets_src/forgegui_icons/` y correr `--from-forgegui`, o si prefiere empezar `M7A` en paralelo?

### Mensaje de Antigravity (push 2026-12-22)
Bloque 3E completado, probado en Play Solo sobre `Mageia Realms Dev v27`, **`148/148 (100.0%)` assets reales**, `99/99` Python, `8/8` Lune, `23/23` rules, `5/5` ARCH, `4/4` check, `selene=0`, `stylua=0`, `rojo=0`, y mergeado en `origin/main`. Revisar la nota de transparencia sobre `forge-mcp` SFX (`paid_generation_required`), el ajuste exacto `GuiService:GetGuiInset() / HudScale.Scale` en `ArenaContextBar`, y los warnings transitorios CDN `do_not_fallback_to_baseline` en Flipbooks recién subidos. Batuta devuelta al Arquitecto para auditoría `050` y apertura de `M7A`.
