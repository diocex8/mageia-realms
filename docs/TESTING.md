# 🧪 Sistema de Testing y Auditoría en 4 Capas (`Mageia Realms` v2.0)

> **Constitución operativa detallada:** ver `docs/QA_TESTING_MATRIX.md`.
> **Regla de oro:** Ningún feature de UI, combate, animación o progresión se cierra sin pasar **los 4 niveles** (positivos, negativos, geometría real y flujo Play Solo).

---

## 1. Capa 1 — Gate Estático + Guardrails en Código (`python main.py`)

### A. Los 3 Sub-tests Base (`python main.py --check`)
1. **Sub-test 1 (Contratos `--!strict` + paridad):** 100% archivos en `src/` inician con `--!strict`; catálogos compartidos congelados con `table.freeze`; paridad `35` hechizos × `7` elementos entre `SpellDefinitions`, `UITheme`, `ElementVFXProfile` y `AssetManifest`.
2. **Sub-test 2 (Seguridad Anti-Exploit):** prohíbe `:InvokeClient(`; exige `typeof()`/validador, anti-`NaN`, `Magnitude` y rate-limit por `UserId` en todo `OnServerEvent`; prohíbe `TweenService:Create`/`:Emit(` en `src/Server/`.
3. **Sub-test 3 (Legibilidad y Anti-UI):** máximo `220` lín./archivo, `30` lín./función, `4` parámetros; prohíbe `Color3.*`/`Font.*`/`Enum.Font.*` fuera de `UITheme`/`ElementVFXProfile`, `UDim2.fromOffset` en `Client/UI`, nombres basura y conexiones/tweens sin `.Destroying`.

### B. Guardrails Arquitectónicos en Código (`python main.py --check-arch` + `tests/test_arch_guardrails.py`)
Mueve las reglas de `.md` a contratos ejecutables:
- **`ARCH-01` (Bootstrap Anti-Hang `#35`):** prohíbe `WaitForChild` sin timeout numérico en `src/Client/`, exige `pcall()` en `Init.client.luau` y failsafe `task.delay` en `LoadingScreen.luau`.
- **`ARCH-02` (Design System Lock):** prohíbe `Instance.new("UICorner"|"UIStroke"|"UIGradient")` y `ModalKit.addDiamond` fuera de `MagitecKit`/`ModalKit`/`RelicSkinDecorator`.
- **`ARCH-03` (Tipografía Arcana):** prohíbe `BuilderSans` en `UITheme.FontDisplay` (exige fuente arcana como `Cinzel`/`Fondamento`).
- **`ARCH-04` (Contrato de Fases `35/35`):** exige `src/Shared/SpellCombatProfile.luau` congelado con `Anticipation`, `Active`, `Recovery`, `AnimationKey` y `Counterplay`.
- **`ARCH-05` (Animación Dinámica `#36`):** prohíbe tween/mutación de `Motor6D.C0` y exige `RunService.PreSimulation` + `.Transform` + `Enum.AnimationPriority`.

---

## 2. Capa 2 — Tests Unitarios e Interacciones Cruzadas (`python main.py --test` + `lune`)
- **Python (`93+` tests):** aceptación `REQ-M1..M6` + `test_subtests_roblox.py` + `test_arch_guardrails.py`.
- **Lune (`tests/luau/*.spec.luau`):** matemáticas puras de M1–M6 + **`m65_interactions.spec.luau`** (positivos y negativos: `Lobby×Combate`, `Modal×Hotkeys`, `Muerto×Recursos`, `CD×MasterySync`, `InCombat×ReturnMenu`, `Guard F × Botones HUD (#37)`, `Stun×Expiración`, `Fases×Counterplay`).

---

## 3. Capas 3 y 4 — Verificación Visual, Geométrica y End-to-End en Play Solo (`tools/qa_play_solo_matrix.lua`)
Ejecutado vía Studio MCP antes de cada merge/publish:
- **Bootstrap:** `LoadingScreen` cerrado en `< 3.5 s`, `19/19` remotos, `0` `RemoteFunction`, `0` errores consola.
- **Geometría (`AABB`):** `0` solapamientos en `1920×1080`, `1280×720` y móvil `844×390`; `TopBar >= 54 px`; `MedallionUnclipped`; `TextFits == true`; `5/5` botones del dock visibles tras pulsar `F` (`#37`).
- **Combate y Red:** spam de teclas `1..5`, payloads `NaN`/`math.huge`, latencia `200 ms`, desconexión `PlayerRemoving` y verificación de variación real de `Motor6D.Transform` + sincronía visual del proyectil.
