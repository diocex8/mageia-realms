# Spec M1 — Núcleo UI/UX Estructural (`ScreenScaler` + `ResourceBar` + `HotbarSlot` + `HUDView`)

> **Estado:** Aprobada por Arquitectura (ODD + ADR-004) · **Fecha:** 2026-12-17
> **Dependencias:** `F0` + `F0.5` cerradas (`UITheme.luau`, `UIAnimator.luau`, `SpellDefinitions.luau`, `AssetManifest.luau`).
> **Regla de arte:** M1 es 100% **estructural y funcional** con los tokens neutros actuales de `UITheme.luau`. No inventar dirección de arte definitiva ni assets finales (pendientes del Dueño para `docs/ART_DIRECTION.md`).
> **Regla de idioma (`AGENTS.md §3.5`):** Todo texto visible en el HUD (`Health`, `Mana`, nombres de hechizos, contador `%.1fs`, avisos) debe estar **100% en inglés**.

---

## 1. Arquitectura de Módulos (1 responsabilidad por archivo, ≤ 220 líneas, funciones ≤ 30 líneas)

| Archivo | Capa | Responsabilidad única |
|---|---|---|
| `src/Shared/Logic/ScreenScaleMath.luau` | Lógica pura (testeable en Lune) | Cálculo matemático puro de escala base `1920×1080`, clamp `[0.55, 1.35]`, boost táctil para garantizar targets ≥ `48 px` y guardia anti-`NaN`/cero. **Sin `game:GetService`.** |
| `src/Client/UI/ScreenScaler.luau` | Escalado UI | Aplica `DeviceSafeInsets`, monta/actualiza `UIScale` escuchando cambios de `ViewportSize` y `CurrentCamera`, y desconecta todo en `.Destroying`. |
| `src/Client/UI/ResourceBar.luau` | Componente UI | Barra líquida reutilizable (Vida / Maná) en `CanvasGroup` con `UIGradient`, barra fantasma de daño (`GhostFill`), texto accesible (`TextScaled` + `UIPadding`) y limpieza `.Destroying`. |
| `src/Client/UI/HotbarSlot.luau` | Componente UI | Ranura de hechizo 1:1 (`UIAspectRatioConstraint`) en 3 capas visuales: superficie con `UIGradient`, borde `UIStroke` con `UIGradient` elemental, icono desde `AssetManifest.iconFor`, insignia de tecla `[1]`–`[5]` rompiendo borde (`ClipsDescendants = false`), máscara de cooldown + contador numérico en décimas (`%.1fs`, accesible para daltonismo) + estado de bloqueo/sin maná. |
| `src/Client/UI/HUDView.luau` | Vista raíz | Orquesta `ResourceBar` (Health + Mana) + 5 `HotbarSlot` en `UIListLayout`, expone API pública reactiva (`mount`, `setElement`, `updateHealth`, `updateMana`, `triggerCooldown`, `showInsufficientMana`, `destroy`). |
| `src/Shared/UIAnimator.luau` | Motor de movimiento | Corrige observaciones F0.5 (`isHovered` touch-safe + `animateCooldownSweep` hacia `UDim2.fromScale(1, 0)`) y añade `pulseReady`, `shakeRejected` y `tweenBarFill`. |
| `src/Shared/UITheme.luau` | Tokens | 3 pesos tipográficos distintos (`Bold`, `Regular`, `Medium`/`SemiBold`) + tokens semánticos de barras (`HealthFill`, `ManaFill`, `GhostFill`). |
| `src/Client/Init.client.luau` | Bootstrap cliente | Monta `MageiaRealmsHUD` (`ResetOnSpawn = false`, `DeviceSafeInsets`), conecta `ScreenScaler` y monta `HUDView`. |

---

## 2. Matriz de Requerimientos Verificables (`REQ-M1-01` .. `REQ-M1-10`)

> **Política ADR-004:** Si falla **1 solo requerimiento**, la entrega de M1 es **RECHAZADA** y debe corregirse o rehacerse antes de merge a `main`. Ningún test en `tests/test_req_m1_hud.py` ni `tests/luau/m1_scale.spec.luau` puede suavizarse.

| ID | Requerimiento (Given / When / Then) | Prueba automática |
|---|---|---|
| **REQ-M1-01** | **Given** resoluciones `1920×1080`, `3840×2160`, `2560×1080`, `360×800` (táctil) o entradas inválidas (`0`, `NaN`) **When** se llama `ScreenScaleMath.computeScale` y `computeTouchSlotPixels` **Then** `1080p → 1.0`, rango acotado `[0.55, 1.35]`, targets táctiles `>= 48 px`, entradas inválidas devuelven `1.0` y el módulo no usa `game:GetService`. | `tests/test_req_m1_hud.py` + `tests/luau/m1_scale.spec.luau` |
| **REQ-M1-02** | **Given** un `ScreenGui` raíz **When** `ScreenScaler.attach(screenGui)` se ejecuta **Then** fija `ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets`, usa `ScreenScaleMath`, escucha `ViewportSize` y libera todas las conexiones en `.Destroying`. | `tests/test_req_m1_hud.py` |
| **REQ-M1-03** | **Given** un valor de Vida o Maná actualizado **When** se crea y actualiza `ResourceBar` **Then** usa `CanvasGroup`, `UIGradient`, barra fantasma (`GhostFill`), tokens de `UITheme`, `TextScaled`, `UIPadding`, animación delegada a `UIAnimator` y limpieza en `.Destroying`. | `tests/test_req_m1_hud.py` |
| **REQ-M1-04** | **Given** una ranura `[1..5]` de `HotbarSlot` **When** entra en cooldown, queda lista o falla por maná insuficiente **Then** usa `CanvasGroup`, `UIAspectRatioConstraint`, `UIGradient`, `UIStroke`, icono desde `AssetManifest.iconFor`, contador numérico en décimas (`%.1f`, daltonismo), `ClipsDescendants = false` para insignia de tecla, `UIAnimator` (`bindInteractiveButton`, `animateCooldownSweep`, `pulseReady`, `shakeRejected`) y limpieza `.Destroying`. | `tests/test_req_m1_hud.py` |
| **REQ-M1-05** | **Given** el jugador equipa un elemento (`Fire` / `Lightning`) **When** `HUDView.mount(screenGui, elementId)` y sus métodos públicos se invocan **Then** monta 2 `ResourceBar` + 5 `HotbarSlot` con `UIListLayout` (sin `UDim2.fromOffset`), expone `mount`, `setElement`, `updateHealth`, `updateMana`, `triggerCooldown`, `showInsufficientMana`, `destroy` y limpia en `.Destroying`. | `tests/test_req_m1_hud.py` |
| **REQ-M1-06** | **Given** el cliente inicia **When** corre `src/Client/Init.client.luau` **Then** crea `ScreenGui` llamado `"MageiaRealmsHUD"` (`ResetOnSpawn = false`, `DeviceSafeInsets`), conecta `ScreenScaler` y monta `HUDView` (sin `return screenGui` ni placeholders de F0). | `tests/test_req_m1_hud.py` |
| **REQ-M1-07** | **Given** todos los módulos UI de M1 **When** corre el auditor de legibilidad y anti-UI genérica **Then** 0 `Color3.*`, 0 `Font.*`, 0 `Enum.Font.*`, 0 `UDim2.fromOffset`, `--!strict`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros y todas las vistas importan `UITheme`. | `tests/test_req_m1_hud.py` + `python main.py --check` |
| **REQ-M1-08** | **Given** `src/Shared/UIAnimator.luau` **When** se presiona/suelta un botón (PC o móvil) o se reinvoca cooldown **Then** rastrea `isHovered` (en táctil vuelve a `1.0`), `animateCooldownSweep` apunta siempre a `UDim2.fromScale(1, 0)`, prohíbe `EasingStyle.Back` en botones y exporta `pulseReady`, `shakeRejected` y `tweenBarFill`. | `tests/test_req_m1_hud.py` |
| **REQ-M1-09** | **Given** `src/Shared/UITheme.luau` **When** las vistas solicitan tipografía y barras **Then** expone 3 pesos distintos (`FontWeight.Bold`, `Regular`, `Medium`/`SemiBold`) vía `Font.new("rbxasset://fonts/families/BuilderSans.json", ...)`, define `HealthFill`, `ManaFill`, `GhostFill` y mantiene `table.freeze`. | `tests/test_req_m1_hud.py` |
| **REQ-M1-10** | **Given** el toolchain Rokit local **When** el Implementador cierra M1 **Then** pasan al 100%: `python main.py --check`, `python main.py --test`, `lune run tests/luau/m1_scale.spec.luau`, `selene src`, `stylua --check src` y `rojo build default.project.json -o build.rbxlx`. | Gate completo en cierre de M1 |
| **REQ-M1-11** | **Given** el HUD montado en `1080p`, `iPhone landscape` y `portrait` **When** se renderizan `HUDView`, `ResourceBar` y `HotbarSlot` **Then** todos los `CanvasGroup` contenedores tienen `BackgroundTransparency = 1` (cero cajas blancas), `HUDView` apila barras y hotbar con `UIListLayout` vertical sin superposición (`AbsolutePosition`/`AbsoluteSize` 0 colisiones en Studio MCP), `UITheme` aplica la paleta limpia **Obsidiana + Oro Celestial (`DivineGold`, `RunicCrystal`)** de `docs/ART_DIRECTION.md §5`, `ResourceBar.update` localiza `Fill` y `GhostFill` de forma recursiva y anima ambos, y `HUDView.setElement` actualiza realmente los spells/paletas de las 5 ranuras. | `tests/test_req_m1_hud.py` + script de colisión `AbsoluteRect` en Studio MCP |
| **REQ-M1-12** | **Given** el cliente y el escalado en tiempo de ejecución **When** inicia `Init.client.luau`, cambia `CurrentCamera` o el jugador interactúa con una ranura **Then** `Init.client` usa guard local sobre `PlayerGui` (sin mutar atributos en `ReplicatedStorage`), `ScreenScaler` reconecta `ViewportSize` cuando cambia `CurrentCamera`, `HotbarSlot` aplica `UIAnimator` sobre la capa visual `Surface` (sin crear `UIStroke` negro sobre el `TextButton` invisible), `pulseReady`/`shakeRejected` operan sobre `Surface` (compatible con `UIListLayout`), `setCooldown` hace cuenta regresiva hasta limpiar el texto, y `HUDView` usa tipo explícito (`export type HUDViewHandle`) sin `table` crudo. | `tests/test_req_m1_hud.py` + playtest Studio MCP |

---

## 3. Anti-Metas (Qué haría que M1 se rechace aunque compile)
- Caja negra semitransparente o **caja blanca opaca de `CanvasGroup` sin `BackgroundTransparency = 1`**.
- Cualquier superposición geométrica entre `HealthBar`, `ManaBar`, `Hotbar`, `Slot1..5` o `KeyBadge` en desktop o móvil.
- Superficie de ranura pintada de color chillón plano en lugar de Obsidiana limpia con acento elemental en el borde (`docs/ART_DIRECTION.md §5`).
- Colores, fuentes o tamaños `UDim2.fromOffset` escritos fuera de `UITheme`.
- Cooldown indicado **solo** por cambio de color (viola daltonismo `docs/UI_UX_GUIDE.md §5`) o congelado en un número fijo sin cuenta regresiva.
- Botones con `Back` easing, rotación, `UIStroke` negro accidental o glow apilado.
- Conexiones o tweens sin limpieza en `.Destroying`, o atributos escritos en `ReplicatedStorage` desde un `LocalScript`.
