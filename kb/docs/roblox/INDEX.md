# 📚 Índice de Documentación Oficial de Roblox (`kb/docs/roblox/`)

> Espejo curado de **36 guías oficiales** de `Roblox/creator-docs` (CC-BY 4.0) seleccionadas específicamente para construir `Mageia Realms`.
> Ver trazabilidad y hashes en [[docs/roblox/SOURCES]].

## Arquitectura & DataModel
- [[docs/roblox/projects-data-model]] (`projects/data-model.md`) — Jerarquía del DataModel y servicios raíz de Roblox Studio.
- [[docs/roblox/projects-client-server]] (`projects/client-server.md`) — Modelo Cliente-Servidor, replicación y fronteras de autoridad.
- [[docs/roblox/projects-cross-platform]] (`projects/cross-platform.md`) — Diseño cross-platform para PC, Móvil, Tablet y Consola.
- [[docs/roblox/projects-file-based-workflows]] (`projects/file-based-workflows.md`) — Flujos basados en archivos externos (Rojo, Git, CI).

## Studio MCP & Testing
- [[docs/roblox/studio-mcp]] (`studio/mcp.md`) — Servidor MCP nativo de Roblox Studio para agentes de IA.
- [[docs/roblox/studio-mcp-open-cloud]] (`studio/mcp-open-cloud.md`) — Integración MCP con Open Cloud y herramientas externas.
- [[docs/roblox/studio-testing-modes]] (`studio/testing-modes.md`) — Modos de prueba en Studio (Play, Run, Multi-Client Server).
- [[docs/roblox/studio-device-simulator]] (`studio/device-simulator.md`) — Emulador de dispositivos móviles, resoluciones y controles táctiles.
- [[docs/roblox/studio-network-simulator]] (`studio/network-simulator.md`) — Simulador de latencia de red y pérdida de paquetes.

## Luau & Scripting
- [[docs/roblox/luau-type-checking]] (`luau/type-checking.md`) — Tipado estricto (--!strict), tipos exportados y refinamiento en Luau.
- [[docs/roblox/scripting-locations]] (`scripting/locations.md`) — Dónde ubicar Server Scripts, LocalScripts y ModuleScripts.
- [[docs/roblox/scripting-module]] (`scripting/module.md`) — Arquitectura modular con ModuleScripts, caché y carga.
- [[docs/roblox/scripting-scheduler]] (`scripting/scheduler.md`) — Task Scheduler (Heartbeat, RenderStepped, Stepped) y presupuesto por frame.
- [[docs/roblox/scripting-attributes]] (`scripting/attributes.md`) — Atributos replicados en instancias y configuración declarativa.
- [[docs/roblox/scripting-debounce]] (`scripting/debounce.md`) — Patrones de debounce y cooldown para prevenir spam de eventos.

## Networking & Seguridad
- [[docs/roblox/events-remote]] (`scripting/events/remote.md`) — RemoteEvents, UnreliableRemoteEvents y comunicación Cliente-Servidor.
- [[docs/roblox/events-bindable]] (`scripting/events/bindable.md`) — BindableEvents y desacoplamiento dentro de la misma frontera.
- [[docs/roblox/security-tactics]] (`scripting/security/security-tactics.md`) — Tácticas oficiales anti-exploit y validación en el servidor.
- [[docs/roblox/security-client-server-boundary]] (`scripting/security/client-server-boundary.md`) — Protección de la frontera Cliente-Servidor y datos autoritativos.
- [[docs/roblox/security-defensive-design]] (`scripting/security/defensive-design.md`) — Diseño defensivo para combate, economía y validación geométrica.
- [[docs/roblox/security-network-ownership]] (`scripting/security/network-ownership.md`) — Network Ownership de física y prevención de exploits de movimiento.

## UI/UX & Motion
- [[docs/roblox/ui-on-screen-containers]] (`ui/on-screen-containers.md`) — ScreenGui, ScreenInsets (DeviceSafeInsets), DisplayOrder y ResetOnSpawn.
- [[docs/roblox/ui-position-and-size]] (`ui/position-and-size.md`) — UDim2 (Scale vs Offset), AnchorPoint y posicionamiento responsive.
- [[docs/roblox/ui-size-modifiers]] (`ui/size-modifiers.md`) — UIScale, UIAspectRatioConstraint y UISizeConstraint.
- [[docs/roblox/ui-appearance-modifiers]] (`ui/appearance-modifiers.md`) — UIGradient, UIStroke, UICorner y capas visuales ricas.
- [[docs/roblox/ui-list-flex-layouts]] (`ui/list-flex-layouts.md`) — UIListLayout y UIFlexItem para hotbars y barras adaptables.
- [[docs/roblox/ui-animation]] (`ui/animation.md`) — TweenService, EasingStyles (Back, Quad, Quint) y microinteracciones UI.
- [[docs/roblox/ui-buttons]] (`ui/buttons.md`) — TextButton, ImageButton, estados interactivos y feedback táctil.
- [[docs/roblox/ui-9-slice]] (`ui/9-slice.md`) — 9-Slice design para marcos ornamentados escalables sin distorsión.

## VFX, Animación & Audio
- [[docs/roblox/effects-particle-emitters]] (`effects/particle-emitters.md`) — ParticleEmitter, curvas NumberSequence/ColorSequence y ráfagas Emit().
- [[docs/roblox/effects-beams]] (`effects/beams.md`) — Beams entre Attachments para rayos, láseres y canalizaciones.
- [[docs/roblox/effects-highlighting]] (`effects/highlighting.md`) — Instancia Highlight para feedback de impacto (hit-flash) y siluetas.
- [[docs/roblox/sound-objects]] (`sound/objects.md`) — Sonidos 2D (UI) y 3D posicionales (Attachments/Parts), PlaybackSpeed y RollOff.

## Input, DataStores & Performance
- [[docs/roblox/input-action-system]] (`input/input-action-system.md`) — Sistema de acciones de entrada multiplataforma (Teclado, Táctil, Gamepad).
- [[docs/roblox/datastores-best-practices]] (`cloud-services/data-stores/best-practices.md`) — Buenas prácticas de DataStoreService, caché, session-lock y límites.
- [[docs/roblox/performance-design]] (`performance-optimization/design.md`) — Diseño para 60+ FPS, presupuesto de memoria, instancias y red.
