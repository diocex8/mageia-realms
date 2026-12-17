# Entrada 007 — F0.5 Hardening: Auditor Blindado, Contratos Luau y Seguridad de Remotes

- **Agente:** OpenCode · **Fecha:** 2026-12-17 · **Rama:** `fix/f05-hardening-auditor-contratos`
- **Autobrief:** `prompts/2026-12-17-f05-hardening.md`

## 1. Qué cambió
- **TDD:** tests ampliados de 13 a **26**. Salida ROJA confirmada antes del fix: `ImportError: cannot import name 'auditar_paridad_catalogos'`. Gate real también en rojo (`3 de 4 gates FALLIDOS`) antes de tocar los contratos.
- **`auditor.py`:** parser de bloques con pila real (`function/if/for/while/do` vs `end`, con `for...do` contando **un** bloque); revisión de **todos** los `OnServerEvent:Connect`; exigencia de `typeof`/validador, anti-`NaN`, magnitud finita y rate-limit; detección de `Color3.*`/`Font.*`/`Enum.Font.*`, `UDim2.fromOffset` en `Client/UI`, falta de `.Destroying`; nombres críticos solo en declaraciones `local ... =` (comentarios y strings ignorados).
- **`auditar_paridad_catalogos`:** comprueba `table.freeze` en los 4 catálogos Shared y que cada hechizo tenga elemento (`UITheme`/`ElementVFXProfile`) e icono (`AssetManifest`).
- **`main.py`:** `_cargar_hechizos(ruta)` lee el `Id` real; paridad integrada al Sub-test 1; `--json` devuelve exit `1` si falla cualquier gate.
- **Contratos Luau:** `Types.luau` con `DeliveryKind`, `StatusSpec`, campos completos de `SpellDef` y payloads de los 4 remotes (`clientTimestamp`, `castId`); `SpellDefinitions.luau` tipado y congelado; `UITheme.luau` con `Font.fromEnum(BuilderSans)`, 3 niveles, tokens `BackgroundDeep`/`SecondaryGlow` y `table.freeze`; `UIAnimator.luau` en inglés, sin `Back`, con `SelectionGained/Lost`, color de borde restaurado, `cleanup()` en `.Destroying` y `animateCooldownSweep` corregido; `ElementVFXProfile`/`AssetManifest` congelados; `Water` retirado temporalmente (Fire y Lightning 100% en paridad).
- **Seguridad:** `SpellRequestService.connect` valida `typeof`, anti-`NaN`, `math.huge`, `Vector3.zero` (magnitud `< 1e-4`), `clientTimestamp` finito, rate-limit 12 req/s por `UserId`, limpieza en `PlayerRemoving` y `script.Destroying`. `Init.client.luau` renombrado a `MageiaRealmsHUD` y sin casteo inválido.
- **Tooling:** `default.project.json` con `$ignoreUnknownInstances: true` en `Remotes`, `Assets`, `VFX` e `Icons`.
- **Docs:** conteos 36 guías / 39 skills, link roto corregido, `clientTimestamp` unificado y fuentes inválidas reemplazadas por `BuilderSans`.

## 2. Por qué (ODD) y alternativas descartadas
- El gate anterior daba `4/4 PASS` con fallas críticas (AUD-01..06). Se definió primero el output observable (tests rojos) y luego se implementó.
- Se descartó relajar tests: la prueba del segundo handler y la de `for..do` se reforzaron; el bug del parser se corrigió en código.
- Se retiró `Water` en vez de rellenar 5 hechizos falsos: mantiene paridad estricta y no inventa contenido fuera de contrato.

## 3. Trade-offs
- El auditor ahora es más estricto: rechaza código que antes pasaba. Eso es intencional (ADR-004: política de rehacer).
- `UIAnimator` expone `cleanup()` y un callback de click opcional; M1 deberá pasar el SFX real desde la vista.
- ADR-004 sigue como Propuesta: se aplicó su §5 por instrucción directa, sin cambiar su estado sin confirmación del Dueño.

## 4. Verificación ejecutada (salida real)
| Comando | Resultado |
|---|---|
| `python main.py --test` | `Ran 26 tests in 0.064s` · `OK` · exit 0 |
| `python main.py --check` | 4/4 `[PASS]` · `TODO VERDE (0 errores)` · exit 0 |
| `python main.py --json` | último gate `"ok": true` · `JSON_EXIT=0` |
| `python tools/sync_roblox_docs.py --verify` | `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md` |
| `json.load` de `default.project.json` y `package.json` | `JSON configs OK` |

## 5. Dudas abiertas
- Dirección de arte y mapa: siguen pendientes del Dueño (no se decidieron).
- Rokit/Rojo no instalados: no se ejecutó `rojo build` ni `selene`; la validación visual en Studio queda para el siguiente paso.
- AUD-07/08/10/11/12/14 quedan registrados en `kb/raw/2026-12-17-auditoria-arquitectura-f0.md` para fases posteriores.
