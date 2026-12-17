---
id: M1
titulo: "Núcleo UI/UX Reactivo: ScreenScaler, HUDView (Barras Líquidas + Hotbar 5 Slots) y Cooldown Radial"
estado: hacer
depende_de: ["F0"]
---

# M1 — Núcleo UI/UX Anti-Genérico (`ScreenScaler` + `HUDView` + `UIAnimator`)

## Entregables
- [ ] `src/Client/UI/ScreenScaler.luau` (`DeviceSafeInsets`, `UIScale` base `1920x1080` con boost táctil móvil ≥ 48px).
- [ ] `src/Client/UI/HUDView.luau` (Barras de Vida y Maná con `UIGradient` animado y barra fantasma de daño; Hotbar de 5 ranuras con `CanvasGroup`, teclas `[1]-[5]` y barrido de cooldown).
- [ ] Pruebas del Sub-test 1 y Sub-test 3 verificando 0 colores/fuentes hardcodeados y conexión completa a `UITheme` + `UIAnimator`.

## Criterio de Listo
- `python main.py --check` 100% en verde + HUD montado por código en `PlayerGui` sin `Offset` rígido.
