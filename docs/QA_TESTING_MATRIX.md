# Matriz de Testing Integral en 4 Capas (`Mageia Realms`)

> **Regla obligatoria (aprobada 2026-12-21):** Ningún cambio de UI, combate, animación o progresión se considera terminado sin superar las **4 capas** — verificando tanto **lo que debe ocurrir** (positivos) como **lo que NO debe ocurrir ni romper sistemas existentes** (negativos).

---

## Capa 1 — Guardrails Estáticos en Código (`python main.py --check` + `--check-arch`)
Mueve las reglas de `.md` a contratos ejecutables que bloquean commits si una IA intenta saltarse la arquitectura:

| ID | Regla en Código | Qué bloquea |
|---|---|---|
| `Sub-test 1..3` | `main.py --check` | `--!strict`, paridad de 35 hechizos, seguridad `OnServerEvent`, `<= 220` lín., `<= 30` lín./función, `Color3`/`Font`/`fromOffset` hardcodeados, fugas `.Destroying`. |
| `ARCH-01` | Bootstrap Anti-Hang (`#35`) | `WaitForChild(...)` sin timeout numérico en `src/Client/`, `Init.client.luau` sin `pcall()` y `LoadingScreen` sin failsafe `task.delay`. |
| `ARCH-02` | Design System Lock | `Instance.new("UICorner" \| "UIStroke" \| "UIGradient")` y `ModalKit.addDiamond` fuera de `MagitecKit`/`ModalKit`/`RelicSkinDecorator`. |
| `ARCH-03` | Tipografía Arcana | `UITheme.FontDisplay` usando `BuilderSans` en cabeceras mayores. |
| `ARCH-04` | Contrato de Fases (`35/35`) | Hechizos sin `SpellCombatProfile` (`Anticipation`, `Active`, `Recovery`, `AnimationKey`, `Counterplay`). |
| `ARCH-05` | Animación Dinámica (`#36`) | Tween/mutación de `Motor6D.C0`; exige `RunService.PreSimulation` + `.Transform` + `Enum.AnimationPriority`. |

---

## Capa 2 — Matriz Conductual y de Interacciones Cruzadas (`tests/luau/*.spec.luau` en Lune)
Todo sistema nuevo agrega pruebas puras deterministas en Lune cubriendo **estados cruzados**:

| Interacción | Caso Positivo (DEBE pasar) | Caso Negativo (NO DEBE pasar) |
|---|---|---|
| `Lobby × Combate` | Clic `ENTER ARENA` oculta Lobby y activa HUD + ContextBar + Dock. | Pulsar `1..5`, `M1`, `Q`, `R`, `C` en Lobby **NO** gasta maná ni emite `CastSpellRequest`. |
| `Modal × Hotkeys` | Abrir Grimorio/Forja/Altar/Keys cierra cualquier otro modal (`ModalKit` exclusivo). | Pulsar `1..5`/`M1` o hacer click en el panel **NO** castea ni cierra el modal por click-through (`#27`). |
| `Muerto × Recursos` | Al morir (`Health <= 0`), barra fija `0 / Max` y Respawn restaura `Max / Max`. | Estando muerto **NO** regenera maná ni permite `Cast`/`M1`/`Evasive` (`#28`). |
| `CD Activo × MasterySync` | Ganar XP sube nivel/rango en Grimorio y sincroniza progreso. | `MasteryStateSync` **NO** reinicia el cooldown visual ni borra un loadout Mix-and-Match (`#33`). |
| `Combate × ReturnMenu` | En `SAFEZONE` el botón `MENU` retorna limpio al Lobby. | En `IN COMBAT` el botón `MENU` se bloquea y **NO** saca al jugador de la arena. |
| `Stun × Evasive/Expiración` | Pulsar `R` limpia `Stun` + tinte y da `0.45 s` i-frames. | Bajo `Stun` **NO** castea `1..5`; al expirar con `100%` maná el tinte **NO** queda pegado (`#31`). |
| `Fases × Animación/VFX` | Cada hechizo recorre `Anticipation → Active → Recovery` sincronizado con clip/curva y 4 fases de audio. | Ningún hechizo se lanza en postura rígida de 1 fotograma ni se interrumpe si `Interruptible = false`. |

---

## Capa 3 — Verificación Visual y Geométrica Automatizada (`tools/qa_play_solo_matrix.lua` en Studio MCP)
Se ejecuta en **Play Solo real** tras `rojo build` y falla si cualquiera de estos invariantes se rompe:
1. **Bootstrap:** `LoadingScreen` desaparece en `< 3.5 s` (incluso si falta un remoto secundario) con `0` errores en consola.
2. **Cero Solapamientos (`AABB`):** Calcula `AbsolutePosition` + `AbsoluteSize` de `HUDView`, `EconomyDockView`, `ArenaContextBar`, `SurgeBoonBar` y `LoadoutPresetBar` → exige `0` intersecciones en `1920×1080`, `1280×720` y móvil `844×390`.
3. **TopBar Clearance (`#24`):** Todo elemento Top-Left / Top-Center cumple `AbsolutePosition.Y >= 56`.
4. **Legibilidad y Recorte:** Ningún `TextLabel` clave tiene `TextFits == false`; el medallón elemental tiene `ClipsDescendants == false` para no cortar sus puntas doradas; toda imagen custom cargada reporta `IsLoaded == true`.
5. **Evidencia Visual (`screen_capture`):** Captura obligatoria de **(a) Lobby**, **(b) HUD Health/Mana + Hotbar en Arena**, **(c) Casteo en medio de `Active` mostrando animación + VFX**, **(d) Grimorio abierto**.

---

## Capa 4 — Pruebas de Regresión End-to-End (Flujo Real del Jugador en Play Solo)
Ejecutadas por el agente antes del `push` con evidencia literal de consola:
- Secuencia completa: `Play → Loading dismiss (<3.5s) → Lobby (intentar castear 1: bloqueado) → ENTER ARENA → Cast 1 + M1 + Dash + Slide + Guard + Evasive (verificar delta de joints > 0 en múltiples frames + VFX + barra HP/Mana formato "X / Y") → Abrir Grimorio (intentar castear 1: bloqueado) → Equipar Mix-and-Match → Castear (verificar CD intacto) → Retorno a Lobby bloqueado en combate y permitido en SAFEZONE`.
