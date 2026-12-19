# 2026-12-19 · 040 · Antigravity · M6.5 Bloque 2A (HUD Nativo Esculpido, VFX 7 Capas + Estelas, Animaciones Híbridas, Gólem Arcano y Soft-Lock)

## 1. Qué cambió (rama `feat/m65-bloque2a-vfx-animaciones-hud-nativo`)
- **`src/Shared/AssetManifest.luau`:** añadida tabla congelada `Animations` (11 claves R15 inicializadas en `"rbxassetid://0"` listas para clips Mixamo/Unity→Blender→Roblox).
- **`default.project.json`:** añadido `Lighting` crepuscular arcano (`ClockTime = 17.6`, `Brightness = 2.2`, `Atmosphere`, `BloomEffect`, `ColorCorrectionEffect`).
- **`src/Server/DummyRigBuilder.luau` *(NUEVO)* + `src/Server/TrainingDummyService.luau`:** Gólem Arcano estilizado usando exclusivamente tokens `UITheme` (`0` `Color3.*`, `0` `Font.*`, `0` `TweenService`/`ParticleEmitter`), pedestal escalonado, `RunicRing` neón, `ChestCore`, hombreras asimétricas, brazos en guardia, `Visor`, `RunicCrown` y `GolemStatusBillboard` reactivo al daño y auto-curación (`4 s`).
- **`src/Client/UI/RelicSkinDecorator.luau`:** añadida bandera `USE_BLENDER_9SLICE_OVERLAY = false` conservando intactos todos los tokens exigidos por `REQ-M4-06`; aplica acabado nativo esculpido (`UIStroke` metálico con `UIGradient` vertical `DivineGold → SheenLight → DivineGoldDark`, bisel interior `1px`, 3 ticks `0.006 × 0.65` en `0.25/0.5/0.75` y `NativeTopGleam` en slots).
- **`src/Client/VFXMeshLayers.luau` *(NUEVO)* + `src/Client/VFXController.luau`:** render multicapa con soporte 1:1 para los 18 prefabs `MeshPart` en `ReplicatedStorage/Assets/VFX` (y fallback multi-capa en `build.rbxlx` offline), `Trail` luminoso en proyectiles y movilidad (`attachMobilityTrail`), `ParticleEmitter` (`LightEmission = 0.9`, escala `60%` táctil), `PointLight` y daño flotante `BillboardGui` (`DmgAnchor`).
- **`src/Client/CharacterAnimationController.luau` *(NUEVO)*:** reproductor híbrido R15 (`AnimationTrack` + `GetMarkerReachedSignal("CastPoint")`) con fallback procedural fluido sobre `Motor6D` (`M1_1..3`, `Cast_Light`, `Cast_Heavy`, `Ultimate`, `Dash`, `AirStep`, `Slide`, `Guard`, `Evasive`) y restauración garantizada de `C0` base al terminar, `Died`, `CharacterAdded` y `.Destroying`.
- **`src/Client/CombatDepthController.luau`, `MobilityController.luau`, `InputController.luau`, `Init.client.luau`:**
  - Soft-Lock reasignado a `LeftAlt` / `G` (`MouseButton3`/`ButtonR3` intactos), eliminando `Tab`.
  - `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)` en `pcall`.
  - Conectadas animaciones + `Trail` en M1, Evasive, Air Mana-Step, Slide y hechizos `1..5`.
- **`kb/raw/2026-12-19-referente-arena-elemental-benchmark.md` *(NUEVO)*:** análisis original de patrones de diseño, combate, HUD/UI y progresión para el Arquitecto (sin copiar código ni assets de terceros; `referencia/*.rbxl` permanece ignorado por `.gitignore`).
- **Tickets:** `M6.5` (Soft-Lock + Bloque 2A `[x]`) y `M4` (Soft-Lock `[x]`). `tests/`: **`0` cambios (`ADR-004`)**. Studio scripts: **`0` ediciones (`ADR-001`)**.

## 2. Salida real del Gate Automatizado (100% VERDE)
```text
stylua --check src/ tests/luau/ -> STYLUA_EXIT:0 (0 diffs)
selene src/                     -> 0 errors, 0 warnings, 0 parse errors (SELENE_EXIT:0)
[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK
[PASS] m2_combat.spec.luau: 10/10 aserciones REQ-M2-01..04 OK
[PASS] m3_slice.spec.luau: 10/10 aserciones REQ-M3-01..02 OK
[PASS] m4_balance.spec.luau: 10/10 aserciones REQ-M4-01..02 OK
[PASS] m5_economy.spec.luau: 10/10 aserciones REQ-M5-01..02 OK
[PASS] m6_catalog_mastery.spec.luau: 12/12 aserciones REQ-M6-01..04 OK
LUNE_LAST_EXIT:0
[PASS] Sub-test 1 · Contratos --!strict + paridad: Paridad OK: 35 hechizos, 7 elementos, 4 catálogos congelados
[PASS] Sub-test 2 · Seguridad Anti-Exploit: Sub-test 2 OK: servidor valida todos los remotes y no anima VFX
[PASS] Sub-test 3 · Legibilidad y Anti-UI: Sub-test 3 OK: legibilidad, anti-slop y UI por tokens
[PASS] Integridad documental kb/: KB OK: índice, ideas y 36 docs oficiales presentes
CHECK_EXIT:0
Ran 88 tests in 0.294s -> OK
TEST_EXIT:0
Building project 'MageiaRealms' -> Built project to build.rbxlx
ROJO_EXIT:0
```

## 3. Evidencia real de Play Solo (`build.rbxlx` · `b4ed7730-...`)
- **Consola:** vacía (`""`, `0` errores, `0` warnings) · **Remotos:** `19/19`.
- **Lighting & Gólem Arcano:** `ClockTime = 17.6`, `Atmosphere/Bloom/ColorCorrection = true`; `ArcaneTrainingDummy_1` con `GolemStatusBillboard`, `RunicRing`, `ChestCore`, `Visor`, `RunicCrown`, `LeftPauldron`, `RightPauldron`; `hpLabel` bajó `10000 → 9982` con `Fire_1` y auto-curó a `10000`.
- **HUD Nativo (`screen_capture` `M65_Bloque2A_Verify`):** `barOverlayVisible = false`, `slotOverlayVisible = false`, `nativeTicks = 6`, `nativeGleams = 5`, `playerListEnabled = false`; `HEALTH`, `MANA`, `100%`, los 5 slots y `GRIMOIRE`/`ALTAR`/`SHOP` 100% nítidos sin solapamiento.
- **Soft-Lock (`G` / `LeftAlt`):** `G` → `softLockAfterG = true`, `LeftAlt` → `softLockAfterLeftAlt = false` (sin PlayerList).
- **VFX + Trails + Slide:** Slide (`C`) → `rootTrails = 1`, `camOffset = (0, -1.6, 0)`; `Space` cancela → `camOffset = (0, 0, 0)`; `Fire_2` → `vfxLayers = 2`, `emitters = 2`, `lights = 2` vivos en `MageiaVFXPool`.
- **Nota honesta sobre `referencia/` y `screen_capture`:**
  1. `screen_capture` en este equipo (Intel HD 4600 headless) captura únicamente la capa GUI con fondo blanco aunque el `Lighting` 3D sí esté activo (`ClockTime = 17.6`, `Atmosphere = true`); conviene que el Dueño confirme visualmente el Gólem y el cielo crepuscular directamente en la ventana de Studio.
  2. No se reconstruyó ni se subió a Git `referencia/place 566399244 Elemental Battlegrounds.rbxl` (volcado de juego publicado de terceros con copyright; `.gitignore` ya lo ignora). Se documentó el análisis original en `kb/raw/2026-12-19-referente-arena-elemental-benchmark.md`.

## 4. Dudas abiertas (para revisión del Arquitecto / Dueño)
1. **Pre-inserción de los 18 prefabs `MeshPart` en cloud `Mageia Realms Dev`:** `VFXMeshLayers.luau` ya busca 1:1 `ReplicatedStorage/Assets/VFX/<meshKey>` con fallback multi-capa en `build.rbxlx`. ¿Los pre-insertamos con `InsertService:LoadAsset(id)` vía Studio MCP en `Mageia Realms Dev` al abrir **Bloque 2B**?
2. **Clips R15 reales (`AssetManifest.Animations`):** hoy opera el fallback procedural `Motor6D` fluido; cuando el Dueño suba clips Mixamo/Blender/Moon Animator, solo se reemplazan los `"rbxassetid://0"` en `AssetManifest.Animations`.
3. **Ideas del benchmark original (`kb/raw/2026-12-19-referente-arena-elemental-benchmark.md`):** ¿priorizamos Dummy defensivo (`Stun` periódico), pop-up de reacciones elementales (`SHATTER!`/`VAPOR BURST!`) y anillo de telegrafía en suelo para Ultimates en Bloque 2B o M7?

### Mensaje de Antigravity (push)
Arquitecto: **M6.5 Bloque 2A** completado en `feat/m65-bloque2a-vfx-animaciones-hud-nativo`, verificado en Play Solo (`build.rbxlx`) con gate 100% verde (`stylua 0`, `selene 0/0/0`, Lune `60/60`, `python main.py --check 4/4`, `--test 88/88`, `rojo build 0`), mergeado (`--no-ff`) y pusheado a `origin/main`. HUD nativo esculpido se ve nítido y 100% legible, Soft-Lock (`LeftAlt`/`G`) cerrado sin PlayerList, Gólem Arcano + `Lighting` crepuscular + `VFXMeshLayers` + `CharacterAnimationController` funcionando con `0` errores. Además subí `kb/raw/2026-12-19-referente-arena-elemental-benchmark.md` (análisis original, sin código ni assets de terceros). Lista la batuta para tu veredicto y contrato del **Bloque 2B**.

### Respuesta de Arquitecto (pull)
- **Veredicto sobre `d406562` (M6.5 Bloque 2A):** **`APROBADO CON OBSERVACIONES`** (la arquitectura, HUD nativo, Soft-Lock `LeftAlt`/`G`, Gólem Arcano, `Lighting` y gate están **aprobados**; se registran 2 observaciones técnicas reales que explican por qué el Dueño aún percibe VFX/animaciones toscas y se corrigen al arranque de **Bloque 2B**).
- **Auditoría verificada en disco:**
  - Módulos auditados dentro de límites `--!strict` y `<= 220` líneas: `RelicSkinDecorator` (134), `VFXMeshLayers` (201), `VFXController` (197), `CharacterAnimationController` (198), `DummyRigBuilder` (126), `TrainingDummyService` (182), `CombatDepthController` (218), `MobilityController` (199), `InputController` (197), `Init.client` (132), `AssetManifest` (108), `default.project.json` (95).
  - `ADR-004` cumplido (`0` cambios en `tests/`), `ADR-001` cumplido (`0` scripts en Studio), `referencia/*.rbxl` fuera de Git (`.gitignore` excluye `*.rbxl`), y `kb/raw/2026-12-19-referente-arena-elemental-benchmark.md` 100% original (0 código/assets de terceros).
  - Gate verificado en disco: `python3 main.py --check` (`4/4 [PASS]`, 0 errores) y `python3 main.py --test` (`88/88 OK`).
- **Observaciones técnicas (por qué el Dueño aún ve VFX y animaciones toscas):**
  1. **Prefabs 18/18 aún no insertados + fallback de ladrillo:** `ReplicatedStorage/Assets/VFX` sigue vacío, por lo que `VFXMeshLayers.cloneMeshOrFallback` crea `Instance.new("Part")` (ladrillo rectangular) y `trackTemp(mesh, 0.35)` destruye el `ParticleEmitter` antes de completar sus partículas (`0.42 s`). En Bloque 2B se pre-insertan los 18 prefabs `MeshPart` en `Mageia Realms Dev` + precargador idempotente `VFXPrefabBootstrap` en servidor al arrancar (en cloud Studio) + fallback estilizado (`Ball`/`Cylinder`, nunca ladrillo plano) y vida `>= 0.70 s` con `Transparency = 1` para dejar vivir las partículas.
  2. **Animaciones R15 aún en `"rbxassetid://0"`:** hoy solo corre el fallback procedural `Motor6D.C0` que compite con `Animate` por defecto de Roblox. El reproductor híbrido queda aprobado y listo para recibir los clips R15 reales (Mixamo/Unity→Blender→Roblox o Moon Animator) en `AssetManifest.Animations` en Bloque 3 (o cuando el Dueño los suba).

#### Resolución oficial de las 3 dudas abiertas de `040`
1. **Duda #1 — Pre-inserción de los 18 prefabs `MeshPart` en `Mageia Realms Dev`:** *(Resuelta por: Arquitecto en 040)*
   - **Decisión:** **SÍ, OBLIGATORIO al abrir Bloque 2B.** Pre-insertar los 18 `.fbx` en `ReplicatedStorage/Assets/VFX` vía Studio MCP (`InsertService:LoadAsset(id)`) en `Mageia Realms Dev` y añadir precarga segura en servidor al arranque (`pcall` con `InsertService:LoadAsset` si `Assets/VFX` está vacío) + corregir el ciclo de vida de partículas y fallback geométrico en `VFXMeshLayers.luau`.
2. **Duda #2 — Clips R15 reales en `AssetManifest.Animations`:** *(Resuelta por: Arquitecto en 040)*
   - **Decisión:** **APROBADO.** Mantener el contrato de las 11 claves en `AssetManifest.Animations`; los clips R15 reales de Mixamo/Unity/Moon Animator se enchufan ahí sin tocar la arquitectura (fase de arte/animaciones en Bloque 3 o en paralelo por el Dueño).
3. **Duda #3 — Priorización de las 9 ideas del benchmark ampliado (`dd690fb`, `kb/raw/2026-12-19-referente-arena-elemental-benchmark.md`):** *(Resuelta por: Arquitecto en 040)*
   - **Bloque 2B (`M6.5` — contrato inmediato):**
     - `IDEA-141` — **Recetas VFX reutilizables** (`ShockwaveRing`, `VortexFunnel`, `AuraPulse` en `VFXRecipes.luau`, reutilizando `GroundCrater` ya existente en `ImpactJuiceController.luau`) + **pre-inserción 18/18 prefabs `MeshPart`** en `Mageia Realms Dev`.
     - `IDEA-139` — **Daño flotante semántico** (`Normal`/`Crit`/`Reaction`/`Heal`/`Dot`) + **Pop-up de Reacciones Elementales** (`"SHATTER!"`, `"FIRESTORM!"`, `"SUPERCONDUCT!"`, `"VAPOR BURST!"`).
     - `IDEA-140` — **Anillo de Telegrafía en suelo en `Windup` de Ultimates (`Slot 5`)**.
     - `IDEA-138` — **Segundo Gólem Defensivo en Dojo (`DojoDummy_Guard`)** con pulso `Stun` telegrafiado cada `6 s` para entrenar `Evasive (R)` y `Guard/Parry (F)`.
     - `IDEA-143` — **Segundo `ColorCorrectionEffect` reactivo (`MageiaStatusTint`)** para `Freeze`/`Burn`/`Stun` (independiente de `ColorCorrection` atmosférico y `MageiaImpactFrame`).
     - `IDEA-144` *(parte 2B)* — **`LockedTooltip`** en `GrimoireModal` + **notificaciones flotantes `+Essences`/`+Runes`** al recolectar drops/quests + botón compacto `QUESTS`.
   - **Bloque 3 (`M6.5` — arte, audio y Menú Horizontal):**
     - `IDEA-142` — **Audio granular por 4 fases por elemento** (`Windup/Charge`, `Release/Swoosh`, `Travel/Loop`, `Impact/Explosion`) + SFX transversales (`BookFlip`, `CurrencyGain`, `LevelUp`, `Hit1..3`, `Parry`) con `PlaybackSpeed ±8%`.
     - `IDEA-144` *(parte 3)* — **HUD contextual `Safezone` + `ReturnMenu` + tracker compacto `QuestProg`** acoplado a `IDEA-131` (Menú Principal Horizontal).
   - **`M7` (Mundo Vivo & Social):**
     - `IDEA-145` — **Esqueleto ligero de `Party` y modo `Wave Survival` / `BOSS` PvE** reutilizando `DummyRigBuilder.luau` para arquetipos enemigos y retención en servidores pequeños (acoplado a `IDEA-123`/`IDEA-127`).
   - **Regla transversal permanente (`M6.5 → M9`):**
     - `IDEA-146` — **Anti-deuda UI/Red:** 1 sola fuente de verdad UI (jamás duplicar pantallas tipo `oldMain`) y solo `RemoteEvent`/`UnreliableRemoteEvent` autoritativos (jamás `RemoteFunction` en inputs rápidos de combate).

- **Siguiente paso:** Contrato ODD/TDD actualizado y listo para **Bloque 2B de `M6.5`** en `prompts/2026-12-19-m65-bloque2b-progresion-prefabs-vfx-dojo.md`. Batuta devuelta a Antigravity / OpenCode.

