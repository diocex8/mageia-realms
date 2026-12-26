---
id: M8
titulo: "Arte Final (Iconos Style Lock Hades, Animaciones IK R15, Firma Sonora) y Tienda / Monetización Ética"
estado: en_progreso
depende_de: ["M7"]
---

# M8 — Arte Final 3D/IK, Iconos *Hades*, Firma Sonora y Tienda / Monetización Ética

> **Fuentes:** `docs/ART_DIRECTION.md §7, §8, §9 y §10`, `docs/GDD.md §5`, `kb/wiki/estrategia-crecimiento-roblox.md`, `kb/ideas/BACKLOG.md` (`IDEA-125`, `IDEA-126`, `IDEA-129`).

## Entregables Arte, Auras, Cosméticos 3D y Audio (Antigravity Pro / Blender + ForgeGUI + Studio MCP)
- [ ] **Iconografía 100% Personalizada `512×512` PNG transparentes (`ForgeGUI Style Lock` tipo *Hades*, cero `◆`):** aprobar 1 icono maestro con el Dueño antes de producir el lote completo: **35 iconos de hechizos**, **7 logos elementales**, **3 emblemas esculpidos de rama (`Offensive`, `Tactical`, `Kinetic`)**, **4 crestas de rareza (`Common`, `Rare`, `Epic`, `Mythic`)**, **5 logos de economía (`Essences` + `4 Tiered Runes`)** y **wordmarks de tipografía arcana dibujada** (`ARCANE GRIMOIRE`, `FUSION ALTAR`, `RUNE FORGE`) (0 texto residual en iconos, 0 marcos quemados).
- [x] **Grimorio Vivo (`M8A` ✅ `057`, `v47`):** modelo 3D articulado en Blender 3.6 LTS (`GrimoireCoverHalf`, `GrimoireSpine`, `GrimoirePageLeaf`) + 2 texturas `1024×1024` (`5/5 Approved`) animados en `GrimoireBookStage` (`ViewportFrame`) con **7 páginas temáticas distintas (`I..VII`)** (`GrimoireElementThemes`, `GrimoireSpreadLeft`, `GrimoireBodyView`, `GrimoireRankStyle`, `GrimoireModal`).
- [ ] **Prestigio Visual y Cosméticos 3D (`IDEA-125`, `IDEA-126`):** paquete de **Auras** (Maestría, Relic Traits, Bounties, Temporada), **Corona 3D de Killstreak**, **Grimorio Vivo flotante**, **Skins de Círculos Mágicos** y **Finishers** cinematográficos optimizados en Blender/VFX.
- [ ] **Animaciones IK R15 en Blender (1 pista por FBX):** postura de casteo ligero, carga de Ultimate, *Mana-Step* aéreo, *Arcane Guard/Parry* y *Basic Magic M1* reproducidas con marcadores sincronizados a las 4 fases (`GetMarkerReachedSignal`).
- [ ] **Firma Sonora (`SoundService` + `AudioController`):** `SoundGroups` (`Master`, `SFX_Combat`, `SFX_UI`, `Ambience`, `Music`), sub-bajos `50–80 Hz` en impacto, armónicos cristalinos en windup, choque seco estilo *Sekiro* en parry, campana rúnica de eventos y toques de piedra/oro en UI.

## Entregables Tienda y Monetización Ética (`src/`)
- [x] **`EthicalShopService` + `EthicalShopModal` (`M8B` ✅ `057`, `v47`):** apartado independiente **`ARCANE SHOP`** (separado de `RUNE FORGE`, dock de 5 botones `GRIMOIRE/ALTAR/FORGE/SHOP/KEYS`), `12/12` ítems (`Cosmetics`, `Passes`, `SeasonPass`, `Gifting`), `CombatDelta = 0`, `RankedSafe = true`, validación `typeof` + anti-`NaN` `~=` + `magnitude` + `ProcessReceipt` idempotente y compra `Essences` server-authoritative verificada en Play Solo (`Need 400 Essences`). Pendiente: asignar `GamePassId` de producción antes de publicar.

## Criterio de Listo
- Checklist de `docs/ART_DIRECTION.md §10` al 100%, compras validadas con `ProcessReceipt` idempotente en servidor, 0 P2W en Ranked y Play Solo consola `null`.
