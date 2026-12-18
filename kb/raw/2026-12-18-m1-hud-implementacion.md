---
tipo: raw
estado: crudo
tema: [m1, hud, uianimator, uiresourcebar, hotbar, studio-mcp, correcciones]
fuente: "Implementación M1 en feat/m1-nucleo-ui, sesión 2026-12-18"
creado: 2026-12-18
validado: null
---

# Hallazgos de la Implementación M1 (Núcleo UI/UX Estructural)

## Idea / hallazgo
El HUD estructural de M1 quedó funcional y verificable en Studio, pero la integración real reveló 5 fallos que el gate estático no podía ver:

1. Rojo genera **dos copias** de los bootstraps (`Init` y el contenedor `Server`/`Client`), por lo que `require(script.Parent...)` falla en la copia cuyo padre es el servicio raíz. Solución: rutas absolutas + guard de idempotencia por atributo (`MageiaServerReady`, `MageiaHudMounted`).
2. `UICorner.CornerRadius` y `UIPadding.PaddingLeft` esperan `UDim`, no `UDim2`.
3. `UIListLayout.Padding` espera `UDim`, no `UDim2`.
4. `TextLabel.Font` no acepta objetos `Font`; se usa `FontFace`.
5. `rbxassetid://0` en `ImageLabel.Image` contamina la consola; se omite el `Image` mientras no haya sprites reales de ForgeGUI.

## Contexto
Tests `REQ-M1-01..10` en ROJO + spec `docs/specs/m1-hud.md` + GDD v1.0 + regla 100% inglés visible.

## Detalle paso a paso
1. Implementados 8 módulos nuevos/ajustados bajo `src/`, con TDD y gate estático verde.
2. `rojo build` → `build.rbxlx`; recarga en Studio; playtest y capturas desktop + iPhone 17 Pro (landscape/portrait).
3. Correcciones iterativas hasta consola `null` en las 3 vistas.

## Relación con el proyecto
Cierra M1 funcionalmente; ADR-001 se respetó (cero edición de scripts por MCP, solo open/close/save de place, play, consola y capturas). El arte definitivo sigue en manos del Dueño.

## Siguiente paso
Auditoría del Arquitecto sobre `feat/m1-nucleo-ui`; si aprueba, merge a `main` y arranque de M2.
