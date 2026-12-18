---
tipo: wiki
estado: validada
tema: [errores, seguridad, roblox, luau, ui, rojo, mcp]
fuente: "Heredado de auto-cotization y std agent + trampas reales de Roblox Studio / Luau"
creado: 2026-12-06
validado: 2026-12-06
---

# Errores Conocidos y Trampas Técnicas (No Repetir Jamás)

> Registro obligatorio de fallos y trampas de infraestructura, Windows, Git y Roblox Studio. Todo agente debe leerlo antes de editar código.

## 1. Trampas de Entorno, Windows y Flujo de Agentes (Heredadas de `auto-cotization` y `std agent`)
1. **Instaladores largos por `npx` (> 1 min) cuelgan la sesión:** Nunca ejecutar descargas masivas interactivas por `npx`; copiar desde proyectos locales o descargar directamente el archivo `SKILL.md` por HTTP.
2. **Codificación UTF-8 en Windows (`PYTHONUTF8=1`):** Los documentos y comentarios llevan tildes y símbolos (`—`, `°`, `≤`). Abrir archivos siempre con `encoding="utf-8"`.
3. **Editar código con `main` como rama activa:** Antes de modificar cualquier archivo en `src/` o `tests/`, verificar `git branch --show-current` y trabajar en `feat/m<n>-<tema>` o `fix/<tema>`.
4. **Reemplazos destructivos en PowerShell:** No usar arreglos anidados de PowerShell para reemplazar texto; usar la herramienta nativa `edit`/`write` o Python con verificación exacta.
5. **Funciones largas que rompen el Sub-test 3 (Legibilidad Humana):** En `Mageia Realms`, ningún archivo `.luau` puede superar **220 líneas** y ninguna función puede superar **30 líneas** ni **4 parámetros**. Si un módulo crece a ~200 líneas, partirlo por responsabilidad antes de añadir lógica nueva.

## 2. Trampas Críticas de Roblox Studio, Rojo, UI y Seguridad Luau
6. **Conflicto de doble autoridad Rojo vs. Roblox Studio MCP:** Si creas o editas un `ModuleScript` directamente dentro de Roblox Studio vía MCP y no lo guardas en `src/`, el próximo `rojo sync` o `rojo build` lo borrará. **Regla:** Todo código Luau vive en `src/`.
7. **Usar `RemoteFunction:InvokeClient(player)` desde el servidor:** Un exploiter puede sobrescribir `OnClientInvoke = function() task.wait(math.huge) end` y dejar colgado el hilo del servidor permanentemente. **Prohibido usar `InvokeClient`.**
8. **Confiar en `NaN` o vectores infinitos en `OnServerEvent`:** En Luau, `typeof(0/0) == "number"` es `true`, pero `NaN` corrompe posiciones (`CFrame`), salud y maná. Validar siempre `val == val` y `math.abs(val) < 1e6` en el servidor.
9. **Animar partículas o `TweenService` visuales en el servidor:** Cada cambio de propiedad en una instancia de `Workspace` en el servidor se replica por red a todos los jugadores a ~20 Hz, viéndose entrecortado y saturando el ancho de banda. **El servidor solo valida el hit y dispara `UnreliableRemoteEvent:FireAllClients`; todos los Tweens y partículas corren en el cliente.**
10. **UI genérica y rota en móvil por usar `Offset` fijo o `Scale` sin restricciones:**
    - `UDim2.fromOffset(400, 300)` se sale de la pantalla en teléfonos pequeños.
    - `Scale` puro sin `UIAspectRatioConstraint` estira los iconos cuadrados de hechizos convirtiéndolos en óvalos en pantallas ultrawide.
    - `UIStroke.Thickness` no escala solo con `Scale`: requiere un componente `UIScale` raíz gestionado por `ScreenScaler.luau`.
11. **Iterar 30 hijos para hacer fade de un menú:** Cambiar `BackgroundTransparency` y `TextTransparency` hijo por hijo es lento y propenso a errores. Usar **`CanvasGroup`** y animar `GroupTransparency` de `0` a `1` en un solo Tween.
12. **Pérdida de datos en `DataStoreService` al cerrar servidor o cambiar de servidor rápido:** No llamar `SetAsync` sin bloqueo de sesión (`SessionLock`) ni omitir `game:BindToClose()`. Usar guardado con reintentos exponenciales (`pcall`) y liberación limpia del lock en `PlayerRemoving` y `BindToClose`.
13. **Trampas visuales de `CanvasGroup` y `UIListLayout` en Luau (hallazgo auditoría M1):**
    - Todo `Instance.new("CanvasGroup")` nace con **`BackgroundTransparency = 0` y fondo blanco opaco** (`255,255,255`). Siempre fijar `BackgroundTransparency = 1` en contenedores raíz/hotbar/ranura.
    - Un `CanvasGroup` **siempre recorta hijos que salgan de sus límites** aunque `ClipsDescendants = false`. Si una insignia (`KeyBadge`) rompe el borde superior de `Surface`, debe quedar dentro del rectángulo de `Slot` usando margen interior (`Surface` más pequeña con padding superior) o usar un `Frame` contenedor con `ClipsDescendants = false`.
    - `UIListLayout` **bloquea cambios en `Position`** de sus hijos directos: cualquier `shakeRejected` debe animar el hijo interno (`Surface`), nunca el `Slot` controlado por el `UIListLayout`.
    - `Instance:FindFirstChild("Fill")` sin segundo argumento `true` **no busca en hijos anidados** (devuelve `nil` silenciosamente si `Fill` vive dentro de `Surface`).
14. **Rojo en Windows (`Init.client.luau` / `Init.server.luau`) y guardias de cliente (hallazgo auditoría M1):**
    - En Windows (sistema de archivos *case-insensitive*), Rojo interpreta `Init.client.luau` / `Init.server.luau` como el archivo especial `init.*.luau` que **convierte a la carpeta padre (`Client` / `Server`) en el propio `LocalScript` / `Script`**. Si se hace `rojo sync` sobre un `.rbxlx` viejo que ya tenía un `Init` suelto, se ejecutan dos copias. Solución: regenerar `build.rbxlx` limpio con `rojo build` y, en el cliente, comprobar idempotencia sobre **`playerGui:FindFirstChild("MageiaRealmsHUD")`** (jamás mutar atributos en `ReplicatedStorage` desde un `LocalScript`).

## Relacionadas
- [[wiki/INDEX]]
- [[wiki/arquitectura-roblox-datamodel]]
- [[wiki/sistema-ui-ux-antigenerico]]
