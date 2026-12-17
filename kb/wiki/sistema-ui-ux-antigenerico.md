---
tipo: wiki
estado: validada
tema: [ui, ux, luau, uianimator, uitheme, escalado, antigenerico]
fuente: "Roblox/creator-docs (ui/position-and-size.md, ui/size-modifiers.md, ui/appearance-modifiers.md, ui/animation.md) + PLANNING.md §3"
creado: 2026-12-06
validado: 2026-12-06
---

# Sistema UI/UX Anti-Genérico en Roblox (`UITheme` + `UIAnimator` + `ScreenScaler`)

> **Resumen en 1 línea:** Arquitectura de interfaz 100% programática en Luau que garantiza respuesta física en cada interacción, escalado perfecto en PC/Móvil/Consola y cambio instantáneo de dirección de arte sin tocar las vistas.

## Lo Esencial
1. **Prohibición de valores mágicos en las vistas:** Ningún archivo en `src/Client/UI/` puede llamar a `Color3.fromRGB(...)` ni asignar `Enum.Font.*` directamente. Todo token visual proviene de `src/Shared/UITheme.luau`.
2. **Escalado Multidispositivo Real (`ScreenScaler.luau`):**
   - `ScreenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets` (protege contra el notch y controles nativos en móvil).
   - `ScreenGui.ResetOnSpawn = false` (el estado de la UI sobrevive al respawn y se actualiza por eventos).
   - Un `UIScale` raíz calcula `scale = math.clamp(math.min(viewport.X / 1920, viewport.Y / 1080), 0.55, 1.35)` con boost táctil en pantallas pequeñas para que ningún botón baje de `48x48 px` físicos.
   - Todo icono o ranura de habilidad incluye `UIAspectRatioConstraint` (`AspectRatio = 1.0`).
3. **Transiciones Limpias con `CanvasGroup`:**
   - Los paneles, modales y tarjetas se envuelven en un `CanvasGroup`, permitiendo animar `GroupTransparency` y aplicar tintes sin recorrer decenas de instancias hijas.
4. **Microinteracciones Simples con Presupuesto (`UIAnimator.luau`):**
   - **Hover:** `UIScale` → `1.04`–`1.06` + un cambio de color de borde (`0.10`–`0.14s`, `Quad/Out`). Sin rotación ni glow.
   - **Press/Click:** Compresión `UIScale` → `0.94`–`0.97` (`0.07`–`0.09s`) + **un** SFX de interfaz. Sin rebote `Back` en botones pequeños.
   - **Listo tras cooldown:** Un solo pulso sutil de brillo (`0.30s`), nunca en bucle infinito.
   - **Apertura de Modal:** `CanvasGroup.GroupTransparency` + escala `0.96` → `1.0` (`0.22`–`0.28s`, `Back/Out`), con `Lighting.BlurEffect.Size ≤ 14`.

> Regla de oro: **un botón = un tween + un sonido**. La expresividad se reserva a los impactos del combate, no a la navegación. Detalle completo: `docs/UI_UX_GUIDE.md §4`.

## Relacionadas
- [[wiki/INDEX]] · [[wiki/arquitectura-roblox-datamodel]] · [[wiki/reglas-prompting]]
- `src/Shared/UITheme.luau` · `src/Shared/UIAnimator.luau`
