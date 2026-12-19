# Contrato ODD/TDD y Prompt — M6.5 Bloque 2B (Prefabs 18/18 MeshPart Reales, Dojo Defensivo y Progresión/Economía Conectadas)

> **Autor:** Arquitecto · **Fecha:** 2026-12-19 · **Rama obligatoria:** `feat/m65-bloque2b-progresion-prefabs-vfx-dojo`
> **Dependencia:** Bloque 2A (`040`, `d406562`) **`APROBADO CON OBSERVACIONES`**.
> **Objetivo del Bloque 2B:** (1) Hacer visibles los **18 modelos 3D reales de Blender** en combate (pre-insertándolos en `ReplicatedStorage/Assets/VFX` + precargador servidor + fix de partículas, telegrafía de Ultimate y pop-up de reacciones elementales), (2) añadir el **Dummy defensivo** que lanza `Stun` telegrafiado cada `6 s` para entrenar `R`/`F` en Play Solo, y (3) conectar de punta a punta **Progresión, Economía, Maestría, Fusion Altar, Rune Forge, Arena Drops, Quests (botón compacto) y Arcane Surge Boons (`Z/X/C`)**.

---

## Prompt listo para pegar en OpenCode / Antigravity

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) · Implementador de M6.5 Bloque 2B (Prefabs 3D VFX Reales, Dojo Defensivo y Progresión/Economía Conectadas).
</rol>

<contexto>
- Repositorio: Mageia Realms (ADR-001 / ADR-004).
- Primero ejecuta `git pull origin main` (trae respuesta pull en `040`, `ESTADO_SINCRONIZACION.md`, `BACKLOG.md` `IDEA-138..146`, `M6.5` actualizado y este contrato) y crea la rama `git checkout -b feat/m65-bloque2b-progresion-prefabs-vfx-dojo`.
- Lee antes de escribir código:
  - `AGENTS.md`, `src/Shared/AssetManifest.luau`, `src/Client/VFXMeshLayers.luau` (201 lín.), `src/Client/VFXController.luau` (197 lín.), `src/Client/ImpactJuiceController.luau` (159 lín.)
  - `src/Server/Init.server.luau`, `src/Server/CombatService.luau` (203 lín.), `src/Server/CombatImpactResolver.luau`, `src/Server/SpellDeliveryService.luau` (217 lín.), `src/Server/TrainingDummyService.luau` (182 lín.), `src/Server/MasteryService.luau`, `src/Server/FusionService.luau`, `src/Server/PlayerDataService.luau`, `src/Server/ArenaDropService.luau`, `src/Server/QuestService.luau`, `src/Server/RuneForgeService.luau`, `src/Server/SurgeBoonService.luau`
  - `src/Client/Init.client.luau`, `src/Client/UI/GrimoireModal.luau`, `src/Client/UI/FusionAltarModal.luau`, `src/Client/UI/RuneForgeModal.luau`, `src/Client/UI/EconomyDockView.luau`
- Mantén `19/19` remotos existentes (`0` `RemoteFunction` en combate — `IDEA-146`) y `0` cambios en `tests/` (`ADR-004`). Revisa qué verifican `tests/test_req_m5_economy.py` y `tests/test_req_m6_catalog.py` (solo lectura) antes de tocar modales/servicios.
</contexto>

<objetivo>
Entregar dos hitos verificables en Play Solo sobre `build.rbxlx` y `Mageia Realms Dev`:
(A) **VFX 3D reales + Recetas + Status Lighting + Dojo Defensivo (`IDEA-138..141`, `IDEA-143`):** pre-insertar los 18 `.fbx` como prefabs `MeshPart` en `ReplicatedStorage/Assets/VFX`, crear `VFXRecipes.luau` (`ShockwaveRing`, `VortexFunnel`, `AuraPulse`, telegrafía Ultimate, daño flotante semántico `Normal`/`Crit`/`Reaction`/`Heal`/`Dot` + pop-up de Reacciones Elementales), pulir `VFXMeshLayers` (cero ladrillos planos, partículas `>= 0.72 s`), añadir `MageiaStatusTint` reactivo (`Freeze`/`Burn`/`Stun`) y spawnear `DojoDummy_Guard` (pulso `Stun` telegrafiado cada `6 s`).
(B) **Progresión y Economía 100% conectadas (`IDEA-144`, `IDEA-146`):** `SelectElementRequest` autoritativo + `LockedTooltip` en `GrimoireModal`, XP de Maestría + bonos de rama/Relic Trait/Surge Boons en `CombatService`, `FusionAltarModal` y `RuneForgeModal` reactivos al perfil real, `ArenaDropSpawner` + recolección física + toasts flotantes `+Essences`/`+Runes`, `QuestService` conectado + botón compacto `QUESTS` in-game y micro-barra `Arcane Surge Boons` (`Z/X/C`).
</objetivo>

<matriz_conductual_obligatoria>
1. **Autoridad Servidor:** `SelectElementRequest` valida `profile.UnlockedElements` en servidor (jamás permitir equipar `Ice`/`Mist`/`Storm` bloqueados). Todo `OnServerEvent` valida `typeof`, `NaN` (`val == val`), rangos finitos y rate-limit por `UserId`.
2. **Modificadores de Combate acotados:** bonos de Maestría (`Offensive`/`Tactical`/`Kinetic`) + `Relic Trait` respetan techo `±10%` (`MasteryFusionMath`); `Surge Boons` solo en Free Arena (bloqueado en Ranked, tope `1.25`, reset al morir).
3. **Estado Muerto / Modal / Respawn:** no se recogen drops muerto; `MageiaStatusTint` se resetea limpio al morir o salir del estado; `SurgeBoonBar` (`Z/X/C`) no bloquea movimiento ni dispara con modal abierto o muerto; `DojoDummy_Guard` respeta i-frames de `Evasive (R)` y `Parry (F)`.
4. **Cero deuda y cero fugas (`IDEA-146`):** 1 sola fuente de verdad UI (jamás clonar vistas `old*`), jamás `RemoteFunction` en combate, cero VFX/Tweens en servidor, limpieza en `.Destroying` y `PlayerRemoving`.
</matriz_conductual_obligatoria>

<arquitectura_y_entregables>
Respeta estrictamente `<= 220` líneas/archivo y `<= 30` líneas/función (Sub-test 3). Usa módulos nuevos en lugar de sobrepasar `220` líneas en archivos existentes:

### A. Prefabs 18/18 `MeshPart`, `VFXRecipes`, `MageiaStatusTint` y Dojo Defensivo (`IDEA-138..141`, `IDEA-143`)
1. **Pre-inserción Studio MCP + `src/Server/VFXPrefabLoader.luau` *(NUEVO, `<= 110` lín.)*:**
   - Pre-insertar los 18 `.fbx` de `AssetManifest.VFXMeshes` en `ReplicatedStorage/Assets/VFX` dentro de `Mageia Realms Dev` vía Studio MCP (`InsertService:LoadAsset(id)`), nombrados **1:1** (`FireProjectileCone`, `FireImpactRing`, ..., `StormThunderRing`) con `Anchored=true`, `CanCollide/CanTouch/CanQuery/CastShadow=false`, `Material=Neon`.
   - Crear `VFXPrefabLoader.init()` llamado desde `Init.server.luau`: para cada clave faltante en `ReplicatedStorage.Assets.VFX`, intenta cargar en `task.spawn` + `pcall(InsertService.LoadAsset, InsertService, assetNum)` extrayendo el primer `MeshPart` y normalizándolo dentro de `ReplicatedStorage.Assets.VFX` (falla silenciosamente en `build.rbxlx` offline).
2. **`src/Client/VFXRecipes.luau` *(NUEVO, `<= 185` lín.)* + pulido `src/Client/VFXMeshLayers.luau` (`<= 210` lín.) — `IDEA-139..141`:**
   - **Recetas reutilizables** (reutilizando `GroundCrater` ya pooled en `ImpactJuiceController.luau`, sin duplicarlo): `spawnShockwaveRing`, `spawnVortexFunnel`, `spawnAuraPulse`, y `spawnUltimateTelegraph` (`IDEA-140`: anillo creciente en el suelo durante `Windup` de `Delivery == "Ultimate"`).
   - **Daño flotante semántico + Pop-up de Reacciones (`IDEA-139`):** diferenciar visualmente `Normal` / `Crit` / `Reaction` / `Heal` / `Dot` usando colores `UITheme` + `BillboardGui` destacado con `"SHATTER!"` / `"FIRESTORM!"` / `"SUPERCONDUCT!"` / `"VAPOR BURST!"` cuando `ctx.reaction` viene poblado.
   - **Fix `VFXMeshLayers.luau`:** si falta el prefab offline usar `Enum.PartType.Ball` (proyectiles/núcleos) o `Enum.PartType.Cylinder` rotado (anillos), nunca ladrillo rectangular; mantener vivo el contenedor del `ParticleEmitter` `>= 0.72 s` (`Transparency = 1` al acabar el tween de `0.28 s`) para que las partículas no se corten en el aire.
3. **Segundo `ColorCorrectionEffect` reactivo (`MageiaStatusTint` — `IDEA-143`):**
   - Añadir en `src/Client/ImpactJuiceController.luau` (hoy 159 lín., tope `<= 215` lín.) o en `src/Client/StatusVisualController.luau` *(NUEVO, `<= 120` lín.)* un `ColorCorrectionEffect` dedicado `MageiaStatusTint` en `Lighting` (separado del `ColorCorrection` atmosférico y de `MageiaImpactFrame`), suscrito a `CombatStateSync`: aplica tinte/saturación sutil para `Freeze` (gélido), `Burn` (ámbar) y `Stun` (desaturado breve) y restaura a neutro al expirar el estado o morir (`Died`).
4. **`src/Server/DojoGuardDummy.luau` *(NUEVO, `<= 140` lín.)* + `src/Server/TrainingDummyService.luau` (`<= 205` lín.) — `IDEA-138`:**
   - Spawnear en `Workspace/DojoDummies` un segundo Gólem `ArcaneGuardDummy_2` en `(16, 4, -24)` (`MageiaDummyId = "DojoDummy_Guard"`).
   - Cada `6.0 s`, emite telegrafía (`ReplicateSpellVFX` `Windup` `0.8 s` antes) y luego aplica pulso `Stun` (`1.5 s`) a jugadores vivos dentro de `14 studs` (respetando i-frames de `Evasive (R)` y guardia/parry `F`), permitiendo probar `R` rompiendo un `Stun` real del servidor en Play Solo.

### B. Progresión, Economía, Maestría, Drops, Quests y Surge Boons Conectados (`IDEA-144`, `IDEA-146`)
5. **`src/Server/CombatProgressionBridge.luau` *(NUEVO, `<= 195` lín.)*:**
   - **Autoridad de `SelectElementRequest`:** valida `typeof(elementId) == "string"`, rate-limit por `UserId`, comprueba `profile.UnlockedElements[elementId] == true` en `PlayerDataService`, actualiza `profile.EquippedElement` y sincroniza `EconomyStateSync` / `MasteryStateSync` (rechaza silenciosamente si está bloqueado).
   - **Puente Combate → Progresión:** expone helpers invocados desde `CombatService` / `SpellDeliveryService` / `CombatImpactResolver`:
     - `computeCombatMultipliers(player, element)` → combina rama dominante de `MasteryService` (`Offensive`/`Tactical`/`Kinetic`, techo `±10%`) + `Relic Trait` + `SurgeBoonService.getActiveMultiplier(player)`.
     - `onSpellCast(player, element)` → registra `QuestService.recordAction(player, "CastSpell", 1)` y `MasteryService.awardMasteryXp(player, element, 6)`.
     - `onDamageDealt(player, element, damage, reactionName)` → otorga XP de maestría (`MasteryService.awardMasteryXp`), registra `QuestService.recordAction` (`DealDamage` / `TriggerReaction`) y acumula progreso para ofrecer `SurgeBoonService.offerBoons(player, "FreeArena")` cada `3` impactos pesados o cada `150` de daño en el Dojo/Arena (disparando `SurgeBoonOffer`).
6. **Conectar `src/Server/CombatService.luau` (`<= 215` lín.) y `src/Server/CombatImpactResolver.luau` (`<= 90` lín.):**
   - Consultar `CombatProgressionBridge.computeCombatMultipliers` para aplicar modificadores reales de daño/CD.
   - Notificar `onSpellCast` y `onDamageDealt` (pasando nombre de reacción elemental y tipo de daño semántico en `ReplicateSpellVFX`).
7. **`src/Server/ArenaDropSpawner.luau` *(NUEVO, `<= 130` lín.)* + `src/Client/ArenaDropController.luau` *(NUEVO, `<= 160` lín.)*:**
   - En servidor: spawnear periódicamente (cada `12 s`, tope `4` drops simultáneos en el Baseplate cerca del Dojo) drops físicos visibles (`Essence`, `BasicRune`, `HealOrb`) llamando `ArenaDropService.spawnDrop(...)` con atributos `MageiaDropId` y `MageiaDropType`, limpiando al recoger o en `.Destroying`.
   - En cliente: detectar cercanía (`<= 5.5 studs`) estando vivo, enviar `DropPickupRequest:FireServer({ dropId = id })` con debounce, y disparar **toast flotante no intrusivo `+Essences` / `+Runes` (`IDEA-144`)** al incrementarse la moneda en `EconomyStateSync`.
8. **Modales Reactivos al Perfil Real (`GrimoireModal`, `FusionAltarModal`, `RuneForgeModal`):**
   - `GrimoireModal.luau`: leer `UnlockedElements` y `Mastery` desde `MasteryStateSync` / `EconomyStateSync`, mostrar candado `[LOCKED]` + **`LockedTooltip` (`IDEA-144`)** indicando la receta de fusión requerida (`Ice`/`Mist`/`Storm`), y enviar `SelectElementRequest` al pulsar `EQUIP`.
   - `FusionAltarModal.luau`: actualizar barras de progreso desde `profile.Mastery` real y mostrar feedback claro cuando falten nivel/runas/essences.
   - `RuneForgeModal.luau`: añadir selector de tier (`Basic` → `Intermediate` → `Master` → `Arcane`) para `FORGE 5→1` + feedback claro cuando falten runas/essences.
9. **`src/Client/UI/QuestPopoverView.luau` *(NUEVO, `<= 195` lín.)* + `src/Client/UI/SurgeBoonBar.luau` *(NUEVO, `<= 190` lín.)*:**
   - **Botón compacto `QUESTS` in-game:** montado en `EconomyDockView` / `Init.client.luau` (sin ocupar sección en el futuro Menú Principal), abre popover compacto leyendo `QuestStateSync`, mostrando misiones diarias/semanales + racha diaria y botón `CLAIM` conectado a `QuestClaimRequest`.
   - **Micro-barra `Arcane Surge Boons` (`Z/X/C`):** escucha `SurgeBoonOffer`, muestra 3 cartas no bloqueantes seleccionables con `Z`/`X`/`C` o click (bloqueado si muerto o modal abierto) enviando `SurgeBoonSelect` y desapareciendo al elegir.
   - Conectar todo en `src/Server/Init.server.luau` y `src/Client/Init.client.luau`.
</arquitectura_y_entregables>

<restricciones>
- MUST: `--!strict`, `<= 220` lín./archivo, `<= 30` lín./función, `<= 4` params, anidación `<= 3`, limpieza `.Destroying`/`PlayerRemoving`.
- MUST NOT: modificar `tests/` (`ADR-004`), editar scripts en Studio (`ADR-001`), hardcodear `Color3`/`Enum.Font`/`UDim2.fromOffset` en `src/Client/UI/`, duplicar vistas UI (`old*`, `IDEA-146`), usar `RemoteFunction` en combate (`IDEA-146`), ni instanciar `TweenService`/`ParticleEmitter`/`Trail`/`Beam` en servidor.
- MUST NOT: tocar todavía el Menú Principal Horizontal tipo *Shindo Life*, `Safezone`/`ReturnMenu`/`QuestProg`, audio granular 4 fases, animación de Libro Vivo del Grimorio ni los 35 iconos `512×512` (eso es **Bloque 3**).
</restricciones>

<criterios_aceptacion>
1. Gate completo 100% verde con salida real: `stylua --check`, `selene src/` (`0/0/0`), Lune (`60/60`), `python main.py --check` (`4/4`), `python main.py --test` (`88/88`), `rojo build` (`EXIT 0`).
2. Verificación en Play Solo (`build.rbxlx` + `Mageia Realms Dev` con los 18 prefabs `MeshPart` en `ReplicatedStorage/Assets/VFX`):
   - Consola limpia (`0` errores, `0` warnings) y `19/19` remotos activos.
   - Hechizos usan prefabs `MeshPart` reales en `Mageia Realms Dev` (y fallback `Ball`/`Cylinder` sin ladrillos planos offline), recetas `VFXRecipes` activas, partículas `>= 0.72 s`, telegrafía en suelo en `Fire_5`, daño flotante semántico y pop-up de reacción elemental.
   - `DojoDummy_Guard` emite `Stun` telegrafiado, **`MageiaStatusTint` reacciona al `Stun`**, y **`R` (Evasive) rompe el `Stun` real del servidor** limpiando el tinte en Play Solo.
   - `SelectElementRequest` bloquea equipar `Ice` si está bloqueado y `GrimoireModal` muestra `LockedTooltip`; al golpear Dummies sube Maestría XP (`MasteryStateSync`), progresa `QuestStateSync` (reclamable desde botón compacto `QUESTS`), aparecen drops físicos recogibles con toast `+Essences`/`+Runes`, y `SurgeBoonOffer` despliega la micro-barra `Z/X/C` aplicando multiplicador real.
3. Actualizar `tickets/hacer/M6.5`, `tickets/hacer/M3`, `tickets/hacer/M5` y `tickets/hacer/M6` marcando `[x]` únicamente lo verificado, registrar entrada `041` en `contexto-agentes/bitacora-agentes/`, actualizar `ESTADO_SINCRONIZACION.md` devolviendo batuta al Arquitecto, merge (`--no-ff`) a `main` y push.
</criterios_aceptacion>
```
