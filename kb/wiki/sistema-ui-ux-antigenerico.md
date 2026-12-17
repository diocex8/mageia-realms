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
4. **Microinteracciones Obligatorias (`UIAnimator.luau`):**
   - **Hover:** `UIScale` → `1.06`, rotación → `2°`, incremento de brillo en `UIStroke` (`0.14s`, `Quad/Out`).
   - **Press/Click:** Compresión inmediata `UIScale` → `0.94` (`0.07s`) + rebote `Back/Out` + disparo de SFX de interfaz.
   - **Apertura de Modal:** Entrada desde offset vertical `+0.08 Scale` con `Enum.EasingStyle.Back` (`0.28s`) sincronizada con `Lighting.BlurEffect` (`Size = 14`).
   - **Feedback de Error (Sin Maná / En Cooldown):** Sacudida horizontal amortiguada (`±6 px` decreciente en `0.22s`) + flash cálido en el borde.

## Relacionadas
- [[wiki/INDEX]] · [[wiki/arquitectura-roblox-datamodel]] · [[wiki/reglas-prompting]]
- `src/Shared/UITheme.luau` · `src/Shared/UIAnimator.luau`
