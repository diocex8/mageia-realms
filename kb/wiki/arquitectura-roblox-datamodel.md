---
tipo: wiki
estado: validada
tema: [arquitectura, roblox, datamodel, networking, seguridad, rojo, mcp]
fuente: "Roblox/creator-docs (projects/data-model.md, projects/client-server.md, scripting/security/security-tactics.md) + PLANNING.md §1-§2"
creado: 2026-12-06
validado: 2026-12-06
---

# Arquitectura del `DataModel` en Roblox Studio, Seguridad Server-Authoritative y Flujo Rojo + MCP

> **Resumen en 1 línea:** Cómo se distribuyen y comunican los servicios de Roblox Studio (`ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts`, `Workspace`, `Lighting`, `SoundService`) para lograr combate instantáneo a 60+ FPS con 0 vulnerabilidades de exploit y 0 acoplamiento entre mecánicas y arte.

## Lo Esencial (Reglas Inquebrantables)
1. **Separación de fronteras (`Client-Server Boundary`):**
   - `ServerScriptService` y `ServerStorage` nunca se replican al cliente; ningún exploiter puede descompilar su bytecode. Ahí vive toda la lógica de daño, maná, cooldowns, estados (`Burn`, `Stun`, `Freeze`) y `DataStoreService`.
   - `ReplicatedStorage/Shared` contiene únicamente contratos de tipos (`Types.luau`), datos declarativos de lectura (`SpellDefinitions.luau`), tokens visuales (`UITheme.luau`, `ElementVFXProfile.luau`) y utilidades puras (`UIAnimator.luau`).
   - `StarterPlayer/StarterPlayerScripts/Client` contiene los controladores de input, cámara, renderizado de VFX local, audio y montaje programático de la UI en `Players.LocalPlayer.PlayerGui`.
2. **Autoridad Híbrida Rojo + Studio MCP:**
   - **Rojo (`default.project.json`)** mapea `src/Shared`, `src/Server` y `src/Client` hacia el `DataModel`. Todo código `.luau` se versiona en Git.
   - **Roblox Studio MCP** se usa para ensamblar mapas en `Workspace`, configurar `Lighting` (`Atmosphere`, `BloomEffect`, `BlurEffect`), prefabricar emisores de partículas en `ReplicatedStorage/Assets/VFX` y ejecutar diagnósticos en vivo.
3. **Combate Híbrido: Validación en Servidor + VFX Predicho en Cliente:**
   - El cliente reproduce la animación de `Windup` al instante y envía `{ spellId, aimDirection, clientTimestamp }` por `CastSpellRequest` (`RemoteEvent`).
   - El servidor valida tipos, anti-`NaN`, rate-limit, maná, cooldown y estado no-aturdido; calcula el impacto con `OverlapParams`/`RaycastParams` y emite `ReplicateSpellVFX` (`UnreliableRemoteEvent`) a todos los clientes para que rendericen las 4 fases del hechizo localmente.

## Límites y Trampas
- Nunca guardar estado mutable de combate en atributos del `Character` sin control del servidor.
- Nunca usar `RemoteFunction:InvokeClient`.
- Nunca acoplar colores o IDs de assets dentro de `CombatService.luau`; usar siempre `SpellDefinitions.luau` y `ElementVFXProfile.luau`.

## Relacionadas
- [[wiki/INDEX]] · [[wiki/sistema-ui-ux-antigenerico]] · [[wiki/errores-conocidos]]
- `PLANNING.md §1–§2`
