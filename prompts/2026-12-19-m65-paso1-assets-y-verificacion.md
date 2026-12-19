# Autobrief — M6.5 Paso 1 (Verificación 4 Fixes + Subida de 24 Assets vía Open Cloud)

<rol>
Ingeniero Senior Roblox (Luau --!strict, Rojo, Rokit, Selene, StyLua, Lune y Studio MCP Open Cloud) en Mageia Realms.
</rol>

<contexto>
- Rama de trabajo: `feat/m65-paso1-assets-y-verificacion` (desde `origin/main` commit `3911a71`).
- Experiencia publicada: `Mageia Realms Dev` (`placeId: 81626108076219`, `universeId: 10790753972`, `creatorId: 11951841447`).
- Archivos fuente: `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md`, `src/Shared/AssetManifest.luau`, `assets_src/exports/*.png`, `assets_src/exports/vfx/*.fbx`.
</contexto>

<objetivo>
Validar el gate completo local y los 4 fixes críticos en Play Solo (Baseplate/Spawn, ClickShield modales, estado muerto/respawn, barrido CD continuo de `Fireball`), subir los 6 PNGs UI v1.1 (`assetType: "Image"`) y los 18 `.fbx` VFX (`assetType: "Model"`) vía `Roblox_Studio.open_cloud_invoke`, registrar sus IDs reales en `src/Shared/AssetManifest.luau` y verificar visualmente los marcos 9-Slice en Studio.
</objetivo>

<entregables>
1. `src/Shared/AssetManifest.luau` con los 6 IDs reales de `UI` + 18 IDs reales de `VFXMeshes` (incluyendo `IceFrostRing`, `StormBoltTrident`, `StormThunderRing`).
2. `tickets/hacer/M6.5-integracion-jugable-movilidad-y-pulido.md` y `tickets/done/M4-combate-balance-y-hud-v1-1.md` actualizados.
3. Bitácora `contexto-agentes/bitacora-agentes/2026-12-19-038-antigravity-m65-paso1-assets-y-verificacion.md` y `ESTADO_SINCRONIZACION.md`.
</entregables>

<restricciones>
- MUST: `ADR-001` (cero edición de scripts dentro de Studio MCP).
- MUST: `ADR-004` (cero cambios en `tests/`).
- MUST: Subir imágenes con `assetType: "Image"` (nunca `"Decal"`) y jamás fabricar `rbxassetid://`.
- MUST: `--!strict`, `<= 220` líneas, `table.freeze` y paridad intacta con `tests/test_req_m4_combat_hud.py` y `tests/test_req_m6_catalog.py`.
- MUST: Merge `--no-ff` a `main` y `git push origin main` (`AGENTS.md §6`).
</restricciones>

<criterios_aceptacion>
1. `stylua --check src/ tests/luau/` -> `EXIT 0`, `selene src/` -> `0/0/0`.
2. Lune `m1..m6` -> `60/60 [PASS]`, `python main.py --check` -> `4/4 [PASS]`, `python main.py --test` -> `88/88 OK`, `rojo build` -> `EXIT 0`.
3. 24/24 assets reales `Approved` en Open Cloud y 6/6 Image IDs con `AssetFetchStatus.Success` en Play Solo.
</criterios_aceptacion>
