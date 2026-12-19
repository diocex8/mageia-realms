# Spec ODD — Fase M4: Profundidad de Combate (*Arcane Flow*), Balance Real (`TTK`/`±10%`) e Integración HUD Esculpido v1.1

> **Estado:** Contrato activo (`ADR-004` — tests `REQ-M4-01..09` en ROJO hasta implementación en `feat/m4-combat-balance-hud`) · **Fecha:** 2026-12-18
> **Fuentes:** `PLANNING.md` v2.2 · `docs/GDD.md` v1.3 (§2, §4.2) · `docs/ART_DIRECTION.md` v1.2 (§5.2–§5.3) · `kb/ideas/BACKLOG.md` (`IDEA-104`, `IDEA-108`, `IDEA-117`, `IDEA-118`, `IDEA-124`) · `kb/wiki/errores-conocidos.md` (`#14`, `#16`).

---

## 1. Contrato de Código Luau (`src/` — Rama `feat/m4-combat-balance-hud`)

| ID | Módulo(s) | Output Observable y Criterio Verificable |
|---|---|---|
| **REQ-M4-01** | `src/Shared/Logic/CombatBalanceMath.luau` | Módulo puro en Lune (`--!strict`, `0` `game:GetService`, `table.freeze`) que exporta: `computeM1Step(step, now, lastHitAt)`, `canTriggerEvasive(now, cooldownEnd, isStunned)`, `canTriggerAirManaStep(airCharges, now, cooldownEnd, isStunned)`, `computeSoftLockWeight(angleDeg, maxAssistDeg)`, `validateKeybind(keyName, bindings)`, `computeElementTtk(burstDamage, sustainedDps, targetHp)`, `isWithinBalanceEnvelope(valA, valB, maxRatio)` y `computeRemainingCooldown(serverRemaining, elapsed)`. |
| **REQ-M4-02** | `src/Shared/Logic/CombatBalanceMath.luau` | Guardias anti-`NaN`/`±inf` + `math.clamp`; **Arcane Break (Evasive)** devuelve `true` incluso cuando `isStunned == true` (cero combos infinitos); `validateKeybind` rechaza teclas reservadas (`W`, `A`, `S`, `D`, `Space`, `LeftShift`, `Escape`, `Slash`) y duplicados; `isWithinBalanceEnvelope` valida envolvente `±10%` (`0.10`). |
| **REQ-M4-03** | `src/Shared/AssetManifest.luau` | Conserva `Icons`, `VFX`, `Audio`, `iconFor` y añade tablas congeladas (`table.freeze`): `UI` (`RelicBarFrame`, `RelicBarDividerTick`, `RelicCrestMedallion`, `RelicSlotFrame`, `AstrolabeRingOuter`, `AstrolabeRingInner`), `VFXMeshes` (6 `.fbx` aprobados de `026`) y `SliceCenters` (`RelicBar = Rect.new(142, 84, 882, 172)`, `RelicSlot = Rect.new(134, 134, 378, 378)`). |
| **REQ-M4-04** | `src/Server/CombatDepthService.luau` | Server-Authoritative: fija `Players.RespawnTime = 2.0` (`<= 2.5 s`); atiende `BasicAttackRequest` (combo M1 de 3 tiempos con `CombatBalanceMath.computeM1Step`) y `EvasiveRequest` (*Arcane Break*, `12 s` CD, `0.45 s` i-frames, limpia `Stun`/`Freeze` vía `StatusEffectService`). Validación estricta `typeof`/anti-`NaN`/rate-limit, limpieza por `player.UserId` en `PlayerRemoving` + `.Destroying`, 0 `TweenService`/`ParticleEmitter`/`InvokeClient`. |
| **REQ-M4-05** | `src/Server/TrainingDummyService.luau` | Servicio autoritativo de **DPS Training Dummies** en *Arcane Dojo* (`init`, `recordHit`, `getStats`): ventana móvil `5 s` de DPS, daño total, ventana `Stun` restante y emisión `DummyTelemetrySync`. Limpieza `.Destroying`, 0 `TweenService`/`ParticleEmitter`/`InvokeClient`. |
| **REQ-M4-06** | `src/Client/UI/RelicSkinDecorator.luau` + `ResourceBar.luau` + `HotbarSlot.luau` | Decorador modular (`applyBarSkin`, `applySlotSkin`, `<= 160` líneas) que aplica 9-Slice limpio (`Enum.ScaleType.Slice`, `AssetManifest.SliceCenters.RelicBar` y `RelicSlot`), monta **3 `DividerTick` independientes en `Scale 0.25 / 0.50 / 0.75`** (Error `#16`) y `RelicCrest`, con fallback limpio sin cajas blancas si el ID es `"rbxassetid://0"`. Conectado en `ResourceBar.luau` y `HotbarSlot.luau` sin superar `220` líneas ni romper M1. |
| **REQ-M4-07** | `src/Client/UI/LoadingScreen.luau` | Pantalla de Carga original **`Astrolabe Awakening` v1.2** (`IDEA-118`, anti-clon): título `MAGEIA REALMS`, anillos giratorios `AstrolabeRingOuter`/`Inner` desde `AssetManifest.UI`, **4 nodos cardinales (`Fire`/`Water`/`Wind`/`Lightning`) que se iluminan en `25% / 50% / 75% / 100%`**, 1 línea de lore táctico en inglés, barra delgada esculpida, `DeviceSafeInsets`, `UITheme` único y `.Destroying`. |
| **REQ-M4-08** | `src/Client/UI/DojoDebugOverlay.luau` + `src/Client/ImpactJuiceController.luau` | (a) Overlay del Dojo (`init`, `toggle`, `toggleHitboxes`, `destroy`) conectado a `DummyTelemetrySync`: DPS en vivo, barra de ventana `Stun` y toggle de visualizador semitransparente de Hitboxes (`IDEA-108`, `UITheme` + `UIAnimator`, `.Destroying`). (b) `ImpactJuiceController` (`init`, `destroy`): micro-flash *Impact Frame* `ColorCorrectionEffect` de `0.05 s` en `Ultimate` + cráter temporal reciclado desde pool (`IDEA-104`, `ReplicateSpellVFX`, `ElementVFXProfile`, 0 `Color3` literales, `.Destroying`). |
| **REQ-M4-09** | `src/Server/Init.server.luau` + `src/Client/Init.client.luau` + Módulos M4 | `Init.server.luau` asegura `BasicAttackRequest`, `EvasiveRequest` y `DummyTelemetrySync` con `ensureRemote` y arranca `CombatDepthService` + `TrainingDummyService`; `Init.client.luau` conserva guard `MageiaRealmsHUD` y monta `DojoDebugOverlay` + `ImpactJuiceController`. Todos los módulos M4 cumplen Sub-test 1 (`--!strict`), Sub-test 2 (seguridad) y Sub-test 3 (`<= 220` líneas, `<= 30` líneas/fn, `<= 4` params, 0 colores/fuentes hardcodeadas). |
| **REQ-M4-10** | `tests/luau/m4_balance.spec.luau` | Suite ejecutable en Lune (`10/10` aserciones): M1 3 tiempos, Evasive activo bajo `Stun`, Air Mana-Step, Soft-Lock acotado, Keybind bloqueando reservadas/duplicadas, balance real `Fire` vs `Lightning` dentro de `±10%` (`TTK`), y `computeRemainingCooldown` anti-deriva. |

---

## 2. Bloque 3D Paralelo Blender (`assets_src/` — Rama `feat/m6-vfx-water-wind-blender`)

Aprovecha el pipeline validado en `026` (`generate_m3_vfx_pack.py`) para cerrar los **2 Elementos Base restantes del catálogo V1** (`Water` + `Wind`, preparando `M6`):

| Archivo `.fbx` (`assets_src/exports/vfx/`) | Presupuesto Tris | Lenguaje Formal Obligatorio (Silueta B&W distinguible de Fire/Lightning) |
|---|---:|---|
| `water_wave_crescent.fbx` | `<= 1,800` | Cresta de ola curva fluida con espuma enrollada en espiral abierta (proyectil/corte de agua). |
| `water_vortex_ring.fbx` | `<= 2,000` | Remolino anular de corriente hidráulica con **centro hueco amplio** y 6 láminas laminares suaves. |
| `water_geyser_column.fbx` | `<= 2,400` | Columna de géiser ascendente con anillos de presión concéntricos y corona en abanico. |
| `wind_slash_arc.fbx` | `<= 1,400` | Media luna aerodinámica ultra afilada (corte de viento en bisel delgado tipo hoja de sable). |
| `wind_tornado_ribbon.fbx` | `<= 2,400` | Doble cinta ciclónica helicoidal abierta con **mucho espacio negativo** entre espirales (nunca cono macizo). |
| `wind_gust_ring.fbx` | `<= 2,000` | Anillo expansivo aerodinámico con 4 corrientes en estela rasgada (estilo *Mana-Step* / empuje). |
| **TOTAL PACK** | **`< 12,000` tris** | Escala `1 stud = 0.28 m`, pivote `(0,0,0)`, `0` ngons, `UV [0..1]`, `0` `*.blend1`, `water_wind_vfx_pack.blend` + `preview_vfx_water_wind.png` (`1600×900`, B&W + color). |
