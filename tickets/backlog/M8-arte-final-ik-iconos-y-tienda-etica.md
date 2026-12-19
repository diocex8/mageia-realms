---
id: M8
titulo: "Arte Final (Iconos Style Lock Hades, Animaciones IK R15, Firma Sonora) y Tienda / Monetización Ética"
estado: backlog
depende_de: ["M7"]
---

# M8 — Arte Final 3D/IK, Iconos *Hades*, Firma Sonora y Tienda / Monetización Ética

> **Fuentes:** `docs/ART_DIRECTION.md §7, §8, §9 y §10`, `docs/GDD.md §5`, `kb/wiki/estrategia-crecimiento-roblox.md`, `kb/ideas/BACKLOG.md` (`IDEA-125`, `IDEA-126`, `IDEA-129`).

## Entregables Arte, Auras, Cosméticos 3D y Audio (Antigravity Pro / Blender + ForgeGUI + Studio MCP)
- [ ] **Iconos `512×512` PNG transparentes (`ForgeGUI Style Lock` tipo *Hades*):** 1 icono maestro aprobado por el Dueño antes de producir los ~30 iconos de hechizos + `Essences` + las `4 Tiered Runes` (0 texto, 0 marcos quemados).
- [ ] **Prestigio Visual y Cosméticos 3D (`IDEA-125`, `IDEA-126`):** paquete de **Auras** (Maestría, Relic Traits, Bounties, Temporada), **Corona 3D de Killstreak**, **Grimorio Vivo flotante**, **Skins de Círculos Mágicos** y **Finishers** cinematográficos optimizados en Blender/VFX.
- [ ] **Animaciones IK R15 en Blender (1 pista por FBX):** postura de casteo ligero, carga de Ultimate, *Mana-Step* aéreo, *Arcane Guard/Parry* y *Basic Magic M1* reproducidas con marcadores sincronizados a las 4 fases (`GetMarkerReachedSignal`).
- [ ] **Firma Sonora (`SoundService` + `AudioController`):** `SoundGroups` (`Master`, `SFX_Combat`, `SFX_UI`, `Ambience`, `Music`), sub-bajos `50–80 Hz` en impacto, armónicos cristalinos en windup, choque seco estilo *Sekiro* en parry, campana rúnica de eventos y toques de piedra/oro en UI.

## Entregables Tienda y Monetización Ética (`src/` — OpenCode)
- [ ] **`ShopService` + `ShopModal` (Server-Authoritative, `MarketplaceService` — `IDEA-129`):**
  - **Cosméticos y Temporada:** Auras de Prestigio/Temporada, Skins de Círculos Mágicos, Finishers, Títulos y **Season Pass**.
  - **Gamepasses QoL y Social:** **Build Presets extra (3–5 loadouts guardables)**, `2x Essences`, `2x Mastery`, **`VIP`** (aura + título + cofre diario), **Servidor Privado + Herramientas Dojo**, forja ágil y **`Gifting`** de Gamepasses a amigos.
  - **Dev Products controlados:** Packs de Runas y aceleradores ligeros (todo elemento desbloqueable 100% jugando).
  - **Candado inquebrantable:** ningún producto pagado rompe la envolvente `±10%` de combate ni otorga ventaja en `Ranked 1v1/2v2`.

## Criterio de Listo
- Checklist de `docs/ART_DIRECTION.md §10` al 100%, compras validadas con `ProcessReceipt` idempotente en servidor, 0 P2W en Ranked y Play Solo consola `null`.
