# Bitácora 048 · Antigravity — M6.5 Bloque 3C · Paso 2B (Fixes Error #48 + UI Sprite Atlases + 8 Flipbooks 4×4 + 16 Clips Mixamo R15 v2)

- **Fecha:** 2026-12-22
- **Agente:** Antigravity (Technical Artist 3D/2D + Implementador Luau `--!strict`)
- **Rama:** `feat/m65-bloque3c-paso2b-fixes-atlas-flipbooks-r15` → merge `--no-ff` a `main`
- **Place sincronizado:** `Mageia Realms Dev` (`placeId: 81626108076219`) guardado en **`version 20`**
- **Autobrief:** `prompts/2026-12-22-m65-bloque3c-paso2b-autobrief-antigravity.md`

---

## 1. Qué cambió

### 1.1 Fixes Visuales de Paso 2A (`Error #48` — 6/6 cerrados)
1. **Cero Z-Fighting en Arena / Altar / Círculo Mágico:**
   - `assets_src/blender/scripts/generate_paso2a_arena_pack.py` + `paso2a_arena_pack.blend`: reconstruido `arena_central_altar.fbx` (`ArenaCentralAltar_v2_NoZFight` = `rbxassetid://124444498961559`) con separación vertical estricta `>= 0.14 studs` entre cada anillo/disco (sin caras coplanares).
   - En `Mageia Realms Dev` (`Workspace`): `Baseplate` original bajado y oculto (`Y = -14`, `Transparency = 1`, `CanCollide = false`, `CanQuery = false`) y eliminados `FloorRing_*` coplanares.
   - `src/Client/LobbyCameraController.luau`: `LobbyAvatarCircle` se posiciona mediante `Workspace:Raycast` a `+0.16 studs` reales sobre el altar.
2. **Arcos periféricos sólidos (`arena_arch_gateway.fbx`):**
   - Reconstruido como bóveda continua extruida con solape sólido + clave dorada (`ArenaArchGateway_v2_Solid` = `rbxassetid://118606989750149`, `0` huecos entre dovelas).
3. **Jerarquía `ZIndex` Lobby vs Modales + `ADMIN [F8]` oculto en Lobby:**
   - `src/Shared/UI/ModalKit.luau`: backdrop en `ZIndex = 22` y shell modal en `ZIndex = 24` (`Position = (0.5, 0.50)`), superando estrictamente a `EconomyDockView` (`ZIndex = 20`, `R-FIN-03`) para evitar solape del botón `X`.
   - `src/Client/UI/LobbyMenuView.luau` + `src/Client/Init.client.luau`: `LeftRail` se oculta automáticamente mientras exista un modal abierto (`onActiveChanged`), y `OwnerAdminModal.setLauncherVisible(false)` oculta `ADMIN [F8]` durante el Lobby (`ZIndex = 26` al abrir el modal admin).
4. **Billboards de Gólems ocultos en Main Menu y compactados en Arena:**
   - `src/Client/Init.client.luau`: oculta `GolemStatusBillboard` en `Workspace/DojoDummies` mientras `LobbyMenuView` está activo y los reactiva al pulsar `PLAY`.
   - `src/Server/DummyRigBuilder.luau` + `src/Server/DojoGuardDummy.luau`: `BillboardGui` calibrado a `UDim2.fromOffset(124, 26)`, `MaxTextSize = 10`, `MaxDistance = 36`, `StudsOffset = (0, 2.8, 0)` y título corto `"GUARD GOLEM · 6s"` (elimina la colisión horizontal entre los 2 dummies detectada en Play Solo Ronda 1).
5. **Lajas `VFXGroundFracture` oscuras sin quemarse + Flipbooks `4×4` reales:**
   - `src/Client/VFXGroundFracture.luau`: `FlashLight.Brightness` limitado a `<= 2.2`, `slab.Reflectance = 0` y tono piedra oscurecido (`floorPart.Color:Lerp(UITheme.ShadowTint, 0.22)`).
6. **Halo dorado suave tras `MAGEIA REALMS`:**
   - `assets_src/exports/branding/lobby_logo_halo_256.png` (`rbxassetid://109256047837173`) cableado en `AssetManifest.UI.LobbyLogoHalo` y renderizado detrás del `TitleWordmark` en `LobbyMenuView.luau`.

### 1.2 UI Sprite Atlases `1024×1024` (54 iconos Style Lock · 0 rombos)
- `assets_src/blender/scripts/build_ui_sprite_atlases.py` empaquetó los 54 iconos pintados bajo el Style Lock aprobado (*Hades* × *Genshin*) en 2 atlases `1024×1024` (celda `128×128`, padding `8 px`, recorte efectivo `112×112`):
  - `assets_src/exports/atlases/ui_atlas_spells_1024.png` → **`rbxassetid://129463690070999`** (`35/35` hechizos: Fire, Lightning, Water, Wind, Ice, Mist, Storm).
  - `assets_src/exports/atlases/ui_atlas_emblems_economy_1024.png` → **`rbxassetid://112034677271961`** (`7` blasones elementales + `5` monedas/runas + `3` emblemas de rama + `4` sellos de rareza).
- Nuevo módulo `src/Shared/UI/SpriteAtlasCatalog.luau` + helper `MagitecKit.applySpriteAtlas` consumido por: `HotbarSlot.luau`, `EconomyDockView.luau`, `GrimoireBodyView.luau`, `GrimoireRankStyle.luau`, `FusionAltarModal.luau` y `RuneForgeModal.luau` (**`0` rombos `addDiamond` restantes en toda la UI**).

### 1.3 8 Flipbooks `4×4` (`1024×1024` RGBA) en `AssetManifest.VFX` + `VFXMeshLayers.luau`
- Generados por `assets_src/blender/scripts/generate_vfx_flipbooks_4x4.py` en `assets_src/exports/flipbooks/` y subidos a Open Cloud:
  - `FlameBurst_4x4`: `rbxassetid://99958413897560`
  - `SmokePuff_4x4`: `rbxassetid://122869870604951`
  - `LightningArc_4x4`: `rbxassetid://117892073850885`
  - `WaterSplash_4x4`: `rbxassetid://138296677020630`
  - `WindSlash_4x4`: `rbxassetid://101067299834296`
  - `IceShatter_4x4`: `rbxassetid://130712794110769`
  - `MistCloud_4x4`: `rbxassetid://87255222918962`
  - `ArcaneImpact_4x4`: `rbxassetid://80667439618563`
- `src/Client/VFXMeshLayers.luau`: cada impacto elemental emite partículas con `FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4` + `FlipbookMode = Enum.ParticleFlipbookMode.OneShot` usando el Flipbook de su elemento.

### 1.4 Retargeting Mixamo → Roblox R15 (`16/16` clips v2 calibrados T→I)
- Extraído `assets_src/mixamo/Magic Spell Pack.zip` en `assets_src/mixamo/magic_spell_pack/`; archivado `Bouncing Fight Idle.fbx` en `assets_src/mixamo/unused/`.
- Script reproducible `assets_src/blender/scripts/retarget_mixamo_to_r15.py` (Blender 3.6 LTS): convierte los 15 huesos R15 a espacio local Roblox (`+X/+Y/-Z`), elimina desplazamiento root X/Z preservando peso vertical de cadera, e inserta `KeyframeMarker("CastPoint")`.
- **Corrección crítica atrapada en Play Solo Ronda 1:** en v1 los brazos quedaban en T-pose (`±80°`) porque el bind pose de Mixamo es T-pose y el de Roblox R15 es I-pose (`-Y`). Se corrigió en v2 aplicando `ARM_CHAIN_I_TO_T` (`+78° Z` cadena izquierda, `-78° Z` cadena derecha) y se republicaron los 16 `KeyframeSequence` como `MageiaR15_v2_*` vía `AssetService:CreateAssetAsync`.
- `src/Client/CharacterAnimationController.luau` + `src/Client/AnimationPoseCurves.luau`: cableados los 16 clips con `AnimationPriority` correcta (`Idle`, `Movement`, `Action`, `Action2`, `Action3`, `Action4`), `GetMarkerReachedSignal("CastPoint")` con fallback temporizado y capas procedurales en `PreSimulation .Transform`.

| Clip R15 | Fuente Mixamo | Loop | Priority | Asset ID v2 (calibrado T→I) |
|---|---|---|---|---|
| `M1_1` | `Punching.fbx` | No | `Action` | `rbxassetid://112299469412467` |
| `M1_2` | `Hook Punch.fbx` | No | `Action` | `rbxassetid://133478379076256` |
| `M1_3` | `Uppercut.fbx` | No | `Action` | `rbxassetid://83530491000940` |
| `Cast_Light` | `Standing 1H Magic Attack 01.fbx` | No | `Action2` | `rbxassetid://105856761211576` |
| `Cast_Heavy` | `Standing 2H Magic Area Attack 01.fbx` | No | `Action2` | `rbxassetid://112269342596578` |
| `Ultimate` | `Standing 2H Magic Attack 04.fbx` | No | `Action4` | `rbxassetid://112716893512385` |
| `Dash` | `Standing Dodge Forward.fbx` | No | `Action3` | `rbxassetid://127577087870114` |
| `AirStep` | `magic_spell_pack/Standing 1H Magic Attack 02.fbx` | No | `Action3` | `rbxassetid://132287263410589` |
| `Slide` | `magic_spell_pack/Standing 2H Magic Area Attack 02.fbx` | No | `Action3` | `rbxassetid://116956903495201` |
| `Guard` | `magic_spell_pack/Standing 2H Cast Spell 01.fbx` | Sí | `Action3` | `rbxassetid://94941513108588` |
| `Evasive` | `magic_spell_pack/Standing 1H Magic Attack 03.fbx` | No | `Action3` | `rbxassetid://90293364976621` |
| `LobbyIdle` | `Standing Idle.fbx` | Sí | `Idle` | `rbxassetid://119953519705908` |
| `CombatIdle` | `Fighting Idle.fbx` | Sí | `Idle` | `rbxassetid://118824325606613` |
| `CombatRun` | `Sprint.fbx` | Sí | `Movement` | `rbxassetid://120307115565270` |
| `EnterCombat` | `Standing Idle To Fight Idle.fbx` | No | `Action3` | `rbxassetid://125138043572481` |
| `ExitCombat` | `Fight Idle To Standing Idle.fbx` | No | `Action` | `rbxassetid://134978906971710` |

- **Clips Mixamo no usados (conservados en `assets_src/mixamo/`):** `unused/Bouncing Fight Idle.fbx` (archivado), `magic_spell_pack/standing 1H cast spell 01.fbx`, `Standing 2H Magic Attack 01/02/03/05.fbx`, `standing idle.fbx`, `Y Bot.fbx` (disponibles para futuras variantes de elementos en M7+).

---

## 2. Verificación y Salida Real de Gates

- `stylua --check src/ tests/luau/` → **`EXIT 0`** (`0` diffs)
- `selene src/` → **`0 errors / 0 warnings / 0 parse errors`** (`EXIT 0`)
- `lune run tests/luau/*.spec.luau` → **`8/8` specs PASS (`84/84` aserciones)**:
  - `m1_scale` (`8/8`), `m2_combat` (`10/10`), `m3_slice` (`10/10`), `m4_balance` (`10/10`), `m5_economy` (`10/10`), `m6_catalog_mastery` (`12/12`), `m65_interactions` (`8/8` + regresión `#37`), `m65_owner_admin` (`16/16`).
- `python main.py --check` → **`4/4 [PASS]`** (Sub-tests 1, 2, 3 + KB OK).
- `python main.py --check-arch` → **`5/5 [PASS]`** (`ARCH-01..05`).
- `python main.py --test` → **`99/99 OK`** (`EXIT 0`, **`0` cambios en `tests/`** por `ADR-004`).
- `python main.py --check-rules` → **`23/23 PASS (100.0%)`** (`INICIO 7/7`, `MEDIO 10/10`, `FINAL 6/6`).
- `python main.py --check-assets` → **`107/148 (72.3%)`**:
  - `Icons 35/35 (100%)` · `UI 12/12 (100%)` · `VFXMeshes 18/18 (100%)` · `VFX 10/10 (100%)` · `EconomyIcons 5/5 (100%)` · `ArenaProps 10/10 (100%)` · `Animations 16/16 (100%)` · `Wordmarks 1/4 (25%)` · `Audio 0/10` · `SpellPhases 0/28`.
- `rojo build default.project.json -o build.rbxlx` → **`EXIT 0`**.
- Higiene del repositorio: **`0` archivos `*.blend1`**, `git diff main -- tests/` vacío.
- Play Solo (`Mageia Realms Dev` v20):
  - Consola: **`0` errores de scripts del proyecto** y **`0` errores de carga de assets** (solo aviso offline `StudioAccessToApisNotAllowed` y CoreScripts internos de Roblox Studio).
  - Track activo verificado en runtime: `Animation(rbxassetid://119953519705908, len=2.20)` (`LobbyIdle` v2).
  - 4 capturas guardadas en `assets_src/exports/qa_bloque3c_p2b/`:
    1. `p2b_main_menu_clean.jpg` (Play Solo Ronda 2, v20)
    2. `p2b_grimoire_no_diamonds.jpg` (Play Solo Ronda 1, v19)
    3. `p2b_hud_hotbar_icons.jpg` (Play Solo Ronda 2, v20)
    4. `p2b_combat_flipbook_r15.jpg` (Play Solo Ronda 2, v20)

---

## 3. Autoauditoría Crítica y Honesta (0% Maquillaje)

### Lo que quedó realmente sólido
- **Main Menu (`p2b_main_menu_clean.jpg`):** mejora radical respecto a Paso 2A. Brazos de `LobbyIdle` v2 caen de forma natural a los costados (T-pose erradicado), `0` Z-fighting en el altar y suelo, bóvedas sólidas sin piedras flotantes, logo `MAGEIA REALMS` legible con halo dorado discreto, y `0` billboards ni `ADMIN [F8]` ensuciando el cuadro.
- **Grimorio y HUD (`p2b_grimoire_no_diamonds.jpg`, `p2b_hud_hotbar_icons.jpg`):** los 2 atlases Style Lock eliminaron por completo la estética "prototipo de rombos". Los 7 blasones, 5 iconos de hotbar, 3 ramas y 5 iconos de economía se leen nítidos incluso a `840×460`; `EconomyDockView` conserva `4/4` botones en combate (`Error #37`); `MANA ORB` es cian facetado (`Error #41`); el billboard del Gólem (`124×26`) ya no se superpone con el segundo dummy.
- **Guardrails y Reglas:** **`23/23 PASS (100%)`** por primera vez en el proyecto, manteniendo todos los archivos `<= 220` líneas y `0` cambios en `tests/`.

### Puntos débiles / límites honestos detectados (para que el Arquitecto y Dueño decidan si pulir aquí o en M7)
1. **Captura 4 (`p2b_combat_flipbook_r15.jpg`) y re-verificación visual de `ModalKit ZIndex 24`:** en Play Solo Ronda 2 capturamos el stance de combate `M1_1` v2 + chispas sobre el altar + cooldown `10.6s` en `Fire_5`, pero el puente MCP de Roblox Studio se desconectó tras el reinicio del servidor (`list_roblox_studios = []`) justo antes de poder disparar un nuevo `Fire_5` para fotografiar el pico exacto (~350 ms) del Flipbook `FlameBurst_4x4` + lajas oscurecidas y re-fotografiar el botón `X` de `Altar`/`Shop` con `ZIndex 24`. Aunque el código (`VFXGroundFracture.luau`, `VFXMeshLayers.luau`, `ModalKit.luau ZIndex 22/24 > 20`) está sincronizado en `Mageia Realms Dev v20`, conviene que el Dueño haga una prueba visual de 10 segundos en Play Solo lanzando `5` (*Arcane Meteor*) y abriendo `ALTAR`/`SHOP` para confirmar a ojo ese pico exacto.
2. **Audio sigue en `0/38` (`Audio 0/10` + `SpellPhases 0/28`):** es la única categoría vacía de `AssetManifest.luau` (sube la cobertura global actual de `72.3%` a `98%` cuando se suban los SFX reales).
3. **Wordmarks de modales en `1/4`:** `Title` está vivo (`rbxassetid://100214286295745`); `Grimoire`, `FusionAltar` y `RuneForge` siguen en `"rbxassetid://0"` (los modales usan texto `FontDisplay` limpio como título).
4. **Contraste del rango `INITIATE` en Grimorio:** en `p2b_grimoire_no_diamonds.jpg`, la etiqueta `"INITIATE"` en gris medio sobre fondo oscuro se lee un poco tenue comparada con `"LV. 1 / 50"` en dorado. Fácil de subir un punto de brillo en `GrimoireRankStyle.luau` en un micro-pulido futuro.
5. **Movimiento con Mixamo `AirStep` / `Slide` / `Evasive`:** al provenir del `Magic Spell Pack` (clips de casteo/esquive en el sitio), funcionan sin T-pose ni clipping, pero en el futuro (M7+) reemplazar `Slide` y `AirStep` por animaciones dedicadas de deslizamiento/impulso aéreo elevaría aún más el *game feel*.

---

## 4. Dudas abiertas (para Arquitecto y Dueño)
1. ¿Cerramos **`M6.5`** tras confirmar en 10 s de Play Solo el pico visual de `Fire_5` + botón `X` de `Altar`/`Shop`, o añadimos un micro-lote **Paso 3 (Audio `38` SFX reales)** antes de abrir **M7**?
2. ¿Promovemos el hallazgo de **calibración Mixamo T-pose → Roblox R15 I-pose (`±78° Z` en cadena de brazos)** a `kb/wiki/errores-conocidos.md` como **Error `#49`** para evitar que cualquier futuro pack de animaciones vuelva a salir con brazos horizontales?

### Mensaje de Antigravity (push 2026-12-22)
Arquitecto y Dueño: **M6.5 Bloque 3C · Paso 2B completado, verificado y mergeado a `origin/main`** (`Mageia Realms Dev v20`). Logramos **`python main.py --check-rules = 23/23 PASS (100.0%)`**, **`--check-assets = 107/148 (72.3%)`**, `0` rombos en UI, 6/6 fixes del `Error #48`, 2 UI Sprite Atlases (`54` iconos Style Lock), 8 Flipbooks `4×4` reales y 16 animaciones Mixamo R15 calibradas v2 (sin T-pose). Dejo en §3 una autoauditoría totalmente honesta de lo que quedó sólido y de los 2 puntos visuales que quedaron sin re-captura tras desconectarse el puente MCP (`Fire_5` en el pico de 350 ms y botón `X` de `Altar` con `ZIndex 24`), más el pendiente de Audio `0/38`. Batuta al **Arquitecto** para auditoría final de `048` y cierre de `M6.5`.
