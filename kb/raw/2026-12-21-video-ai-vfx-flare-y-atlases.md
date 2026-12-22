# Hallazgos: Video AI VFX Roblox ("How I Make Roblox VFX With GPT-6.3 Astra" / Flare) + Estándar Universal de Atlases

- **Fuente:** YouTube `https://www.youtube.com/watch?v=xwrnl35S5po` ("How I Make Roblox VFX With GPT-6.3 Astra" — demo del flujo **Flare** sobre CLI + Roblox Studio MCP).
- **Fecha de análisis:** 2026-12-21.

---

## 1. Qué Hace el Flujo del Video (y Por Qué Funciona)
El creador construyó una CLI/skill llamada **Flare** que conecta un agente de código con **Roblox Studio MCP** para generar habilidades y VFX sin colocar partículas a mano. No necesitamos pagar ni instalar Flare porque **ya tenemos el 90% de esa infraestructura** (Antigravity + Blender MCP + Open Cloud + Studio MCP `screen_capture`), pero **sí nos faltaba adoptar sus 3 disciplinas operativas clave**:

1. **Tip 1 · Arte propio obligatorio (0 partículas stock de Roblox):** Prohibir destellos/humo genéricos default de Roblox; el agente siempre hornea/sube texturas custom (Flipbooks `4×4`), mallas 3D UV-unwrapped y trails propios.
2. **Tip 2 · Bucle cerrado de autocorrección visual vía Studio MCP:** Nunca dar un VFX por terminado solo porque el log dice `emitters = 2`. El agente debe **lanzar el hechizo en Play Solo, capturar varios instantes clave (`t = 0.15 s` Windup, `t = 0.40 s` Peak/Impact, `t = 0.80 s` Aftermath), mirar las capturas reales y corregir escala/contraste/timing antes de entregar al Dueño**.
3. **Tip 3 · Dirigir una *Escena / Línea de Tiempo* (Storyboard), no un objeto aislado:** Nunca pedir *"haz una bola de fuego"*. Especificar beat por beat:
   - `t = 0.00–0.20 s` (*Anticipation*): sello en suelo, absorción de chispas hacia el caster, carga de postura y ligero acercamiento de cámara.
   - `t = 0.20–0.45 s` (*Travel / Release*): malla UV rotando + estela con humo oscuro de contraste + chispas direccionales.
   - `t = 0.45–0.55 s` (*Peak / Impact*): Hitstop `0.05 s` + `Highlight` blanco + Flipbook `4×4` + onda expansiva + FOV kick (`70→78→70`) + camera shake amortiguado.
   - `t = 0.55–1.80 s` (*Aftermath*): cráter/marca en el suelo desvaneciéndose + brasas ascendentes lentas + humo oscuro disipándose.

---

## 2. Estándar Universal de "Varios Assets en 1 Imagen" (Flipbooks, UI Sprite Atlases y Trim Sheets 3D)

Empaquetar varios assets en una sola textura **`1024×1024` (límite nativo de Roblox)** es una buena práctica casi universal en motores de videojuegos para reducir draw calls, descargas de red, esperas de moderación y parpadeos al cargar, **con 3 reglas exactas en Roblox**:

| Tipo de Asset | ¿Usar 1 sola imagen compartida? | Técnica exacta en Roblox | Regla crítica anti-bugs |
|---|---|---|---|
| **Partículas animadas VFX** (fuego, humo, rayos, salpicaduras, cortes) | **SÍ (100% obligatorio)** | **Flipbook (`4×4` o `8×8`)** en `ParticleEmitter.FlipbookLayout = Enum.FlipbookLayout.Grid4x4` | Tamaño `1024×1024` RGBA alpha limpio; 1 sola descarga = 16–64 frames fluidos. |
| **Iconos UI pequeños/medianos** (`35` hechizos, `7` blasones, `5` divisas, `3` ramas) | **SÍ (muy recomendado)** | **UI Sprite Atlas (`1024×1024`)** leído con `ImageLabel.ImageRectOffset` + `ImageRectSize` (p. ej. grilla `6×6` o `8×8` de celdas `128×128`) | **Padding obligatorio `4–8 px` transparentes** entre celdas para evitar *color bleeding* en mipmaps/filtrado bilineal. |
| **Props 3D de escenario en Blender** (losas, pilares, borde de arena, Gólem) | **SÍ (muy recomendado)** | **Trim Sheet / Color Palette Atlas 3D** (`1024×1024` PBR compartido por varios `MeshPart`) | Todos los props de la Arena comparten 1 sola textura en VRAM en vez de 15 materiales distintos. |
| **Marcos `ScaleType.Slice` (9-Slice) y Assets Hero grandes (`>= 512 px`)** (Logo `MAGEIA REALMS`, Anillos del Astrolabio `1024×1024`, End-Caps) | **NO (excepción obligatoria)** | **PNG individual** | En Roblox, `ScaleType.Slice` **NO funciona bien combinado con `ImageRectOffset`/`ImageRectSize`**, y los assets hero grandes perderían nitidez dentro de un atlas `1024×1024`. |
