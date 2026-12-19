# Autobrief — Fix Click-Through en Modales + Bloqueo de Estado Muerto (Combate, Vida y Maná)

## ROL
Arquitecto de Sistemas Roblox / Desarrollador Luau (`--!strict`) / Ingeniero UI-UX.

## CONTEXTO
- Proyecto: Mageia Realms (`src/` Rojo + `main.py --check` / `--test`)
- Archivos auditados: `src/Shared/UI/ModalKit.luau`, `src/Server/CombatService.luau`, `src/Client/InputController.luau`, `src/Client/Init.client.luau`, `src/Client/UI/ResourceBar.luau`, `PLANNING.md` y todos los servicios M1–M6.
- Causas raíz verificadas:
  1. `ModalKit.createShell` usaba `Frame` (`Active = true`) para `Surface`; en Roblox un `Frame` no absorbe `.Activated` de un `TextButton` detrás (`MageiaModalBackdrop`), por lo que hacer click en zonas sin botones dentro de Grimoire/Altar/Shop cerraba el modal.
  2. `InputController.tryCastSlot` y `tryManaStep` no verificaban estado vivo (`Humanoid.Health > 0` y `~= Dead`) ni `ModalKit.isOpen()`.
  3. `CombatService.regenMana` (servidor) e `InputController.onHeartbeat` (cliente) regeneraban maná aun estando muerto, y `Init.client.luau` no bloqueaba `HealthChanged` tras `Humanoid.Died`/`CharacterRemoving`.

## OBJETIVO
1. Hacer que `Surface` en `ModalKit.createShell` absorba clicks reales (`TextButton` con `AutoButtonColor = false`) para que solo `X`, `Esc` o el área exterior cierren los modales.
2. Bloquear 100% el lanzamiento de hechizos (cliente y servidor) estando muerto o con modal abierto.
3. Congelar estáticamente Vida (`0%`) y Maná (sin recarga ni brillo cian) mientras el personaje está muerto, y reiniciar ambos a `100%` + limpiar cooldowns únicamente al reaparecer (`CharacterAdded`).

## ENTREGABLES
1. `src/Shared/UI/ModalKit.luau` (`Surface` como `TextButton` + `ModalKit.isOpen()`).
2. `src/Server/CombatService.luau` (`isAlive` + skip de `regenMana` si el jugador está muerto).
3. `src/Client/CombatHudSync.luau` + `src/Client/InputController.luau` (guardia vivo/modal + congelación de maná en muerte).
4. `src/Client/Init.client.luau` (bloqueo estático de `HEALTH 0%` durante estado muerto hasta `CharacterAdded`).
5. `kb/wiki/errores-conocidos.md` (Errores `#27` y `#28`).

## RESTRICCIONES
- MUST: `--!strict`, `<= 215` líneas/archivo, funciones `<= 28` líneas, `max_col <= 118`.
- MUST NOT: Modificar `tests/` (`ADR-004`) ni usar `Color3` o `Enum.Font` literales fuera de `UITheme`.

## CRITERIOS_ACEPTACION
1. `python3 main.py --check` -> 4/4 `[PASS]`.
2. `python3 main.py --test` -> 88/88 `OK`.
3. Confirmación en Play Solo: click en fondo/tarjetas de Grimoire/Altar/Shop no cierra el modal; muerto no ataca, Vida queda fija en `0%`, Maná queda congelado sin recargar; al reaparecer ambos vuelven a `100%` con cooldowns limpios.
