# 🎨 Marco de Dirección de Arte y Guía de Evolución Visual (`Mageia Realms`)

> **Estrategia acordada con el Dueño:**
> 1. **Etapa A (Fases M1–M4):** Construir y validar todas las mecánicas de combate, UI reactiva y progresión replicando la precisión funcional de *Elemental Battlegrounds*, usando el tema base desacoplado en `src/Shared/UITheme.luau` y `src/Shared/ElementVFXProfile.luau`.
> 2. **Etapa B (Fase M5 — Giro de Identidad Propia):** Elegir y bloquear la dirección artística definitiva del juego. Como el 100% de los colores, tipografías, bordes, sonidos y partículas están centralizados en tokens, el cambio de identidad se aplica sin tocar el motor de combate.

---

## 1. Las 3 Direcciones de Arte Candidatas para la Etapa B (Registradas en `kb/ideas/BACKLOG.md`)

| Dirección | Paleta de Superficie | Geometría de UI y Tipografía | Estilo de VFX y Audio |
|---|---|---|---|
| **A. Arcane Runic Obsidian** *(Fantasía Oscura Noble)* | Obsidiana profunda (`#10131A`), pizarra arcana (`#1A202C`) y filigrana de bronce/oro antiguo (`#D4AF37`). | Marcos biselados con esquinas cortadas a 45°, grabados rúnicos en `UIStroke` con `UIGradient` rotatorio; tipografía `Font.fromEnum(Enum.Font.BuilderSans)` en 3 niveles (`FontDisplay`/`FontBody`/`FontLabel`). | Círculos mágicos geométricos en `Windup`, partículas de brasa/cristal pesado y audio con resonancia metálica y coral. |
| **B. Cyber-Elemental High-Contrast** *(Energía Táctica Moderna)* | Carbón translúcido (`#0B0E14`), acero azulado (`#161C28`) y bordes neón saturados por elemento. | Paneles inclinados (`Rotation = -2°` o máscaras diagonales), indicadores digitales de décimas de segundo; tipografía `BuilderSans` con `FontSizeDisplay/Body/Label`. | Distorsión energética limpia, `Beams` con pulsos de alta velocidad, chispas geométricas y audio con sub-bajo sintético + impacto físico. |
| **C. Stylized Cel-Anime Action** *(Expresivo y Ultra-Legible en Móvil)* | Tinta oscura (`#14111A`) con sombras sólidas desplazadas (`DropShadow` duro sin difuminar) y contrastes vibrantes. | Contornos gruesos (`UIStroke = 3px`), insignias de teclas que rompen el marco, destellos 2D en las esquinas; fuente `FredokaOne / Bangers / BuilderSansExtraBold`. | *Impact frames* de alto contraste, estelas tipo pincelada en `Trail`, anillos de choque planos estilizados y audio explosivo tipo anime fighting. |

---

## 2. Reglas Inquebrantables Anti-UI Genérica (Activas desde la Etapa A)

1. **Regla 3+1 de Color:** Toda pantalla usa exactamente 3 tonos de superficie neutra (`BackgroundDeep`, `SurfacePanel`, `SurfaceElevated`) + 1 paleta de acento del elemento equipado (`Primary`, `SecondaryGlow`, `DarkShade`).
2. **Profundidad en 3 Capas:**
   - Capa 1: Sombra paralela desplazada (`DropShadow` a `+4px Y`).
   - Capa 2: Cuerpo del panel con `UIGradient` vertical u oblicuo (`75°`).
   - Capa 3: Borde `UIStroke` con `UIGradient` que brilla más en la arista superior que en la inferior (simula luz cenital).
3. **Lenguaje de Movimiento con Presupuesto (`UIAnimator.luau`):**
   - Ningún elemento aparece o desaparece con `.Visible = true/false` en seco.
   - Un botón = **un tween + un sonido**: hover `1.04`–`1.06` (`0.10`–`0.14 s`), click `0.94`–`0.97` (`0.07`–`0.09 s`). Sin rotación ni glow por defecto.
   - `Back` y `BlurEffect` se reservan para la apertura de un modal principal; los paneles secundarios usan `CanvasGroup` + `GroupTransparency` con `Quad`.
   - Regla completa: `docs/UI_UX_GUIDE.md §4`.
4. **Protocolo de Style Lock para ForgeGUI:**
   - Antes de generar iconos de un elemento, se sube una imagen maestra de referencia en ForgeGUI (*Reference-Guided Style*).
   - Todos los iconos se exportan en `512x512 PNG` con fondo transparente, sin marcos ni textos quemados en la imagen (el marco y el número de tecla los dibuja Luau).
