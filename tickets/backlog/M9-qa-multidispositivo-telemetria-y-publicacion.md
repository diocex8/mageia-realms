---
id: M9
titulo: "QA Multidispositivo (PC/Móvil/Consola), Optimización 60 FPS, Telemetría LiveOps RFY y Publicación"
estado: backlog
depende_de: ["M8"]
---

# M9 — QA Multidispositivo, Optimización Extrema 60 FPS, Telemetría y Publicación RFY

> **Fuentes:** `docs/TESTING.md`, `kb/wiki/estrategia-crecimiento-roblox.md`, `kb/ideas/BACKLOG.md` (`IDEA-115`, `IDEA-116`).

## Entregables QA, Optimización y LiveOps (OpenCode + Arquitecto)
- [ ] **Matriz multidispositivo (`Device Simulator`):** PC `1080p`/`4K`/`Ultrawide`, iPhone/iPad landscape & portrait (**incluido ajuste definitivo de margen inferior del HUD sobre el thumbstick nativo en portrait**) y Consola (foco visible `GuiService.SelectedObject` + navegación Gamepad).
- [ ] **Pruebas de estrés y red:** `Network Simulator` a `200 ms` (verificar predicción de `Windup` fluida), `Multi-Client 2+ Players` (sincronización VFX/hitboxes/parry/bounties) y `MicroProfiler` estable a **60 FPS** en móvil (object pooling, culling, límites de partículas/mallas).
- [ ] **Observabilidad ligera LiveOps (`AnalyticsService`):** telemetría de balance (tasa de uso/victoria por elemento/hechizo), duración de combates y embudo RFY 28 días (`< 30 s` al primer hechizo, `D1 ≥ 16%`, `D7 ≥ 6%`).
- [ ] **Preparación Update 1 (Semana 2 RFY) + Publicación:** `roblox-publish-checklist` al 100%, miniaturas/iconos de alto QPTR y plan de parche Semana 2 (`Earth` + `Plasma [Magitec]`).

## Criterio de Listo
- Gate 100% verde (`python main.py --check`, `--test`, `stylua`, `selene`, `lune`, `rojo build`), 60 FPS en móvil, 0 fugas `.Destroying`, 0 errores en consola y checklist de publicación firmado.
