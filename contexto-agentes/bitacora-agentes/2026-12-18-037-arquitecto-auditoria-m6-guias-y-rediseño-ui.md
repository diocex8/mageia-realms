# 2026-12-18 · 037 · Arquitecto · Auditoría `035` (APROBADO 18/18 VFX) + `036` + Guías DevForum/VFX + Rediseño UI M6 y Fixes UX

## 1. Qué cambió
- **Auditoría `035` (`feat/m6-vfx-fusions-blender`):** ✅ **APROBADO** — 6 Mesh VFX de Fusiones (`Ice`/`Mist` ×3 + `Storm` ×3, `3,500 / 12,000` tris, `0` ngons, `UV [0..1]`, `0` `*.blend1`, `preview_vfx_fusions_v1.png` impecable). **Inventario `18/18` Mesh VFX V1 completo.**
- **Auditoría `036` (`feat/m6-catalog-mastery-fusion`):** Backend/Lógica (`REQ-M6-01..06`, `09`, `10`) ✅ aprobados; UI M6 ❌ rechazada visualmente y por 3 bugs UX reportados en Play Solo por el Dueño.
- **Nuevas guías técnicas (fuentes externas estudiadas a petición del Dueño):**
  - `docs/UI_UX_GUIDE.md §9`: síntesis práctica de Roblox DevForum (`uiuxartist` #3074034) + reglas anti-bugs M6+ (Mobile-first, `Scale` + `Offset` en biseles `4px`, Safe Area Top-Right `Y >= 0.085`, exclusión mutua con backdrop único, `Activated` universal, cero jerga interna).
  - `docs/VFX_ANIMATION_GUIDE.md`: traducción completa de `UNREAL VFX TO ROBLOX STUDIO EXPORT (PCqbjtha_6o · Astra 6.3)` a pipeline volumétrico en **7 capas para Roblox Studio + Blender 3.6 LTS sin Unity**, mapeado a nuestros `18/18` `.fbx`.
  - `kb/wiki/errores-conocidos.md`: registrados Errores `#23` (backdrops apilados/modales superpuestos), `#24` (dock invadiendo TopBar) y `#25` (hotbar sin `Activated` + `MouseButton1Up`).
- **Rediseño UI + 3 Bugfixes en `src/` (autorizado explícitamente por el Dueño tras validar 3 conceptos visuales propios):**
  - `src/Shared/UITheme.luau`: `ModalCornerRadius = 4` (bisel angular Magitec, cero píldoras).
  - `src/Shared/UIAnimator.luau`: `Activated` cross-platform (PC+Touch+Gamepad), `LineJoinMode = Bevel`, `openModal` anima `GroupTransparency` + `UIScale (0.94 → 1.0)` y se añade `closeModal`.
  - `src/Shared/UI/ModalKit.luau`: gestor único de modales con **exclusión mutua** (`registerModal`, `toggleModal`, `closeAll`, `notifyClosed`), **un único backdrop sutil (`0.72`)** clickeable + tecla `ESC`, y `createShell` (Error `#19`).
  - `src/Client/UI/EconomyDockView.luau`: movido a `Y = 0.085`, `ZIndex = 20` (despeja TopBar/Mic de Roblox) + `setActiveTab` visual.
  - `src/Client/UI/GrimoireModal.luau` + `src/Client/UI/GrimoireBodyView.luau`: layout centrado de 3 zonas sin huecos vacíos (7 elementos con diamantes e indicador activo · Cámara de Maestría + Preview en vivo de los 5 hechizos del elemento · 3 tarjetas de rama con barras de stat + CTA `EQUIP <ELEMENT>` que actualiza `HUDView` al instante).
  - `src/Client/UI/FusionAltarModal.luau`: 3 cámaras verticales esculpidas (`ICE`, `MIST`, `STORM`) con ecuaciones visuales de cristales padre (`◆ + ◆ → ◇`), barra de progreso Lv. 25, costes limpios, cinta `-25% AFFINITY` y botón biselado `FUSE ELEMENT` (0 jerga interna).
  - `src/Client/UI/RuneForgeModal.luau`: comparte el backdrop único de `ModalKit` (cero velos oscuros apilados).
  - `src/Client/InputController.luau` + `src/Client/Init.client.luau`: clicks/taps (`Activated`) en las 5 ranuras de la hotbar ahora lanzan hechizos; `EconomyDockView` usa `ModalKit.toggleModal` + `setActiveTab`.

## 2. Por qué y alternativas descartadas
- **Alternativa descartada:** cerrar M6 con la UI plana/bugueada de `036` y pasar a M7. Se descartó porque arrastraría 3 bugs reales de jugabilidad (clicks de hotbar rotos, pantalla oscurecida por backdrops apilados y solapamiento con TopBar) además de estética AI-slop.
- **Solución elegida:** generar 3 conceptos de referencia de alta calidad, aplicar las guías de DevForum + VFX, corregir directamente la UI en `src/` y delegar a OpenCode la verificación en Roblox Studio MCP (`stylua`/`selene`/`lune`/`rojo` + Play Solo + capturas reales) para cerrar M6 con calidad real antes de abrir M7.

## 3. Verificación con salida real
- `python3 main.py --check` → **`4/4 [PASS]` (`Paridad OK: 35 hechizos, 7 elementos, 4 catálogos congelados`, `RESULTADO: TODO VERDE (0 errores)`)**
- `python3 main.py --test` → **`Ran 88 tests in 0.148s — OK`**

## 4. Handoff y dudas abiertas
- **Para OpenCode (siguiente paso inmediato):** tras subir estos cambios a `main`, ejecutar `stylua`, `selene`, `lune` (`60/60`), `rojo build` y Play Solo en Roblox Studio MCP verificando: (1) clicks en los 5 slots de la hotbar lanzan hechizos, (2) abrir `GRIMOIRE` → `ALTAR` → `SHOP` cierra el anterior sin apilar fondos oscuros y `ESC`/click fuera cierra limpio, (3) `EconomyDockView` no choca con el TopBar, (4) capturas reales de los modales rediseñados en `assets_src/exports/`.
- **Tras esa verificación de OpenCode:** el Arquitecto cierra M6 definitivamente y emite el contrato ODD/TDD en ROJO de **M7** (*Continental Valley*, 3 Pilares, Eventos/Bosses, Corona 3D, `Party`, `Ranked`).
