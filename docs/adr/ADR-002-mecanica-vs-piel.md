# ADR-002 — Desacoplamiento Mecánica vs. Identidad Visual

- **Estado:** Aceptada · **Fecha:** 2026-12-17 · **Autor:** OpenCode · **Decide:** Dueño

## Contexto
El dueño quiere replicar primero las mecánicas de *Elemental Battlegrounds* y después guiar el juego hacia un arte propio. Si los colores, fuentes, SFX y partículas se escriben dentro de `CombatService`, cambiar el estilo obligaría a reescribir el motor.

## Decisión
- El combate solo conoce identificadores semánticos (`SpellId`, `ElementId`).
- Colores y tipografías → `src/Shared/UITheme.luau`.
- Perfiles visuales/sonoros de las 4 fases → `src/Shared/ElementVFXProfile.luau`.
- IDs de assets externos → `src/Shared/AssetManifest.luau`.
- El Sub-test 3 falla si aparece `Color3.fromRGB` o `Enum.Font.` fuera de los archivos de tokens.

## Alternativas descartadas
1. **Temas por archivo de vista:** duplicación y drift entre pantallas.
2. **Generar pantallas completas en ForgeGUI:** estáticas, no escalan y gastan créditos.

## Consecuencias
- Positivo: la Etapa B es un cambio de tokens, no una refactorización del combate.
- Costo: disciplina de no hardcodear valores; el gate lo hace cumplir.
