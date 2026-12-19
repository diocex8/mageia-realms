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
