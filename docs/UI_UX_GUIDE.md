# Guía de UI/UX de `Mageia Realms` — Capas, Anti-Plantillas IA y Movimiento Simple

> **Propósito:** Que la interfaz se sienta **diseñada para este juego**, no ensamblada por un generador. Reglas derivadas de los proyectos propios del dueño (`auto-cotization`, `std agent`), de la documentación oficial de Roblox UI y del estudio de interfaces de juegos con gramática visual fuerte (Hades, Hollow Knight, Persona 5, Dead Cells). Se toman **principios**, nunca assets ni copias.

---

## 1. Decisión de método: Primero Referencia, después Prompt

El dueño quiere evitar el "look de IA". Hay dos caminos posibles:

| Camino | Cómo funciona | Costo / Riesgo | Veredicto |
|---|---|---|---|
| **A. Solo prompt descriptivo** | Pedir "una UI de elementos oscura y moderna" al modelo/generador | Produce el promedio de internet: caja negra, `UICorner`, borde gris, cero identidad | ❌ Descartado |
| **B. Reference-First (elegido)** | Armar un *moodboard* con 3–5 imágenes reales de UIs avanzadas, extraer su gramática (jerarquía, densidad, grosores, formas, movimiento) y convertirla en tokens en `UITheme.luau` | Requiere criterio y una sesión de revisión, pero da una identidad consistente y reproducible | ✅ Elegido (pendiente de confirmación del dueño) |

**Flujo B (obligatorio antes de generar cualquier asset visual):**
1. Elegir 3–5 referencias reales (fotos/screenshots de juegos avanzados) con permiso de uso solo como inspiración.
2. Escribir en `docs/ART_DIRECTION.md`: qué se toma de cada una (1 línea por referencia) y qué se **rechaza** explícitamente.
3. Fijar la *silueta maestra* por elemento en Blender (IDEA-110/111).
4. Subir esa imagen como *Reference-Guided Style* a ForgeGUI para los iconos (IDEA-102).
5. Solo entonces generar o programar componentes.

---

## 2. Señales de "UI genérica de IA" (Prohibido)

| Señal | Por qué delata IA | Regla que la bloquea |
|---|---|---|
| Rectángulo negro semitransparente + `UICorner` de 8px + borde gris de 1px | Es el output por defecto de cualquier generador | Superficie debe tener gradiente con dirección definida y borde con peso distinto arriba/abajo |
| Botones sin estado hover/press o con sprites sin respuesta | No hay *game feel* | Todo botón pasa por `UIAnimator.bindInteractiveButton` (§4) |
| Tres columnas simétricas de tarjetas idénticas | Patrón de plantilla | Jerarquía asimétrica: un elemento focal + soportes más pequeños |
| Gradiente neón saturado en todo | "Cyberpunk genérico" | Máximo **1 acento por elemento**, el resto neutro |
| `UIStroke` gris uniforme, sin variación | Falta de intención lumínica | Borde con `UIGradient`: más claro en el borde superior |
| Iconos con el mismo trazo pero colores distintos | Paleta sin gramática | Style Lock: misma silueta maestra, mismo grosor de trazo |
| Texto centrado sin jerarquía, tipografía por defecto | No hay diseño editorial | 3 niveles de texto: Display / Body / Label, con pesos distintos |
| Menús que aparecen con fade seco | No hay transición con intención | `CanvasGroup` + `GroupTransparency` con easing definido (§4) |

---

## 3. Arquitectura por Capas (sin sobrediseño)

Máximo **3 capas visuales**. Más capas = ruido y costo de render.

| Capa | Qué es | Cómo se construye en Roblox |
|---|---|---|
| **1. Fondo / Atmósfera** | Da contexto sin competir con el HUD | `Frame` con `UIGradient` vertical suave + una viñeta sutil (un solo `ImageLabel` con transparencia). **Sin partículas 2D en pantallas de combate.** |
| **2. Superficie** | El panel o contenedor que se lee | `Frame` + `UICorner` pequeño + 1 `UIGradient` direccional. Un solo `DropShadow` desplazado (`+3px Y`), nunca sombras dobles. |
| **3. Acento** | El estado activo / elemento equipado | `UIStroke` con `UIGradient` del elemento + icono PNG de ForgeGUI + insignia de tecla que rompe levemente el borde. |

**Regla de restricción:** Si un componente necesita una cuarta capa para entenderse, el problema es de jerarquía, no de decoración. Se simplifica el contenido antes de añadir otra capa.

---

## 4. Presupuesto de Movimiento (Simple por Defecto)

La regla anterior pedía "hover 1.06 + rotación 2° + brillo". Se **refina** a petición del dueño: movimiento simple, sin apilar efectos.

| Estado | Animación permitida | Duración / Easing | Prohibido |
|---|---|---|---|
| **Hover** | `UIScale` a `1.04`–`1.06` + un cambio de color de borde | `0.10`–`0.14 s`, `Quad/Out` | Rotación, glow, blur en cada botón |
| **Click / Press** | Compresión a `0.94`–`0.97` + **un** SFX de interfaz | `0.07`–`0.09 s`, `Quad/Out` | Rebote `Back` en botones pequeños |
| **Listo / Cooldown terminado** | **Un** pulso sutil de brillo (`1.0` → `0.85` → `1.0`) | `0.30 s`, una sola vez | Pulsos infinitos, estroboscopio |
| **Apertura de modal** | `CanvasGroup.GroupTransparency` + `UIScale` de `0.96` a `1.0` | `0.22`–`0.28 s`, `Back/Out` | Animar hijo por hijo |
| **Blur de fondo** | `Lighting.BlurEffect.Size` hasta `10`–`14` | Solo en modales importantes | Blur en cada panel o botón |
| **Barras de recurso** | Interpolación suave del valor +.barra fantasma de daño | `0.20`–`0.35 s` | Rebotar numéricamente, destellar en rojo permanente |

**Principio:** *Un botón = un tween + un sonido.* La expresividad se reserva para los momentos de impacto (hechizos, fatal, victoria), no para la navegación.

---

## 5. Casos que Deben Estar Cubiertos (Escalabilidad y Accesibilidad)

| Caso | Comportamiento esperado |
|---|---|
| **PC 1920×1080** | Base de diseño; `UIScale = 1.0`. |
| **4K / 2560×1440** | `ScreenScaler` escala `UIStroke.Thickness` y tipografía; no se agranda solo el `Frame`. |
| **Ultrawide 21:9** | `UIAspectRatioConstraint` mantiene iconos 1:1; la hotbar no se estira. |
| **Móvil con notch** | `ScreenInsets = DeviceSafeInsets`; targets táctiles ≥ 48 px físicos. |
| **Gamepad** | `GuiService.SelectedObject` apunta al primer botón; hay foco visible distinto del hover. |
| **Daltonismo** | El estado no depende solo del color: cooldown lleva número en décimas y icono de candado. |
| **Texto localizado largo** | `TextScaled = true` con `TextSize` mínimo; contenedores con `UIPadding`, nunca texto recortado. |
| **Maná insuficiente / Stun** | Shake corto de la ranura + color de acento apagado + SFX de error (sin diálogo modal). |
| **Bajo FPS / lag de red** | La UI usa el estado **predicho local** para feedback inmediato y corrige al llegar `CombatStateSync`. |
| **Muchos jugadores / muchos VFX** | Pool de instancias; la UI no crea ni destruye `Frame` en cada impacto. |

---

## 6. Componentes Base (Contratos con el Código)

| Componente | Archivo | Regla visual |
|---|---|---|
| `ScreenScaler` | `src/Client/UI/ScreenScaler.luau` | `DeviceSafeInsets` + `UIScale` base 1920×1080 + boost táctil |
| `HUDView` | `src/Client/UI/HUDView.luau` | 3 capas, barras con gradiente animado, hotbar de 5 ranuras |
| `ElementSelectModal` | `src/Client/UI/ElementSelectModal.luau` | `CanvasGroup`, apertura `Back`, blur de fondo, iconos con Style Lock |
| `UITheme` | `src/Shared/UITheme.luau` | Único lugar con `Color3.fromRGB` y `Enum.Font` |
| `UIAnimator` | `src/Shared/UIAnimator.luau` | Único lugar con Tweens de UI; presupuesto §4 |

---

## 7. Checklist antes de dar por terminada una pantalla

- [ ] ¿Viene de una referencia real documentada, no de un prompt suelto?
- [ ] ¿Tiene exactamente 3 capas visuales y un solo acento?
- [ ] ¿Cada botón tiene hover/click simples y un solo SFX?
- [ ] ¿No hay colores ni fuentes hardcodeados fuera de `UITheme`?
- [ ] ¿Pasa en 1080p, 4K, ultrawide y móvil con notch?
- [ ] ¿El estado se entiende sin depender solo del color?
- [ ] ¿`python main.py --check` está en verde?

---

## 8. Relacionadas
- `AGENTS.md §4` (Sub-test 3) y `§8` (Prompting)
- `docs/ART_DIRECTION.md` · `docs/VFX_ANIMATION_GUIDE.md` · `kb/wiki/sistema-ui-ux-antigenerico.md`
- `kb/referencias/blender.md` · `kb/ideas/BACKLOG.md` (IDEA-001/002/003/102/113/114/115)

---

## 9. Prácticas Oficiales de Roblox DevForum (`uiuxartist` #3074034) y Reglas Anti-Bugs (M6+)

> **Fuente:** Guía oficial del equipo de Engine UI de Roblox (`devforum.roblox.com/t/designing-ui-tips-and-best-practices/3074034` — Mike Mariano / `uiuxartist`) y auditoría real Play Solo de `M6` (`037`).

| Principio | Implementación Obligatoria en `Mageia Realms` | Anti-Patrón Prohibido |
|---|---|---|
| **1. Mobile-First & Device Emulator** | Diseñar y probar siempre en teléfono antes que en 4K (`Test > Device`). Si cabe en móvil sin recortarse, escala limpio a tablet, PC y consola. | Construir paneles rígidos solo pensados para 1920×1080. |
| **2. `Scale` + `AnchorPoint` + Cuándo SÍ usar `Offset`** | Posición y tamaño en `Scale` + `UISizeConstraint`/`UIAspectRatioConstraint` y `AnchorPoint = (0.5, 0.5)` en modales centrados. **Excepción correcta para `Offset`:** radios de esquina fijos (`UITheme.ModalCornerRadius = 4px`), grosor de `UIStroke` (`1.4–2.0px`), divisores y `UIPadding` (nunca `Scale >= 0.12` en `UICorner` de botones o modales). | Usar `UICorner` grande o en `Scale` que vuelve botones delgados en cápsulas/píldoras ovaladas. |
| **3. Safe Areas de Roblox (TopBar, Chat, Voz, Joystick)** | `ScreenInsets = DeviceSafeInsets` en el `ScreenGui` raíz ya descuenta la TopBar de Roblox (`58 px`); por tanto Top-Left (`ArenaContextBar`, `X = 0.008`) y Top-Right (`EconomyDockView`, `X = 0.992`, `ZIndex = 20`) se **esquinan limpiamente en `Y = 0.012–0.025`** sin doble desplazamiento vertical. | Aplicar un segundo offset `Y = 0.145–0.15` encima de `DeviceSafeInsets` (deja el HUD flotando demasiado abajo) o poner `ZIndex = 1` debajo de modales. |
| **4. Exclusión Mutua y Backdrop Único (`ModalKit`)** | Solo **UN** modal abierto a la vez (`ModalKit.toggleModal`). Un **único** backdrop sutil (`BackgroundTransparency = 0.72`, `TextButton` clickeable para cerrar + tecla `ESC`). Al abrir `Altar` se cierra `Grimoire`; al volver a pulsar el mismo botón se cierra. | Que cada modal cree su propio backdrop oscuro (`0.35 + 0.35 + 0.45`), oscureciendo la pantalla y superponiendo ventanas. |
| **5. `Activated` Universal (PC + Touch + Gamepad)** | Conectar acciones interactivas a `GuiButton.Activated` (tanto en `UIAnimator.bindInteractiveButton` como en las 5 ranuras de `HotbarSlot` vía `InputController`). | Depender solo de `MouseButton1Up` o solo de teclas `1..5` ignorando clicks en la hotbar. |
| **6. `UIStroke.LineJoinMode = Bevel` + `9-Slice` + `CanvasGroup` Error `#19`** | `LineJoinMode = Enum.LineJoinMode.Bevel` en bordes metálicos; `9-Slice` con interior transparente; `CanvasGroup` siempre con `BackgroundTransparency = 1` + `Frame("Surface")` interior para degradados; `openModal` anima `GroupTransparency` + `UIScale (0.94 → 1.0)`. | `UIGradient` oscuro directo bajo `CanvasGroup` (caja negra/blanca) o apertura seca sin escala. |
| **7. Jerarquía Editorial y Cero Jerga Interna** | Agrupar por zonas con `UIPadding`, cero huecos negros vacíos, 1 CTA principal dominante (`EQUIP`, `FUSE ELEMENT`) y textos 100% dirigidos al jugador en inglés. | Mostrar frases técnicas del GDD al jugador (ej. *"HARD TIER CEILING · NO COMBINATORIAL EXPLOSION"*) o dejar media ventana vacía. |

---

## 10. Reglas Anti-Plantilla v2 — Auditoría Visual del Dueño (2026-12-18)

| Área Auditada | Defecto Detectado en M6 | Regla Definitiva (`M6.5`–`M8`) |
|---|---|---|
| **Flujo Lobby vs. PvP** | Botones de `Grimoire`/`Altar`/`Shop` flotando sobre la arena en pleno combate. | **Menú Principal / Lobby con Scroll Horizontal (tipo *Shindo Life*)** al cargar el juego (`PLAY`, `GRIMOIRE`, `ALTAR`, `FORGE/SHOP`). En partida solo queda HUD de combate + **botón compacto de `QUESTS`** en la UI + botón para regresar al Menú únicamente fuera de combate / en SafeZone. |
| **Iconografía (Cero `◆`)** | Rombos planos en elementos, ramas (`Offensive/Tactical/Kinetic`), rarezas (`Common..Mythic`), hechizos sin logo y monedas `B/I/M/A`. | 100% iconos personalizados (`512×512 PNG` Style Lock): **7 Logos Elementales**, **35 Iconos de Hechizos**, **3 Emblemas de Rama**, **4 Crestas de Rareza** y **5 Logos de Economía** (`Essences` + 4 Runas). |
| **Tipografía de Títulos** | Fuente sans estándar en `ARCANE GRIMOIRE` / `FUSION ALTAR` con look de plantilla genérica. | **Tipografía arcana dibujada / wordmarks PNG** para encabezados mayores + fuente serif/display arcana coherente en `UITheme.luau`. |
| **Espaciado y Densidad** | Lista de 7 elementos pegada entre sí; `B 100` chocando contra `◆I 0` en el Economy Dock; abreviaturas poco intuitivas. | `UIListLayout.Padding` generoso (`>= 8–10 px` / `0.025–0.035 Scale`), `UIPadding` interno en cada fila, contadores de economía separados con su icono propio, tooltip descriptivo y pulso luminoso al cambiar valor. |
| **Grimorio y Sensación de Poder** | Panel estático sin animación de libro ni diferencia visual entre `Lv. 1` y `Lv. 50`. | **Animación de Libro Vivo** al abrir/desbloquear elemento (animación distinta por elemento + futura capa de **Estrellas/Sellos** por forma y color) + **5 rangos visuales de nivel** (`Initiate` → `Celestial`) que escalan marco, brillo y cresta. |

---

## 11. Regla Estricta de UI Producción (Bloque 3D, 2026-12-22)
1. **Prohibidos los rectángulos planos con `UICorner`:** todo panel principal combina `ImageLabel` (`ScaleType.Slice` / atlas) cuando aplica, `UIGradient` vertical de **3 paradas** (`SurfaceElevated → SurfacePanel → BackgroundDeep`), `UIStroke` biselado con `UIGradient` de **3 paradas** (`SheenLight → acento → DivineGoldDark`), `UIPadding` consistente y `CanvasGroup`.
2. **Micro-interacciones con física (`UIAnimator`):** prohibidos `Linear` y `Quad` para menús/botones; usar **`Exponential`**, **`Quint`** o **`Back`** (`0.10–0.24 s`, hover `1.04x` + desplazamiento `SurfaceGradient.Offset`, press `0.95x`). `Quad` queda reservado únicamente a barras líquidas (`tweenBarFill` / `setBarRegenGlow`) para preservar `R-MED-05`.

---

## 12. Simetría del HUD Inferior y Pantalla de Carga Rúnica (`M7`)

1. **Contenedor Inferior Unificado y Simétrico (`HUDView.luau`):**
   - Contenedor raíz anclado con `AnchorPoint = Vector2.new(0.5, 1)` y `Position = UDim2.fromScale(0.5, 0.96)`.
   - **Barras de Vida y Maná centradas exactamente en `X = 0.50`** sobre el mismo eje vertical que la Hotbar de habilidades (`1..5`), cumpliendo `math.abs(centerBarsX - centerHotbarX) <= 0.005` en `16:9` (`1920×1080`, `1280×720`), **Ultrawide (`2560×1080`)** y **Móvil (`844×390`)**.
   - **`ElementMedallion` circular anclado a la izquierda del clúster** (fuera del ancho de centrado de `BarsStack`, con `UIAspectRatioConstraint = 1`) para no desplazar nunca el eje central de las barras.
2. **Pantalla de Carga con Círculo Mágico Multicapa (`LoadingScreen.luau`):**
   - Inspiración estructural de círculo mágico giratorio (identidad 100% *Mageia Realms*, sin copiar *Voxel Element Arena*).
   - **Precarga asíncrona no bloqueante con `ContentProvider:PreloadAsync()`** mostrando porcentaje numérico real (`0% → 100%`) y progreso por lote.
   - Anillos rúnicos contrarrotantes animados en **`RunService.RenderStepped`** + **núcleo pulsante** + fade-out limpio vía `CanvasGroup.GroupTransparency`.
   - **Botón `SKIP`** siempre accesible + **failsafe timeout (`6.0 s`)** para garantizar que ningún jugador quede congelado.
