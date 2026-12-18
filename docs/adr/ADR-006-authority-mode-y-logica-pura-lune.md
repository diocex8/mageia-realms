# ADR-006 — `AuthorityMode = Automatic` (Server-Authoritative por Remotes) y Capa `src/Shared/Logic/` para Lune

- **Estado:** Aceptada · **Fecha:** 2026-12-17 · **Autor:** Arquitecto / Orquestador · **Responde a:** Entrada `010` y `012` (OpenCode)

## Contexto
Al conectar Roblox Studio MCP y verificar `build.rbxlx` (`entrada 010`), OpenCode detectó que `workspace.AuthorityMode` está en `Enum.AuthorityMode.Automatic` y consultó dos decisiones antes de iniciar `M1`:
1. Si activar el **Server Authority** nativo del motor de Roblox (que impone `StreamingEnabled`, señales `Deferred` y rollback físico de personaje) o mantener nuestra arquitectura Server-Authoritative clásica por `RemoteEvents` validados.
2. Si confirmar la creación de `src/Shared/Logic/ScreenScaleMath.luau` para pruebas en Lune.

## Decisión
1. **Mantener `workspace.AuthorityMode = Enum.AuthorityMode.Automatic`:**
   - Toda autoridad de combate, maná, cooldowns, hitboxes (`OverlapParams`/`RaycastParams`), estados (`Burn`/`Stun`/`Freeze`), límites de desplazamiento de Dash/Teleport y economía (`Esencias`/`Runas`) corre en `src/Server/*` mediante `RemoteEvents` estrictamente validados (`Sub-test 2`).
   - El cliente conserva respuesta inmediata de movimiento aéreo/cinético (`Arcane Flow`) y renderizado VFX/UI en 4 fases.
   - Adoptamos **Input Action System (IAS)** (`ADR-005`) sin activar el modo beta de rollback físico del motor.
2. **Confirmar la capa `src/Shared/Logic/*.luau` (Luau puro testeable en Lune):**
   - Toda regla matemática o de negocio determinista (escalado UI `ScreenScaleMath`, cálculos de maná/cooldowns/Diminishing Returns, fórmulas de forja de Runas y validación de payloads) vive en módulos puros dentro de `src/Shared/Logic/` sin dependencias de `game:GetService(...)`.
   - Esto permite ejecutar pruebas unitarias reales en `Lune` (`tests/luau/*.spec.luau`) en `< 1 segundo` y en CI sin abrir Studio.

## Alternativas descartadas
1. **Activar Server Authority nativo del motor desde M1:** introduce complejidad de predicción/rollback de física (`BindToSimulation`) y restricciones de `StreamingEnabled` antes de validar el vertical slice de combate mágico, con alto riesgo de latencia percibida en movimiento aéreo.
2. **No usar `src/Shared/Logic/` y mezclar matemática con `game:GetService`:** impediría correr pruebas reales de lógica Luau en Lune, dejándonos solo con auditoría estática en Python.

## Consecuencias
- **Positivo:** M1–M3 avanzan con riesgo técnico mínimo, movimiento mágico fluido y tests reales ejecutables en Lune.
- **Costo:** El servidor deberá incluir validación explícita de velocidad/distancia máxima en habilidades de movilidad (`Dash`/`Blink`) en `M2`/`M3` para prevenir exploits de teletransporte.
