# Autobrief · M6.5 Bloque 3D — Visual Direction, Fix Animaciones R15 v3 (Brazos + Slide Ctrl), VFX 4 Fases No-Lineales y UI Producción

```xml
<rol>
Director de Arte Técnico 3D/2D, Especialista en Animación R15 (Blender 3.6 LTS) e Ingeniero Senior Roblox Luau (--!strict) para MAGEIA REALMS.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama activa: feat/m65-bloque3d-visual-juice-vfx-anim-v3 (desde main @ 621012e)
- Archivos fuente de verdad: AGENTS.md, docs/ART_DIRECTION.md, docs/VFX_ANIMATION_GUIDE.md, docs/UI_UX_GUIDE.md, src/Shared/UITheme.luau, src/Shared/ElementVFXProfile.luau, src/Shared/AssetManifest.luau
- Causa raíz detectada:
  1. `retarget_mixamo_to_r15.py`: `BASIS_BL_TO_RBX = ((1,0,0),(0,0,1),(0,-1,0))` rotaba 180° hacia atrás respecto a Roblox `-Z`, mandando los brazos detrás de la espalda; `Slide` apuntaba a un clip de casteo en lugar de un deslizamiento real.
  2. `VFXRecipes.luau`: `makeNeonPart` creaba cilindros/esferas `Enum.Material.Neon` planos que tapaban las mallas Blender y los Flipbooks `4×4`.
  3. `VFXMeshLayers.luau` / `VFXPool.luau`: carecían de 4 emisores dedicados (`Charge`, `Main`, `Sparks` con gravedad, `Smoke`) con curvas no-lineales `NumberSequence` (`Size`, `Transparency`, `Squash`) y `ColorSequence` de 3 paradas.
  4. `UIAnimator.luau` / `MagitecKit.luau` / `ModalKit.luau`: botones/paneles requerían degradados de 3 paradas, `UIGradient.Offset` en hover y easings `Exponential`/`Quint`/`Back`.
</contexto>

<especificacion_visual_4_lineas>
1. Paleta fija (centralizada en UITheme.luau / ElementVFXProfile.luau): 3 colores base — Obsidiana (#0B0E15 / #141924 / #202738), Oro Celestial (#E0BA66 / #846630) y Marfil (#F4F1E8) — más 1 acento activo (#7EE8FA Cristal Rúnico o el elemento equipado).
2. Capas UI: 0 Frame planos sólidos; paneles y botones en MagitecKit/ModalKit combinan UIGradient vertical de 3 paradas (SurfaceElevated -> SurfacePanel -> BackgroundDeep), UIStroke biselado con UIGradient de 3 paradas (SheenLight -> accent -> DivineGoldDark), UIPadding uniforme, CanvasGroup y atlases/9-Slice.
3. Capas VFX (4 Fases reales, 0 primitivas Neon planas): (1) Anticipación (Astrolabio rotatorio SurfaceGui en suelo + ChargeEmitter convergente + PointLight), (2) Impacto (Mesh Blender ForceField + Flipbook 4x4 OneShot con ColorSequence 3 paradas núcleo blanco->primario->sombra + PointLight Exponential/Out + Hitstop 0.04-0.07s + FOV 70->78 Exponential), (3) Disipación (SparksEmitter VelocityParallel con gravedad -34 + Squash + lajas orgánicas VFXGroundFracture), (4) Residuo (SmokePuff_4x4 lento ascendente + marca rúnica oscura en el suelo).
4. Curvas de tiempo: VFX NumberSequence no-lineales en Size, Transparency (entrada rápida 0.05s, salida exponencial) y Squash + Rotation/RotSpeed aleatorias; UI con Exponential/Quint/Back (0.11-0.24s, hover 1.04x + desplazamiento de UIGradient.Offset) y Quad reservado solo a barras líquidas (preserva R-MED-05).
</especificacion_visual_4_lineas>

<objetivo>
Corregir matemáticamente el retargeting Mixamo->R15 v3 (eliminando brazos doblados hacia atrás + generando clip real Slide para Ctrl) con verificación FK automática, rediseñar el pipeline VFX a 4 fases no-lineales sin primitivas Neon planas ni valores estáticos, e implementar UI de nivel producción con degradados de 3 paradas y easings Exponential/Quint/Back manteniendo el 100% de gates y 0 cambios en tests/.
</objetivo>

<entregables>
1. `assets_src/blender/scripts/retarget_mixamo_to_r15.py` + 16 FBX/JSON actualizados + 2 packs JSON en scratch + auto-verificación FK.
2. `src/Client/CharacterAnimationController.luau` + `src/Client/MobilityController.luau`.
3. `src/Client/VFXPool.luau` + `src/Client/VFXMeshLayers.luau` + `src/Client/VFXRecipes.luau` + `src/Client/ImpactJuiceController.luau`.
4. `src/Shared/UIAnimator.luau` + `src/Shared/UI/MagitecKit.luau` + `src/Shared/UI/ModalKit.luau` + `src/Client/UI/GrimoireRankStyle.luau`.
5. Actualización documental: `docs/VFX_ANIMATION_GUIDE.md`, `docs/UI_UX_GUIDE.md`, `kb/wiki/errores-conocidos.md` (#49/#50), bitácora `049`, `ESTADO_SINCRONIZACION.md`, `kb/output/2026-12-22-sesion-m65-bloque3d-visual-juice.md`.
</entregables>

<restricciones>
- MUST: `--!strict`, `<= 220` líneas/archivo, `<= 30` líneas/función, `<= 4` parámetros, `.Destroying`, 0 inline `if cond then a else b` (Error #20).
- MUST: `0` cambios en `tests/` (`ADR-004`).
- MUST: `0` `Enum.Material.Neon` en `VFXRecipes.luau` y `VFXMeshLayers.luau`.
- MUST: `0` `*.blend1` en el repositorio.
- MUST NOT: Inventar `rbxassetid://` si Studio MCP está desconectado.
</restricciones>

<criterios_aceptacion>
1. Blender 3.6 ejecuta `retarget_mixamo_to_r15.py` con exit 0 y todas las aserciones FK en PASS.
2. `stylua --check src/ tests/luau/` (0 diffs), `selene src/` (0/0/0), Lune `8/8` (`84/84`), `python main.py --check` (`4/4 PASS`), `--check-arch` (`5/5 PASS`), `--test` (`99/99 OK`), `--check-rules` (`23/23 PASS`), `rojo build` (`EXIT 0`).
3. Merge `--no-ff` a `main` y `git push origin main` con bitácora `049` y salida real de todos los comandos.
</criterios_aceptacion>
```
