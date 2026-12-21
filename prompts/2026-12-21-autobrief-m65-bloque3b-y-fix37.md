# Autobrief — M6.5 Bloque 3B Unificado + Addendum Fix Error #37 (2026-12-21)

<rol>
Ingeniero Senior Roblox Luau (`--!strict`), Diseñador de Sistemas UI Magitec y Especialista en Animación/Combate R15 + QA Studio MCP para MAGEIA REALMS.
</rol>

<contexto>
- Proyecto: Mageia Realms (`origin/main` en `e517a78`)
- Rama activa: `feat/m65-bloque3b-guardrails-hud-animaciones-qa`
- Archivos leídos: `AGENTS.md`, `prompts/2026-12-21-m65-bloque3b-guardrails-hud-animaciones-qa.md`, `contexto-agentes/bitacora-agentes/2026-12-19-043-antigravity-m65-bloque3a-fix33-ias-lobby-grimorio-dock-audio.md`, `kb/wiki/errores-conocidos.md` (`#1..#37`), `docs/QA_TESTING_MATRIX.md`, `tools/qa_play_solo_matrix.lua`, `auditor.py` (`ARCH-01..05`), `tests/test_arch_guardrails.py`, `tests/test_req_m1_hud.py`, `tests/test_req_m4_combat_hud.py`, `tests/test_req_m5_economy.py`, `tests/test_req_m6_catalog.py`, `public/assets/aistudio/image_9c7095ac.png`.
- Instancias del DataModel: `ReplicatedStorage`, `StarterPlayerScripts`, `PlayerGui` (`MageiaRealmsHUD`, `MageiaLoadingScreen`), `Workspace`, `Lighting`.
</contexto>

<objetivo>
Llevar `python main.py --check-arch` de `0/5` ROJO a `5/5 [PASS]` VERDE ejecutando en orden estricto:
(1) Bootstrap blindado anti-hang (`ARCH-01`, Error `#35`) + suite Lune `tests/luau/m65_interactions.spec.luau` (7 interacciones + Error `#37`);
(2) `MagitecKit.luau` + Tipografía Arcana (`ARCH-02`, `ARCH-03`) + HUD Health/Mana 1:1 Compuesto 3 Partes (`ElementMedallion` + 2 barras apiladas `"562 / 720"` / `"320 / 500"`, End-Caps `ScaleType.Fit`) + Rediseño Lobby/Grimorio doble página sin `addDiamond` + **Fix Error `#37`** (`GRIMOIRE/ALTAR/SHOP/QUESTS/KEYS` y `5/5` slots siempre `Visible = true` al pulsar `F` o estar en combate);
(3) `SpellCombatProfile.luau` (`35/35`, `ARCH-04`) + `CharacterAnimationController.luau` en `RunService.PreSimulation` sobre `Motor6D.Transform` + `Enum.AnimationPriority` (`ARCH-05`, Error `#36`) sincronizado con VFX y Audio 4 fases;
(4) QA Play Solo 4 Capas con `tools/qa_play_solo_matrix.lua` (`0 FAIL`) + capturas verificadas + publish `v5`.
</objetivo>

<entregables>
1. Paso 1: `LoadingScreen.luau` (failsafe `task.delay(3.5)`), `Init.client.luau` (`safeInit` con `pcall` + timeouts), timeouts numéricos en los 7 controladores cliente y `tests/luau/m65_interactions.spec.luau` (incluyendo regresión Error `#37`).
2. Paso 2: `src/Shared/UITheme.luau` (`FontDisplay` arcana `Fondamento.json` / `Cinzel.json`), `src/Shared/UI/MagitecKit.luau`, migración `ARCH-02` de vistas cliente (0 `Instance.new("UICorner"|"UIStroke"|"UIGradient")` fuera de kits y 0 `ModalKit.addDiamond`), `HUDView.luau` + `ResourceBar.luau` 1:1 con `image_9c7095ac.png` (+ sprites PNG 2D en `assets_src/exports/`), `LobbyMenuView.luau` + `GrimoireBodyView.luau` + `GrimoireRankStyle.luau` rediseñados, y `EconomyDockView.luau` + `InputController.luau` cumpliendo **Fix Error `#37`**.
3. Paso 3: `src/Shared/SpellCombatProfile.luau` (`35/35`), `src/Client/CharacterAnimationController.luau` (`PreSimulation` + `.Transform` 3 tramos + locomoción + `AnimationPriority`), sincronización con `InputController`, `CombatDepthController`, `MobilityController`, `VFXController` y `AudioController`.
4. Paso 4: `tools/qa_play_solo_matrix.lua` actualizado con `MageiaRealmsHUD` + regresión `#37` + delta `.Transform` en Play Solo (`0 FAIL`), capturas en `assets_src/exports/`, publish `v5` y bitácora `044`.
</entregables>

<restricciones>
- MUST: `--!strict`, `<= 220` lín./archivo, `<= 30` lín./función, `<= 4` parámetros, sin `if cond then a else b` inline, `.Destroying` limpio.
- MUST: Preservar 100% inmutables los `93` tests Python (`ADR-004`).
- MUST: En `EconomyDockView.setCombatMode` jamás ocultar ningún botón (`GRIMOIRE`, `ALTAR`, `SHOP`, `QUESTS`, `KEYS` siempre `Visible = true` — Fix `#37`).
- MUST NOT: Usar `ScaleType.Slice` en End-Caps ornamentales, `ClipsDescendants = true` en `ElementMedallion`, `WaitForChild` sin timeout en `src/Client/`, `ModalKit.addDiamond`, `BuilderSans` en `FontDisplay` ni mutar `Motor6D.C0`.
</restricciones>

<criterios_aceptacion>
1. `python main.py --check` (`4/4 PASS`), `python main.py --check-arch` (`5/5 PASS`), `python main.py --test` (`93/93 OK`).
2. `stylua --check src/ tests/luau/` (`0`), `selene src/` (`0/0/0`), `lune` (`100% PASS` en los 7 specs), `rojo build` (`EXIT 0`).
3. `tools/qa_play_solo_matrix.lua` en Play Solo real → `0 FAIL` + capturas verificadas.
</criterios_aceptacion>

<incertidumbre>
- En Roblox, `rbxasset://fonts/families/Fondamento.json` y `Merriweather.json` están integradas nativamente en el motor (`BuilderSans`/`Fondamento`/`GrenzeGotisch`/`Merriweather`/`Antique`); verificaremos en Play Solo real que `TextFits == true` y que la fuente arcana renderiza nítida sin fallback vacío.
</incertidumbre>
