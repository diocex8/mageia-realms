---
tipo: wiki
estado: validada
tema: [prompting, orquestacion, claude, delegacion, anti-slop]
fuente: "Guía oficial de Anthropic (platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) + std agent/kb/wiki/reglas-prompting.md"
creado: 2026-12-06
validado: 2026-12-06
---

# Reglas de Prompting (Claude) y Orquestación de Tareas para Roblox

> **Resumen en 1 línea:** Cómo redactar briefs técnicos y creativos verificables para que el agente (o subagente) entregue código Luau `--!strict`, UI/UX con *game feel* y VFX en 4 fases al primer intento sin parecer plantilla de IA.

## 1. Las 10 Leyes Oficiales de Prompting (Anthropic) Aplicadas a Roblox

1. **Criterio de éxito primero:** Antes de escribir el prompt, define cómo se comprueba el éxito (`python main.py --check` en verde + comportamiento observable en Roblox Studio).
2. **Claro y directo:** Inicia con un verbo de acción y el archivo/servicio exacto (`Implementa en src/Server/CombatService.luau...`).
3. **Contexto y motivación (*el porqué*):** Explica la razón técnica detrás de cada restricción (*"Usa `CanvasGroup` porque animar transparencia en 25 hijos individuales frame a frame degrada el render en móvil"*).
4. **Especificidad del motor:** Nombra las clases exactas de Roblox (`UIScale`, `UIAspectRatioConstraint`, `UIStroke`, `UIGradient`, `OverlapParams`, `UnreliableRemoteEvent`), rutas y tipos de `src/Shared/Types.luau`.
5. **Ejemplo bueno + Anti-ejemplo:** Muestra el patrón esperado frente al patrón genérico prohibido.
6. **Estructura con etiquetas XML o encabezados fijos:** `<rol>`, `<contexto>`, `<objetivo>`, `<entregables>`, `<restricciones>`, `<ejemplo_contraste>`, `<criterios_aceptacion>`.
7. **Rol de una frase:** Preciso y técnico (*"Actúa como Arquitecto Luau Server-Authoritative y Diseñador UI/UX en Roblox"*), sin dramatismo vacío.
8. **Permiso para la incertidumbre:** *"Si falta un token en `UITheme.luau` o un parámetro en `SpellDefinitions.luau`, pregúntalo o decláralo como supuesto explícito; no inventes números mágicos."*
9. **Encadenar tareas (Chain of Prompts), nunca apilar:**
   - **Paso 1:** Definir tipos y catálogo en `src/Shared/`.
   - **Paso 2:** Implementar lógica autoritativa en `src/Server/` + pruebas del Sub-test 1 y 2.
   - **Paso 3:** Implementar vista/controlador en `src/Client/` con `UITheme` + `UIAnimator` + prueba del Sub-test 3.
10. **Exigir autoverificación con evidencia real:** Prohibido aceptar un "listo" sin la tabla `Comando → Salida real`.

---

## 2. Las 5 Plantillas Oficiales de Delegación del Orquestador

### 2.1 Plantilla para Delegar un Módulo de UI/UX Anti-Genérica
```xml
<rol>Ingeniero UI/UX de Roblox especialista en interfaces reactivas en Luau (--!strict).</rol>
<contexto>
- Rama: feat/m1-nucleo-ui
- Contratos base: src/Shared/Types.luau, src/Shared/UITheme.luau, src/Shared/UIAnimator.luau
- Destino en DataModel: StarterPlayerScripts/Client/UI/<NombreVista>.luau
</contexto>
<objetivo>
Construir <componente UI> 100% por código Luau con soporte multidispositivo (PC 1080p/4K, Móvil touch >= 48px, Gamepad) y microinteracciones físicas en todos sus estados.
</objetivo>
<restricciones>
- MUST: Usar `ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets` y conectar `ScreenScaler`.
- MUST: Leer todos los colores, gradientes, bordes y fuentes desde `UITheme.luau`.
- MUST: Vincular cada botón a `UIAnimator.bindInteractiveButton` (hover 1.04–1.06 + un cambio de borde, press 0.94–0.97 + un SFX; sin rotación ni glow).
- MUST NOT: Usar `Color3.fromRGB` ni `Enum.Font` literales dentro de la vista, ni `UDim2.fromOffset` para contenedores raíz.
- MUST NOT: Superar 30 líneas por función ni 220 líneas por archivo.
</restricciones>
<criterios_aceptacion>
1. `python main.py --check` pasa Sub-test 1, 2 y 3 con 0 errores.
2. Desconexión limpia de eventos en `.Destroying`.
</criterios_aceptacion>
```

### 2.2 Plantilla para Delegar Lógica de Combate Server-Authoritative
```xml
<rol>Arquitecto Backend Luau especialista en combate multijugador Server-Authoritative y seguridad anti-exploit.</rol>
<contexto>
- Rama: feat/m2-motor-combate
- Contratos base: src/Shared/Types.luau, src/Shared/SpellDefinitions.luau
- Destino: src/Server/<Servicio>.luau
</contexto>
<objetivo>
Implementar la validación autoritativa de <mecánica/hechizo> garantizando 0 confianza en el cliente y replicación ligera vía `UnreliableRemoteEvent`.
</objetivo>
<restricciones>
- MUST: Validar en `OnServerEvent` los tipos con `typeof()`, rechazar `NaN` (`v == v`), comprobar magnitud finita y aplicar rate-limit por `UserId`.
- MUST: Leer costo de maná, cooldown, rango y daño exclusivamente desde `SpellDefinitions.luau` en el servidor.
- MUST NOT: Aceptar `damage`, `cooldown` o `targetHumanoid` directo del cliente sin verificación geométrica (`OverlapParams`/`RaycastParams`).
- MUST NOT: Usar `RemoteFunction:InvokeClient` ni ejecutar `TweenService` visuales en el servidor.
</restricciones>
<criterios_aceptacion>
1. `python main.py --check` en verde (Sub-test 2 Anti-Exploit 100% aprobado).
2. Casos borde cubiertos: jugador aturdido (`Stun`), maná insuficiente, spam de paquetes, desconexión (`PlayerRemoving`).
</criterios_aceptacion>
```

### 2.3 Plantilla para Delegar VFX, Animación y Audio (4 Fases Sensoriales)
```xml
<rol>Especialista en VFX, Animación Procedural y Audio Reactivo en Roblox Studio.</rol>
<contexto>
- Rama: feat/m3-vertical-slice
- Perfiles: src/Shared/ElementVFXProfile.luau, src/Client/VFXController.luau, src/Client/AudioController.luau
</contexto>
<objetivo>
Implementar el ciclo visual y sonoro de <Hechizo/Elemento> en el cliente, desacoplado por tokens para permitir cambiar el estilo artístico en la Etapa B sin tocar el motor.
</objetivo>
<restricciones>
- MUST: Cubrir las 4 fases obligatorias: (1) Windup/Anticipación, (2) Release/Disparo, (3) Travel/Proyectil, (4) Impact/Explosión + Highlight fugaz + CameraShake atenuado por distancia.
- MUST: Variar el `PlaybackSpeed` del audio entre `0.92` y `1.08` para evitar fatiga auditiva en impactos repetidos.
- MUST: Limpiar todas las instancias temporales con `task.delay` o pool de objetos.
</restricciones>
<criterios_aceptacion>
1. 0 partículas huérfanas tras el impacto; `python main.py --check` en verde.
</criterios_aceptacion>
```

### 2.4 Plantilla para Prompt de ForgeGUI (Fábrica de Sprites con Style Lock)
```text
TASK: Generate a single isolated 2D game spell icon (512x512 PNG, transparent background).
SUBJECT: [Spell Name & Elemental Form — e.g., condensed spiral fireball erupting from an arcane sigil].
STYLE LOCK: Match the uploaded style reference exactly — bold outer silhouette, high-contrast rim lighting, crisp readable shapes at 64x64px, zero text overlays, zero background box or UI frame (the frame is rendered natively in Luau).
PALETTE: Primary [Hex 1], Secondary Glow [Hex 2], Deep Shadow [Hex 3].
NEGATIVE RULES: Do NOT include health bars, borders, keybind numbers, background rectangles, or small cluttered details that disappear on mobile screens.
```

## Relacionadas
- `AGENTS.md §8` · `.agents/skills/prompt-craft/SKILL.md`
- [[wiki/sistema-ui-ux-antigenerico]]
- [[wiki/arquitectura-roblox-datamodel]]
