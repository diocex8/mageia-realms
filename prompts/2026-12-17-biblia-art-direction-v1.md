# Autobrief — Biblia de Dirección de Arte v1.0 (`docs/ART_DIRECTION.md`) y Sincronización `docs/GDD.md` v1.1

```xml
<rol>
Director de Arte Técnico y Arquitecto de Proyecto de MAGEIA REALMS (Roblox Studio, Blender, ForgeGUI Style Lock, UI/UX anti-genérica).
</rol>

<contexto>
- Origen: El Dueño ya entregó el prompt de M1 a OpenCode (batuta activa en OpenCode / entrada 015 reservada para M1) y respondió las preguntas de Dirección de Arte para convertir `docs/ART_DIRECTION.md` en una Biblia de Arte única y con esencia propia.
- Referencias aprobadas por el Dueño: Tate no Yuusha, SAO (worldbuilding/zonas), Sekiro (combate preciso y legible), Elden Ring (variedad no lineal de builds/stats), Hollow Knight (arte puro e inconfundible), Hunter x Hunter (sistema de poder expresivo por usuario), Black Myth: Wukong (UI limpia y ordenada), Solo Leveling (variedad de poderes), Sol's RNG (solo composición de auras/vistas, NO gameplay simulador), Hades (iconos pintados a mano con relieve).
- Anti-referencias explícitas: Untitled MMA / UI de IA genérica, mapas sobrecargados sin guía visual, tutoriales largos, sobrecarga de botones/neón barato/RGB sin sentido, UI de simulador infantil, VFX cegador que arruina el gameplay.
- Decisiones clave del Dueño: firma híbrida (círculos mágicos evolutivos + chispas de Esencia), ciclo dinámico día/tarde/noche con eventos de mundo (`Blood Moon`), 20% Magitec en contraste geográfico natural (Antigua Celestial + Industrial Rúnica sin forzarse), UI elemental-divina limpia (Obsidiana + Oro Celestial + toques de Mármol y Cristal Rúnico), VFX Anime Estilizado + Geométrico Rúnico, iconos pintados a mano tipo Hades + gemas/runas esculpidas, Mapa Central = Valle Continental amplio con Dojo y landmarks claros, audio = sub-bajos potentes limpios con toque divino/épico, progresión no lineal + P2W ligero/controlado sin romper jugabilidad.
- Archivos leídos: `docs/ART_DIRECTION.md`, `docs/UI_UX_GUIDE.md`, `docs/GDD.md`.
</contexto>

<objetivo>
Reescribir `docs/ART_DIRECTION.md` como Biblia de Arte v1.0 accionable (tokens de dirección, moodboard/anti-referencias, siluetas maestras por elemento, Lighting/ciclo/Blood Moon, layout del Valle Continental, protocolo ForgeGUI Style Lock y guía Blender/Audio), sincronizar los matices nuevos en `docs/GDD.md` (v1.1) y verificar el gate completo sin interferir con la rama ni la entrada `015` de OpenCode.
</objetivo>

<entregables>
1. `docs/ART_DIRECTION.md` (v1.0 — Biblia de Arte completa basada 100% en decisiones del Dueño).
2. `docs/GDD.md` (v1.1 — sincronización de Valle Continental, ciclo dinámico + `Blood Moon`, progresión no lineal y P2W ligero controlado).
3. `kb/wiki/INDEX.md` (verificar enlace visible a `docs/ART_DIRECTION.md`).
</entregables>

<restricciones>
- MUST: Reflejar fielmente cada preferencia y anti-referencia del Dueño sin inventar estéticas ajenas.
- MUST: Mantener todos los textos visibles in-game 100% en inglés (`AGENTS.md §3.5`), y la documentación interna en español.
- MUST NOT: Tocar `src/*.luau`, `tests/*.py` ni ocupar la entrada de bitácora `015` (reservada a la entrega M1 de OpenCode en curso).
- MUST: Ejecutar `python3 main.py --check`, `test_subtests_roblox.py` y `sync_roblox_docs.py --verify`.
</restricciones>

<criterios_aceptacion>
1. `docs/ART_DIRECTION.md` cubre los 9 pilares (Moodboard/Anti-referencias, Firma 1 segundo, Valle Continental + Magitec 80/20, Ciclo + Blood Moon, UI Divina-Ordenada, VFX + Siluetas V1, ForgeGUI Style Lock, Blender y Audio).
2. `python3 main.py --check` -> 4/4 PASS (exit 0).
3. `python3 -m unittest tests/test_subtests_roblox.py` -> 26/26 OK (exit 0).
4. `python3 tools/sync_roblox_docs.py --verify` -> 36 guías OK (exit 0).
</criterios_aceptacion>

<incertidumbre>
1. Los tonos hexadecimales exactos de `UITheme.luau` en M5 se afinarán con capturas reales en Studio MCP al probar el mapa del Valle Continental; aquí quedan propuestos como paleta base verificable por el Dueño.
2. Nombres finales de las 2 Fusiones V1 (`Ice`/`Mist` y `Storm`) siguen abiertos a ajuste del Dueño antes de M2/M3.
</incertidumbre>

<resultado_real>
- `python3 main.py --check` -> exit 0 · 4/4 `[PASS]` (`TODO VERDE (0 errores)`)
- `python3 -m unittest tests/test_subtests_roblox.py` -> exit 0 · `Ran 26 tests in 0.018s — OK`
- `python3 tools/sync_roblox_docs.py --verify` -> exit 0 · `[OK] Verificadas 36 guías oficiales de Roblox + INDEX.md + SOURCES.md`
- `docs/ART_DIRECTION.md` v1.0 y `docs/GDD.md` v1.1 escritos y enlazados en `kb/wiki/INDEX.md` sin tocar `src/` ni ocupar la entrada `015` de OpenCode.
</resultado_real>
```
