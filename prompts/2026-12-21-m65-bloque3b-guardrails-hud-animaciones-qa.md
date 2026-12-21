<rol>
Ingeniero Senior Roblox Luau (`--!strict`), Diseñador de Sistemas UI Magitec y Especialista en Animación/Combate R15 + QA Studio MCP para MAGEIA REALMS.
</rol>

<contexto>
- Haz `git pull origin main` antes de empezar y crea rama independiente: `git checkout -b feat/m65-bloque3b-guardrails-hud-animaciones-qa`.
- Lee obligatoriamente:
  1. `contexto-agentes/bitacora-agentes/2026-12-19-043-antigravity-m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio.md` (`### Respuesta de Arquitecto (pull 2026-12-21)`)
  2. `kb/wiki/errores-conocidos.md` (en especial `#33`, `#34`, `#35`, `#36`)
  3. `docs/QA_TESTING_MATRIX.md` y `tools/qa_play_solo_matrix.lua`
  4. `auditor.py` (`ARCH-01..05`) y `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`
- Ejecuta `python main.py --check-arch` al iniciar: verás el baseline **TDD ROJO (0/5)** con las violaciones exactas en `src/` que este bloque debe llevar a **5/5 VERDE**.
</contexto>

<objetivo>
Ejecutar **M6.5 Bloque 3B** en orden estricto de 4 pasos:
1. **Testing + Fix Bloqueante `#35` (`LoadingScreen`):** blindar el bootstrap cliente (timeouts, `pcall`, failsafe `3.5 s`) y añadir la suite de interacciones cruzadas en Lune (`tests/luau/m65_interactions.spec.luau`) antes de tocar estética.
2. **Design System `MagitecKit` + Tipografía Arcana + HUD Health/Mana 1:1:** mover toda la estética a tokens/builders obligatorios (`ARCH-02`, `ARCH-03`), eliminar `ModalKit.addDiamond` y construir el HUD Health/Mana idéntico al arte objetivo (Medallón Octogonal Obsidiana/Oro + 2 barras apiladas con End-Caps `ScaleType.Fit`, divisores dorados `25/50/75%`, cabeceras externas `HEALTH`/`MANA` y lectura `"562 / 720"` / `"320 / 500"`), además de rehacer Lobby y Grimorio sin cajas/rombos genéricos.
3. **Combate Cohesivo Unificado (Animaciones + Fases + VFX + Audio):** crear `SpellCombatProfile.luau` (`35/35` hechizos con `Anticipation`, `Active`, `Recovery`, `AnimationKey`, `Counterplay`), reescribir `CharacterAnimationController.luau` eliminando por completo `Motor6D.C0` (`ARCH-05`, Error `#36`) para usar `RunService.PreSimulation` + `.Transform` multi-fase (`Anticipation → Strike → Follow-Through → Recovery`) + locomoción arcana + `Enum.AnimationPriority.Action..Action4` y clips R15 reales sincronizados con VFX y Audio 4 fases.
4. **QA Play Solo 4 Capas + Publish `v5`:** pasar `python main.py --check`, `python main.py --check-arch` (`5/5 PASS`), `python main.py --test`, `lune`, `selene`, `stylua`, `rojo build`, ejecutar `tools/qa_play_solo_matrix.lua` en Play Solo real (`0 FAIL`, `0` overlaps en `1920×1080`, `1280×720` y `844×390`), capturar evidencias (`Lobby`, `HUD Arena`, `Casteo en Active`, `Grimorio`) y actualizar `Mageia Realms Dev` (`v5`).
</objetivo>

<entregables>
### Paso 1 — Bootstrap Blindado (`ARCH-01`) + Matriz Lune de Interacciones
1. `src/Client/UI/LoadingScreen.luau`: añadir failsafe automático `task.delay(3.5, ...)` que garantiza el cierre de `MageiaLoadingScreen` aunque falle algún controlador; limpiar timer en `dismiss`/`Destroying`.
2. `src/Client/Init.client.luau`: envolver cada controlador en `safeInit(name, fn)` con `pcall` y pasar inicialización de red no-bloqueante (`task.spawn`) para que `LoadingScreen` avance por hitos reales y nunca se cuelgue; timeout numérico en `WaitForChild("PlayerGui", 5)`.
3. Todos los controladores en `src/Client/` (`InputController`, `VFXController`, `CombatDepthController`, `StatusVisualController`, `ArenaDropController`, `ImpactJuiceController`, `DojoDebugOverlay`): añadir timeout numérico explícito (ej. `WaitForChild("Remotes", 8)`) y retorno seguro si `nil` (`warn(...)`, nunca freeze).
4. `tests/luau/m65_interactions.spec.luau`: suite Lune pura que verifique las 7 interacciones cruzadas positivas y negativas de `docs/QA_TESTING_MATRIX.md` (`Lobby×Combate`, `Modal×Hotkeys`, `Muerto×Recursos`, `CD×MasterySync`, `InCombat×ReturnMenu`, `Stun×Expiración`, `Fases×Counterplay`).

### Paso 2 — Design System `MagitecKit` (`ARCH-02`, `ARCH-03`) + HUD Health/Mana 1:1 + Lobby/Grimorio
5. `src/Shared/UITheme.luau`: cambiar `FontDisplay` de `BuilderSans.json` a una fuente arcana oficial de Roblox (`Cinzel.json` o `Fondamento.json` con `Enum.FontWeight.Bold`); conservar `BuilderSans.json` únicamente en `FontBody`/`FontLabel` para legibilidad numérica pequeña.
6. `src/Shared/UI/MagitecKit.luau` (`<= 220` lín.): kit declarativo único para primitivas UI (`applyRunicPanel`, `applyBevelStroke`, `applyGlossyFill`, `createMedallionFrame`, `createOrnateBarEndCap`, `createDividerTicks`, `createCrestBadge`, `applyRuneHeader`). Migrar todas las vistas de `src/Client/UI/`, `StatusVisualController` y `ArenaDropController` para eliminar cualquier `Instance.new("UICorner"|"UIStroke"|"UIGradient")` suelto y las **10 llamadas a `ModalKit.addDiamond`**.
7. `src/Client/UI/HUDView.luau` + `src/Client/UI/ResourceBar.luau` (+ sprites PNG 2D limpios `EndCapLeft`/`EndCapRight`/`OctagonMedallion` en `assets_src/exports/` subidos a Open Cloud y enlazados en `AssetManifest.UI` con fallback nativo `MagitecKit`):
   - **Arquitectura Compuesto 3 Partes (PROHIBIDO 9-slice en End-Caps ornamentales):**
     - **Izquierda (`ElementMedallion`):** marco octagonal obsidiana/oro con 8 puntas doradas y 4 gemas cian (`ScaleType.Fit`, `UIAspectRatioConstraint 1:1`, **`ClipsDescendants = false`**) + icono elemental brillante en el centro (cambia dinámicamente al equipar elemento).
     - **Derecha (2 barras APILADAS verticalmente, NO lado a lado):**
       - **Arriba (`HEALTH`):** cabecera dorada `HEALTH` **ENCIMA** de la barra (no dentro); pista obsidiana con doble bisel dorado, relleno carmesí glossy (`UIGradient`), barra fantasma gris/blanca (`GhostFill`) que persigue al bajar vida, 3 divisores verticales dorados (`25% / 50% / 75%`), texto centrado blanco con sombra oscura **`"562 / 720"`** (valores reales `math.floor(current) .. " / " .. math.floor(max)`, NO `"100%"`), y `LeftCap` + `RightCap` ornamentales con gema cian (`ScaleType.Fit`) en ambos extremos.
       - **Abajo (`MANA`):** cabecera cian `MANA` **ENCIMA** de la barra; ~80% del ancho de `HEALTH`, relleno azul arcano glossy, 3 divisores dorados (`25/50/75%`), texto centrado **`"320 / 500"`** y sus propios `LeftCap`/`RightCap` ornamentales.
     - Mantener 100% de funcionalidades previas: congelado al morir (`0 / Max`), reset al respawn, pulso `RegenEdge` y `GhostFill`.
8. `src/Client/UI/LobbyMenuView.luau` + `src/Client/UI/GrimoireBodyView.luau` + `src/Client/UI/GrimoireRankStyle.luau` + `src/Client/UI/EconomyDockView.luau`:
   - Reemplazar las 4 tarjetas planas con rombo del Lobby por paneles de silueta arcana con crestas/emblemas reales, jerarquía tipográfica `FontDisplay` y contraste elemental real.
   - Reemplazar el estiramiento plano `Size.X` del Grimorio por maquetación de **doble página con lomo central dorado**, sello elemental en cabecera y progresión visual real por rango `Lv. 1→50`.
   - **Fix `#37` (`EconomyDockView.setCombatMode`):** PROHIBIDO poner `.Visible = false` en `ALTAR`, `SHOP` o cualquier botón del rail al pulsar `F` (Guardia) o entrar en combate; todos los botones del HUD permanecen siempre visibles (`5/5`).

### Paso 3 — Combate Cohesivo Unificado (`ARCH-04`, `ARCH-05`, Errores `#36`, `#38`, `#39`, `docs/VFX_ANIMATION_GUIDE.md` v2.0)
9. `src/Shared/SpellCombatProfile.luau` (`<= 220` lín., congelado con `table.freeze`): define para los **35/35 hechizos** (`Fire/Water/Wind/Ice/Mist/Storm/Lightning × 1..5`): `Anticipation` (segundos), `Active` (segundos), `Recovery` (segundos), `AnimationKey` (clave de pose/clip), `Priority` (`Action..Action4`), `UpperBodyOnly` (boolean) y `Counterplay` (`"Parryable" | "Interruptible" | "Dodgeable" | "Blockable"`).
10. **Fix `#39` (`src/Server/SpellDeliveryService.luau`):** en hechizos `AoE`/`Shield`/`Ultimate`, respetar el tiempo real de `Windup` antes de ejecutar `hitbox.queryModels` (cancelando si el caster muere o recibe `Stun` siendo `Interruptible == true`), emitiendo `"Release"` en el frame exacto del impacto. En `Projectile`, enviar `speed`, `maxRange` y `castId` en `"Travel"`.
11. **Fix `#38` (VFX Modular con Flipbooks `4×4` + Pooling + Sincronía Proyectil en `VFXMeshLayers.luau` + `AssetManifest.VFXFlipbooks`):**
    - Añadir Flipbooks reutilizables `Grid4x4` (`FlameBurst_4x4`, `SmokePuff_4x4`, `SparkSlash_4x4`, `LightningArc_4x4`, `WaterSplash_4x4`, `FrostShatter_4x4`, `ArcaneRing_1x1`, `EnergyStreak_Beam`) en `AssetManifest` y configurarlos en `ParticleEmitter` (`FlipbookLayout = Grid4x4`, `FlipbookMode = OneShot/Loop`) + capa de humo oscuro contraste (`LightEmission = 0.15`) en lugar de partículas default sin textura ni mallas `Neon` sólidas.
    - Sincronizar `renderTravel` con el `speed`, `maxRange` y `castId` enviados por el servidor: el proyectil visual vuela a la velocidad real y se detiene/recicla instantáneamente al recibir `"Impact"` con el mismo `castId` (cero proyectiles congelados a `36 studs`).
    - Reutilizar instancias desde `MageiaVFXPool` (object pooling real sin `:Clone()`/`:Destroy()` por cada casteo).
12. `src/Client/CharacterAnimationController.luau` (`<= 220` lín.):
    - **PROHIBIDO** mutar o hacer tween de `Motor6D.C0` (`ARCH-05`).
    - Implementar bucle `RunService.PreSimulation` aplicando curvas de rotación suaves sobre **`Motor6D.Transform`** (compatible con R15/R6 y preparado para `AnimationTrack` real) con **3 fases explícitas (`Anticipation → Strike/Release → Follow-Through/Recovery`)** alimentadas por `SpellCombatProfile` (ninguna pose queda congelada!).
    - Añadir **locomoción arcana dinámica** (postura de combate en idle, inclinación de carrera/dash, deslizamiento fluido, retroceso al lanzar proyectil, elevación en Ultimate).
    - Configurar prioridades oficiales en `AnimationTrack`: `Action` (M1 1-2-3), `Action2` (Hechizos), `Action3` (Dash/Slide/Guard/Evasive), `Action4` (Ultimate/Stun), y enlazar clips R15 reales en `AssetManifest.Animations`.
13. Sincronizar `InputController`, `CombatDepthController`, `MobilityController`, `VFXController` y `AudioController` para que `Anticipation`, `Active/Release`, `Travel` e `Impact` disparen al unísono usando los tiempos de `SpellCombatProfile` + SFX de 4 fases.

### Paso 4 — Verificación QA 4 Capas + Publish `v5`
14. Ejecutar los gates obligatorios + `tools/qa_play_solo_matrix.lua` en Play Solo Studio MCP (verificando también `5/5` botones del dock visibles tras pulsar `F`), capturar `screen_capture` (Lobby, HUD Arena 1:1, Casteo en fase `Active` mostrando movimiento + Flipbook/Mesh VFX, Grimorio abierto) y publicar `v5` en `Mageia Realms Dev` (`placeId: 81626108076219`) si `0 FAIL`.
</entregables>

<restricciones>
- MUST: NO modificar ninguno de los `88` tests Python existentes ni los `5` de `tests/test_arch_guardrails.py` (`ADR-004`). Solo añadir `tests/luau/m65_interactions.spec.luau`.
- MUST: Todo archivo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, sin `if cond then a else b` en una línea (`Error #20`) y con limpieza `.Destroying`.
- MUST: `python main.py --check` (`4/4 PASS`) Y `python main.py --check-arch` (`5/5 PASS`) en verde antes de hacer merge a `main`.
- MUST NOT: Usar `ScaleType.Slice` (9-slice) sobre End-Caps ornamentales ni usar `CanvasGroup` con `ClipsDescendants = true` sobre `ElementMedallion`.
- MUST NOT: Dejar `WaitForChild` sin timeout en `src/Client/`, usar `ModalKit.addDiamond`, usar `BuilderSans` en `FontDisplay` ni tweenear `Motor6D.C0`.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO (HUD): `ElementMedallion` (`ClipsDescendants = false`, `ScaleType.Fit`) a la izquierda + `HealthStack` y `ManaStack` apilados a la derecha con cabecera `HEALTH`/`MANA` arriba, `LeftCap`/`RightCap` `ScaleType.Fit`, pista central nativa con `MagitecKit.applyGlossyFill`, `GhostFill`, 3 divisores dorados `25/50/75%` y texto `"562 / 720"`.
- PATRÓN REQUERIDO (ANIMACIÓN): `RunService.PreSimulation` evaluando curva senoidal/cubic-out en 3 tramos (`Anticipation → Strike → Recovery`) sobre `joint.Transform` + `AnimationTrack` con `Enum.AnimationPriority.Action2` disparado en sincronía con `SpellCombatProfile[spellId]` y `VFXController`.
- ANTI-PATRÓN PROHIBIDO: Barras lado a lado tipo píldora con `"100%"` apretado adentro; `ModalKit.addDiamond` en tarjetas de Lobby/Grimorio; `TweenService:Create(joint, info, { C0 = ... })` congelado por `task.delay`.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python main.py --check` → `4/4 [PASS]` (`EXIT 0`).
2. `python main.py --check-arch` → `5/5 [PASS]` (`EXIT 0`).
3. `python main.py --test` → `93/93 OK` (`EXIT 0`).
4. `stylua --check src/ tests/luau/` → `0 diffs`; `selene src/` → `0/0/0`; `lune` → `100% PASS` (incluyendo `m65_interactions.spec.luau`); `rojo build` → `EXIT 0`.
5. Play Solo Studio MCP: ejecutar `tools/qa_play_solo_matrix.lua` → `0 FAIL` (`LoadingDismissed=true`, `ZeroWidgetOverlaps=PASS`, `TopBarClearance=PASS`, `MedallionUnclipped=PASS`, `VisibleLabelsFit=PASS`, `0` errores consola) + prueba real de que `Motor6D.Transform` varía dinámicamente en >= 3 frames durante un casteo + capturas de pantalla verificadas.
6. Registrar entrada `044` en `contexto-agentes/bitacora-agentes/`, actualizar `ESTADO_SINCRONIZACION.md` y marcar checkboxes en `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`.
</criterios_aceptacion>
