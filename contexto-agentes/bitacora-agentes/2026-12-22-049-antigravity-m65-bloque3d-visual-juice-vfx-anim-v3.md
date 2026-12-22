# Entrada 049 · M6.5 Bloque 3D — Dirección Visual Estricta, Animaciones R15 v3 (Fix 180° + Slide), VFX 4 Fases y UI Producción

- **Fecha:** 2026-12-22
- **Agente:** Antigravity (Implementador / Artista Técnico)
- **Rama:** `feat/m65-bloque3d-visual-juice-vfx-anim-v3` (merge `--no-ff` a `main`)
- **Autobrief:** `prompts/2026-12-22-m65-bloque3d-visual-juice-vfx-anim-v3.md`
- **Place sincronizado:** `Mageia Realms Dev` (`placeId: 81626108076219`, **`version 24`**)

## Ficha Visual (4 Líneas)
1. **Paleta fija (`UITheme.luau` / `ElementVFXProfile.luau`):** 3 base — Obsidiana (`#0B0E15/#141924/#202738`), Oro Celestial (`#E0BA66/#846630`), Marfil (`#F4F1E8`) + 1 acento activo (`#7EE8FA` o elemento equipado).
2. **Capas UI:** 0 `Frame` sólidos planos; `MagitecKit`/`ModalKit` combinan `UIGradient` vertical **3 paradas** (`SurfaceElevated → SurfacePanel → BackgroundDeep`), `UIStroke` biselado con `UIGradient` **3 paradas** (`SheenLight → acento → DivineGoldDark`), `UIPadding`, `CanvasGroup` y atlases/9-Slice.
3. **Capas VFX (4 fases, 0 `Neon` plano):** *Anticipación* (`AstrolabePlane SurfaceGui` + `ChargeEmitter` + `PointLight`), *Impacto* (Mesh Blender `ForceField` + Flipbook `4×4 OneShot` + `ColorSequence` 3 paradas + `PointLight Exponential/Out` + Hitstop `0.05–0.07s` + FOV `70→78 Exponential`), *Disipación* (`SparksEmitter` `VelocityParallel` gravedad `-34` + `Squash` + `VFXGroundFracture`), *Residuo* (`SmokePuff_4x4` lento ascendente + marca rúnica oscura en suelo).
4. **Curvas de tiempo:** VFX con `NumberSequence` no-lineales (`Size`, `Transparency`, `Squash`) + `Rotation`/`RotSpeed` aleatorias; UI con `Exponential`/`Quint`/`Back` (`0.10–0.24s`, hover `1.04x` + `SurfaceGradient.Offset`), `Quad` reservado solo a barras líquidas (preserva `R-MED-05`).

## 1. Qué cambió

### A. Fix Matemático Mixamo → Roblox R15 v3 + Clip `Slide` Dedicado (`Error #49`)
- **Causa raíz verificada en Blender 3.6:** Mixamo importa mirando a `-Y` (`Left=+X, Right=-X, Up=+Z`), mientras Roblox R15 mira a `-Z` (`Left=-X, Right=+X, Up=+Y`). La matriz previa rotaba las animaciones **180° hacia atrás**.
- **Corrección en `assets_src/blender/scripts/retarget_mixamo_to_r15.py`:**
  - `BASIS_BL_TO_RBX = Matrix(((-1,0,0), (0,0,1), (0,1,0)))` (`det = +1.0`).
  - `ARM_CHAIN_I_TO_T`: brazo izquierdo `-90° Z`, derecho `+90° Z`.
  - Nuevo clip `build_slide_clip()` (15 huesos, `0.55s`, `Action3`, `CastPoint=0.14s`, cadera `ty=-1.05`).
  - Assertions FK automáticas (`verify_fk()`): **`4/4 PASS`** (`BLENDER_EXIT=0`):
    - `LobbyIdle F0`: `L_arm=(-0.241, -0.97, 0.011)` · `R_arm=(0.147, -0.981, 0.125)`
    - `Cast_Light peak min RightLowerArm.z = -0.993` (`< -0.70`)
    - `M1_1 peak min ForeArm.z = -0.864` (`< -0.40`)
    - `Slide min LowerTorso ty = -1.046` (`<= -0.90`)
- **16 Animaciones `MageiaR15_v3_*` publicadas en `src/Shared/AssetManifest.luau`:**
  | Acción | Asset ID v3 | Acción | Asset ID v3 |
  |---|---|---|---|
  | `M1_1` | `93092166868602` | `Slide` | `89332525599040` |
  | `M1_2` | `85231821360271` | `Guard` | `104002273581372` |
  | `M1_3` | `127337056815894` | `Evasive` | `138344571092994` |
  | `Cast_Light` | `105869801655345` | `LobbyIdle` | `84297123759548` |
  | `Cast_Heavy` | `87249440036203` | `CombatIdle` | `96357654889840` |
  | `Ultimate` | `113833672902213` | `CombatRun` | `135902425565088` |
  | `Dash` | `93233553756773` | `EnterCombat` | `110359327327595` |
  | `AirStep` | `113559220183159` | `ExitCombat` | `100833622429692` |

### B. VFX 4 Fases No-Lineales, Juice e Interacción UI (11 scripts `src/` sincronizados a Studio v24)
- `src/Client/VFXPool.luau`: `BurstNode` de 4 fases (`ChargeEmitter`, `MainEmitter`, `SparksEmitter` gravedad `-34`, `SmokeEmitter`, `FlashLight`) + `setActiveTimeScale`.
- `src/Client/VFXMeshLayers.luau` (`213` lín.): `ELEMENT_FX` unificado, `emitter.Texture` + `Grid4x4`/`OneShot` (`R-INI-05` PASS), curvas `NumberSequence` (`SIZE_*`, `ALPHA_*`, `SQUASH_*`), `ColorSequence` 3 paradas.
- `src/Client/VFXRecipes.luau` (`188` lín.): **`0` `Enum.Material.Neon`**, reemplazado por `AstrolabePlane` `SurfaceGui` contra-rotando `AstrolabeRingOuter`/`Inner` + `ForceField`.
- `src/Client/ImpactJuiceController.luau` (`215` lín.): FOV kick `Exponential` (`70 → 78 → 70`), shake amortiguado, Hitstop `0.05–0.07s` + cráteres en pool.
- `src/Client/CharacterAnimationController.luau` (`218` lín.): blending `0.16/0.22s`, `applyHitstop`, **`fix require circular`** con `LobbyMenuView` (detectado en Play Solo QA; ahora consulta `PlayerGui:FindFirstChild("LobbyMenuView", true)`) y fix en `startAction` para no dejar `activeTrack = nil` al cambiar pista.
- `src/Client/MobilityController.luau` (`216` lín.): compacto y enlazado al clip `Slide` dedicado.
- `src/Shared/UIAnimator.luau`: `Exponential` hover `1.04x` + `SurfaceGradient.Offset`, `Quint` press `0.95x`/cierre, `Back` modales (`Quad` solo barras líquidas para `R-MED-05`).
- `src/Shared/UI/MagitecKit.luau` (`216` lín.) y `src/Shared/UI/ModalKit.luau` (`212` lín.): helpers `setGrad3`/`addGrad3` de 3 parámetros (`<= 4`) con gradientes de 3 paradas en superficies y `UIStroke` biselado.
- `src/Client/UI/GrimoireRankStyle.luau`: `INITIATE` elevado a `UITheme.TextPrimary`, `playBookOpen` con `Exponential/Out`.

### C. Documentación & KB
- Actualizados `docs/VFX_ANIMATION_GUIDE.md` (§7), `docs/UI_UX_GUIDE.md` (§11), `kb/wiki/errores-conocidos.md` (`#49`, `#50`), `ESTADO_SINCRONIZACION.md` y `kb/output/2026-12-22-sesion-m65-bloque3d-visual-juice.md`.

## 2. Verificación Real (Salidas Exactas)
- `stylua --check src/ tests/luau/` → **`0`**
- `selene src/` → **`0 errors, 0 warnings, 0 parse errors`**
- Lune (`tests/luau/*.spec.luau`) → **`8/8` specs PASS (`84/84` aserciones)**
- `python main.py --check` → **`TODO VERDE (4/4 [PASS], 0 errores)`**
- `python main.py --check-arch` → **`5/5 [PASS]`**
- `python main.py --test` → **`Ran 99 tests in 0.520s ... OK`**
- `python main.py --check-rules` → **`23/23 PASS (100.0%)`** (`INICIO 7/7`, `MEDIO 10/10`, `FINAL 6/6`)
- `python main.py --check-assets` → **`107/148 (72.3%)`**
- `rojo build default.project.json -o build.rbxlx` → **`ROJO=0`**
- **Play Solo QA (`Mageia Realms Dev v24`, 0 errores Lua):**
  - `assets_src/exports/qa_bloque3d/b3d_lobby_idle_v3.jpg` (`130,778` bytes): `LobbyIdle` v3 (`84297123759548`, `len=2.20`) activo; `LA=(-1.39,-0.07,-0.44) LH=(-1.41,-0.62,-0.95) RA=(1.52,-0.28,-0.18) RH=(1.61,-0.86,-0.62)` — ambos brazos al frente (`Z < 0`), 0 torsión, 0 `ADMIN [F8]` en Lobby.
  - `assets_src/exports/qa_bloque3d/b3d_combat_vfx_4phase.jpg` (`135,445` bytes): `CombatIdle` v3 (`96357654889840`, `len=1.80`) activo, HUD 5/5 iconos pintados, `22.6s` en slot 5 tras lanzar `Fire_5`, `Cast_Light` (`105869801655345`): `LH=(-0.29,0.13,-2.57) RH=(1.60,1.20,0.21)`.
  - `assets_src/exports/qa_bloque3d/b3d_slide_v3.jpg` (`143,843` bytes): `Slide` v3 (`89332525599040`) baja `LowerTorso` de `-0.76` a **`-1.60` (`delta = -0.84 studs`)**, brazos equilibrados y lajas `VFXGroundFracture` tono piedra sin quemado amarillo.

## 3. Transparencia Honesta (Sin Ocultar Límites)
1. **ForgeGUI:** NO se usó ForgeGUI directamente; los 54 iconos en los 2 UI Sprite Atlases `1024×1024` (estilo *Hades × Genshin*) fueron generados con el subagente `image-generator`.
2. **Audio:** `0/10` en `AssetManifest.Audio` y `0/28` en `SpellPhases` (`0/38` SFX reales pendientes).
3. **Wordmarks:** `1/4` (`Title` real; faltan `Grimoire`, `FusionAltar`, `RuneForge`).
4. **Advertencias `ContentId` detectadas en Play Solo (pre-existentes en Flipbooks `AssetManifest.VFX`):** `80667439618563` (`ArcaneImpact_4x4`/`ImpactRing`), `101067299834296` (`WindSlash_4x4`/`SpellTrail`) y `99958413897560` (`FlameBurst_4x4`) devolvieron `No asset content representation found while do_not_fallback_to_baseline is set to true`. Conviene verificar si se subieron como `Decal` vs `Image` ID o siguen en procesamiento en Creator Dashboard.

## 4. Dudas Abiertas
1. ¿Re-subir/resolver los 3+ Flipbooks `4×4` que arrojan `No asset content representation found` antes de cerrar `M6.5`?
2. ¿Abordar los `38` SFX reales (`AssetManifest.Audio` + `SpellPhases`) y los 3 Wordmarks restantes como Bloque 3E o pasar directo a `M7`?

### Mensaje de Antigravity (push 2026-12-22)
Bloque 3D completo, probado en Play Solo sobre `Mageia Realms Dev v24`, 100% verde en todos los gates y mergeado en `origin/main`. Revisar especialmente las 3 advertencias de `ContentId` de los Flipbooks (`80667439618563`, `101067299834296`, `99958413897560`) y los 2 cierres pendientes (Audio `0/38` y 3 Wordmarks).

---

### Respuesta de Arquitecto (pull 2026-12-22)
- **Veredicto:** **`APROBADO EN CÓDIGO, ANIMACIONES R15 v3 Y ARQUITECTURA VFX/UI`** — se elige **Decisión A (Bloque 3E corto de cierre `M6.5`)** antes de mover `M1..M6` + `M6.5` a `tickets/done/` y abrir `M7`.
- **Verificación independiente en entorno Arquitecto (`889d0c6`):**
  - `python3 main.py --check` → **`4/4 [PASS]`**
  - `python3 main.py --check-arch` → **`5/5 [PASS]`**
  - `python3 main.py --test` → **`99/99 OK`** (`0` cambios en `tests/`, `ADR-004` intacto)
  - `python3 main.py --check-rules` → **`23/23 PASS (100.0%)`** (`INICIO 7/7`, `MEDIO 11/11`, `FINAL 5/5`)
  - `python3 main.py --check-assets` → **`107/148 (72.3%)`**
  - Inspección visual real de `b3d_lobby_idle_v3.jpg`, `b3d_combat_vfx_4phase.jpg` y `b3d_slide_v3.jpg`: animaciones R15 v3 sin inversión 180° ni T-pose, `Slide` baja cadera limpiamente, arcos sólidos, 0 Z-fighting, lajas oscuras sin quemado, 0 rombos.
- **Hallazgos visuales y pedidos nuevos del Dueño (incorporados en Bloque 3E):**
  1. **HUD Superior demasiado abajo (`Error #51`):** `ArenaContextBar` (`Y=0.15`) y `EconomyDockView` (`Y=0.145`) aplicaban doble offset vertical encima de `ScreenInsets = DeviceSafeInsets`. Regla `R-FIN-03` y `docs/UI_UX_GUIDE.md §9` ya actualizadas por el Arquitecto para esquinado limpio (`Y = 0.012–0.016`).
  2. **Apuntado con Cursor del Mouse:** `InputController.luau:38` apunta con `CurrentCamera.CFrame.LookVector`; el Dueño exige apuntado real hacia el **cursor del mouse** (`ViewportPointToRay` + `Workspace:Raycast` + giro suave del avatar al castear, con fallback cámara en Touch/Gamepad).
  3. **Flipbooks `4×4` invisibles en Play Solo:** los IDs que lanzan `No asset content representation found` impiden ver las partículas Flipbook en `b3d_combat_vfx_4phase.jpg` y `b3d_slide_v3.jpg`. Se resuelve en Bloque 3E (`Image` ID real vs `Decal` ID).
  4. **Pipeline ForgeGUI para Iconos:** confirmado que Antigravity no tiene MCP directo a ForgeGUI; se prepara el flujo híbrido (`assets_src/forgegui_icons/` + `--from-forgegui` en `build_ui_sprite_atlases.py`) + prompts listos para que el Dueño exporte desde ForgeGUI y se re-empaqueten al instante.
- **Resolución de Dudas Abiertas (`048` + `049`):**
  - *Duda `048 #2` (promover calibración Mixamo → R15 a `errores-conocidos.md`):* **Resuelta por: Arquitecto en `049`** — ya promovido como Error `#49` y validado con 4/4 asserts FK.
  - *Duda `049 #1` (re-subir/resolver Flipbooks `4×4` antes de cerrar `M6.5`):* **Resuelta por: Arquitecto en `049`** — **SÍ, obligatorio en Bloque 3E** (`0` warnings `ContentId` en Play Solo + captura con partículas Flipbook visibles).
  - *Duda `049 #2` (Audio `38` SFX + `3` Wordmarks en Bloque 3E vs `M7`):* **Resuelta por: Arquitecto en `049`** — **Decisión A: Bloque 3E cierra `M6.5`** (HUD esquinado + Mouse Aiming + Flipbooks `ContentId` + Audio `38/38` + `3` Wordmarks + hook ForgeGUI). Tras aprobar Bloque 3E cerramos `M1..M6.5` → `tickets/done/` y arrancamos **`M7A` (Locomoción: Sprint / Air Sprint / Slide-Jump)** y **`M7B` (Rediseño de Moveset habilidad por habilidad)**.
- **Contrato liberado:** `prompts/2026-12-22-m65-bloque3e-hud-corners-mouse-aim-flipbooks-audio.md`.

