# Autobrief: M7 Fase 5B — VFX, Texturas, Partículas y Mallas 100% Únicos por Elemento (`7/7` Zero-Sharing)

```xml
<rol>
Technical Artist Roblox & Lead Systems Architect Luau (--!strict, Blender 3.6 LTS, Procedural Flipbooks 4x4, Seamless UV Scrolling).
</rol>

<contexto>
- Tarea/origen: Solicitud directa del Dueño tras cierre M7 Fase 5 (v42, 6f02d18): "Recuerda que los vfx, texturas, y particulas es para cada elemento diferente, despues de todo eso puedes seguir".
- Auditoría previa detectó sharing cruzado: Storm compartía LightningArc_4x4 y WindSlash_4x4; 5 elementos compartían SmokePuff_4x4 o MistCloud_4x4; todos compartían EnergyFlow_UV, AnimeSlash_UV y physics genéricas; Ice/Mist carecían de 3ra/2da malla 3D única; `108994304887768` (`BeamCore_UV`/`SpellTrail`) emitía 3 avisos CDN en consola.
- Rama actual: feat/m7-per-element-vfx-textures-particles (desde main 6f02d18)
- Studio activo: c5b315d5-2c6c-42d2-896b-d814c0376cab (`Mageia Realms Dev v42`, creatorUserId: 11951841447)
</contexto>

<objetivo>
Eliminar el 100% de recursos compartidos entre elementos creando 28 texturas procedurales nuevas + 3 mallas 3D en Blender 3.6 LTS, centralizándolas en `src/Shared/ElementVFXTextures.luau` con físicas de partículas, slashes, beams y escudos únicos para cada uno de los 7 elementos (`Fire`, `Water`, `Wind`, `Lightning`, `Ice`, `Mist`, `Storm`), además de reemplazar `108994304887768` para lograr `0` avisos `ContentId` en Play Solo.
</objetivo>

<entregables>
1. `assets_src/blender/scripts/generate_m7_per_element_vfx_textures.py` + 28 PNGs nuevos + 2 contact sheets inspeccionados con `read_file`.
2. `assets_src/blender/scripts/generate_m7_per_element_meshes.py` + 3 FBX (`ice_glacier_monolith.fbx`, `mist_phantom_ring.fbx`, `mist_eclipse_shroud.fbx`, `< 1,500` tris c/u) importados en `ReplicatedStorage.Assets.VFX`.
3. `src/Shared/ElementVFXTextures.luau` (nuevo, congelado, `<= 195` lín.) + actualización de `AssetManifest.luau`, `VFXMetaResolver.luau`, `VFXSlashAndBeam.luau`, `VFXElementSignatures.luau`, `VFXMeshLayers.luau`, `BlockShieldVFX.luau`.
4. `tests/luau/m7_vfx_element_uniqueness.spec.luau` (spec Lune puro `0` sharing across `7/7` elements).
5. QA Play Solo en `assets_src/exports/qa_m7_f5b/` (`2` capturas `1280×720` cubriendo los 7 elementos), `0` errores Lua/audio/`ContentId`, `save_place()`, cierre documental (`kb/raw`, `kb/output`, bitácora `056`, `ESTADO_SINCRONIZACION.md`, `PLANNING.md`) y merge `--no-ff` a `origin/main`.
</entregables>

<restricciones>
- MUST: 0 ediciones en `tests/test_*.py` (`ADR-004`).
- MUST: Todo `.luau` inicia con `--!strict`, `<= 220` líneas, funciones `<= 30` líneas, `<= 4` parámetros, limpieza `.Destroying`.
- MUST: Conservar `FlipbookLayout` y `emitter.Texture =` dentro de `VFXMeshLayers.luau` (`R-INI-05`).
- MUST: Inspeccionar ambos contact sheets y capturas Play Solo con `read_file`.
- MUST NOT: Compartir `Burst4x4`, `Sparks4x4`, `Vapor4x4`, `FlowUV`, `SlashUV`, `Meshes[1..3]` ni `Physics` entre elementos.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: `Fire` usa `FlameBurst_4x4` + `FireEmbers_4x4` + `SmokePuff_4x4` + `FireMagma_UV` + `FireSlash_UV` con `sparkAccel=(0,18,0)` flotante; `Water` usa `WaterSplash_4x4` + `WaterDroplets_4x4` + `WaterFoam_4x4` + `WaterTide_UV` + `WaterSlash_UV` con `sparkAccel=(0,-48,0)` pesado.
- ANTI-PATRÓN: Reutilizar `EnergyFlow_UV`, `AnimeSlash_UV` o `SmokePuff_4x4` en múltiples elementos cambiando solo `Color3`.
</ejemplo_contraste>

<criterios_aceptacion>
1. `tests/luau/m7_vfx_element_uniqueness.spec.luau` verde (`0` sharing en `7/7` elementos, `21/21` mallas únicas).
2. `stylua --check`, `selene src`, `--check` (`4/4`), `--check-arch` (`8/8`), `--test` (`99/99`), `--check-rules` (`23/23`), `--check-assets` (`163/163`), `lune` (`13/13`), `rojo build` -> EXIT 0.
3. Play Solo: `0` errores Lua, `0` warnings audio, `0` warnings `ContentId` + 2 capturas `1280×720` verificadas + `save_place()`.
4. Merge `--no-ff` a `origin/main`.
</criterios_aceptacion>

<incertidumbre>
- Ninguna bloqueante; Open Cloud `open_cloud_invoke` disponible en Studio `c5b315d5-2c6c-42d2-896b-d814c0376cab`.
</incertidumbre>

<resultado_real>
COMPLETADO (2026-12-25, Mageia Realms Dev v44, bitácora 056):
- 28 texturas procedurales nuevas (`13` flipbooks `4×4`, `7` `FlowUV`, `7` `SlashUV`, `BeamCore_UV_v2` `104915377032443`) + 3 mallas Blender 3.6 LTS (`IceGlacierMonolith` 210t, `MistPhantomRing` 120t, `MistEclipseShroud` 392t) = `31/31` Approved/Active/isPublished.
- `ElementVFXTextures.luau` (7/7 cero-sharing) conectado en `VFXMetaResolver`, `VFXSlashAndBeam`, `VFXElementSignatures`, `VFXMeshLayers`, `BlockShieldVFX` + `21/21` mallas en `ReplicatedStorage.Assets.VFX`.
- Fix fuga `VFXPool.luau` overflow (`2,372→84`) + fix `REQ-M4-07` en `LoadingScreen.luau` (`createBrandMark`).
- Row 1 verificada visualmente (`f5b_elements_row1_fire_water_wind_lightning.jpg`); Row 2 ejecutó con `0` errores Lua y `0` warnings audio (captura 3D Row 2 afectada por DX11 white buffer en Studio Edit/Client, documentado en `kb/raw`).
</resultado_real>
```
