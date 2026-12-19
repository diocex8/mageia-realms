# Contrato ODD/TDD y Prompt — M6.5 Bloque 2A (HUD Nativo Esculpido, VFX 7 Capas + Estelas, Animaciones Híbridas R15/Procedural, Dummy Estilizado y Soft-Lock)

> **Autor:** Arquitecto · **Fecha:** 2026-12-19 · **Rama obligatoria:** `feat/m65-bloque2a-vfx-animaciones-hud-nativo`
> **Dependencia:** Bloque 1 (`039`, `f9885a6`) **`APROBADO CON OBSERVACIONES`**.
> **Objetivo del Bloque 2A:** Transformar radicalmente cómo se ve y se siente el combate en Play Solo: (1) quitar los marcos 9-Slice 3D gruesos de Blender que tapan el HUD y reemplazarlos por un **HUD Nativo Esculpido en Roblox**, (2) cerrar **Soft-Lock** (`LeftAlt`/`G`/`MouseButton3`/`ButtonR3` + `PlayerList` desactivada), (3) conectar los **18 prefabs `MeshPart` + VFX anime de 7 capas + estelas (`Trail`/`Beam`/`ParticleEmitter`/`PointLight`) + daño flotante**, (4) añadir **`CharacterAnimationController` híbrido (R15 real + fallback procedural `Motor6D`)** para que el personaje tenga animaciones reales de M1, Casteo, Ultimate, Dash, Slide, Guardia y Evasive, y (5) estilizar el **Arcane Training Dummy** + atmósfera `Lighting` crepuscular arcana.

---

## Prompt listo para pegar en OpenCode / Antigravity

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) / Especialista VFX & Animación R15 · Implementador de M6.5 Bloque 2A.
</rol>

<contexto>
- Repositorio: Mageia Realms (ADR-001 / ADR-004).
- Primero ejecuta `git pull origin main` (trae respuesta pull en `039`, `ESTADO_SINCRONIZACION.md`, `BACKLOG.md` `IDEA-136..137`, `M6.5` dividido en `2A`/`2B` y este contrato) y crea la rama `git checkout -b feat/m65-bloque2a-vfx-animaciones-hud-nativo`.
- Lee antes de escribir código:
  - `AGENTS.md`, `docs/VFX_ANIMATION_GUIDE.md`, `docs/ART_DIRECTION.md`
  - `src/Client/UI/RelicSkinDecorator.luau` (101 lín.), `src/Client/CombatDepthController.luau` (220/220 lín. — al límite!), `src/Client/VFXController.luau` (219/220 lín. — al límite!), `src/Client/MobilityController.luau` (195 lín.), `src/Client/InputController.luau` (194 lín.), `src/Client/Init.client.luau` (125 lín.)
  - `src/Shared/AssetManifest.luau` (94 lín.), `src/Shared/ElementVFXProfile.luau`, `src/Server/TrainingDummyService.luau` (209 lín.), `default.project.json`
- Mantén `19/19` remotos y `0` cambios en `tests/` (`ADR-004`). Revisa `tests/test_req_m4_combat_hud.py` (solo lectura) para preservar todos los símbolos verificados en `RelicSkinDecorator.luau` y `AssetManifest.luau`.
</contexto>

<objetivo>
Hacer que Mageia Realms se vea y se sienta como un juego de combate elemental anime real en Play Solo: HUD 100% nítido y legible con acabado nativo esculpido (sin overlays 3D de Blender tapando texto), Soft-Lock operativo sin conflicto CoreGui, VFX volumétricos con mallas 3D + estelas + partículas + luz + números de daño flotantes, animaciones de personaje para todas las acciones de combate/movilidad y Dummy Arcano estilizado bajo iluminación atmosférica.
</objetivo>

<matriz_conductual_obligatoria>
1. **Animaciones / Motor6D:** solo corre en cliente (`RenderStepped`/tracks `Animator`); al morir, cambiar de personaje (`CharacterAdded`) o `.Destroying`, restaura inmediatamente `C0` originales de todos los `Motor6D` y detiene todos los `AnimationTrack` (cero personajes congelados o rotos al reaparecer).
2. **Estelas (`Trail`) y VFX:** 100% en cliente (`VFXController`/`VFXMeshLayers`), jamás en servidor (Sub-test 2). Limpieza determinista de clones, partículas, luces, trails y tweens tras su duración y en `.Destroying`.
3. **Soft-Lock:** responde a `LeftAlt`, `G`, `MouseButton3` y `ButtonR3` (NO `Tab`), nunca dispara con `ModalKit.isOpen()` o muerto, y se limpia solo al morir o salir de rango (`70 studs`).
4. **HUD Nativo:** cero `Color3` literales, cero `Enum.Font` hardcodeado, cero `UDim2.fromOffset` en `src/Client/UI/`; `HEALTH`, `MANA`, `100%` y los 5 nombres de hechizo 100% despejados y legibles en PC `1080p` y móvil.
</matriz_conductual_obligatoria>

<arquitectura_y_entregables>
Respeta estrictamente `<= 220` líneas/archivo y `<= 30` líneas/función (Sub-test 3). Usa esta descomposición modular:

### 1. Fix HUD Nativo Esculpido (`src/Client/UI/RelicSkinDecorator.luau`)
- Sustituir el overlay visual 9-Slice grueso de Blender que tapa el texto por acabado **nativo esculpido de Roblox**:
  - Mantener la bandera `local USE_BLENDER_9SLICE_OVERLAY = false` y la función `makeSliceOverlay` intacta (preservando TODOS los tokens exigidos por `REQ-M4-06`: `AssetManifest`, `UITheme`, `Enum.ScaleType.Slice`, `SliceCenters`, `RelicBarFrame`, `RelicBarDividerTick`, `RelicCrestMedallion`, `RelicSlotFrame`, `0.25`, `0.5`, `0.75`, `applyBarSkin`, `applySlotSkin`), pero con los `ImageLabel` de Blender en `Visible = false` mientras `USE_BLENDER_9SLICE_OVERLAY == false`.
  - Cuando `USE_BLENDER_9SLICE_OVERLAY == false`, aplicar en `applyBarSkin`:
    - Marco exterior nítido (`UIStroke` metálico con `UIGradient` vertical `DivineGold` → `SheenLight` → `DivineGoldDark`, `Thickness = 2`) + bisel interior sutil (`Frame` transparente con `UIStroke` 1px `SurfaceStroke`).
    - 3 muescas nativas finas (`Frame`, ancho `Scale 0.006`, alto `Scale 0.65`, `BackgroundColor3 = UITheme.DivineGold`, `BackgroundTransparency = 0.55`) en `0.25`, `0.5`, `0.75` que jamás tapen texto.
  - Cuando `USE_BLENDER_9SLICE_OVERLAY == false`, aplicar en `applySlotSkin`:
    - Borde esculpido nítido (`UIStroke` metálico dorado con `UIGradient`) + resplandor interior superior sutil (`Frame` `1px` en borde top con `UITheme.SheenLight`, `Transparency = 0.65`), dejando `100%` libre el centro del slot para `SpellName` y futuros iconos `512×512`.

### 2. Cierre de Soft-Lock + CoreGui PlayerList (`src/Client/Init.client.luau` + `src/Client/CombatDepthController.luau`)
- En `Init.client.luau`: desactivar la PlayerList nativa en arena de forma segura (`pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end)`) para que nunca tape `EconomyDockView`.
- En `CombatDepthController.luau` *(actualmente 220/220 lín. — compactar o mover helper para quedar `<= 212` líneas)*:
  - Reemplazar `Enum.KeyCode.Tab` por `Enum.KeyCode.LeftAlt` y `Enum.KeyCode.G` (manteniendo `MouseButton3` y `ButtonR3`).

### 3. VFX Volumétricos de 7 Capas + Estelas + Daño Flotante (`src/Client/VFXMeshLayers.luau` + `src/Client/VFXController.luau`)
- **Ensamblaje Studio MCP (`ADR-001`):** pre-insertar los 18 `.fbx` de `AssetManifest.VFXMeshes` como prefabs `MeshPart` nombrados **1:1** dentro de `ReplicatedStorage/Assets/VFX` (normalizando `Anchored = true`, `CanCollide/CanTouch/CanQuery/CastShadow = false`, `Material = Enum.Material.Neon`) en `Mageia Realms Dev` / place sincronizado.
- **`src/Client/VFXMeshLayers.luau` *(NUEVO, `<= 215` líneas)*:**
  - Resuelve `ReplicatedStorage:FindFirstChild("Assets") -> VFX -> FindFirstChild(meshKey)` y clona el `MeshPart` real a `0 ms` (con fallback estilizado multi-capa si se corre en `build.rbxlx` sin prefabs).
  - Construye las capas anime por fase:
    - **`Windup`:** anillo rúnico en el suelo/manos + `ParticleEmitter` ascendente (`LightEmission = 0.9`, `ColorSequence` blanco→elemental→profundo) + `PointLight` suave.
    - **`Release` / `M1_Hit` / `Evasive_Break`:** arco de corte / anillo expansivo con malla 3D (`FireImpactRing`, `WindSlashArc`, `LightningStaticRing`, `IceFrostRing`, `StormThunderRing`, etc.) + estallido de chispas (`ParticleEmitter:Emit(14)`).
    - **`Travel`:** proyectil con malla 3D orientada en `aimDirection` (`FireProjectileCone`, `LightningBoltArc`, `WaterWaveCrescent`, `IceShardCluster`, `StormBoltTrident`, etc.) + **`Trail` luminoso** entre 2 `Attachment`s (`LightEmission = 1`, `FaceCamera = true`) + partículas de cola + `PointLight` + **`Beam`** eléctrico/energético para rayos.
    - **`Impact`:** explosión multi-capa (núcleo brillante + anillo 3D expansivo + pilar/corona si es AoE/Ultimate + `ParticleEmitter:Emit(24)` + `PointLight` flash + `CameraShake` + **número de daño / impacto flotante `BillboardGui`** o `Highlight` breve sobre el Dummy/rival cercano).
  - Expone `VFXMeshLayers.attachMobilityTrail(root: BasePart, color: Color3, duration: number)` para generar **estelas visibles reales en el cuerpo del jugador** durante **Dash, Air Mana-Step (`Q`) y Slide (`C`)**.
- **`src/Client/VFXController.luau` *(refactorizar delegando render en `VFXMeshLayers`, mantener `<= 200` lín. y firma `playPhase`/`init`/`destroy`)*:**
  - Soportar también `spellId == "M1_Hit"` (cortes arcanos dorados/elementales), `spellId == "Evasive_Break"` (onda expansiva defensiva cian/oro) y `spellId == "ManaStep"` (anillo de viento + estela).

### 4. Animaciones de Personaje Híbridas (`src/Shared/AssetManifest.luau` + `src/Client/CharacterAnimationController.luau`)
- En `src/Shared/AssetManifest.luau`: añadir tabla congelada `Animations` con las claves listas para enchufar IDs R15 de Mixamo/Unity/Moon Animator (`M1_1`, `M1_2`, `M1_3`, `Cast_Light`, `Cast_Heavy`, `Ultimate`, `Dash`, `AirStep`, `Slide`, `Guard`, `Evasive`, inicializadas en `"rbxassetid://0"` hasta subir clips R15).
- **`src/Client/CharacterAnimationController.luau` *(NUEVO, `<= 215` líneas)*:**
  - Si `AssetManifest.Animations[action]` es un ID real (`~= "rbxassetid://0"`), carga y reproduce `AnimationTrack` en `Humanoid.Animator` con `Enum.AnimationPriority.Action` (y soporta `GetMarkerReachedSignal("CastPoint")`).
  - Si es `"rbxassetid://0"`, ejecuta **animación procedural fluida sobre `Motor6D`** (`Waist`/`UpperTorso` o `Torso`, `RightShoulder`, `LeftShoulder`, `RootJoint`, `RightHip`/`LeftHip` en R15 y R6), interpolada con `TweenService` y con **restauración garantizada de `C0` base** al terminar, morir o respawnear:
    - `M1` (pasos 1, 2, 3): braceo alterno con giro de torso + estocada final en paso 3.
    - `Cast_Light` / `Cast_Heavy` (Slots 1–4): extensión frontal de brazo(s) **solo tren superior** (sin frenar caminar/saltar).
    - `Ultimate` (Slot 5): ambos brazos arriba en canalización + empuje dramático.
    - `Dash` / `AirStep`: torso inclinado agresivamente hacia adelante + brazos atrás + llamada a `VFXMeshLayers.attachMobilityTrail`.
    - `Slide`: inclinación baja hacia atrás + piernas adelantadas + estela en pies durante `duration` (cancelada inmediatamente al saltar/terminar).
    - `Guard` (`F`): brazos cruzados en guardia frontal.
    - `Evasive` (`R`): giro/retroceso evasivo de `360°` breve.
  - Conectar `CharacterAnimationController.play(action, duration)` desde `MobilityController`, `CombatDepthController` e `InputController`, e inicializarlo en `Init.client.luau`.

### 5. Dummy Gólem Arcano Estilizado + Atmósfera `Lighting` (`src/Server/TrainingDummyService.luau` + `default.project.json`)
- En `TrainingDummyService.luau` (extraer `src/Server/DummyRigBuilder.luau` `<= 140` lín. para no pasar de 220 lín.):
  - Construir un **Gólem / Maniquí Arcano estilizado** sobre el pedestal en `(0, 4, -24)`: pedestal octogonal escalonado con anillo rúnico neón (`UITheme.RunicCrystal`), columna/pierna de obsidiana, torso blindado con ribete dorado (`UITheme.DivineGold`), hombreras asimétricas, brazos articulados en postura de guardia, cabeza estilizada con visor neón y corona rúnica flotante, núcleo cristalino en el pecho + `BillboardGui` limpio encima mostrando `"ARCANE GOLEM · HP"` actualizado al recibir daño.
- En `default.project.json`: añadir propiedades de `Lighting` (atmósfera crepuscular arcana sobria: `ClockTime = 17.6`, `Brightness = 2.2`, `EnvironmentDiffuseScale = 0.6`, `EnvironmentSpecularScale = 0.8`) + instancias hijas `Atmosphere`, `BloomEffect` (`Intensity = 0.55`, `Threshold = 1.1`) y `ColorCorrectionEffect` sutil para eliminar el fondo blanco cegador y hacer brillar los VFX anime.
</arquitectura_y_entregables>

<restricciones>
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` lín./archivo, `<= 30` lín./función, `<= 4` params, anidación `<= 3`, limpieza `.Destroying`.
- MUST NOT: Modificar ningún archivo dentro de `tests/` (`ADR-004`).
- MUST NOT: Editar scripts en Studio (`ADR-001`).
- MUST NOT: Hardcodear `Color3`, `Enum.Font` o `UDim2.fromOffset` en `src/Client/UI/` (usar siempre `UITheme`).
- MUST NOT: Instanciar `TweenService`, `ParticleEmitter`, `Trail` ni `Beam` en el servidor (Sub-test 2).
</restricciones>

<criterios_aceptacion>
1. Gate completo 100% verde con salida real: `stylua --check`, `selene src/` (`0/0/0`), Lune (`60/60`), `python main.py --check` (`4/4`), `python main.py --test` (`88/88`), `rojo build` (`EXIT 0`).
2. Verificación en Play Solo (`build.rbxlx` / `Mageia Realms Dev` sincronizado) + captura visual (`screen_capture`) confirmando:
   - HUD 100% limpio y legible (`HEALTH`, `MANA`, `100%` y los 5 slots sin ningún marco 3D tapando texto).
   - `LeftAlt` / `G` activa y desactiva Soft-Lock sobre `ArcaneTrainingDummy_1` y la `PlayerList` nativa NO tapa `EconomyDockView`.
   - `Fire_1`, `Fire_3`, `Fire_5`, `M1`, `Q` (Air Mana-Step), `C` (Slide) y `R` (Evasive) disparan **animaciones visibles del personaje** + **VFX volumétricos con mallas/estelas `Trail`/partículas/luz** + **restauración limpia de postura al terminar y al morir/respawnear**.
   - `ArcaneTrainingDummy_1` muestra el diseño estilizado de Gólem Arcano bajo `Lighting` crepuscular (cero fondo blanco cegador) y consola vacía (`0` errores, `0` warnings).
3. Actualizar `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md` y `tickets/hacer/M4-combate-balance-y-hud-v1-1.md` (marcar `[x]` Soft-Lock y los ítems verificados de Bloque 2A), registrar entrada `040` en `contexto-agentes/bitacora-agentes/`, actualizar `ESTADO_SINCRONIZACION.md` devolviendo batuta al Arquitecto, merge (`--no-ff`) a `main` y push.
</criterios_aceptacion>
```
