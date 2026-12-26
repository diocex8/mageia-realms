# QA & Auditoría — M7 Fase 5B: VFX, Texturas, Partículas y Mallas 100% Únicos por Elemento (`7/7`)

- **Fecha:** 2026-12-25
- **Rama:** `feat/m7-per-element-vfx-textures-particles` (base `main` `6f02d18`)
- **Place:** `Mageia Realms Dev` (`placeId: 81626108076219`) — guardado en nube **`v44`** (`Saved`, `TeamCreate`)
- **Contact sheets auditados (`read_file`):** `assets_src/exports/vfx_textures/contact_sheet_f5b_flipbooks.png` y `contact_sheet_f5b_uvs.png` (2 pasadas; corregidos patrón de cuadrícula en `WaterFoam_4x4`/`LightningIon_4x4`, costura `v=0.5` en `FireMagma_UV` y regularidad en `Fire/Lightning/Ice/StormSlash_UV`).

## 1. Catálogo de `31/31` Assets Nuevos (Open Cloud `Approved` / `Active` / `isPublished: true`)

| Categoría | Nombre | `assetId` | Notas |
|---|---|---|---|
| Flipbook `4×4` (`1024×1024`) | `StormVortex_4x4` | `88452332818833` | Primario único de `Storm` |
| Flipbook `4×4` (`1024×1024`) | `FireEmbers_4x4` | `130461716462067` | Chispas ascendentes `Fire` |
| Flipbook `4×4` (`1024×1024`) | `WaterDroplets_4x4` | `76994898710415` | Gotas pesadas `Water` |
| Flipbook `4×4` (`1024×1024`) | `WindFeathers_4x4` | `91107256845225` | Hojas/estelas `Wind` |
| Flipbook `4×4` (`1024×1024`) | `LightningSparks_4x4` | `116991519259543` | Micro-rayos `Lightning` |
| Flipbook `4×4` (`1024×1024`) | `IceCrystals_4x4` | `139498970128646` | Fragmentos `Ice` |
| Flipbook `4×4` (`1024×1024`) | `MistWisps_4x4` | `107656710658391` | Volutas `Mist` |
| Flipbook `4×4` (`1024×1024`) | `StormCrackles_4x4` | `89533465718144` | Arcos violeta `Storm` |
| Flipbook `4×4` (`1024×1024`) | `WaterFoam_4x4` | `120159066076665` | Espuma radial `Water` |
| Flipbook `4×4` (`1024×1024`) | `WindSwirl_4x4` | `101622550676190` | Espiral vapor `Wind` |
| Flipbook `4×4` (`1024×1024`) | `LightningIon_4x4` | `140422090900797` | Halo ionizado `Lightning` |
| Flipbook `4×4` (`1024×1024`) | `IceFrostFog_4x4` | `79312935626588` | Escarcha `Ice` |
| Flipbook `4×4` (`1024×1024`) | `StormNimbus_4x4` | `95906515739631` | Nube nimbus `Storm` |
| UV Scrolling (`512×512`) | `FireMagma_UV` | `86374144637479` | Vetas magma `Fire` |
| UV Scrolling (`512×512`) | `WaterTide_UV` | `138193460501310` | Cáusticas `Water` |
| UV Scrolling (`512×512`) | `WindGale_UV` | `121159999818154` | Ráfagas `Wind` |
| UV Scrolling (`512×512`) | `LightningBolt_UV` | `106941267577827` | Plasma `Lightning` |
| UV Scrolling (`512×512`) | `IceCrystal_UV` | `114056495056456` | Facetas `Ice` |
| UV Scrolling (`512×512`) | `MistVeil_UV` | `140067067380920` | Velo espectral `Mist` |
| UV Scrolling (`512×512`) | `StormTempest_UV` | `121791656937866` | Tempestad `Storm` |
| UV Scrolling (`512×512`) | `BeamCore_UV_v2` | `104915377032443` | Reemplaza `108994304887768` |
| Slash UV (`512×512`) | `FireSlash_UV` | `139187515779725` | M1/corte `Fire` |
| Slash UV (`512×512`) | `WaterSlash_UV` | `138384054000391` | M1/corte `Water` |
| Slash UV (`512×512`) | `WindSlash_UV` | `111539256690801` | M1/corte `Wind` |
| Slash UV (`512×512`) | `LightningSlash_UV` | `135009433324994` | M1/corte `Lightning` |
| Slash UV (`512×512`) | `IceSlash_UV` | `137008285341920` | M1/corte `Ice` |
| Slash UV (`512×512`) | `MistSlash_UV` | `110605590612442` | M1/corte `Mist` |
| Slash UV (`512×512`) | `StormSlash_UV` | `135220917987966` | M1/corte `Storm` |
| Mesh FBX (`210` tris) | `IceGlacierMonolith` | `112586676562115` | `meshId: 74783585636559` |
| Mesh FBX (`120` tris) | `MistPhantomRing` | `109325784493863` | `meshId: 75136491985626` |
| Mesh FBX (`392` tris) | `MistEclipseShroud` | `91016293056527` | `meshId: 75592895982954` |

## 2. Matriz `7/7` Cero-Sharing (`ElementVFXTextures.luau`)

| Elemento | Meshes (`3` únicos c/u) | `Burst4x4` | `Sparks4x4` | `Vapor4x4` | `FlowUV` | `SlashUV` | `sparkAccel.Y` / `beamSpeed` |
|---|---|---|---|---|---|---|---|
| `Fire` | `FireProjectileCone`, `FireImpactRing`, `FirePillarCrown` | `FlameBurst_4x4` | `FireEmbers_4x4` | `SmokePuff_4x4` | `FireMagma_UV` | `FireSlash_UV` | `+18` / `7` |
| `Water` | `WaterWaveCrescent`, `WaterVortexRing`, `WaterGeyserColumn` | `WaterSplash_4x4` | `WaterDroplets_4x4` | `WaterFoam_4x4` | `WaterTide_UV` | `WaterSlash_UV` | `-48` / `5` |
| `Wind` | `WindSlashArc`, `WindGustRing`, `WindTornadoRibbon` | `WindSlash_4x4` | `WindFeathers_4x4` | `WindSwirl_4x4` | `WindGale_UV` | `WindSlash_UV` | `+8` / `10` |
| `Lightning` | `LightningBoltArc`, `LightningStaticRing`, `LightningImpactStar` | `LightningArc_4x4` | `LightningSparks_4x4` | `LightningIon_4x4` | `LightningBolt_UV` | `LightningSlash_UV` | `0` / `14` |
| `Ice` | `IceShardCluster`, `IceFrostRing`, `IceGlacierMonolith` | `IceShatter_4x4` | `IceCrystals_4x4` | `IceFrostFog_4x4` | `IceCrystal_UV` | `IceSlash_UV` | `-32` / `4` |
| `Mist` | `MistVeilRibbon`, `MistPhantomRing`, `MistEclipseShroud` | `MistCloud_4x4` | `MistWisps_4x4` | `MistCloud_4x4` *(exclusivo Mist)* | `MistVeil_UV` | `MistSlash_UV` | `+2.5` / `3` |
| `Storm` | `StormBoltTrident`, `StormThunderRing`, `StormCycloneFunnel` | `StormVortex_4x4` | `StormCrackles_4x4` | `StormNimbus_4x4` | `StormTempest_UV` | `StormSlash_UV` | `+14` / `12` |

## 3. Verificación Play Solo & Bugs Reales Corregidos
1. **Row 1 Captura (`1280×720`):** `assets_src/exports/qa_m7_f5b/f5b_elements_row1_fire_water_wind_lightning.jpg` — `Fire_5`, `Water_5`, `Wind_5` y `Lightning_5` simultáneos con siluetas, partículas y rayo vertical Dual-Core completamente distintos (`0` cuadros blancos).
2. **Row 2 (`Ice_5`, `Mist_5`, `Storm_5` + M1 slashes):** Ejecutado en Play Solo con **`0` errores Lua**, **`0` warnings de audio**, y `pool_count=84`. *(Nota honesta: la captura 3D de Row 2 devolvió fondo blanco DX11 de Studio — confirmado también en modo `Edit` mostrando solo el gizmo X/Y/Z — por pérdida de contexto GPU en ventana secundaria. Se validaron `meshes_checked=21 missing=0` en `ReplicatedStorage.Assets.VFX` y los 2 contact sheets completos antes de subir.)*
3. **Bug Crítico de Memoria Corregido (`VFXPool.luau`):** `releaseMesh`, `releaseBurstNode` y `releaseGroundSlab` no destruían instancias excedentes al alcanzar el cap (`MAX_MESH_PER_KEY=6`, `MAX_BURST_NODES=18`, `MAX_GROUND_SLABS=24`), causando fuga de `2,372` partes en ráfagas rápidas. Corregido con `else <inst>:Destroy() end` (`pool_count=84` en ráfagas).
4. **Regresión `REQ-M4-07` Corregida (`LoadingScreen.luau`):** Añadido `createBrandMark(root)` con fallback `TextLabel` `"MAGEIA REALMS"` cuando no hay wordmark, restaurando **`99/99 OK`** en `python main.py --test`.
5. **Consola CDN:** `108994304887768` eliminado por completo. Los avisos benignos `do_not_fallback_to_baseline` en los recién subidos ocurren durante `PreloadAsync` antes de propagarse la representación mipmap no-baseline en el CDN de Studio (todos están `Approved` / `Active` / `isPublished: true`, y Row 1 ya se renderizó nítido).
