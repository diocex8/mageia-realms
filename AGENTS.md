# Instrucciones de trabajo y reglas del proyecto (ROBLOXCITO · Luau + Rojo + Studio MCP)

## 1. Optimización de tokens y comunicación (siempre activa)
- Se aplica `token-efficiency` por defecto: respuestas al grano, estructuradas en tablas y listas, sin relleno ni introducciones vacías.
- **La brevedad aplica a la respuesta, nunca al prompt.** Un prompt ambiguo genera código genérico, bugs de replicación Cliente/Servidor y retrabajo. Nunca recortes contexto, contratos de tipos, límites de seguridad ni criterios de aceptación en una instrucción.
- Nunca sacrificar precisión técnica, seguridad Server-Authoritative ni calidad visual por brevedad.

## 2. Protocolo de Skills (`.agents/skills/`)
El repositorio cuenta con **skills de proceso, ingeniería y dominio Roblox/UI-UX** en `.agents/skills/`:
- **Prioridad obligatoria:** Primero las skills de proceso (`brainstorming`, `writing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`) y luego las de dominio (`roblox-luau`, `roblox-architecture`, `roblox-security`, `roblox-networking`, `roblox-ui`, `roblox-animation-vfx`, `roblox-audio`, `roblox-datastores`, `roblox-studio-mcp`, `roblox-testing`, `clean-code`, `design-taste-frontend`, `ui-ux-pro-max`).
- **Transversal:** `prompt-craft` aplica siempre que se redacte un prompt para un subagente, para otro agente, para ForgeGUI o para revisar una instrucción antes de ejecutarla. Ver `.agents/skills/prompt-craft/SKILL.md`.
- **Protocolo "utiliza las skills necesarias para esta instrucción":**
  1. Antes de ejecutar: escanear `.agents/skills/` y proponer un plan numerado (skill, por qué aplica, orden de ejecución).
  2. Esperar confirmación si hay decisiones abiertas; invocar cada skill con la herramienta nativa `skill`.
  3. Al terminar: registrar en 2 líneas qué skills se aplicaron.

## 3. Regla de Autoridad Híbrida: Rojo (`src/`) vs. Roblox Studio MCP
Para evitar que Rojo y el MCP de Roblox Studio se sobrescriban mutuamente:
1. **`src/*.luau` (Git + Rojo) es la única fuente de verdad del código:** Todo `ModuleScript`, `Script` de servidor y `LocalScript` de cliente vive en `src/Shared`, `src/Server` o `src/Client`. Prohibido crear o editar scripts únicamente dentro de Studio sin persistirlos en `src/`.
2. **Roblox Studio + MCP es dueño del ensamblaje espacial y sensorial:** `Workspace` (mapas, zonas de spawn, carpetas de proyectiles), `Lighting` (`Atmosphere`, `BloomEffect`, `ColorCorrectionEffect`, `BlurEffect`), `SoundService` (`SoundGroups`), y prefabs de partículas (`ReplicatedStorage/Assets/VFX`) se inspeccionan, ajustan y prueban vía MCP, documentando sus nombres y atributos esperados en `src/Shared/AssetManifest.luau`.
3. **Desacoplamiento Mecánica vs. Identidad Visual:** El motor de combate (`Server` y controladores `Client`) jamás contiene colores `Color3`, fuentes `Enum.Font`, IDs de audio ni curvas de animación literales. Consume exclusivamente tokens de `src/Shared/UITheme.luau` y `src/Shared/SpellDefinitions.luau`. Así podemos replicar primero las mecánicas exactas del referente y luego aplicar una dirección de arte 100% propia sin tocar el motor.

## 4. Regla de Oro: Código Legible para Humanos + 3 Sub-tests Obligatorios

**Antes de dar por válido cualquier módulo Luau o hacer merge a `main`, debe superar estos 3 Sub-tests (`python main.py --check` / `--test` + pruebas en Studio):**

### Sub-test 1: Contratos, Tipado Estricto (`--!strict`) y Casos Borde
- Todo archivo `.luau` inicia con `--!strict` en la primera línea.
- Prueba los contratos de datos (`SpellDefinitions`, cálculo de maná, cooldowns, estados alterados `Burn`/`Stun`/`Freeze`, serialización de perfil) y casos borde: spam de teclas en ráfaga (debounce), maná insuficiente, desconexión de jugador a mitad de un casteo (`PlayerRemoving`), objetivo destruido antes del impacto.

### Sub-test 2: Seguridad Roblox Anti-Exploit (`roblox-security` + Server-Authoritative)
- **El cliente NUNCA es fuente de verdad:** Prohibido aceptar `damage`, `cooldown`, `manaCost`, `hitPosition` final o `targetHumanoid` sin validación geométrica y de estado en el servidor. El cliente solo envía `{ spellId: string, aimDirection: Vector3, clientTimestamp: number }`.
- **Validación obligatoria en `OnServerEvent`:** Todo handler valida `typeof()` de cada argumento, comprueba `val == val` (anti-`NaN`), verifica magnitud finita, aplica rate-limit por `player.UserId` y comprueba estado vivo/no-aturdido en el servidor.
- **Prohibido `RemoteFunction:InvokeClient`:** Un cliente malicioso puede hacer `task.wait(math.huge)` en `OnClientInvoke` y colgar el hilo del servidor para siempre.
- **Replicación VFX fuera del servidor:** El servidor jamás instancia `TweenService` visuales ni partículas de alta frecuencia; valida el evento y dispara `UnreliableRemoteEvent:FireAllClients` para que cada cliente renderice a 60–120 FPS.

### Sub-test 3: Auditoría de Legibilidad Humana (`clean-code`) y Anti-UI Genérica
Cada archivo `.luau` se audita automáticamente contra estas **6 reglas obligatorias**:
1. **Legibilidad en < 2 minutos:** Archivo ≤ 220 líneas; función ≤ 30 líneas; anidación ≤ 3 niveles; máximo 4 parámetros por función (si necesita más, usar tabla tipada `Config` o `Context`).
2. **Nombres con intención real:** Verbos y sustantivos claros (`canCastSpell`, `applyElementalStatus`, `animateButtonPress`, `computeResponsiveScale`). Prohibido usar identificadores basura (`x`, `tmp`, `data2`, `proc`, `val1`, `tbl`).
3. **Prohibida la UI genérica de IA:** Ningún módulo de interfaz puede instanciar `Frame` o `TextButton` con colores `Color3.fromRGB` literales sueltos ni `Enum.Font` hardcodeados; todo color, gradiente, borde y tipografía se lee de `UITheme`.
4. **Microinteracciones simples con presupuesto (`UIAnimator`):** Todo botón interactivo se conecta a `UIAnimator.bindInteractiveButton`: hover escala `1.04`–`1.06` + un solo cambio de borde (`0.10`–`0.14 s`); click compresión `0.94`–`0.97` + **un** SFX (`0.07`–`0.09 s`). Prohibido apilar rotación, glow y blur en cada botón; `Back` y `BlurEffect` se reservan para la apertura de un modal principal. Detalle completo en `docs/UI_UX_GUIDE.md §4`.
5. **Escalado multidispositivo real:** Todo `ScreenGui` raíz usa `ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets` + instancia `UIScale` controlada por resolución base (`1920x1080`), y los contenedores usan `Scale` + `UIAspectRatioConstraint` (nunca `UDim2.fromOffset` rígido para layouts principales).
6. **Cero fugas de memoria (`Maid`/`Janitor` o tabla de conexiones):** Todo `.Connected` o `Tween` vinculado a una instancia destruible se limpia en `.Destroying`.

## 5. Memoria Obligatoria (`kb/`, `tickets/` y `bitacora-agentes/`)
- **Al iniciar cualquier sesión:** Leer `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md`, `kb/ideas/BACKLOG.md`, el último entregable de `kb/output/` y `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`.
- **Durante y al cerrar cada fase:**
  1. Registrar hallazgos o pruebas crudas en `kb/raw/YYYY-MM-DD-tema.md`.
  2. Registrar ideas nuevas de mecánicas, arte o UI en `kb/ideas/BACKLOG.md`.
  3. Promover conocimiento validado (que pase las 6 pruebas de `kb/README.md`) a `kb/wiki/tema.md` y actualizar `kb/wiki/INDEX.md`.
  4. Crear el entregable de cierre en `kb/output/YYYY-MM-DD-sesion-mX.md` y mover el ticket en `tickets/` (`backlog/ → hacer/ → done/`).

## 6. Regla General de Flujo Git (Ramas Independientes Obligatorias)
- **Prohibido desarrollar features o cambios de código Luau directamente sobre `main`.**
- Todo feature, fase (`M1`–`M6`), refactor o bugfix se trabaja en una rama:
  - Features/Fases: `git checkout -b feat/m<n>-<tema>`
  - Bugfixes: `git checkout -b fix/<tema>`
  - Tooling/Mantenimiento: `git checkout -b chore/<tema>`
- **Gate obligatorio antes de `merge` a `main`:**
  1. `python main.py --check` (ejecuta los 3 Sub-tests sobre `src/` y `tests/`) al 100% en verde.
  2. Si `selene` / `stylua` / `rojo` están instalados en el entorno, `selene src` y `rojo build -o build.rbxlx` sin errores.
  3. Documentación de cierre actualizada (§9).
- *(Excepción: actualizaciones puras de documentación en `*.md`, `kb/`, `tickets/` o `bitacora-agentes/` pueden ir directas a `main`).*

## 7. Dudas, problemas y discusión entre agentes (Orquestador ↔ Implementador)
- Todo cambio relevante, decisión de arquitectura o duda se registra en `contexto-agentes/bitacora-agentes/YYYY-MM-DD-NNN-<agente>-<tema>.md` con: (1) Qué cambió, (2) Por qué y alternativas descartadas, (3) Errores y correcciones, (4) Verificación con salida real, (5) Dudas abiertas y preguntas.
- **Discutir antes de actuar** si un cambio altera contratos de red (`RemoteEvents`), esquema de `DataStore`, estructura de `SpellDefinitions` o dirección de arte.
- **Las dudas no se cierran por cuenta propia:** solo se marcan `Resuelta por: <agente o dueño> en <entrada>` cuando otro agente o el dueño responde.

---

## 8. Prompting de Élite y Orquestación de Tareas (Guía Oficial de Claude)

> **Fuentes:** Guía oficial de Anthropic (`platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices`), `Best practices for prompt engineering` (`claude.com/blog/best-practices-for-prompt-engineering`) y `.agents/skills/prompt-craft/SKILL.md`.

Un prompt no es un deseo ("hazme una UI de elementos bonita" o "haz el sistema de fuego"); es un **contrato de ingeniería y diseño verificable**. Cuando delegues tareas a OpenCode, a un subagente o a otro modelo, aplica obligatoriamente estas reglas.

### 8.1 Las 10 Leyes del Prompt Eficiente
1. **Criterio de éxito primero:** Define qué comportamiento observable en Roblox Studio o en `python main.py --check` demuestra que la tarea está terminada.
2. **Verbo de acción + componente exacto del DataModel:** Empieza con acción directa y ruta real (`Implementa en src/Client/UI/HotbarController.luau...`, no `Sería bueno tener una hotbar`).
3. **Contexto y el *porqué* de las restricciones:** Explica la razón física o de red (*"El servidor solo emite `UnreliableRemoteEvent` con `{spellId, origin, targetPos}` porque animar partículas en el servidor satura el ancho de banda a >50 KB/s"*). El modelo respeta mejor una regla cuando conoce su causa.
4. **Especificidad de Roblox Studio:** Indica servicio (`ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts`), instancias (`CanvasGroup`, `UIScale`, `UIStroke`, `UIGradient`, `OverlapParams`), tipos Luau (`--!strict`) y límites numéricos.
5. **Ejemplo bueno + Anti-ejemplo (One-Shot Contrastivo):** En UI/UX y VFX, muestra qué **SÍ** hacer (3 capas, `UIGradient` direccional, un tween `Quad/Out` de `0.12s`) y qué **NO** hacer (caja negra `BackgroundTransparency = 0.5` con `UICorner = 8px` sin animación ni jerarquía).
6. **Estructura con etiquetas claras (Encabezados o XML):** Separa `<rol>`, `<contexto>`, `<objetivo>`, `<arquitectura_roblox>`, `<restricciones>`, `<criterios_aceptacion>`.
7. **Rol focalizado en 1 frase:** Define la lente experta sin teatralidad innecesaria.
8. **Permiso explícito para la incertidumbre:** *"Si falta una definición en `SpellDefinitions.luau` o un token en `UITheme.luau`, detente y pregúntalo o decláralo como supuesto explícito; no inventes valores mágicos."*
9. **Encadenamiento en vez de mega-prompts (Chain of Tasks):** Nunca pidas en un solo prompt "la UI + el servidor de combate + el DataStore + los VFX". Divide en: (1) Contrato/Tipos → (2) Lógica Server + Test → (3) Controlador Cliente/UI + Animación → (4) Auditoría de los 3 Sub-tests.
10. **Autoverificación exigida al cierre:** Obliga al agente a contrastar su código contra los 3 Sub-tests y mostrar la salida real del comando antes de responder.

### 8.2 Plantilla Maestra Obligatoria (Orquestador / Delegador → Agente o Subagente)

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) / Diseñador UI-UX.
</rol>

<contexto>
- Proyecto: robloxcito (Arena Elemental Server-Authoritative)
- Rama activa: feat/m<N>-<tema>
- Archivos fuente de verdad: PLANNING.md, src/Shared/Types.luau, src/Shared/UITheme.luau, src/Shared/SpellDefinitions.luau
- Instancias del DataModel involucradas: <ReplicatedStorage | ServerScriptService | StarterPlayerScripts | PlayerGui | Workspace>
</contexto>

<objetivo>
<Resultado observable en 1-2 frases que debe existir al terminar>
</objetivo>

<entregables>
1. <ruta/exacta/Archivo1.luau> (responsabilidad única, <= 220 líneas, funciones <= 30 líneas)
2. <tests/test_modulo.py o spec> (prueba de los 3 Sub-tests)
</entregables>

<restricciones>
- MUST: Iniciar con `--!strict` y tipar parámetros, retornos y tablas exportadas.
- MUST: Consumir colores/tipografías/sonidos únicamente desde `UITheme.luau` y animaciones desde `UIAnimator.luau`.
- MUST: Validar tipos (`typeof`), `NaN` (`x == x`), rangos y cooldowns en el servidor antes de mutar estado.
- MUST NOT: Hardcodear `Color3.fromRGB`, `Enum.Font` o `UDim2.fromOffset` en contenedores raíz de UI.
- MUST NOT: Ejecutar efectos de partículas o `TweenService` visuales en el servidor ni usar `RemoteFunction:InvokeClient`.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: Botón envuelto en `CanvasGroup` con `UIScale` local, borde `UIStroke` con `UIGradient` elemental y suscripción a `UIAnimator.bindInteractiveButton(btn, "ElementAction")`.
- ANTI-PATRÓN PROHIBIDO: `Instance.new("TextButton")` con fondo gris plano, sin estados hover/press, sin `UIAspectRatioConstraint` y con `Size = UDim2.fromOffset(120, 40)`.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python main.py --check` devuelve 0 errores en los 3 Sub-tests (Funcional, Seguridad Anti-Exploit, Legibilidad/Anti-UI Genérica).
2. Reporte final en orden: Qué cambió → Por qué → Trade-offs → Salida real del gate → Dudas abiertas.
</criterios_aceptacion>
```

### 8.3 Reglas Anti-"AI Slop" (En Código Luau, UI/UX, VFX y Documentación)
1. **En UI/UX de Roblox:** Prohibido el "síndrome de plantilla IA" (rectángulo oscuro `rgb(25,25,25)` + `UICorner(0,8)` + `UIStroke` gris de 1px + texto blanco centrado sin jerarquía). Toda pantalla requiere:
   - Jerarquía de 3 planos de profundidad (Fondo con gradiente y viñeta → Superficie con bisel/borde iluminado → Acento elemental activo).
   - Microinteracción en cada estado (`Idle`, `Hover`, `Press`, `Cooldown`, `ReadyFlash`, `InsufficientManaShake`).
   - Geometría con intención (inclinación, marcos asimétricos, insignias superpuestas que rompen el borde del contenedor con `ClipsDescendants = false` controlado).
2. **En VFX y Audio:** Ningún poder se lanza en silencio ni con una sola partícula genérica. Todo hechizo tiene **4 fases obligatorias**: `Anticipation (Wind-up)` → `Release (Cast)` → `Travel (Projectile/Beam)` → `Impact (Burst + CameraShake + Decal/Crater + Sound Pitch Variation ±8%)`.
3. **En Documentación y Reportes:** Prohibido usar adjetivos vacíos ("robusto", "moderno", "dinámico", "sinergia"). Exigir nombres de clases de Roblox, propiedades exactas, presupuestos en milisegundos y rutas de archivos.

## 9. Cierre Documental Obligatorio (Definition of Done)
Ninguna tarea o ticket se considera terminado sin:
1. `python main.py --check` ejecutado con salida 100% verde mostrada en el reporte.
2. Entrada o actualización en `kb/raw/` (si hubo hallazgos), promoción a `kb/wiki/` (si se validó un patrón nuevo) y entregable de sesión en `kb/output/`.
3. Actualización de `kb/ideas/BACKLOG.md` si surgieron ideas nuevas durante la implementación.
4. Movimiento del ticket en `tickets/` (`backlog/ → hacer/ → done/`) y actualización de `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`.
