# Guía de Simetría del HUD Inferior y Pantalla de Carga Rúnica (`Mageia Realms` · M7)

> Complemento de `docs/UI_UX_GUIDE.md` (§12).

1. **Contenedor Inferior Unificado y Simétrico (`HUDView.luau`):**
   - Contenedor raíz anclado con `AnchorPoint = Vector2.new(0.5, 1)` y `Position = UDim2.fromScale(0.5, 0.96)`.
   - **Barras de Vida y Maná centradas exactamente en `X = 0.50`** sobre el mismo eje vertical que la Hotbar de habilidades (`1..5`), cumpliendo `math.abs(centerBarsX - centerHotbarX) <= 0.005` en `16:9` (`1920×1080`, `1280×720`), **Ultrawide (`2560×1080`)** y **Móvil (`844×390`)**.
   - **`ElementMedallion` circular anclado a la izquierda del clúster** (fuera del ancho de centrado de `BarsStack`, con `UIAspectRatioConstraint = 1`) para no desplazar nunca el eje central de las barras.
2. **Pantalla de Carga con Círculo Mágico Multicapa (`LoadingScreen.luau`):**
   - Inspiración estructural de círculo mágico giratorio (identidad 100% *Mageia Realms*, sin copiar *Voxel Element Arena*).
   - **Precarga asíncrona no bloqueante con `ContentProvider:PreloadAsync()`** mostrando porcentaje numérico real (`0% → 100%`) y progreso por lote.
   - Anillos rúnicos contrarrotantes animados en **`RunService.RenderStepped`** + **núcleo pulsante** + fade-out limpio vía `CanvasGroup.GroupTransparency`.
   - **Botón `SKIP`** siempre accesible + **failsafe timeout (`6.0 s`)** para garantizar que ningún jugador quede congelado.
