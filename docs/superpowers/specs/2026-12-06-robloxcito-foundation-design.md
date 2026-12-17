# MAGEIA REALMS — Especificación de Diseño de Fundación y Arquitectura (`F0`)

> **Fecha:** 2026-12-06 · **Estado:** Aprobado por el Dueño · **Rama:** `main` (Fundación F0)

## 1. Intención y Propósito
Establecer la base arquitectónica, documental, de reglas de prompting (Claude), base de conocimiento (`kb/`), documentos oficiales de Roblox (`kb/docs/roblox/`), skills (`.agents/skills/`) y validación automatizada (`main.py --check`) para construir un juego de combate elemental en Roblox Studio que:
1. Replique en su **Etapa A (`M1`–`M4`)** las mecánicas, fluidez y *game feel* de *Elemental Battlegrounds*.
2. Evolucione en su **Etapa B (`M5`)** hacia una dirección de arte e identidad propia sin reescribir el motor de combate, gracias al desacoplamiento total entre mecánicas (`CombatService`, `SpellDefinitions`) y presentación (`UITheme`, `UIAnimator`, `ElementVFXProfile`).

## 2. Metas, No-Metas y Anti-Metas
- **Metas:**
  - Código 100% Luau `--!strict` versionado en Git con Rojo (`src/`) y probado en vivo con Roblox Studio MCP.
  - UI 100% programática y animada (`UITheme` + `UIAnimator`), responsive en PC, Móvil y Consola.
  - Combate Server-Authoritative inmune a exploits de daño/cooldown/maná, con VFX replicados vía `UnreliableRemoteEvent`.
  - Gate automatizado de 3 Sub-tests (`python main.py --check`) ejecutable en `< 1s`.
- **No-Metas en F0:** Implementar todos los elementos o mapas finales antes de cerrar el núcleo UI (`M1`) y el motor de combate (`M2`).
- **Anti-Metas (Fracaso aunque "funcione"):**
  - Pedirle pantallas completas a ForgeGUI que se vean estáticas y genéricas.
  - Hardcodear colores, fuentes o partículas dentro de la lógica de combate.
  - Animar partículas o `TweenService` visuales desde el servidor.

## 3. Enfoques Evaluados y Decisión
1. **Enfoque 1 (Elegido): Autoridad Híbrida Rojo (`src/`) + Roblox Studio MCP + Gate Python 3 Sub-tests.**
   - *Por qué gana:* Une el control de versiones, testing y reglas de legibilidad humana de `auto-cotization` y `std agent` con la inspección espacial en vivo del MCP de Roblox Studio, sin conflictos de sobrescritura.
2. **Enfoque 2 (Descartado): Solo Studio MCP sin Rojo ni validador local.**
   - *Por qué se descarta:* Imposible auditar regresiones en Git, sin tests automatizados y propenso a perder scripts en un archivo binario `.rbxl`.
3. **Enfoque 3 (Descartado): Generar toda la UI como imágenes en ForgeGUI.**
   - *Por qué se descarta:* Gasta créditos rápido, no escala bien entre 4K y móvil, y carece de gradientes animados y microinteracciones físicas.
