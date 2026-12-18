# ADR-001 — Autoridad Híbrida: Rojo (`src/`) vs. Roblox Studio MCP

- **Estado:** Aceptada · **Fecha:** 2026-12-17 · **Autor:** OpenCode · **Decide:** Dueño (plan F0)

## Contexto
Rojo sincroniza archivos del repositorio al `DataModel`; el MCP nativo de Studio permite editar instancias en vivo. Sin una regla clara, ambos pueden sobrescribirse: un script creado en Studio desaparece en el próximo `rojo sync`.

## Decisión
- `src/Shared`, `src/Server`, `src/Client` (vía `default.project.json`) son la **única fuente de verdad del código Luau**.
- El MCP de Studio es dueño del ensamblaje espacial y sensorial: `Workspace`, `Lighting`, `SoundService`, `ReplicatedStorage/Assets/VFX`.
- **Regla de oro operativa:** OpenCode edita código Luau **solo en `src/`** y sincroniza con `rojo serve` / `rojo build`. El MCP de Studio se usa **solo** para construir/ajustar `Workspace` (mapas, zonas), `Lighting` (`Atmosphere`, `Bloom`, `Blur`), `SoundService`, prefabs en `ReplicatedStorage/Assets/VFX` (protegidos con `"$ignoreUnknownInstances": true`), ejecutar `start_stop_play`, leer `get_console_output` y tomar `screen_capture` para verificar UI/efectos. **Prohibido editar scripts vía MCP.**
- Todo cambio visual o de prefab en Studio se documenta en `src/Shared/AssetManifest.luau`.

## Alternativas descartadas
1. **Solo Studio MCP:** sin Git granular, sin tests ni CI; un `.rbxl` binario difícil de revisar por diffs.
2. **Solo Rojo sin MCP:** imposible ajustar iluminación, mapas y prefabs de partículas con feedback visual inmediato.

## Consecuencias
- Positivo: historial limpio, gate automático y verificación visual disponible.
- Costo: disciplina de no editar scripts dentro de Studio; se vigila con el Sub-test 2 y la revisión de bitácora.
