# Autobrief: M8C — Libro Vivo Grimorio Dibujado a Mano (Hojas Reales + Surco Central) y Contraste de Logos

```xml
<rol>
Lead UI/UX Systems Architect Roblox & Technical Illustrator (Nano Banana hand-drawn assets, Open Cloud RGBA pipeline, Luau --!strict).
</rol>

<contexto>
- Tarea/origen: Feedback visual del Dueño sobre M8A/M8B (`v47`): "Quisiera que el libro las habilidades esten en hojas, no en un plano gris, eso no parece un libro, y cuadra bien los iconos y logos por si a caso, tambien ve que los colores de los logos no tengan contraste con el fondo ya que arcane grimoire se ve feo, y quisiera que se vea dibujado a mano todo lo que es el fondo, las hojas, y se note la marca en el medio de un libro con paginas y hojas, reales".
- Rama activa: `feat/m8c-handdrawn-grimoire-and-logo-contrast` (desde `main` `779dbea`)
- Contratos a preservar: `REQ-M6-07` (`GrimoireModal`), `ARCH-02`, `Error #59` (sin `UIGradient` oscuro en `TextLabel`), `Error #60` (espejo `SSS.Server`/`SPS.Client`).
</contexto>

<objetivo>
Sustituir el plano rectangular gris de `GrimoireModal` por una ilustración cenital **dibujada a mano** de un grimorio mágico antiguo abierto con **pilas reales de hojas**, **dos páginas crema-marfil cálidas**, **surco/costura central nítida** y **hoja suelta animada al cambiar página (`I..VII`)**, con todo el texto/habilidades/maestrías escritos en tinta sobre el papel, iconos perfectamente cuadrados `1:1`, nuevo wordmark `ARCANE GRIMOIRE` luminoso de alto contraste y halo de legibilidad para `FUSION ALTAR`/`RUNE FORGE` + despeje del logo del Lobby frente al TopBar nativo de Roblox.
</objetivo>

<entregables>
1. 3 ilustraciones PNG generadas vía `image-generator` y recortadas con chroma-key limpio + despill en `assets_src/blender/scripts/process_m8c_handdrawn_grimoire.py`:
   - `assets_src/exports/ui/GrimoireOpenBook_HandDrawn.png` (`1024×680`, RGBA)
   - `assets_src/exports/ui/GrimoireTurningLeaf_HandDrawn.png` (`512×680`, RGBA)
   - `assets_src/exports/branding/wordmark_grimoire_handdrawn.png` (`1024×256`, RGBA)
   - `assets_src/exports/ui/contact_sheet_m8c_handdrawn.png` (auditado sobre fondo oscuro y claro)
2. 3 nuevos `rbxassetid://` subidos a Open Cloud (`AssetType = Image`, `moderationState = Approved`) en `GrimoireElementThemes.luau` y `AssetManifest.luau`.
3. `src/Shared/UITheme.luau` (tokens tinta/pergamino), `src/Shared/UI/ModalHeaderTitle.luau` (halo de contraste), `src/Client/UI/GrimoireModal.luau`, `GrimoireSpreadLeft.luau`, `GrimoireBodyView.luau`, `GrimoireRankStyle.luau`, `LoadoutPresetBar.luau`, `LobbyMenuView.luau`.
4. `tests/luau/m8_living_grimoire.spec.luau` actualizado + `4` capturas reales Play Solo en `assets_src/exports/qa_m8c_handdrawn_grimoire/`.
</entregables>

<restricciones>
- MUST: 0 ediciones en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` con `--!strict`, `<= 220` lín., funciones `<= 30` lín., `<= 4` params, `.Destroying`, `0` `Color3` literal fuera de `UITheme.luau`.
- MUST: Preservar símbolos obligatorios `REQ-M6-07` y `ARCH-02`.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `Surface` 100% transparente sobre ilustración de libro abierto dibujado a mano, tinta sepia oscura (`InkDark`/`InkMuted`) sobre pergamino crema (`ParchmentWarm`), iconos cuadrados `1:1` (`UIAspectRatioConstraint`), logo `ARCANE GRIMOIRE` dorado luminoso con contorno oscuro fino.
- ANTI-PATRÓN: Caja rectangular gris/negra plana con paneles oscuros flotando encima, letras de piedra negra invisibles sobre fondo oscuro o iconos deformados.
</ejemplo_contraste>

<criterios_aceptacion>
1. `stylua --check`, `selene src`, `--check` (`4/4`), `--check-arch` (`8/8`), `--check-rules` (`23/23`), `--check-assets` (`163/163`), `--test` (`99/99`), `lune` (`15/15`), `rojo build` -> EXIT 0.
2. 4 capturas Play Solo inspeccionadas con `read_file` + `0` errores Lua + `save_place()`.
3. Merge `--no-ff` a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- Ajustar márgenes internos exactos de `LeftPage`/`RightPage` después de ver la proporción real de las hojas en el PNG generado para que ningún texto pise el surco central ni las pilas de papel laterales.
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25, bitácora `058`, `Mageia Realms Dev v49`):
- 3 ilustraciones PNG dibujadas a mano (chroma `#00FF00` + despill limpio + contact sheet verificado) subidas a Open Cloud `3/3 Approved`: `GrimoireOpenBook_HandDrawn` (`105744620914573`), `GrimoireTurningLeaf_HandDrawn` (`122330775158903`), `Wordmark_ArcaneGrimoire_HandDrawn` (`97073772075228`).
- `GrimoireModal` (`218` lín.) sin plano gris, `GrimoireSpreadLeft` (`208` lín.) tinta sepia + iconos `1:1`, `GrimoireBodyView` (`189` lín.), `GrimoireRankStyle` (`211` lín.) con volteo de hoja real, `LoadoutPresetBar`, `ModalHeaderTitle` (`52` lín., `HeaderBackGlow`), `LobbyMenuView` (`214` lín., despeje TopBar).
- Gates: `stylua --check` 0 · `selene` 0/0/0 · `--check` `4/4` · `--check-arch` `8/8` · `--check-rules` `23/23` · `--check-assets` `163/163` · `--test` `99/99` · `lune` `15/15` · `rojo build` 0.
- Play Solo QA: `0` errores Lua, `0` warnings `ContentId`, `4` capturas en `assets_src/exports/qa_m8c_handdrawn_grimoire/`, `save_place()` → `version: 49`.
</resultado_real>
