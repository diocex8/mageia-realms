# 🧪 Sistema de Testing y Auditoría de los 3 Sub-tests (`Mageia Realms`)

> Basado en la Regla de Oro de `std agent` y `auto-cotization`, adaptada a Luau `--!strict`, seguridad anti-exploit de Roblox y diseño UI/UX anti-genérico.

---

## 1. Los 3 Sub-tests Automatizados (`python main.py --check`)

### Sub-test 1: Contratos Luau (`--!strict`), Arquitectura, Datos de Hechizos y Casos Borde
- **Análisis estático e inmutabilidad:**
  - El 100% de los archivos `.luau` en `src/` declaran `--!strict` en la línea 1.
  - El chequeo estático (`luau-lsp analyze` / typechecker de Studio) pasa con **0 errores de tipo** y sin escapes injustificados a `:: any`.
  - Todo `ModuleScript` de configuración o catálogo en `src/Shared/` exporta sus tipos (`export type`) y retorna una tabla con **congelado profundo** (`deepFreeze`, evitando mutaciones en subtablas anidadas).
- **Integridad de dependencias y Rojo:**
  - Cero dependencias circulares en cadenas de `require()`.
  - Fronteras estrictas de carpetas: `src/Shared/` nunca importa desde `src/Server/` ni `src/Client/`; `src/Client/` nunca importa desde `src/Server/`.
  - `default.project.json` mapea todos los módulos de `src/` sin scripts huérfanos ni colisiones de nombres.
- **Integridad cruzada (`SpellDefinitions`, `UITheme`, `ElementVFXProfile` y `AssetManifest`):**
  - Todo elemento presente en `SpellDefinitions` tiene su paleta completa en `UITheme.Elements` y su perfil de 4 fases (`Windup`, `Release`, `Travel`, `Impact`) en `ElementVFXProfile`.
  - Toda referencia de icono, sonido, animación o textura (`iconKey`, `soundKey`, `animKey`) usada en `SpellDefinitions` o `ElementVFXProfile` existe en `AssetManifest.luau` con formato `rbxassetid://<id_positivo>` válido (prohibido `rbxassetid://0`, cadenas vacías o `"TODO"`).
- **Invariantes y casos borde de hechizos:**
  - **Unicidad:** Ningún `spellId` está duplicado en todo el catálogo y ningún `slot` (`1`–`5`) se repite dentro del mismo elemento.
  - **Valores finitos y válidos:** Todo hechizo cumple `manaCost > 0`, `cooldownSeconds > 0`, `baseDamage >= 0`, `windupSeconds >= 0`, `range > 0` y `slot` entero entre `1` y `5` (ningún campo numérico puede ser `NaN` ni `math.huge`).
  - **Coherencia de combate:** `cooldownSeconds >= windupSeconds`, `manaCost` no supera el maná máximo base del jugador, y todo hechizo define los parámetros obligatorios de su arquetipo (ej. `projectileSpeed > 0` en proyectiles, `radius > 0` en AoE, o efecto explícito si `baseDamage == 0`).

### Sub-test 2: Seguridad Roblox Anti-Exploit (Server-Authoritative)
- Escanea todos los scripts de `src/Server/`:
  - **Prohibición absoluta de `InvokeClient` y ejecución dinámica:** Falla si aparece `:InvokeClient(`, `loadstring(` o `require(<número>)` en cualquier archivo del proyecto.
  - **Validación obligatoria en toda entrada de red (`OnServerEvent` y `OnServerInvoke`):** Todo manejador remoto debe pasar por el validador central de payloads o verificar explícitamente:
    - Tipos (`typeof`), finitud numérica (anti-`NaN` y anti-`math.huge`/`-math.huge`) y longitud máxima en `string`/tablas.
    - **Rate-limit** por jugador y validación de estado/rango en servidor (nunca confiar en daño, maná, cooldown, moneda o posición de impacto enviados por el cliente).
  - **Integridad de red y datos:** Falla si se asigna `:SetNetworkOwner(` a un jugador sobre proyectiles o hitboxes autoritativos, o si un acceso a `DataStore` (`GetAsync`/`SetAsync`/`UpdateAsync`) no está envuelto en `pcall` con manejo de fallos.
  - **Cero VFX pesados en servidor:** Falla si un script en `src/Server/` llama a `:Emit(`, instancia `ParticleEmitter`, `Trail`, `Beam`, `Highlight` o `PointLight` decorativos, o ejecuta `TweenService:Create(` sobre propiedades visuales de combate/VFX (el servidor solo notifica al cliente vía evento).

### Sub-test 3: Auditoría de Legibilidad Humana (`clean-code`) y Anti-UI Genérica
- **Límites estructurales para lectura humana en < 2 minutos:**
  - Máximo **220 líneas** por archivo de lógica `.luau` *(excepción: registros puros de datos/tokens como `UITheme.luau`, `ElementVFXProfile.luau` o catálogos de hechizos sin lógica de negocio)*.
  - Máximo **30 líneas** por función `function ... end` *(si una vista UI excede el límite, extraer sub-componentes puros como `buildSlot` o `buildHeader`)*.
  - Máximo **4 parámetros** por función *(si requiere más, agrupar en una tabla tipada `params`/`config`)*.
  - Prohibidos los nombres crípticos (`tmp`, `data2`, `proc`, `tbl`, `val1`, `foo`, `a1`) *(se permiten `x, y, z` en matemáticas vectoriales y `_`, `index` en iteradores cortos)*.
- **Higiene Luau y cero fugas de memoria:**
  - Todo módulo incluye `--!strict` en la línea 1 y evita `any` sin justificación.
  - Prohibidas las APIs legacy `wait(`, `spawn(` y `delay(` (usar siempre `task.wait`, `task.spawn`, `task.delay`).
  - Toda conexión `:Connect(` creada en ciclos de vida de personaje o UI se registra en un recolector (`Trove`/`Maid`) o se desconecta en `Destroy()`.
- **Reglas Anti-UI y Anti-VFX Genéricos (alineadas con `ART_DIRECTION.md`):**
  - Ningún archivo fuera de `src/Shared/UITheme.luau` y `src/Shared/ElementVFXProfile.luau` puede contener llamadas crudas a `Color3.fromRGB(`, `Color3.fromHex(`, `Color3.new(`, `Color3.fromHSV(`, `Enum.Font.` o `Font.fromEnum(`/`Font.new(`.
  - Todo módulo de vista en `src/Client/UI/` debe importar y usar `UITheme` y `UIAnimator`.
  - Prohibido llamar a `TweenService:Create(` directamente o alternar `.Visible = true/false` en seco dentro de `src/Client/UI/` fuera de `UIAnimator.luau` *(salvo estado inicial oculto al instanciar el template)*.
  - Falla si un script en `src/Client/VFX/` crea partículas con `ColorSequence.new(colorUnico)` plano sin gradiente o usa `Enum.EasingStyle.Linear` en animaciones de impacto/UI *(salvo barras de progreso continuas o rotaciones en bucle)*.

## 2. Matriz de Pruebas en Roblox Studio (Antes de Cerrar Cada Fase M1–M6)

| # | Fase Mín. | Escenario de Prueba | Herramienta en Studio | Resultado Esperado |
|---|---|---|---|---|
| 1 | M1+ | **Spam de Teclas 1–5 en Ráfaga (20 pulsaciones/s)** | Play Solo + Output | `InputController` filtra localmente; `CombatService` aplica rate-limit sin errores ni doble cobro de maná. |
| 2 | M1+ | **Payload Malicioso desde Cliente (`NaN`, `math.huge`, tipos incorrectos, `spellId` inexistente, origen/rango falsificado)** | Command Bar / MCP | `CombatService` valida tipos, rango y línea de visión; rechaza el paquete en silencio o registra intento inválido sin alterar el estado del servidor. |
| 3 | M2+ | **Casteo bajo Estado Alterado (`Stun` / `Freeze`)** | 2-Player Local Server | El servidor bloquea el lanzamiento aunque el cliente intente forzar `FireServer`. |
| 4 | M2+ | **Escalado en Móvil (iPhone 14 / Android `360x800`)** | Device Simulator | `DeviceSafeInsets` evita el notch; `ScreenScaler` mantiene botones ≥ 48px sin solapar controles táctiles; los iconos conservan proporción 1:1. |
| 5 | M2+ | **Escalado en 4K (`3840x2160`) y Ultrawide (`3440x1440`)** | Device Simulator | `UIScale` escala `UIStroke.Thickness` y textos proporcionalmente; la hotbar permanece centrada y los paneles laterales no se despegan de sus anclas. |
| 6 | M2+ | **Latencia Alta (`200 ms` Ping)** | Network Simulator | El `Windup` local inicia al instante; la confirmación del servidor llega sin tirones bruscos de cámara ni desincronización de cooldowns. |
| 7 | M3+ | **Desconexión a Mitad de un Hechizo (`PlayerRemoving`)** | Local Server | El servidor limpia el estado del jugador, cancela proyectiles pendientes y libera el session-lock del `DataStore`. |
| 8 | M2+ | **Muerte y Respawn a Mitad de Casteo o Stun (`Humanoid.Died` / `CharacterAdded`)** | 2-Player Local Server | Se cancelan VFX, animaciones y restricciones (`WalkSpeed`, `LinearVelocity`); al reaparecer el HUD se re-vincula sin duplicar conexiones ni dejar controles bloqueados. |
| 9 | M2+ | **Fuga de Memoria e Instancias Huérfanas (50+ Hechizos Seguidos)** | `F9` Dev Console + MicroProfiler | `Workspace` no acumula `Part`/`Attachment` huérfanos; `LuaHeap` se estabiliza tras el GC y el frame time en cliente permanece ≤ 16.6 ms (60 FPS). |
| 10 | M1+ | **Proyectiles a Quemarropa y Paredes Delgadas (Self-Hit y Tunneling)** | 2-Player Local Server | El proyectil ignora al lanzador y a jugadores en zona segura; no atraviesa muros delgados ni objetivos en movimiento rápido (`Shapecast` / `Raycast` por segmento). |
| 11 | M1+ | **Pérdida de Foco y Clic sobre UI (`Alt+Tab`, `Esc`, Chat `/`, Botones HUD)** | Play Solo | Al perder foco durante un hechizo cargado o canalizado, el estado se libera o cancela limpiamente; interactuar con UI (`gameProcessedEvent`) nunca dispara ataques ni habilidades. |
| 12 | M3+ | **Colisión Simultánea y Sobrepaso de Empuje (Race Condition / Fling)** | 3-Player Local Server | Dos golpes letales en el mismo frame disparan la muerte y recompensa una sola vez; los impulsos de *knockback* tienen techo de velocidad para evitar lanzar al jugador al vacío. |
| 13 | M4+ | **Cambio Rápido de Elemento / Loadout con Cooldown Activo** | Play Solo + Output | Cambiar de elemento no reinicia cooldowns globales ni permite saltar tiempos de recarga; los tokens de `UITheme` actualizan la paleta sin tweens congelados. |
| 14 | M4+ | **Fallo de `DataStore` y Apagado de Servidor (`BindToClose`)** | Play Solo (Mock Error) + Stop | Si falla la carga inicial, el perfil entra en modo solo-lectura o expulsa sin sobrescribir datos reales con ceros; al cerrar el servidor, `BindToClose` guarda todos los perfiles activos. |