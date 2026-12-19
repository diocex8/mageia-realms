---
id: M4
titulo: "Profundidad de Combate (M1, Evasive, Soft-Lock, Slide), Balance Real (TTK/±10%) e Integración HUD Esculpido v1.1"
estado: backlog
depende_de: ["M3"]
---

# M4 — Profundidad de Combate, Balance Real (`TTK`/`±10%`) y HUD Esculpido v1.1 en Studio

> **Regla `AGENTS.md §5.5`:** Al abrir M4, verificar que ningún sistema de combate/UI acordado en `docs/GDD.md §2` o `docs/ART_DIRECTION.md §5.2–5.3` quede fuera antes de generar `docs/specs/m4-*.md` y sus tests ADR-004.

## Entregables Código (`src/` — OpenCode)
- [ ] **Combate completo *Arcane Flow*:** *Basic Magic M1* (combo ligero de 3 tiempos), *Arcane Break* (Evasive anti-combo infinito con cooldown), *Mana-Step* aéreo (1 carga recargable al tocar suelo) + *Slide* por pendientes y respawn rápido `<= 2.5 s`.
- [ ] **Apuntado y controles (`ADR-005`):** *Free-Aim + Soft-Lock opcional* (PC mira libre + asistencia angular acotada en móvil/gamepad) y remapeo de teclas personalizable (IAS) bloqueando teclas reservadas y duplicados.
- [ ] **Balance verificable (`TTK` / DPS / techo `±10%`) + Dojo de Práctica (`IDEA-108`):** simulador/test automatizado de DPS, coste de maná y Time-to-Kill sobre `SpellDefinitions.luau`, **DPS Training Dummies** autoritativos con indicador de ventana `Stun` y toggle opcional de **visualizador semitransparente de Hitboxes** para QA y jugadores en el Dojo.
- [ ] **Juice de Impacto (`IDEA-104`):** micro-flash *Impact Frame* (`ColorCorrectionEffect` por `0.05 s`) en Ultimates/reacciones críticas + marcas/cráteres temporales alineados a la normal del raycast.
- [ ] **Integración real del HUD Esculpido v1.1 y Pantalla de Carga en Studio (`AssetManifest.luau`):** conectar los IDs subidos a Creator Dashboard de `relic_bar_frame_9slice.png` (`Rect.new(142, 84, 882, 172)`), `relic_bar_divider_tick.png` (`Scale 0.25/0.50/0.75`), `relic_crest_medallion.png`, `relic_slot_frame.png` (`Rect.new(134, 134, 378, 378)`) y `LoadingScreen.luau` (`Astrolabe Awakening` en `ReplicatedFirst`) reemplazando la UI estructural de M1.

## Dependencia previa del Dueño (no bloquea combate/balance)
- [ ] Subir los 6 PNGs aprobados de `assets_src/exports/` a Roblox Creator Dashboard para registrar los `rbxassetid://` reales en `AssetManifest.luau`.

## Criterio de Listo
- Gate completo (`stylua`, `selene`, `lune`, `main.py --check`, `main.py --test`, `rojo build`), 0 combos infinitos, DPS/TTK dentro de `±10%`, y capturas Studio MCP mostrando el **HUD Esculpido v1.1** y **`Astrolabe Awakening`** con `OVERLAPS = 0` y consola `null`.
