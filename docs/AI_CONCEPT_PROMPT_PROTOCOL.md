# Protocolo Obligatorio de Prompts para Plantillas, Conceptos UI e Iconos IA (`Mageia Realms`)

> **Por qué existe este documento (2026-12-21):** Las plantillas antiguas (`assets_src/archive/v1_legacy_m1_m6/ref_m5_ui_concepts.png`) fracasaron porque se generaron con scripts Python PIL o prompts vagos que introdujeron: rombos `◆` repetidos en todo, colores genéricos planos, un logo de texto feo en lugar del logo real, cajas flotando sin retícula, abreviaturas ilegibles (`B 100 / I 0`) y solapes con el TopBar de Roblox.

---

## 1. Las 8 Reglas Anti-Slop (Obligatorias en TODO Prompt Visual)

1. **PROHIBIDO dibujar mockups/plantillas de diseño con Python PIL/Pillow:** PIL solo sirve para post-procesado técnico (resize, recorte alpha, empaquetado). Los conceptos visuales se crean con modelos de imagen guiados por referencia real o renders de Blender; los iconos se crean con **ForgeGUI (Style Lock)**.
2. **Anclaje obligatorio a nuestros assets reales:** Todo concepto de pantalla/lobby/menú debe inyectar como referencia visual el logo oficial (`assets_src/exports/branding/wordmark_mageia_realms_transparent.png`) y la paleta exacta:
   - Fondo profundo: Obsidiana `#0B0E15` · Superficie panel: `#141924` · Elevación: `#202738`
   - Metal principal: Oro Celestial `#E0BA66` con sombra `#846630` (metal cepillado/biselado, **nunca** amarillo plano)
   - Acento energético: Cristal Rúnico cian `#7EE8FA`
   - Barras vitales: Vida rojo rubí `#D64452` · Maná azul zafiro `#4094EC`
3. **Cero rombos (`◆`) y cero clones recoloreados:** Cada elemento (Fuego, Agua, Viento, Rayo, Hielo, Niebla, Tormenta), cada hechizo y cada divisa debe describir una **silueta única e identificable** (ej. llama dentada, ola espiral, ala de vendaval, rayo bifurcado, cristal hexagonal, nube velada, tridente tormentoso).
4. **Proporción real de viewport `16:9` con Zona Segura Roblox (`TopBar`):** Todo concepto de HUD/menú debe respetar un margen reservado de **`64 px` en Top-Left** para el menú/chat nativo de Roblox y **`0` paneles flotando en el centro de combate** (centro despejado `>= 60%`).
5. **Retícula estricta y cero espacio muerto incoherente:** Especificar siempre coordenadas/anclajes exactos (`Top-Left`, `Top-Right`, `Bottom-Center`, `Modal centrado 62%×68%`), separación uniforme (`8–12 px`) y alineación por bordes compartidos.
6. **Etiquetas reales y legibles (cero abreviaturas crípticas):** Usar textos reales del juego (`ESSENCES`, `GRIMOIRE`, `FUSION ALTAR`, `RUNE FORGE`, `SAFEZONE`) — jamás `B 100 / I 0 / M 0 / A 0` ni texto lorem ipsum / texto deformado.
7. **Profundidad de 3 planos y materiales reales:** Prohibido el estilo "wireframe SaaS plano con borde 1 px". Exigir siempre: (1) fondo de arena/escena con profundidad o desenfoque atmosférico, (2) superficie obsidiana con bisel interior y sombra proyectada, (3) ornamentación dorada biselada en esquinas/crestas.
8. **Aprobación en 1 muestra (*Style Lock*) antes del lote:** Nunca generar 35 iconos ni 4 pantallas a ciegas. Generar **1 solo asset maestro**, auditarlo contra estas 8 reglas con el Dueño y solo entonces producir el resto bloqueando estilo, grosor de trazo e iluminación.

---

## 2. Lista Negativa Obligatoria (*Negative Prompt*)

Incluir siempre este bloque al final de cualquier prompt de imagen o ForgeGUI:

```text
NEGATIVE / FORBIDDEN:
generic diamond placeholders (◆), repeated recolored shapes, flat SaaS blue-grey boxes,
plain serif text logo instead of sculpted obsidian-gold emblem, neon rainbow glow,
blurry or misspelled text, cryptic abbreviations (B/I/M/A), floating misaligned panels,
empty dead margins, baked square borders inside icons, opaque background behind icons,
pill/capsule buttons, overlapping top-left UI under Roblox menu bar, watermarks.
```

---

## 3. Plantilla Maestra A — Icono / Blasón en ForgeGUI (`512×512` PNG Transparente)

```text
Game ability icon for "Mageia Realms" (dark fantasy arcane-magitec action RPG),
style inspired by Hades and Genshin Impact sculpted iconography:
SUBJECT: <descripción de 1 sola silueta inequívoca, ej. "blazing meteor fireball with curved golden ember tail">.
COMPOSITION: centered single emblem filling 78% of frame, bold readable silhouette at 48x48px, crisp beveled edges.
MATERIALS & PALETTE: <color elemental exacto + celestial gold #E0BA66 rim accents + subtle runic crystal #7EE8FA core glint>.
BACKGROUND: 100% pure transparent alpha background, zero square frame, zero card box, zero text, zero numbers.
STYLE LOCK: match exact line weight, bevel depth, and warm-gold lighting of the approved master icon.
[Adjuntar lista NEGATIVE / FORBIDDEN de §2]
```

---

## 4. Plantilla Maestra B — Concepto de Pantalla UI (`16:9` sobre Escena Real)

```text
High-craft 16:9 in-game UI concept mockup for "Mageia Realms" (Roblox stylized dark-fantasy elemental arena):
SCENE BACKDROP: stylized low-poly arcane stone arena at golden-twilight dusk with obsidian pillars and warm/cyan rim lighting (never blank white or empty flat blue void).
BRANDING: use the exact attached sculpted obsidian-and-celestial-gold MAGEIA REALMS wordmark (never plain flat text).
PALETTE LOCK: obsidian #0B0E15 / #141924 panels, brushed celestial gold #E0BA66 bevel frames, runic crystal cyan #7EE8FA accents, ruby health #D64452, sapphire mana #4094EC.
LAYOUT & ALIGNMENT:
- Reserve top-left 180x64px clear for native Roblox menu buttons.
- <Listar solo los bloques visibles con anclaje exacto, ej. Bottom-Center medallion + stacked symmetric Health 100% / Mana 100% bars + 5 square spell slots with unique elemental icons; Top-Right unified obsidian-gold currency & 5-button dock aligned flush right>.
- Strict 12px grid alignment, zero floating misaligned boxes, 60%+ center combat view clear.
ICONS & TYPOGRAPHY: unique custom silhouette icon per element/spell/currency (zero repeated diamonds), crisp arcane display headers (Cinzel/Fondamento style) + clean sans numbers.
[Adjuntar lista NEGATIVE / FORBIDDEN de §2]
```

---

## 5. Checklist Rápido de Auditoría antes de Aceptar una Plantilla
- [ ] ¿Cero rombos `◆` o iconos repetidos recoloreados?
- [ ] ¿Usa el logo oficial esculpido (o icono transparente sin marco quemado)?
- [ ] ¿Cumple estrictamente `#0B0E15` / `#141924` / `#E0BA66` / `#7EE8FA` sin colores genéricos?
- [ ] ¿Todos los paneles están alineados a retícula con `0` solape en Top-Left (menú Roblox) y `0` texto cortado?
- [ ] ¿El archivo se guardó en la carpeta de versión correcta (`assets_src/VERSION_INDEX.md`)?

---

## 6. Estándar de Empaquetado en Atlas (`1024×1024`) vs. PNG Individual
- **Empaquetar en Atlas (`1024×1024` RGBA):**
  - **VFX animados:** Flipbooks `4×4` u `8×8` (`ParticleEmitter.FlipbookLayout`).
  - **Iconos UI repetibles** (`35` hechizos, `7` blasones, `5` divisas, `3` ramas): después de generarlos con ForgeGUI Style Lock, empaquetarlos en 1–2 **UI Sprite Atlases `1024×1024`** (celdas `128×128` con **`6–8 px` de padding transparente** anti-bleeding) consumidos en Luau vía `ImageRectOffset` + `ImageRectSize`.
  - **Props 3D Blender:** 1 Trim Sheet / Palette Atlas compartido por toda la Arena.
- **Mantener como PNG individual (NUNCA meter en atlas):**
  - Marcos con `ScaleType.Slice` (incompatibles con `ImageRectOffset` en Roblox).
  - Assets hero grandes `>= 512 px` (Logo `MAGEIA REALMS`, Anillos del Astrolabio, End-Caps) para conservar nitidez 1:1.

