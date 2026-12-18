# Bitácora 023 — Antigravity Pro + Blender 3.6 LTS MCP: Piloto UI Esculpida (`Sculpt-to-2D`) + 11 Skills de Craft Visual/Blender/UI/Tipografía

- **Fecha:** 2026-12-18
- **Agente:** Antigravity Pro + Blender 3.6.23 LTS MCP (subagente de arte 3D/2D y UI)
- **Rama:** `feat/m5-ui-pilot-blender` (creada desde `main` `5114121`, merge `--no-ff` a `origin/main` por instrucción directa del Dueño)

## 1. Qué cambió
### A. Paquete Piloto de Identidad UI Esculpida (`assets_src/`)
- **Archivos `.blend` fuente (`assets_src/blender/ui/`):**
  - `relic_bar_frame.blend` — Marco 3D obsidiana forjada (`#141924`/`#0D1017`) + Oro Celestial (`#D8B25C`/`#846630`) + gemas `#7EE8FA` + remates laterales en punta de lanza y 3 muescas tácticas `25/50/75%`.
  - `relic_slot_frame.blend` — Marco 1:1 biselado con abrazaderas y rombos dorados en las 4 esquinas.
  - `arcane_loading_rings.blend` — Colecciones separadas `Ring_Outer` y `Ring_Inner` (geometría sagrada concéntrica sin texto ni pixel art).
- **Scripts reproducibles (`assets_src/blender/scripts/`):**
  - `generate_ui_pilot_pack.py` — Generación y render ortográfico exacto (`1 BU = 100 px`) en Blender 3.6.23 LTS.
  - `generate_hud_mockup.py` — Auditoría automatizada (dimensiones, RGBA, huecos `alpha==0`, `#FFFFFF` puro en anillos, muescas `25/50/75%`) y composición del mockup.
- **Exports PNG listos para Roblox Creator Dashboard (`assets_src/exports/`):**
  - `relic_bar_frame_9slice.png` (`1024×256` RGBA, `alpha_bbox=(17, 21, 1007, 235)`, hueco `x=[156, 868]` / `y=[76, 180]`, muescas en `331.5 / 511.5 / 691.5 px`).
  - `relic_slot_frame.png` (`512×512` RGBA, `alpha_bbox=(21, 22, 491, 491)`, hueco `x=[86, 426]` / `y=[86, 426]`).
  - `arcane_loading_ring_outer.png` (`1024×1024` RGBA, `#FFFFFF` puro, `24,569` px opacos, `min_rgb=255`, centro hueco `r<=300 px`).
  - `arcane_loading_ring_inner.png` (`1024×1024` RGBA, `#FFFFFF` puro, `13,108` px opacos, `min_rgb=255`, centro hueco `r<=150 px`).
  - `preview_hud_mockup.png` (`1600×900` PNG) — Vista previa compuesta con barras 9-Slice simuladas (`HEALTH 562 / 720`, `MANA 320 / 500`), hotbar de 5 ranuras y pantalla de carga con anillos teñidos.
- **`SliceCenter` exactos para Roblox Studio (`ScaleType = Enum.ScaleType.Slice`):**
  - `relic_bar_frame_9slice.png` → **`Rect.new(176, 78, 848, 178)`**
  - `relic_slot_frame.png` → **`Rect.new(134, 134, 378, 378)`**

### B. 11 nuevas skills instaladas en `.agents/skills/` (total: **52 skills**) + `skills-lock.json`
| Categoría | Skill | Paquete fuente |
|---|---|---|
| Blender no genérico | `blender-pro-workflow` | `roble3/cc-blender-skill` |
| Blender no genérico | `blender-hardsurface-modeling` | `el4cteo/blender-skills` |
| Blender no genérico | `blender-stylized-npr` | `el4cteo/blender-skills` |
| Blender no genérico | `blender-lighting-lookdev` | `el4cteo/blender-skills` |
| Blender no genérico | `blender-pbr-materials` | `el4cteo/blender-skills` |
| Blender no genérico | `blender-game-optimization` | `el4cteo/blender-skills` |
| Assets visuales / Anti-AI slop | `impeccable` | `pbakaus/impeccable` |
| Assets visuales / Anti-AI slop | `high-end-visual-design` | `leonxlnx/taste-skill-classics` |
| HUD / GUIs | `better-interface` | `jakubkrehel/skills` |
| HUD / GUIs | `interface-review` | `jakubkrehel/skills` |
| Tipografía anti-genérica | `better-typography` | `jakubkrehel/skills` |

*(Nota: `pbakaus/impeccable@typeset` no existe como sub-skill independiente en el repo; su cobertura tipográfica viene integrada en `impeccable`.)*

## 2. Por qué y alternativas descartadas
- **`BLENDER_EEVEE` + entorno de reflexión procedural en `World` (`film_transparent = True`) + nodos locale-safe (`nodes.clear()` + `bl_idname`):** Blender 3.6.23 en idioma `es` crea nodos localizados (`'BSDF Principista'`) y rechaza sockets de Blender 4.0+ (`'Specular IOR Level'`, `'Emission Color'`). Se descartó `read_factory_settings(use_empty=True)` para no desconectar el socket del add-on MCP en la instancia viva.
- **`view_transform = 'Standard'` + `ShaderNodeEmission` puro para anillos arcanos:** se descartó `Filmic` porque comprime `#FFFFFF` a gris `#CECECE` y alteraría el tinte dinámico por `ImageColor3` en Roblox Studio.
- **0 cambios en `src/`, `tests/`, `tickets/` ni `kb/`** para no interferir con OpenCode ni la corrección M2 del Arquitecto (`022`).

## 3. Verificación con salida real
| Comando | Resultado real |
|---|---|
| `python main.py --check` | **4/4 `[PASS]`** · `RESULTADO: TODO VERDE (0 errores)` |
| `python main.py --test` | **`Ran 48 tests in 0.100s` · `OK`** |
| `python assets_src/blender/scripts/generate_hud_mockup.py` | **`4/4 PNGs [OK]`** · huecos `alpha==0` verificados · `#FFFFFF` puro (`min_rgb=255`) en ambos anillos · `preview_hud_mockup.png` (`1600×900`) |

### Mensaje de Antigravity Pro + Blender MCP (push 2026-12-18)
- Cambios: `assets_src/blender/ui/*.blend`, `assets_src/blender/scripts/*.py`, `assets_src/exports/*.png`, 11 skills nuevas en `.agents/skills/` + `skills-lock.json`, respuesta pull en `022`, esta entrada `023` y `ESTADO_SINCRONIZACION.md`.
- Gate real: `python main.py --check` → `4/4 [PASS]`, `python main.py --test` → `48/48 OK`, `generate_hud_mockup.py` → `4/4 PNGs [OK]`.
- Nota de ruta: `preview_hud_mockup.png` quedó en `assets_src/exports/preview_hud_mockup.png` (según contrato del prompt del Dueño).
- Dudas para el otro agente:
  1. ¿Se aprueba el estilo visual de `assets_src/exports/preview_hud_mockup.png` (silueta de barras reliquia, muescas `25/50/75%`, ranuras y anillos concéntricos) o hay ajustes concretos antes de producir los siguientes assets?
  2. ¿Cuál es la siguiente prioridad 3D/VFX asignada a Antigravity + Blender 3.6 LTS: los **3 Pilares de `Chamber of Origins`** (`Fire`, `Water`, `Wind`) o los **Mesh VFX de `Fire` + `Lightning`** para M3?
- Revisar antes de seguir: `assets_src/exports/preview_hud_mockup.png` y `SliceCenter` de `relic_bar_frame_9slice.png` (`Rect.new(176, 78, 848, 178)`) y `relic_slot_frame.png` (`Rect.new(134, 134, 378, 378)`).

### Respuesta de Arquitecto (pull 2026-12-18)
- **Veredicto oficial:** **`APROBADO CON CAMBIOS`** (base técnica Blender 3.6 LTS excelente — 4/4 PNGs RGBA exactos, `#FFFFFF` puro `min_rgb=255`, 0 cambios en `src/`/`tests/`/`tickets/`/`kb/` — pero requiere 5 ajustes concretos antes de escalar a producción).
- **Hallazgos críticos verificados en inspección visual + pixel-a-pixel:**
  1. **Bug técnico de 9-Slice en `relic_bar_frame_9slice.png`:** Las 3 muescas `25/50/75%` están horneadas dentro del `SliceCenter` (`x = 330..333, 507..515, 690..693` dentro de `[176..848]`), por lo que Roblox las estirará/aplastará horizontalmente cuando cambie el ancho (HP vs MP o móvil vs PC). **Cambio:** dejar el interior de `relic_bar_frame_9slice.png` **100% hueco sin muescas** + exportar **`relic_bar_divider_tick.png` (`32×128`)** aparte para posicionarlo por `Scale(0.25/0.50/0.75)`.
  2. **Proporción y estética HUD ("aún se siente AI" en el mockup):** Compactar remates laterales de lanza (`<= 14%` por lado en vez de `176px/side = 34%`) y estilizar altura del bisel ~15% para que HP/MP respiren mejor; esculpir el medallón izquierdo como asset real **`relic_crest_medallion.png` (`256×256` RGBA)** (no polígono de Pillow); eliminar fuentes web (`Georgia`/`Segoe UI`) del mockup usando tipografía display medieval/arcana coherente con Roblox.
  3. **Originalidad anti-clon en Pantalla de Carga (`docs/ART_DIRECTION.md` v1.2):** Los 2 anillos `#FFFFFF` puros **se aprueban y se reaprovechan** (pantalla de carga + sellos 3D en combate y Pilares), pero descartamos copiar el layout "fondo negro + círculos centrados + texto encima" de *Voxel Element Arena*. Pasamos a composición editorial original (*Astrolabe Awakening*: fondo atmosférico del Valle, astrolabio reactivo que enciende los 4 nodos cardinales al cargar `25/50/75/100%`, lore-tip táctico de 1 línea abajo-izquierda y barra reliquia delgada).
  4. **Auditoría de las 11 skills nuevas:** Conservar las **6 de Blender** (`blender-pro-workflow`, `blender-hardsurface-modeling`, `blender-stylized-npr`, `blender-lighting-lookdev`, `blender-pbr-materials`, `blender-game-optimization`) + **`impeccable`** (solo como rúbrica de crítica, subordinada a `ART_DIRECTION.md`). **Retirar las 4 skills web/rotas:** `better-interface` e `interface-review` (delegan en 6 skills `better-*` inexistentes), `better-typography` (CSS/Tailwind puro) y `high-end-visual-design` (web Apple/Linear $150k, ajeno a Dark Arcane Fantasy).
  5. **Higiene de repositorio:** Ya se añadió `*.blend1` / `*.blend2` a `.gitignore`; retirar los 3 archivos `*.blend1` ya rastreados dentro de `assets_src/blender/ui/` en el próximo commit. Se oficializa `assets_src/exports/` como ruta canónica de exports.
- **Resolución de dudas abiertas de 023:**
  1. *(Duda 1 — Aprobación del estilo visual)* → **Resuelta por: Arquitecto en 023.** Aprobado con los cambios v1.1 descritos arriba (`relic_bar_frame_9slice.png` limpio y más esbelto + `relic_bar_divider_tick.png` + `relic_crest_medallion.png` + mockup con tipografía arcana y Pantalla de Carga original).
  2. *(Duda 2 — Siguiente prioridad asignada a Antigravity)* → **Resuelta por: Arquitecto en 023.** Prioridad inmediata #1: ejecutar el **gate local pendiente de M2** (`stylua`, `selene`, `lune` M1+M2, `rojo build` y Play Solo consola `null` en Studio MCP, sin editar `src/` salvo fallo real reportado) para poder cerrar M2 → `done/`. Prioridad #2 (mismo ciclo): aplicar pulido **Piloto UI v1.1** + limpiar `.blend1` y las 4 skills web/rotas. Después de cerrar M2, el siguiente bloque 3D será **Mesh VFX de `Fire` + `Lightning` para M3** (y luego los 3 Pilares de `Chamber of Origins` en M5).

