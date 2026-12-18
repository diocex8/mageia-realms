---
name: blender-roblox-pipeline
description: Pipeline profesional Blender + Antigravity Pro -> Roblox Studio para modelos 3D optimizados, Mesh VFX, animaciones IK y UI 2D esculpida 9-Slice por render ortográfico.
---

# Skill: `blender-roblox-pipeline` (Antigravity Pro + Blender MCP → Roblox Studio)

## Cuándo aplicar
Siempre que se creen o revisen modelos 3D (pilares, templos, arquitectura destructible, Mesh VFX, runas 3D), animaciones IK de personaje R15 o marcos 2D esculpidos para UI (barras reliquia, ranuras, medallones) mediante Blender y Antigravity Pro.

## 1. Presupuestos de Geometría y Escala Roblox (Innegociables)
- **Escala oficial:** `1 Roblox Stud = 0.28 metros` en Blender (o configurar `Unit Scale = 0.28` / exportar FBX con escala calibrada `0.01` verificando altura de referencia R15 = `5.5 studs ≈ 1.54 m`).
- **Triángulos máximos (60 FPS en móvil):**
  - Props / Runas / Pilares medianos: **`<= 5.000 tris`** (`LOD` limpio, biseles suaves sin subsurf innecesario).
  - Landmarks grandes / Templos modulares: piezas separadas **`<= 10.000 tris`** cada una (permite culling y destrucción por segmentos).
  - Mesh VFX (cortes de viento, espirales, anillos, pilares): **`<= 2.500–8.000 tris`** (techo absoluto **`20.000 tris`** para Ultimate compleja).
- **Prohibido importar mallas IA crudas:** si se usa una referencia o base generada por IA, SIEMPRE pasa por **retopología limpia / decimate controlado + normales recalculadas (`Shift+N`) + pivote en el centro de base `(0, 0, 0)`** antes de exportar `.fbx`.
- **Colisiones:** en Studio usar `CollisionFidelity = Box` o `Hull` para arquitectura y `CanCollide = false` para Mesh VFX.

## 2. Truco Pro: `Blender Sculpt-to-2D` para UI Esculpida (`9-Slice`)
Para evitar tanto el *AI slop* como las cajas planas de Luau:
1. Modela en Blender el marco de la barra (`Relic Health Bar`), ranura (`HotbarSlot`) o medallón con volumen real (obsidiana oscura `#141924` + filigrana de oro celestial `#D8B25C`, remates laterales y muescas `25%/50%/75%`).
2. Usa **Cámara Ortográfica** frontal + iluminación cenital cálida limpia + `Film → Transparent = ON` (`RGBA`, `PNG` 16-bit o 8-bit limpio).
3. Deja el **centro 100% hueco transparente** (jamás pintes el relleno rojo/azul ni el texto `720/720` dentro del PNG; eso lo anima Luau a 60–120 FPS).
4. Exporta dimensiones exactas:
   - Marco de barra 9-Slice: `1024×256 PNG` (con zona central recta estirable documentando el `SliceCenter` exacto en píxeles).
   - Marco de ranura 1:1: `512×512 PNG`.
   - Círculos mágicos geométricos: `1024×1024 PNG` **en blanco puro `#FFFFFF` sobre transparente** (para teñir dinámicamente por elemento con `ImageColor3`).

## 3. Animaciones IK para R15
- Rig compatible con **Roblox R15**; **1 sola pista de animación por archivo `.fbx`** (`CastLight`, `CastUltimate`, `ManaStepAir`, `ArcaneParry`).
- Marcar keyframes exactos de las 4 fases (`Windup`, `Release`, `Impact`, `Recovery`) para sincronizar `GetMarkerReachedSignal` en Luau.

## 4. Handoff Obligatorio hacia el Repositorio (`AssetManifest.luau`)
Cada entrega de Antigravity Pro + Blender debe incluir:
1. Archivo fuente `.blend` en `assets_src/blender/<categoria>/` (fuera de `src/`).
2. Export listo para Studio (`.fbx` o `.png`) con conteo de triángulos / resolución / `SliceCenter` anotado.
3. Una vez subido a Roblox Creator Dashboard por el Dueño, el `rbxassetid://...` se registra **únicamente** en `src/Shared/AssetManifest.luau` (nunca hardcodeado en scripts de combate o UI).
