---
tipo: wiki
estado: validada
tema: [errores, seguridad, roblox, luau, ui, rojo, mcp]
fuente: "Heredado de auto-cotization y std agent + trampas reales de Roblox Studio / Luau"
creado: 2026-12-06
validado: 2026-12-06
---

# Errores Conocidos y Trampas Técnicas (No Repetir Jamás)

> Registro obligatorio de fallos y trampas de infraestructura, Windows, Git y Roblox Studio. Todo agente debe leerlo antes de editar código.

## 1. Trampas de Entorno, Windows y Flujo de Agentes (Heredadas de `auto-cotization` y `std agent`)
1. **Instaladores largos por `npx` (> 1 min) cuelgan la sesión:** Nunca ejecutar descargas masivas interactivas por `npx`; copiar desde proyectos locales o descargar directamente el archivo `SKILL.md` por HTTP.
2. **Codificación UTF-8 en Windows (`PYTHONUTF8=1`):** Los documentos y comentarios llevan tildes y símbolos (`—`, `°`, `≤`). Abrir archivos siempre con `encoding="utf-8"`.
3. **Editar código con `main` como rama activa:** Antes de modificar cualquier archivo en `src/` o `tests/`, verificar `git branch --show-current` y trabajar en `feat/m<n>-<tema>` o `fix/<tema>`.
4. **Reemplazos destructivos en PowerShell:** No usar arreglos anidados de PowerShell para reemplazar texto; usar la herramienta nativa `edit`/`write` o Python con verificación exacta.
5. **Funciones largas que rompen el Sub-test 3 (Legibilidad Humana):** En `Mageia Realms`, ningún archivo `.luau` puede superar **220 líneas** y ninguna función puede superar **30 líneas** ni **4 parámetros**. Si un módulo crece a ~200 líneas, partirlo por responsabilidad antes de añadir lógica nueva.

## 2. Trampas Críticas de Roblox Studio, Rojo, UI y Seguridad Luau
6. **Conflicto de doble autoridad Rojo vs. Roblox Studio MCP:** Si creas o editas un `ModuleScript` directamente dentro de Roblox Studio vía MCP y no lo guardas en `src/`, el próximo `rojo sync` o `rojo build` lo borrará. **Regla:** Todo código Luau vive en `src/`.
7. **Usar `RemoteFunction:InvokeClient(player)` desde el servidor:** Un exploiter puede sobrescribir `OnClientInvoke = function() task.wait(math.huge) end` y dejar colgado el hilo del servidor permanentemente. **Prohibido usar `InvokeClient`.**
8. **Confiar en `NaN` o vectores infinitos en `OnServerEvent`:** En Luau, `typeof(0/0) == "number"` es `true`, pero `NaN` corrompe posiciones (`CFrame`), salud y maná. Validar siempre `val == val` y `math.abs(val) < 1e6` en el servidor.
9. **Animar partículas o `TweenService` visuales en el servidor:** Cada cambio de propiedad en una instancia de `Workspace` en el servidor se replica por red a todos los jugadores a ~20 Hz, viéndose entrecortado y saturando el ancho de banda. **El servidor solo valida el hit y dispara `UnreliableRemoteEvent:FireAllClients`; todos los Tweens y partículas corren en el cliente.**
10. **UI genérica y rota en móvil por usar `Offset` fijo o `Scale` sin restricciones:**
    - `UDim2.fromOffset(400, 300)` se sale de la pantalla en teléfonos pequeños.
    - `Scale` puro sin `UIAspectRatioConstraint` estira los iconos cuadrados de hechizos convirtiéndolos en óvalos en pantallas ultrawide.
    - `UIStroke.Thickness` no escala solo con `Scale`: requiere un componente `UIScale` raíz gestionado por `ScreenScaler.luau`.
11. **Iterar 30 hijos para hacer fade de un menú:** Cambiar `BackgroundTransparency` y `TextTransparency` hijo por hijo es lento y propenso a errores. Usar **`CanvasGroup`** y animar `GroupTransparency` de `0` a `1` en un solo Tween.
12. **Pérdida de datos en `DataStoreService` al cerrar servidor o cambiar de servidor rápido:** No llamar `SetAsync` sin bloqueo de sesión (`SessionLock`) ni omitir `game:BindToClose()`. Usar guardado con reintentos exponenciales (`pcall`) y liberación limpia del lock en `PlayerRemoving` y `BindToClose`.
13. **Trampas visuales de `CanvasGroup` y `UIListLayout` en Luau (hallazgo auditoría M1):**
    - Todo `Instance.new("CanvasGroup")` nace con **`BackgroundTransparency = 0` y fondo blanco opaco** (`255,255,255`). Siempre fijar `BackgroundTransparency = 1` en contenedores raíz/hotbar/ranura.
    - Un `CanvasGroup` **siempre recorta hijos que salgan de sus límites** aunque `ClipsDescendants = false`. Si una insignia (`KeyBadge`) rompe el borde superior de `Surface`, debe quedar dentro del rectángulo de `Slot` usando margen interior (`Surface` más pequeña con padding superior) o usar un `Frame` contenedor con `ClipsDescendants = false`.
    - `UIListLayout` **bloquea cambios en `Position`** de sus hijos directos: cualquier `shakeRejected` debe animar el hijo interno (`Surface`), nunca el `Slot` controlado por el `UIListLayout`.
    - `Instance:FindFirstChild("Fill")` sin segundo argumento `true` **no busca en hijos anidados** (devuelve `nil` silenciosamente si `Fill` vive dentro de `Surface`).
14. **Rojo en Windows (`Init.client.luau` / `Init.server.luau`) y guardias de cliente (hallazgo auditoría M1):**
    - En Windows (sistema de archivos *case-insensitive*), Rojo interpreta `Init.client.luau` / `Init.server.luau` como el archivo especial `init.*.luau` que **convierte a la carpeta padre (`Client` / `Server`) en el propio `LocalScript` / `Script`**. Si se hace `rojo sync` sobre un `.rbxlx` viejo que ya tenía un `Init` suelto, se ejecutan dos copias. Solución: regenerar `build.rbxlx` limpio con `rojo build` y, en el cliente, comprobar idempotencia sobre **`playerGui:FindFirstChild("MageiaRealmsHUD")`** (jamás mutar atributos en `ReplicatedStorage` desde un `LocalScript`).
15. **Desincronización de `tickets/backlog/` frente a `PLANNING.md` / `GDD.md` y mega-fases infladas (hallazgo auditoría M3, 2026-12-18):**
    - **Qué pasó:** Al evolucionar `GDD.md`, `ART_DIRECTION.md`, `kb/ideas/BACKLOG.md` y `PLANNING.md`, los tickets futuros en `tickets/backlog/M4..M6` quedaron con texto viejo ("Shards" en vez de `Essences`/`4 Runes`) y sin reflejar sistemas ya acordados (balance `TTK`, `Relic Trait Roll`, eventos, integración del HUD v1.1, monetización ética), además de comprimir demasiados sistemas en una sola fase.
    - **Regla anti-repetición:** Cada vez que cambie el alcance o antes de abrir cualquier fase nueva, ejecutar la **Auditoría de Cobertura de Fase** (`AGENTS.md §5.5`): contrastar `tickets/backlog/M*.md` contra `PLANNING.md`, `GDD.md`, `ART_DIRECTION.md` y `kb/ideas/BACKLOG.md`, actualizando o dividiendo fases en el mismo turno si falta algo ya hablado.
16. **Hornear divisiones o detalles no estirables dentro del `SliceCenter` de un PNG 9-Slice (hallazgo auditoría 023, 2026-12-18):**
    - En Roblox Studio (`ScaleType = Enum.ScaleType.Slice`), todo píxel opaco dentro del rectángulo interior `SliceCenter` se estira horizontal o verticalmente al cambiar el tamaño de la barra (ej. Vida vs Maná o PC vs móvil). **Regla:** El interior de `SliceCenter` debe tener `alpha == 0` al 100%; las muescas `25/50/75%` se exportan como micro-asset independiente (`relic_bar_divider_tick.png`) posicionado por `Scale`.
17. **Usar `UICorner` en `Scale` (`UITheme.CornerRadius = 0.16`) sobre paneles altos/modales y `TextScaled` sin `UITextSizeConstraint` (hallazgo visual M5 `032`, 2026-12-18):**
    - **Qué pasó:** `UDim.new(0.16, 0)` funciona en barras horizontales finas, pero sobre un panel vertical (`EconomyDockView`) o modal (`RuneForgeModal`) calcula el 16% del lado corto (`~35–70 px`), deformando la ventana en una cápsula/"salchicha" genérica. Además, `TextScaled = true` sin `UITextSizeConstraint` ni `UIPadding` aplasta el texto gigante contra los bordes.
    - **Regla anti-repetición:** Para paneles, docks y modales usar radios sobrios en píxeles escalados por el `UIScale` raíz (`UDim.new(0, 6)` en docks/botones y `UDim.new(0, 8)` en modales — **jamás** `Scale >= 0.12` en contenedores grandes), añadir siempre `UIGradient` + `UIPadding` + `UITextSizeConstraint`, y capturar screenshot en Studio MCP antes de dar por buena cualquier vista UI nueva.
18. **Olvidar desempaquetar `existing.Data` en `DataStoreService:UpdateAsync` con wrapper de Session-Lock (hallazgo auditoría M5 `032`, 2026-12-18):**
    - **Qué pasó:** `saveToStore` guarda `{ Data = profile, SessionJobId = jobId, UpdatedAt = os.time() }`, pero `tryLoadAttempt` llamó `ProfileSchema.migrate(existing)` en vez de `ProfileSchema.migrate(existing.Data)`. En pruebas locales sin API Services (modo memoria) el bug queda oculto, pero en producción borraría el perfil al segundo ingreso.
    - **Regla anti-repetición:** Todo loader con wrapper `{ Data, SessionJobId, UpdatedAt }` debe extraer `existing.Data` (con fallback seguro si el registro legacy ya era plano) y probar explícitamente un ciclo guardar → recargar.
19. **Aplicar `UIGradient` oscuro directamente como hijo de un `CanvasGroup` (hallazgo visual M5 `033`, 2026-12-18):**
    - **Qué pasó:** En Roblox, un `UIGradient` hijo directo de un `CanvasGroup` multiplica la textura compuesta de **todos los descendientes**, convirtiendo un modal o tarjeta en un rectángulo negro ilegible aunque el código y los tests pasen en verde.
    - **Regla anti-repetición:** Todo modal basado en `CanvasGroup` debe mantener `CanvasGroup.BackgroundTransparency = 1` sin `UIGradient`, y delegar el fondo/degradado/borde a un `Frame` hijo `Surface` (`BackgroundColor3 = UITheme.SheenLight` + `UIGradient`), validándolo siempre con `screen_capture` en Studio MCP.

20. **Expresiones `if ... then ... else` inline en Luau y auditor de legibilidad (hallazgo M6 `036`, 2026-12-18):**
    - **Qué pasó:** `local value = if cond then a else b` es válido en Luau, pero `auditor._balance` cuenta el `if` sin un `end` en la misma línea y deja un bloque abierto; las funciones vecinas se miden como una sola y el gate reporta falsamente `función de 90 líneas > 30`.
    - **Regla anti-repetición:** en `src/*.luau` usar siempre bloques `if/end` (o `and/or` para valores simples); nunca la forma inline de expresión `if`.
21. **IDs de hechizo generados dinámicamente frente a tests de texto (hallazgo M6 `036`, 2026-12-18):**
    - **Qué pasó:** `ElementCatalogV1` construía `Id = element .. "_" .. slot`, por lo que el literal `Water_1` no aparecía en el archivo y `REQ-M6-01` fallaba aunque el hechizo existiera en runtime. `SpellDefinitions` inyectaba con un bucle y `auditar_paridad_catalogos` solo veía 10 hechizos.
    - **Regla anti-repetición:** todo catálogo cuyo ID se valida por texto debe declarar los IDs como literales (`SPELL_IDS`) y asignar cada hechizo explícitamente en `SpellDefinitions` antes de `table.freeze`.
22. **`screen_capture` de Studio MCP no persiste el PNG en disco (hallazgo M6 `036`, 2026-12-18):**
    - **Qué pasó:** la herramienta devuelve la imagen en la conversación y el texto `"Captured the Client view."`, pero ni `capture_id` con ruta absoluta, ni `PrintWindow` sobre Studio minimizado, ni `video_capture` (`NoDeviceSupport`) producen un archivo utilizable.
    - **Regla anti-repetición:** para evidencia visual guardada, pedir autorización para traer Studio al frente, capturar con `System.Drawing.CopyFromScreen`, guardar en `assets_src/exports/` y devolver el foco a la ventana original; documentar el límite en la bitácora.

23. **Modales sin exclusión mutua y con backdrops oscuros individuales (hallazgo Play Solo M6 `037`, 2026-12-18):**
    - **Qué pasó:** `GrimoireModal`, `FusionAltarModal` y `RuneForgeModal` creaban cada uno su propio `Frame` negro (`BackgroundTransparency = 0.35..0.45`) y `Init.client.luau` abría uno sin cerrar los otros. Al pulsar `GRIMOIRE` y luego `ALTAR`, ambos modales se superponían y los velos negros se apilaban oscureciendo toda la pantalla.
    - **Regla anti-repetición:** Todos los modales pasan por `ModalKit.registerModal` / `ModalKit.toggleModal` con **exclusión mutua estricta** y **un único backdrop sutil (`Transparency = 0.72`)** clickeable para cerrar + tecla `ESC`.
24. **Colocar `EconomyDockView` en `Y = 0.018` invadiendo los controles del TopBar de Roblox (hallazgo Play Solo M6 `037`, 2026-12-18):**
    - **Qué pasó:** En el cliente real, el pill de micrófono/cámara del TopBar de Roblox se dibuja arriba a la derecha y tapó directamente los botones `ALTAR` y `SHOP`.
    - **Regla anti-repetición:** Todo dock Top-Right debe situarse en **`Y >= 0.085`** con **`ZIndex >= 20`** para despejar el TopBar nativo y permanecer siempre accesible incluso con un modal abierto.
25. **Hotbar sin evento `Activated` y `UIAnimator` atado a `MouseButton1Up` (hallazgo Play Solo M6 `037`, 2026-12-18):**
    - **Qué pasó:** `HotbarSlot` pasaba `onClick = nil` y `InputController` solo escuchaba teclas `1..5`, por lo que hacer click/tap en los 5 botones de hechizos no lanzaba ninguna habilidad. Además, `MouseButton1Up` dispara clicks accidentales al arrastrar y falla en gamepad/táctil.
    - **Regla anti-repetición:** Todo botón usa `GuiButton.Activated` en `UIAnimator.bindInteractiveButton`, e `InputController` conecta `Activated` de las 5 ranuras de `HUDView.Slots` a `tryCastSlot(index)`.
26. **`ScreenGui.ZIndexBehavior = Global` (default) + `UIStroke.ApplyStrokeMode = Contextual` en `TextButton` vacío (hallazgo Play Solo M6, 2026-12-18):**
    - **Qué pasó:** Al no fijar `screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling`, el backdrop (`ZIndex = 9`) quedó globalmente por encima de los botones hijos de los modales (`ZIndex = 1`), haciendo que cualquier click dentro de un modal lo cerrara al instante y permitiendo que las barras de Vida/Maná se dibujaran sobre el modal. Además, `UIStroke` en `TextButton` con `Text = ""` hereda `ApplyStrokeMode.Contextual` y vuelve invisible el borde.
    - **Regla anti-repetición:** Todo `ScreenGui` raíz declara `ZIndexBehavior = Enum.ZIndexBehavior.Sibling`; todo `Surface` de modal usa `Active = true`; todo `UIStroke` de marco/botón declara `ApplyStrokeMode = Enum.ApplyStrokeMode.Border`.
27. **`Frame` con `Active = true` NO bloquea `.Activated` de un `TextButton` backdrop detrás (hallazgo Play Solo M6, 2026-12-18):**
    - **Qué pasó:** `ModalKit.createShell` usaba `Instance.new("Frame")` con `Active = true` para `Surface` delante de `MageiaModalBackdrop` (`TextButton`). En Roblox, un `Frame` absorbe el click de la cámara 3D (`GameProcessedEvent`), pero deja pasar `.Activated` al `TextButton` hermano que está detrás cuando se hace click en zonas del modal que no son botones.
    - **Regla anti-repetición:** Toda superficie raíz de modal sobre un backdrop interactivo debe ser un `TextButton` (`AutoButtonColor = false`, `Text = ""`, `Selectable = false`, `Active = true`) para absorber el 100% de los clicks interiores.
28. **Combate y regeneración de Vida/Maná activos en estado muerto (hallazgo Play Solo M6, 2026-12-18):**
    - **Qué pasó:** `InputController` no verificaba `Humanoid.Health > 0` ni `HumanoidStateType.Dead` (ni `ModalKit.isOpen()`), permitiendo disparar `Windup`/SFX estando muerto; además `CombatService.regenMana`, `InputController.onHeartbeat` y `Init.client.luau` seguían regenerando Maná/Vida durante el tiempo de muerte antes del respawn.
    - **Regla anti-repetición:** Antes de implementar cualquier mecánica de combate o recurso, definir la matriz de estados `Vivo / Muerto / Modal abierto / Respawn`: estando muerto se bloquea todo input de combate, se congela Maná en servidor+cliente (apagando `RegenEdge`), se bloquea Vida en `0%` y solo `CharacterAdded` reinicia ambos a `100%` y limpia cooldowns.
29. **Barrido negro de cooldown reiniciándose a 100% cada `0.20 s` por los ticks de recarga de maná (hallazgo Play Solo M6, 2026-12-18):**
    - **Qué pasó:** `CombatService.regenMana` emitía `CombatStateSync` a `5 Hz` con toda la tabla `cooldownEnds`; `CombatHudSync.syncCooldowns` volvía a llamar `HUDView.triggerCooldown` en cada tick, y `UIAnimator.animateCooldownSweep` reseteaba `mask.Size = UDim2.fromScale(1, 1)` cada `0.20 s` haciendo saltar el bloque negro arriba y abajo (sobre todo en CDs cortos). Además, `SpellName` se superponía con el texto `0.2s` y los timestamps `os.clock()` del servidor se comparaban directo contra el `os.clock()` del cliente.
    - **Regla anti-repetición:** El servidor incluye `serverNow = os.clock()` para convertir cooldowns al reloj local; `CombatHudSync` deduplica por `(slotIndex, spellId, endAt)` y solo dispara `triggerCooldown` cuando inicia un cooldown nuevo o cambia de hechizo; `UIAnimator.animateCooldownSweep` acepta `startRatio` y limpia `Size = (1, 0)` si `seconds <= 0`; `HotbarSlot` atenúa `SpellName` mientras el texto de CD está activo.
30. **Usar un token de color oscuro (`UITheme.StrokeNeutral`) en `ColorCorrectionEffect.TintColor` oscurece el 75% de la pantalla (hallazgo Play Solo M6.5 `041`, 2026-12-19):**
    - **Qué pasó:** `StatusVisualController` aplicó `tint.TintColor = UITheme.StrokeNeutral` (`RGB(64, 74, 98)`) al recibir `Stun`. En Roblox, `ColorCorrectionEffect.TintColor` es multiplicativo por canal: multiplicar por `0.25` vuelve la pantalla casi negra de golpe y confunde al jugador.
    - **Regla anti-repetición:** Todo `ColorCorrectionEffect.TintColor` debe usar colores luminosos cercanos al blanco (`UITheme.SheenLight` o pasteles altos `>= 180` en al menos dos canales) combinados con `Saturation` moderada (`-0.25..-0.40`) y un aviso textual claro del estado (`"STUNNED · PRESS [R]"`).
31. **No sincronizar la expiración de `statuses` en `CombatService` cuando el maná está al `100%` deja `Stun` y tinte bloqueados en cliente (hallazgo Play Solo M6.5 `041`, 2026-12-19):**
    - **Qué pasó:** `CombatService.regenMana` solo disparaba `CombatStateSync` si `math.abs(state.Mana - state.SyncedMana) >= 0.05`. Al recibir `Stun` con maná lleno (`100/100`), el servidor jamás enviaba el paquete de limpieza `statuses = {}` al expirar los `1.5 s`, dejando la pantalla tintada y los casteos `1..5` bloqueados indefinidamente en `InputController`.
    - **Regla anti-repetición:** `CombatService` debe rastrear `HadStatuses` y sincronizar siempre que cambie la presencia de estados activos aunque el maná no haya variado; además `InputController` y `StatusVisualController` deben guardar la expiración local (`os.clock() + duration`) de cada estado para auto-expirar limpiamente incluso si se pierde un evento.
32. **Ubicar barras flotantes de recompensa (`SurgeBoonBar`) cerca de `Y = 0.815` choca con `HUDView` en viewports de Studio (hallazgo Play Solo M6.5 `041`, 2026-12-19):**
    - **Qué pasó:** `HUDView` tiene `MinSize = (520, 148)` anclado en `Y = 0.97`; en ventanas de Studio de `650–750 px` de alto las barras `HEALTH`/`MANA` suben hasta `Y ≈ 0.75`, por lo que `SurgeBoonBar` en `Y = 0.815` se montó literalmente encima de Vida y Maná.
    - **Regla anti-repetición:** Toda micro-barra temporal de elecciones (`SurgeBoonBar`, banners de estado) va en **Top-Center (`Y = 0.085`, `AnchorPoint = (0.5, 0)`)** para despejar también el TopBar nativo de Roblox (`0..58 px`, Error `#24`), dejando libre tanto el dock inferior (`HUDView`) como el Top-Right (`EconomyDockView`), y colocando banners de estado debajo (`Y = 0.21`).
33. **`MasteryStateSync` en cada casteo/impacto borrando los cooldowns visuales de la hotbar + rechazo silencioso de casteo en servidor (hallazgo Play Solo M6.5 `042`, 2026-12-19):**
    - **Qué pasó:** `MasteryService.awardMasteryXp` disparaba `MasteryStateSync` en cada casteo e impacto; `GrimoireModal.onMasterySync` llamaba incondicionalmente a `HUDView.setElement(hud, payload.equipped)`, que ejecutaba `HotbarSlot.setCooldown(slot, 0)` y `HotbarSlot.ready(slot)` en los 5 slots. Como `CombatHudSync.trackedByHud` retenía el `endAt` previo, el barrido visual de cooldown jamás se redibujaba y las habilidades en CD (`5–28 s`) parecían listas con maná lleno pero no se lanzaban. Además, `CombatService.handleCastRequest` no re-sincronizaba estado ante drift de predicción de maná/CD, e `Init.client.luau` dejaba `CoreGuiType.Backpack` habilitado compitiendo con `1..5`/`Q`.
    - **Regla anti-repetición:** (1) `HUDView.setElement` / `setSlotSpell` jamás reinician el cooldown de un slot cuyo `spellId` no cambió; (2) `MasteryService.awardMasteryXp` solo sincroniza progreso de maestría/XP sin re-disparar `setElement` ni pisar un loadout Mix-and-Match; (3) `CombatService.handleCastRequest` re-sincroniza `CombatStateSync` (con throttle `0.25 s`) cuando rechaza por maná/CD/estado; (4) `Init.client.luau` desactiva `Enum.CoreGuiType.Backpack` y el controlador de input usa `BindActionAtPriority` (`High.Value`) con `Sink` en combate activo.

## Relacionadas
- [[wiki/INDEX]]
- [[wiki/arquitectura-roblox-datamodel]]
- [[wiki/sistema-ui-ux-antigenerico]]


