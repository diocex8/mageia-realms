# Contrato ODD/TDD y Prompt — M6.5 Bloque 2C (Fixes Play Solo del Dueño, Visibilidad VFX 3D, Mix-and-Match y Sync Cloud Dev)

> **Autor:** Arquitecto · **Fecha:** 2026-12-19 · **Rama obligatoria:** `feat/m65-bloque2c-fixes-play-solo-y-mix-match`
> **Dependencia:** Bloque 2B (`041`, `014e9ac`) **`CAMBIOS REQUERIDOS`** tras prueba real en Play Solo del Dueño.
> **Objetivo del Bloque 2C:** Corregir los 4 bugs reales de UX/combate (Errores `#30`, `#31`, `#32` + visibilidad real de mallas 3D y etiquetas en orbes/Guard Golem), cerrar `Hotbar Mix-and-Match + 3 Build Presets` y sincronizar `Mageia Realms Dev` (`v5`, preservando los `18/18` prefabs `MeshPart`) para dejar el Dojo 100% nítido y sin fricción antes de **Bloque 3** (Animaciones R15 reales, Menú Horizontal *Shindo Life*, Libro Vivo, Iconos `512×512` y Audio 4 fases).

---

## Prompt listo para pegar en Antigravity / OpenCode

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) · Implementador de M6.5 Bloque 2C (Estabilización Play Solo, Visibilidad VFX 3D, Hotbar Mix-and-Match + Presets y Sync Cloud Dev).
</rol>

<contexto>
- Repositorio: Mageia Realms (ADR-001 / ADR-004).
- Primero ejecuta `git pull origin main` (trae respuesta pull en `041`, Errores `#30..#32` en `kb/wiki/errores-conocidos.md`, `M6.5` con sección `Bloque 2C` y `ESTADO_SINCRONIZACION.md`) y crea `git checkout -b feat/m65-bloque2c-fixes-play-solo-y-mix-match`.
- Lee antes de editar:
  - `kb/wiki/errores-conocidos.md` (especialmente `#30`, `#31`, `#32`)
  - `src/Client/StatusVisualController.luau` (150 lín.), `src/Server/CombatService.luau` (214 lín.), `src/Client/InputController.luau` (197 lín.)
  - `src/Client/UI/SurgeBoonBar.luau` (178 lín.), `src/Client/UI/HUDView.luau` (142 lín.), `src/Client/VFXMeshLayers.luau` (213 lín.)
  - `src/Server/ArenaDropSpawner.luau` (93 lín.), `src/Server/DojoGuardDummy.luau` (136 lín.), `src/Client/UI/GrimoireModal.luau` (216 lín.), `src/Server/CombatProgressionBridge.luau` (199 lín.)
- Mantén `19/19` remotos (cero `RemoteFunction` en combate) y `0` cambios en `tests/` (`ADR-004`).
</contexto>

<objetivo>
Eliminar los 4 problemas detectados por el Dueño en Play Solo real, completar `Hotbar Mix-and-Match + 3 Build Presets` y dejar `Mageia Realms Dev` (`placeId: 81626108076219`) sincronizado con los 18/18 prefabs `MeshPart` intactos.
</objetivo>

<matriz_conductual_obligatoria>
1. **Error `#30` (Pantalla oscura):** `ColorCorrectionEffect.TintColor` JAMÁS usa colores oscuros (`StrokeNeutral`). Para `Stun`: `UITheme.SheenLight`, `Saturation = -0.35`, `Contrast = 0.08`, `Brightness = -0.02`, acompañado de un aviso discreto Top-Center `"STUNNED · PRESS [R] TO BREAK"` visible solo mientras dure el `Stun`.
2. **Error `#31` (Stun atascado con maná lleno y habilidades bloqueadas tras acabar el CD):**
   - **Servidor (`CombatService.luau`):** rastrear `HadStatuses: boolean` en `PlayerState`; en `regenMana`, si `hasActiveStatuses ~= state.HadStatuses` enviar `syncState` inmediatamente **incluso si `state.Mana == MAX_MANA`**.
   - **Cliente (`InputController.luau` y `StatusVisualController.luau`):** almacenar cada estado con su tiempo de expiración local (`os.clock() + duration`) cuando `typeof(dur) == "number"`, de modo que al pasar `1.5 s` el `Stun` y el tinte se limpien automáticamente en cliente aunque se retrase o pierda un sync. Jamás bloquear casteos `1..5` tras expirar `Stun` o cooldown.
3. **Error `#32` (Superposición `SurgeBoonBar` sobre `HEALTH`/`MANA`):** `SurgeBoonBar` debe vivir en **Top-Center** (`Position = UDim2.fromScale(0.5, 0.04)`, `AnchorPoint = Vector2.new(0.5, 0)`) con título claro `"ARCANE SURGE · PICK 1 [Z / X / C]"` y `0` superposición con `HUDView` (abajo) o `EconomyDockView` (arriba-derecha) en resoluciones de `1280×720`, `1920×1080` y viewport compacto de Studio (`~960×600`).
4. **Claridad visual del Dojo y VFX 3D:**
   - Todo orbe de `ArenaDropSpawner` lleva `BillboardGui` limpio (`"ESSENCES +25"`, `"BASIC RUNE +5"`, `"MANA ORB"`); `ArcaneGuardDummy_2` lleva rótulo `"GUARD GOLEM · STUN PULSE (6s)"`.
   - En `VFXMeshLayers.luau`, los `MeshPart` de proyectil/impacto permanecen visibles **`0.55–0.65 s`** con escala y rotación suave (no desaparecen en `0.28 s`), haciendo claramente apreciables las siluetas 3D de Blender.
5. **Mix-and-Match + 3 Build Presets:** el jugador puede asignar cualquier hechizo de elementos **desbloqueados** en los slots `1..5` y guardar/cargar hasta 3 Build Presets validados en servidor (`profile.UnlockedElements`), respetando `ADR-005` y sin añadir nuevos remotos (reutilizando `SelectElementRequest` con payload tipado `{ action = "EquipSlot" | "SavePreset" | "LoadPreset", ... }` manteniendo 100% compatibilidad con `{ elementId = ... }`).
</matriz_conductual_obligatoria>

<arquitectura_y_entregables>
Respeta estrictamente `<= 220` lín./archivo y `<= 30` lín./función (Sub-test 3):
1. **`src/Client/StatusVisualController.luau` (`<= 195` lín.):** cambiar `Stun` a `UITheme.SheenLight` + `Saturation = -0.35`, auto-expiración local por `duration` (`task.delay` con token), y banner compacto `"STUNNED · PRESS [R] TO BREAK"` en Top-Center (`Y = 0.13`, debajo de `SurgeBoonBar`) limpiado en expiración, `Died` y `.Destroying`.
2. **`src/Server/CombatService.luau` (`<= 218` lín.) + `src/Client/InputController.luau` (`<= 212` lín.):** añadir `HadStatuses` en `PlayerState` para sincronizar siempre la expiración de `Stun`/`Freeze`/`Burn` aun con maná `100%`; en `InputController`, expirar `activeStatuses` por timestamp local `os.clock() + duration` y asegurar que tras terminar CD + tener maná suficiente el casteo responda de inmediato al `0.00 s`.
3. **`src/Client/UI/SurgeBoonBar.luau` (`<= 195` lín.):** reubicar a `Position = UDim2.fromScale(0.5, 0.04)`, `AnchorPoint = Vector2.new(0.5, 0)`, añadir barra de encabezado `"ARCANE SURGE · PICK 1 [Z / X / C]"` sin tapar Vida/Maná ni `EconomyDockView`.
4. **`src/Server/ArenaDropSpawner.luau` (`<= 125` lín.) + `src/Server/DojoGuardDummy.luau` (`<= 145` lín.):** añadir `BillboardGui` discreto (`AlwaysOnTop = false`, `MaxDistance = 45`) a los drops (`"ESSENCES +25"`, `"BASIC RUNE +5"`, `"MANA ORB"`) y actualizar rótulo de `ArcaneGuardDummy_2` a `"GUARD GOLEM · STUN PULSE (6s)"`.
5. **`src/Client/VFXMeshLayers.luau` (`<= 218` lín.):** subir duración visible de `renderTravel` (`0.55 s` recorriendo `36 studs` con giro axial suave) y `renderImpact` (`0.58 s` con expansión visible antes de desvanecer, manteniendo contenedor de partículas `>= 0.85 s`) para que los 18 `MeshPart` de Blender se distingan nítidamente en pantalla.
6. **Hotbar Mix-and-Match + 3 Build Presets (`src/Server/LoadoutPresetService.luau` *(NUEVO, `<= 150` lín.)* + `src/Client/UI/LoadoutPresetBar.luau` *(NUEVO, `<= 160` lín.)* + conexión en `CombatProgressionBridge`, `HUDView` e `Init.client.luau`):**
   - Permite alternar slots `1..5` entre los hechizos de elementos desbloqueados (`Fire`/`Water`/`Wind`/`Lightning` + fusiones desbloqueadas) y guardar/cargar 3 Presets (`P1 / P2 / P3`) dentro del `GrimoireModal`, sincronizados con `HUDView` y validados en servidor (`profile.UnlockedElements`, rechazando elementos bloqueados).
7. **Sincronización Cloud `Mageia Realms Dev` (`placeId: 81626108076219`):** tras pasar el gate local, sincronizar el árbol actualizado en `Mageia Realms Dev` **verificando que `ReplicatedStorage/Assets/VFX` conserve los `18/18` `MeshPart`**, guardar **`version 5`** y verificar Play Solo sin errores ni warnings.
</arquitectura_y_entregables>

<restricciones>
- MUST: `--!strict`, `<= 220` lín./archivo, `<= 30` lín./función, `<= 4` params, anidación `<= 3`, limpieza `.Destroying`/`PlayerRemoving`.
- MUST NOT: modificar `tests/` (`ADR-004`), editar scripts directamente en Studio (`ADR-001`), hardcodear `Color3`/`Enum.Font`/`UDim2.fromOffset` en `src/Client/UI/`, duplicar pantallas UI (`old*`), ni añadir nuevos remotos (`19/19` exactos).
- MUST NOT: tocar todavía Menú Horizontal *Shindo Life*, Libro Vivo, Iconografía `512×512`, Audio 4 fases ni Clips R15 (**Bloque 3**).
</restricciones>

<criterios_aceptacion>
1. Gate 100% verde con salida real: `stylua --check`, `selene src/` (`0/0/0`), Lune (`60/60`), `python main.py --check` (`4/4`), `python main.py --test` (`88/88`), `rojo build` (`EXIT 0`).
2. Verificación en Play Solo (`build.rbxlx` + `Mageia Realms Dev` v5):
   - Al acercarse a `ArcaneGuardDummy_2` con **`100%` maná**: `MageiaStatusTint` aplica tinte claro sutil (pantalla **NO oscura**, `TintColor == SheenLight`), aparece banner `"STUNNED · PRESS [R] TO BREAK"`, y tras `1.5 s` **sin tocar nada** el `Stun` y el tinte desaparecen solos y los hechizos `1..5` vuelven a castear al instante.
   - Al spamear habilidades `1..5` hasta agotar CD: al terminar el CD se puede volver a lanzar inmediatamente (0 bloqueo fantasma).
   - `SurgeBoonBar` aparece arriba al centro (`Y = 0.04`) con `0` solapamiento sobre `HEALTH`/`MANA` y sobre `EconomyDockView` (comprobar con `AbsolutePosition`/`AbsoluteSize` en Play Solo).
   - Orbes muestran etiqueta legible, mallas `MeshPart` (`18/18`) duran `0.55–0.58 s` visibles en vuelo/impacto, y Mix-and-Match + Presets `P1/P2/P3` actualizan `HUDView` rechazando elementos bloqueados en servidor.
   - `Mageia Realms Dev` guardado (`version 5`) con `18/18` `MeshPart` intactos en `ReplicatedStorage/Assets/VFX` y consola limpia (`0` errores/warnings).
3. Marcar `[x]` únicamente lo verificado en `tickets/hacer/M6.5`, registrar entrada `042` en `contexto-agentes/bitacora-agentes/`, actualizar `ESTADO_SINCRONIZACION.md` devolviendo batuta al Arquitecto, merge (`--no-ff`) a `main` y push.
</criterios_aceptacion>
```
