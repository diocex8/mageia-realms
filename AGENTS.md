# Instrucciones de trabajo y reglas del proyecto (MAGEIA REALMS · Luau + Rojo + Studio MCP)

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
4. **REGLA DE ORO — No pisarse entre sí (ADR-001), obligatoria para OpenCode:**
   - **Edición de código:** OpenCode edita código Luau **SOLO en `src/`** (`src/Shared`, `src/Server`, `src/Client`) y sincroniza con `rojo serve` / `rojo build`. **Prohibido** crear o editar scripts dentro de Roblox Studio vía MCP; todo script del `DataModel` debe persistir primero en `src/`.
   - **Uso permitido del Studio MCP:** **SOLO** construir/ajustar `Workspace` (mapas, zonas de spawn, prefabs), `Lighting` (`Atmosphere`, `BloomEffect`, `ColorCorrectionEffect`, `BlurEffect`), `SoundService` (`SoundGroups`), prefabs en `ReplicatedStorage/Assets/VFX` (protegidos por `"$ignoreUnknownInstances": true` en `default.project.json`), ejecutar `start_stop_play`, leer `get_console_output` y tomar `screen_capture` para comprobar visualmente UI y efectos.
   - Cualquier cambio visual o de prefab hecho vía MCP se documenta en `src/Shared/AssetManifest.luau`. Ningún otro uso del MCP está autorizado sin decisión nueva (ADR).
5. **Regla de Idioma del Juego (100% Inglés para el Jugador — enmienda `ADR-004`):**
   - Todo texto visible dentro del juego —UI/HUD, menús, botones, tooltips, notificaciones, nombres de elementos, hechizos, monedas (`Essences`, `Basic Rune`, `Intermediate Rune`, `Master Rune`, `Arcane Rune`), modos, tienda y títulos— se escribe **100% en inglés** (audiencia global de Roblox).
   - El código Luau (`src/*.luau`) también usa identificadores/APIs en inglés (`ADR-004`).
   - La documentación interna del repositorio (`docs/`, `kb/`, `tickets/`, `prompts/`, bitácoras y comentarios breves internos) se mantiene en español.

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

## 5. Memoria Obligatoria (`kb/`, `PLANNING.md`, `tickets/` y `bitacora-agentes/`)
- **Al iniciar cualquier sesión:** Leer `PLANNING.md`, `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md`, `kb/ideas/BACKLOG.md`, el último entregable de `kb/output/` y `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`.
- **Durante y al cerrar cada fase (Regla Anti-Desactualización):**
  1. Registrar hallazgos o pruebas crudas en `kb/raw/YYYY-MM-DD-tema.md`.
  2. **Toda idea nueva** (mecánica, arte, UI, VFX, 3D o flujo) que surja en cualquier fase se agrega obligatoriamente a **`kb/ideas/BACKLOG.md`** con su ID `IDEA-XXX` y fase asignada.
  3. Actualizar `kb/` según las reglas necesarias: errores nuevos a `kb/wiki/errores-conocidos.md`, conocimiento validado (6 pruebas de `kb/README.md`) a `kb/wiki/tema.md` y actualizar `kb/wiki/INDEX.md`.
  4. **Mantener `PLANNING.md` y `tickets/backlog/` siempre vivos y completos:** cada vez que avance/cierre una fase, cambie el alcance, se agreguen fases nuevas o cambie la arquitectura/orquestación, actualizar **`PLANNING.md` y los tickets afectados en `tickets/backlog/`** en el mismo turno para que nunca queden desactualizados respecto a `GDD.md`, `ART_DIRECTION.md` y `kb/ideas/BACKLOG.md`.
  5. **Auditoría Obligatoria de Cobertura al Abrir una Fase Nueva (Regla del Dueño — 2026-12-18):** antes de crear el contrato ODD/TDD de cualquier fase (`M3`–`M9`), contrastar el ticket contra `GDD.md`, `ART_DIRECTION.md`, `PLANNING.md` y `kb/ideas/BACKLOG.md`. Si falta cualquier mecánica, elemento, balance, economía, evento, gancho de retención o pieza visual ya acordada —o si una fase quedó demasiado inflada—, **actualizar el ticket y/o dividir la fase en `PLANNING.md` antes de empezar**.
  6. Crear el entregable de cierre en `kb/output/YYYY-MM-DD-sesion-mX.md` y mover el ticket en `tickets/` (`backlog/ → hacer/ → done/`).

## 6. Regla General de Flujo Git (Ramas Independientes Obligatorias)
- **Prohibido desarrollar features o cambios de código Luau directamente sobre `main`.**
- Todo feature, fase (`M1`–`M9`), refactor o bugfix se trabaja en una rama:
  - Features/Fases: `git checkout -b feat/m<n>-<tema>`
  - Bugfixes: `git checkout -b fix/<tema>`
  - Tooling/Mantenimiento: `git checkout -b chore/<tema>`
- **Gate obligatorio antes de `merge` a `main`:**
  1. `python main.py --check` (ejecuta los 3 Sub-tests sobre `src/` y `tests/`) al 100% en verde.
  2. Si `selene` / `stylua` / `rojo` están instalados en el entorno, `selene src` y `rojo build -o build.rbxlx` sin errores.
  3. Documentación de cierre actualizada (§9).
- *(Excepción: actualizaciones puras de documentación en `*.md`, `kb/`, `tickets/` o `bitacora-agentes/` pueden ir directas a `main`).*
- **Regla obligatoria para Subagentes (`merge` + `push` final a `main`):** Todo subagente desarrolla en su rama independiente, supera el gate completo, pushea su rama y **SIEMPRE** hace `git merge --no-ff <rama>` a `main` seguido de `git push origin main` (nunca dejar entregables aislados en una rama secundaria), ya que el Arquitecto/Orquestador audita únicamente `origin/main`.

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
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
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

### 8.4 Protocolo de Autobrief Obligatorio (Aplicación Operativa de las Reglas Anteriores)
Antes de ejecutar **cualquier** tarea —incluidas instrucciones de orquestación, revisiones y respuestas— el agente debe:
1. Redactar un **autobrief** usando la plantilla maestra de `§8.2`, adaptado a la tarea real.
2. Guardarlo en `prompts/YYYY-MM-DD-<tema>.md` (plantilla en `prompts/_TEMPLATE.md`).
3. Declarar explícitamente: `ROL`, `CONTEXTO` (archivos leídos), `OBJETIVO`, `ENTREGABLES`, `RESTRICCIONES` (MUST / SHOULD / MUST NOT), `EJEMPLO_CONTRASTE` si toca UI/VFX, `CRITERIOS_ACEPTACION` (comandos verificables) e `INCERTIDUMBRE`.
4. Solo después del autobrief se invocan las skills y se ejecuta. Al cerrar, marcar cada criterio con la **salida real** del comando.

> **Sin autobrief no hay ejecución.** El autobrief es el contrato que vuelve verificable la respuesta; no es un trámite ni un resumen decorativo.

### 8.5 Cómo Trabajar (Extraído de las Reglas)
1. **Leer:** `AGENTS.md`, `PLANNING.md`, `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md`, `kb/ideas/BACKLOG.md`, `docs/UI_UX_GUIDE.md`, bitácora y ticket activo.
2. **Autobrief:** escribir el contrato de la tarea (§8.4) antes de tocar nada.
3. **Skills:** primero las de proceso (`brainstorming`, `writing-plans`, TDD, debugging, verificación), después las de dominio (Roblox/UI/seguridad).
4. **Contrato → TDD → código:** tipos y tokens primero; prueba roja; implementación mínima; refactor.
5. **Gate:** `python main.py --check` y `--test` en verde antes de declarar terminado; nunca afirmar "verde" sin salida.
6. **Cierre:** documentación (`kb/raw`, `kb/output`, wiki si aplica), bitácora, tickets y estado; luego merge en rama.

### 8.6 Método ODD — Output-Driven Development (Adoptado)
> Fuente: Yi Fu, *ODD: Output-Driven Development — A Novel Methodology for AI-Assisted Software Engineering*, Zenodo DOI `10.5281/zenodo.18207648` (2026). Resumen operativo en `docs/METHODOLOGIES.md`.

1. ODD invierte la cadena clásica: `Intención → Contrato → IA genera → Verificación → Valor` (en lugar de `Requisito → Código → Revisión → Valor`).
2. Prioriza **artefactos y responsabilidad de decisión** sobre el código: todo artefacto debe poder responder *"¿quién, bajo qué condiciones, autorizó mi existencia?"*.
3. Reglas en este repositorio:
   - Todo ticket y autobrief define primero el **output observable** y su criterio de aceptación.
   - Los artefactos de verdad son `AGENTS.md`, `PLANNING.md`, contratos Luau, `kb/`, ADRs y bitácora; el código es una consecuencia verificable de ellos.
   - Toda decisión relevante se registra con autor, fecha, alternativas descartadas y criterio (bitácora + `docs/adr/`).
   - La contextualización se arma en capas: `AGENTS` → `PLANNING` → `wiki/INDEX` → `errores-conocidos` → `ideas` → ticket → autobrief.
4. **Límite honesto:** el propio paper excluye la exploración creativa y lo subjetivo/estético. Para arte se usa `brainstorming` + **Reference-First** (`docs/UI_UX_GUIDE.md §1`), no ODD.
5. **Ambigüedad de siglas:** existen *Observability-Driven Development*, *Outcome-Driven Development* y *Overview-Design-Details*. En `Mageia Realms`, **ODD = Output-Driven Development**.

## 9. Cierre Documental Obligatorio (Definition of Done)
Ninguna tarea o ticket se considera terminado sin:
1. `python main.py --check` ejecutado con salida 100% verde mostrada en el reporte.
2. Entrada o actualización en `kb/raw/` (si hubo hallazgos), promoción a `kb/wiki/` (si se validó un patrón/regla nueva) y entregable de sesión en `kb/output/`.
3. Actualización obligatoria de `kb/ideas/BACKLOG.md` con toda idea nueva surgida durante la fase.
4. Actualización obligatoria de `PLANNING.md` y de los tickets futuros en `tickets/backlog/` si avanzó una fase, cambió el roadmap o se incorporaron sistemas acordados en `GDD.md`/`ART_DIRECTION.md`/`kb/ideas/BACKLOG.md`.
5. Movimiento del ticket en `tickets/` (`backlog/ → hacer/ → done/`) y actualización de `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`.

---

## 10. Bitácora y Conversación Inter-Agentes en CADA Push / Pull (AMBOS Agentes)

> Aplica por igual al **Arquitecto/Orquestador** y al **Implementador**. Ninguno puede hacer push ni pull sin dejar rastro y sin responder al otro.

### 10.1 Reglas obligatorias
1. **En CADA push**, el agente que sube debe crear una entrada numerada en `contexto-agentes/bitacora-agentes/YYYY-MM-DD-NNN-<agente>-<tema>.md` con:
   - Qué cambió (archivos exactos), por qué, alternativas descartadas, verificación con salida real y **dudas abiertas**.
   - Una sección final `### Mensaje de <agente> (push)` dirigida al otro agente.
2. **En CADA pull**, el agente que baja debe **leer la última entrada del otro agente** y escribir su `### Respuesta de <agente> (pull)` en esa misma entrada **antes de tocar código**: veredicto, dudas respondidas (marcando `Resuelta por: <agente> en <entrada>`) y dudas nuevas.
3. **Las dudas no se cierran por quien las planteó.** Solo se marcan resueltas por el otro agente o por el Dueño.
4. `ESTADO_SINCRONIZACION.md` debe reflejar siempre: quién hizo el último push, quién hizo el último pull, batuta actual, gate real y lista de dudas pendientes.
5. Un push sin bitácora o un pull sin respuesta se considera **incompleto** y debe corregirse antes de continuar.

### 10.2 Plantilla de conversación (pegar al final de cada entrada)
```markdown
### Mensaje de <agente> (push YYYY-MM-DD)
- Cambios: <rutas exactas + 1 línea por cambio>
- Gate real: <comando → salida>
- Dudas para el otro agente:
  1. <pregunta concreta; si no hay, escribir "ninguna">
- Revisar antes de seguir: <rutas o decisión>

### Respuesta de <otro agente> (pull YYYY-MM-DD)
- Veredicto: aprobado | aprobado con cambios | rechazado
- Dudas respondidas: <numeradas, con "Resuelta por: ...">
- Nuevas dudas: <numeradas>
- Siguiente paso: <indicación verificable>
```

### 10.3 Herramientas instaladas (Rokit 1.2.0)
`rokit.toml` fija Rojo 7.8.0, Selene 0.33.0, StyLua 2.7.0 y Lune 0.11.2. Antes de cada merge: `rojo build default.project.json -o build.rbxlx`, `selene src`, `stylua --check src`, además de `python main.py --check` y `--test`.
