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
- `docs/ART_DIRECTION.md` · `kb/wiki/sistema-ui-ux-antigenerico.md`
- `kb/referencias/blender.md` · `kb/ideas/BACKLOG.md` (IDEA-001/002/003/102/113/114/115)
