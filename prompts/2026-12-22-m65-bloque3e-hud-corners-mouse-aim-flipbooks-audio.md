# Autobrief ODD/TDD — M6.5 Bloque 3E (Cierre M6.5: HUD Esquinado + Apuntado con Mouse + Fix Flipbooks 4×4 + Audio 38 SFX + 3 Wordmarks + Hook ForgeGUI)

```xml
<rol>
Arquitecto de Gameplay Luau (--!strict) & Technical Artist Roblox (Open Cloud + Studio MCP + Audio/VFX Pipeline).
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama obligatoria: git checkout -b feat/m65-bloque3e-hud-mouse-aim-flipbooks-audio
- Auditoría `049` APROBADA por Arquitecto (ver `contexto-agentes/bitacora-agentes/2026-12-22-049-antigravity-m65-bloque3d-visual-juice-vfx-anim-v3.md`).
- Este bloque es el **cierre definitivo de `M6.5`** antes de arrancar `M7A` (Locomoción: Sprint / Air Sprint / Slide-Jump) y `M7B` (Rediseño de Moveset habilidad por habilidad).
- Cambios ya aplicados por el Arquitecto en `main`: `docs/UI_UX_GUIDE.md §9` y `tools/audit_middle_rules.py (R-FIN-03)` ya permiten esquinado limpio bajo `DeviceSafeInsets`; Error `#51` documentado en `kb/wiki/errores-conocidos.md`.
</contexto>

<objetivo>
(1) Esquinado limpio de `ArenaContextBar` (Top-Left) y `EconomyDockView` (Top-Right) eliminando el doble offset vertical (`Error #51`), (2) cambiar el apuntado de hechizos y M1 a **apuntado real con el cursor del Mouse** (`ViewportPointToRay` + `Raycast`, con fallback cámara en Touch/Gamepad), (3) reparar los 10 `ContentId` de Flipbooks `4×4` en `AssetManifest.VFX` (`0` warnings `No asset content representation found` en Play Solo), (4) publicar e integrar los `38` SFX reales (`Audio` + `SpellPhases`) y los `3` Wordmarks faltantes (`Grimoire`, `FusionAltar`, `RuneForge`) llevando `--check-assets` a `>= 98%`, y (5) preparar el pipeline `assets_src/forgegui_icons/` para reemplazar los iconos por exportaciones reales de **ForgeGUI** en 1 comando.
</objetivo>

<entregables>
1. **HUD Esquinado en Esquinas Superiores + Limpieza Lobby (`Error #51`):**
   - `src/Client/UI/ArenaContextBar.luau`: cambiar posición raíz de `UDim2.fromScale(0.015, 0.15)` a **`UDim2.fromScale(0.008, 0.014)`** (esquina Top-Left pegada limpiamente debajo de la TopBar gracias a `DeviceSafeInsets`). Compactar altura a `UDim2.fromScale(0.22, 0.082)` con `MinSize(256, 62)` / `MaxSize(336, 76)` para máximo aire visual.
   - `src/Client/UI/EconomyDockView.luau`: cambiar posición raíz de `UDim2.fromScale(0.988, 0.145)` a **`UDim2.fromScale(0.992, 0.014)`** (`AnchorPoint = (1, 0)`, `ZIndex = 20`) y compactar a `UDim2.fromScale(0.34, 0.080)` con `MinSize(456, 72)` / `MaxSize(556, 86)` (0 clipping en los 4 botones y 5 monedas).
   - `src/Client/UI/LobbyMenuView.luau` / `src/Client/ArenaDropController.luau`: ocultar visualmente los `BillboardGui` de `ArenaDrops` (`MANA ORB` / `ESSENCES`) mientras `LobbyMenuView.isOpen()` sea `true` para que no floten en primer plano del Main Menu (`b3d_lobby_idle_v3.jpg`).

2. **Apuntado Real con el Cursor del Mouse (`InputController.luau` + `CombatDepthController.luau`):**
   - Crear un helper compartido limpio `src/Client/MouseAimResolver.luau` (`<= 90` lín., `--!strict`):
     * Si `UserInputService.MouseEnabled` y NO estamos en Touch-only/Gamepad-only: lee `local pos = UserInputService:GetMouseLocation()`, proyecta `local ray = camera:ViewportPointToRay(pos.X, pos.Y)` y ejecuta `Workspace:Raycast(ray.Origin, ray.Direction * 240, params)` excluyendo `{ LocalPlayer.Character, Workspace:FindFirstChild("MageiaVFXPool"), Workspace:FindFirstChild("ArenaDrops") }`.
     * Calcula `targetPoint = hit and hit.Position or (ray.Origin + ray.Direction * 180)`.
     * Devuelve `aimDir = (targetPoint - origin)` normalizado (validando `Magnitude > 1e-4` y anti-`NaN`, con fallback seguro a `camera.CFrame.LookVector` si el cursor apunta detrás del jugador o sobre touch/gamepad).
     * **Giro natural del personaje al castear:** si `root` está vivo y no bloqueado, orientar suavemente la componente horizontal (yaw `XZ`) del `HumanoidRootPart` hacia `aimDir` al lanzar un hechizo apuntado (`Projectile`, `Beam`, `AoE` dirigido) para que el personaje mire realmente hacia donde apunta el mouse.
   - Conectar `MouseAimResolver.resolve(origin)` en `InputController.luau` (hechizos `1..5`, respetando Soft-Lock solo si el jugador activó explícitamente `ToggleLock`) y en `CombatDepthController.luau` (`M1`).
   - Mantener 100% el contrato Server-Authoritative (`{ spellId, aimDirection, castId, clientTimestamp }`, sin confiar en coordenadas de daño del cliente).

3. **Fix Definitivo de `ContentId` en Flipbooks `4×4` (`AssetManifest.VFX`):**
   - Auditar los 10 IDs actuales de `AssetManifest.VFX` (`ImpactRing`, `SpellTrail`, `FlameBurst_4x4`, `SmokePuff_4x4`, `LightningArc_4x4`, `WaterSplash_4x4`, `WindSlash_4x4`, `IceShatter_4x4`, `MistCloud_4x4`, `ArcaneImpact_4x4`).
   - Diagnosticar por qué `80667439618563`, `101067299834296` y `99958413897560` lanzan `No asset content representation found while do_not_fallback_to_baseline is set to true` (resolver `Decal` ID → `Image` ID real o re-subir como `AssetType = Image` / verificar estado `Approved`).
   - Verificar en Play Solo (`Mageia Realms Dev`) que al lanzar `Fire_1`, `Fire_5`, `Wind_1` y `Lightning_1` aparecen **`0` warnings de `ContentId`** y las ráfagas Flipbook `4×4` se ven nítidas en captura real.

4. **Cierre de Cobertura Real: `38/38` SFX (`Audio` + `SpellPhases`) + `3/3` Wordmarks (`Grimoire`, `FusionAltar`, `RuneForge`):**
   - **Audio (`AssetManifest.Audio` `10/10` + `AssetManifest.SpellPhases` `28/28`):** sintetizar/diseñar por capas los SFX limpios (`.ogg`/`.wav` `44.1 kHz` en `assets_src/audio/`, con diseño elemental diferenciado para `Fire`, `Lightning`, `Water`, `Wind`, `Ice`, `Mist`, `Storm` en 4 fases `Windup`/`Release`/`Travel`/`Impact` + 10 SFX UI/Combate), subir vía Open Cloud y registrar los 38 `rbxassetid://` reales en `AssetManifest.luau`. Verificar en Play Solo que `AudioController` reproduce con pitch `±8%` sin errores de carga.
   - **3 Wordmarks PNG transparentes (`1024×256`):** estilo coherente con el logo oficial `MAGEIA REALMS` (oro celestial biselado + serif arcano, fondo alfa limpio) para `Grimoire`, `FusionAltar` y `RuneForge`, subir a Open Cloud, registrar en `AssetManifest.Wordmarks` y cablear en los headers de `GrimoireModal`, `FusionAltarModal` y `RuneForgeModal`.

5. **Pipeline Listo para Iconos Reales de ForgeGUI (`assets_src/forgegui_icons/`):**
   - Crear `assets_src/forgegui_icons/README.md` con la convención exacta de nombres (`Fire_1.png..Storm_5.png`, `Element_*.png`, `Currency_*.png`, `Branch_*.png`, `Rarity_*.png`).
   - Añadir bandera `--from-forgegui` a `assets_src/blender/scripts/build_ui_sprite_atlases.py` para que, apenas el Dueño deposite sus PNGs exportados de ForgeGUI en `assets_src/forgegui_icons/`, el script haga chroma-key/trim si hace falta, empaquete los 2 atlases `1024×1024` (celda `128×128`, padding `8 px`) y actualice `atlas_manifest.json` en 1 comando.
</entregables>

<restricciones>
- MUST: `0` cambios en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, limpieza en `.Destroying`.
- MUST: Mantener `python main.py --check` (`4/4`), `--check-arch` (`5/5`), `--test` (`99/99`), `--check-rules` (`23/23 PASS`), `stylua`, `selene`, `lune` y `rojo build` al 100% en verde.
- MUST NOT: Reintroducir `Enum.Material.Neon` sólido, rombos placeholder ni doble offset vertical en el HUD superior.
</restricciones>

<criterios_aceptacion>
1. `python main.py --check` -> `4/4 [PASS]` · `--check-arch` -> `5/5 [PASS]` · `--test` -> `99/99 OK` · `--check-rules` -> **`23/23 PASS (100.0%)`**.
2. `python main.py --check-assets` -> **`>= 145/148 (>= 98.0%)`** (`VFX 10/10` sin warnings, `Audio 10/10`, `SpellPhases 28/28`, `Wordmarks 4/4`, `Animations 16/16`).
3. `stylua --check`, `selene src/`, `lune run tests/luau/*.spec.luau`, `rojo build` -> EXIT 0.
4. En `assets_src/exports/qa_bloque3e/`, **4 capturas reales Play Solo (`1280×720`)**:
   - `b3e_hud_corners_clean.jpg` (`SAFEZONE/MENU/QUESTS` esquinado arriba-izquierda y `ESS..ARC/GRIMOIRE..KEYS` esquinado arriba-derecha sin espacio desperdiciado).
   - `b3e_mouse_aim_cast.jpg` (personaje apuntando/lanzando `Fire_1` en dirección al cursor del mouse fuera del centro de cámara).
   - `b3e_flipbook_vfx_visible.jpg` (ráfaga Flipbook `4×4` real visible en impacto + `0` warnings `ContentId` en consola).
   - `b3e_modal_wordmark.jpg` (Grimorio o Altar abierto mostrando su nuevo Wordmark PNG real).
</criterios_aceptacion>
```
