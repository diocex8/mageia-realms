# 📡 Estado de Sincronización Inter-Agentes (`Mageia Realms`)

> **Última actualización:** 2026-12-19 · **Fase Activa:** 🟡 **`M6.5` — Bloque 1 implementado y verificado (`039`), pendiente veredicto Arquitecto sobre Soft-Lock `Tab`/CoreGui** (`tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`).

| Campo | Valor Actual |
|---|---|
| **Último push / pull** | **Push:** Antigravity (`039` · `feat/m65-bloque1-combate-movilidad-dojo` → `main`) · **Batuta:** Arquitecto |
| **Fases base (`src/` + tests)** | `F0` cerrada en `tickets/done/`; `M1`..`M6` + `M6.5` activas en `tickets/hacer/` con tests verdes (`88/88` Python, `60/60` Lune) hasta completar integración jugable y visual real. |
| **Paso 1 de `M6.5` (`038`)** | ✅ **`APROBADO`:** 4 fixes verificados en Play Solo + **24/24 assets reales** (6 PNGs UI `Image` `Success` 6/6 + 18 `.fbx` VFX `Model` `Approved` 18/18) enlazados en `src/Shared/AssetManifest.luau` (`0` cambios en `tests/`, `ADR-004`). |
| **Bloque 1 de `M6.5` (`039`)** | ✅ **Implementado y verificado en Play Solo (`build.rbxlx`):** Dummy físico `(0, 4, -24)`, M1 `8→10→16` (`+34`, bloqueado en modal/muerto), `Fire_1` (`+18`), `Fire_3` (`+28 studs`), `Fire_5` (`WalkSpeed 0→16`), `Q` Air Mana-Step, `C` Slide (`42 studs/s`, cancela `Space`), `R` Evasive (`11.9998 s` CD, `statuses = {}`), `F3` Dojo Overlay + `SelectionBox` en jugador y Dummy. ⚠️ Soft-Lock quedó `[ ]` por conflicto `Tab`/CoreGui PlayerList. |
| **Dirección UI/Lobby aprobada (18-Dic)** | Documentadas `IDEA-131..135` en `BACKLOG.md`, `ART_DIRECTION.md §5.5`, `UI_UX_GUIDE.md §10`, `GDD.md §3.1`, `PLANNING.md` y tickets `M6.5`/`M8` (a implementar en Bloques 3 y 4). |
| **Mesh VFX V1 (`18/18`)** | ✅ **Subidos y enlazados (`038`)** — Estrategia híbrida aprobada: pre-insertar 18 prefabs `MeshPart` en `ReplicatedStorage/Assets/VFX` en Bloque 2 para clonar a `0 ms` en `VFXController.luau`. |
| **Errores Conocidos** | `kb/wiki/errores-conocidos.md` actualizado hasta **`#29`**. |
| **Gate actual en disco** | `stylua --check` `0` · `selene src/` `0/0/0` · Lune `60/60` · `python main.py --check` **`4/4 [PASS]`** · `python main.py --test` **`88/88 OK`** · `rojo build` `EXIT 0`. |
| **Siguiente paso** | Veredicto Arquitecto sobre `039` (decisión `Tab` vs `PlayerList`/`LeftAlt`/`G`) y apertura del **Bloque 2 de `M6.5`** (VFX 7 capas con prefabs `MeshPart` + Audio + Progresión conectada). |

## Pendientes del Dueño
1. Al llegar a **Bloque 3 de `M6.5`**: aprobar el **icono maestro Style Lock *Hades*** y la **tipografía/wordmark arcana** para generar todo el set (7 elementos, 35 hechizos, 3 ramas, 4 rarezas, 5 monedas) + elegir SFX reales.
2. Opcional para **Bloque 2**: activar *Enable Studio Access to API Services* en `Mageia Realms Dev` (`placeId: 81626108076219`) si desea probar DataStore real desde Studio; sincronizar `build.rbxlx` con `rojo serve` para capturas limpias con `Baseplate` + `Lighting`.

## Dudas abiertas (de `039`)
1. `Tab` es interceptado por Roblox CoreGui PlayerList (tapa `GRIMOIRE`/`ALTAR`/`SHOP` en la captura `M65_Bloque1_Dojo_Verify`). ¿Desactivar `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)` o reasignar Soft-Lock a `G` / `LeftAlt` además de `MouseButton3` / `ButtonR3`?
2. Validación multi-cliente de `R` rompiendo `Stun` aplicado por otro jugador (en Play Solo 1 cliente `execute_luau` corre en VM aislada).
3. Fondo blanco en `screen_capture` de `build.rbxlx` (`Lighting`/skybox en `default.project.json` o GPU local Intel HD 4600).
