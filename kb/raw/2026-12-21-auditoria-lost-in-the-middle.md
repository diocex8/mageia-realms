# Auditoría Empírica "Lost in the Middle" — Cumplimiento de Reglas por Posición (`2026-12-21`)

- **Comando reproducible:** `python3 main.py --check-rules` (`tools/audit_middle_rules.py`)
- **Tests unitarios de detectores:** `tests/test_middle_rules_compliance.py` (`99/99 OK` en `python3 main.py --test`)
- **Alcance:** 23 reglas reales extraídas de 5 documentos (`AGENTS.md`, `docs/ART_DIRECTION.md`, `docs/UI_UX_GUIDE.md`, `docs/VFX_ANIMATION_GUIDE.md`, `docs/AI_CONCEPT_PROMPT_PROTOCOL.md`) verificadas contra archivos reales del repositorio (`src/Client/`, `src/Server/`, `src/Shared/`, `default.project.json`, `assets_src/`, `kb/`).

## 1. Resultado Empírico por Posición en el Documento (Curva U confirmada)

| Zona del `.md` | Reglas cumplidas | Cumplimiento | Conclusión |
|---|---:|---:|---|
| **INICIO (`0–25%`)** | **5 / 7** | **71.4%** | Cumplimiento alto (los 2 fallos son reglas nuevas de VFX de hoy aún pendientes de Bloque 3C). |
| **MEDIO (`26–75%`)** | **2 / 10** | **20.0%** | **Efecto "Lost in the Middle" confirmado:** 8 de 10 reglas enterradas en el medio fueron omitidas. |
| **FINAL (`76–100%`)** | **5 / 6** | **83.3%** | Cumplimiento alto (el único fallo es UI Sprite Atlas añadido hoy en `§6`). |

## 2. Resultado Empírico por Tipo de Regla (Causa Raíz y Solución Real)

| Mecanismo de exigencia | Reglas cumplidas | Cumplimiento |
|---|---:|---:|
| **Reglas con Gate ejecutable en código (`--check` / `--check-arch`)** | **5 / 5** | **100.0%** |
| **Reglas escritas solo como prosa `.md` (sin gate previo)** | **7 / 18** | **38.9%** |

## 3. Reglas del Medio que las IAs Omitieron (Evidencia Exacta)
1. `docs/ART_DIRECTION.md:81` (`35.8%`) → `default.project.json`: `Lighting.Sky` sin las 6 texturas `Skybox*`.
2. `docs/ART_DIRECTION.md:101` (`44.7%`) → `src/Server/ArenaDropSpawner.luau`: `ManaCrystal` rojo (`UITheme.HealthFill`) y `BillboardGui` con `UDim2.fromScale`.
3. `docs/ART_DIRECTION.md:115` (`50.9%`) → `src/Shared/AssetManifest.luau`: `Icons = 0/35` reales.
4. `docs/ART_DIRECTION.md:146` (`64.6%`) → `src/Shared/AssetManifest.luau`: `EconomyIcons = 0/5` reales.
5. `docs/UI_UX_GUIDE.md:79` (`55.2%`) → `src/Client/**/*.luau`: `0` referencias a `GuiService.SelectedObject` (soporte Gamepad olvidado por completo).
6. `docs/VFX_ANIMATION_GUIDE.md:34` (`35.1%`) → `src/Server/SpellDeliveryService.luau:199-205`: ejecuta `hitbox.queryModels` en frame 0 justo después de `Windup`.
7. `docs/VFX_ANIMATION_GUIDE.md:43` (`44.3%`) → `src/Client/VFXMeshLayers.luau:164-166`: proyectil fijo a `36 studs` / `0.55 s` sin `speed` ni `castId`.
8. `docs/VFX_ANIMATION_GUIDE.md:60` (`61.9%`) → `src/Client/VFXMeshLayers.luau`: clona y destruye instancias por casteo en lugar de reciclarlas.

## 4. Antídoto Adoptado en `Mageia Realms`
- **Ninguna regla crítica puede vivir solo en prosa en el medio de un `.md`:** toda restricción importante se convierte en detector automático en `python main.py --check-rules` + `tests/test_middle_rules_compliance.py`.
- En prompts futuros a Antigravity / otros agentes, exigir `python main.py --check-rules` junto a `--check` y `--check-arch`.
