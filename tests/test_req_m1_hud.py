"""Tests de aceptación por requerimientos de M1 (ADR-004: Feature Acceptance Gate).

Escritos por el Arquitecto en estado ROJO ANTES de implementar M1.
PROHIBIDO suavizar, omitir o modificar estas aserciones para "hacer pasar" M1.
Si una prueba falla, la implementación de M1 se rechaza y se corrige/rehace.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from auditor import auditar_estricto_y_contratos, auditar_legibilidad

RAIZ = Path(__file__).resolve().parent.parent
SRC = RAIZ / "src"

SCREEN_SCALE_MATH = SRC / "Shared" / "Logic" / "ScreenScaleMath.luau"
SCREEN_SCALER = SRC / "Client" / "UI" / "ScreenScaler.luau"
RESOURCE_BAR = SRC / "Client" / "UI" / "ResourceBar.luau"
HOTBAR_SLOT = SRC / "Client" / "UI" / "HotbarSlot.luau"
HUD_VIEW = SRC / "Client" / "UI" / "HUDView.luau"
CLIENT_INIT = SRC / "Client" / "Init.client.luau"
UI_ANIMATOR = SRC / "Shared" / "UIAnimator.luau"
UI_THEME = SRC / "Shared" / "UITheme.luau"
LUNE_SPEC = RAIZ / "tests" / "luau" / "m1_scale.spec.luau"

MODULOS_UI_M1 = (SCREEN_SCALER, RESOURCE_BAR, HOTBAR_SLOT, HUD_VIEW)


def _leer_texto(ruta: Path) -> str:
    return ruta.read_text(encoding="utf-8", errors="replace")


class TestReqM1HudAcceptance(unittest.TestCase):
    """Cubre REQ-M1-01 a REQ-M1-10 definidos en docs/specs/m1-hud.md."""

    def test_req_m1_01_screen_scale_math_puro_y_acotado(self) -> None:
        self.assertTrue(SCREEN_SCALE_MATH.is_file(), "REQ-M1-01: falta src/Shared/Logic/ScreenScaleMath.luau")
        texto = _leer_texto(SCREEN_SCALE_MATH)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M1-01: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M1-01: lógica pura no debe usar game:GetService")
        self.assertIn("function ScreenScaleMath.computeScale", texto)
        self.assertIn("function ScreenScaleMath.computeTouchSlotPixels", texto)
        self.assertIn("1920", texto)
        self.assertIn("1080", texto)
        self.assertIn("48", texto)
        self.assertIn("table.freeze", texto)

    def test_req_m1_02_screen_scaler_device_safe_insets_y_viewport(self) -> None:
        self.assertTrue(SCREEN_SCALER.is_file(), "REQ-M1-02: falta src/Client/UI/ScreenScaler.luau")
        texto = _leer_texto(SCREEN_SCALER)
        self.assertIn("ScreenScaleMath", texto)
        self.assertIn("DeviceSafeInsets", texto)
        self.assertIn("UIScale", texto)
        self.assertIn("ViewportSize", texto)
        self.assertIn("function ScreenScaler.attach", texto)
        self.assertIn(".Destroying", texto)

    def test_req_m1_03_resource_bar_liquida_con_barra_fantasma(self) -> None:
        self.assertTrue(RESOURCE_BAR.is_file(), "REQ-M1-03: falta src/Client/UI/ResourceBar.luau")
        texto = _leer_texto(RESOURCE_BAR)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "CanvasGroup",
            "UIGradient",
            "GhostFill",
            "TextScaled",
            "UIPadding",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M1-03: falta '{obligatorio}' en ResourceBar.luau")
        self.assertIn("function ResourceBar.new", texto)

    def test_req_m1_04_hotbar_slot_tres_capas_daltonismo_y_animacion(self) -> None:
        self.assertTrue(HOTBAR_SLOT.is_file(), "REQ-M1-04: falta src/Client/UI/HotbarSlot.luau")
        texto = _leer_texto(HOTBAR_SLOT)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "AssetManifest",
            "iconFor",
            "CanvasGroup",
            "UIAspectRatioConstraint",
            "UIGradient",
            "UIStroke",
            "ClipsDescendants",
            "%.1f",
            "bindInteractiveButton",
            "animateCooldownSweep",
            "pulseReady",
            "shakeRejected",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M1-04: falta '{obligatorio}' en HotbarSlot.luau")
        self.assertIn("function HotbarSlot.new", texto)

    def test_req_m1_05_hud_view_orquesta_barras_y_cinco_ranuras(self) -> None:
        self.assertTrue(HUD_VIEW.is_file(), "REQ-M1-05: falta src/Client/UI/HUDView.luau")
        texto = _leer_texto(HUD_VIEW)
        for obligatorio in (
            "ResourceBar",
            "HotbarSlot",
            "UIListLayout",
            "UITheme",
            "SpellDefinitions",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M1-05: falta '{obligatorio}' en HUDView.luau")
        for metodo in (
            "function HUDView.mount",
            "setElement",
            "updateHealth",
            "updateMana",
            "triggerCooldown",
            "showInsufficientMana",
            "destroy",
        ):
            self.assertIn(metodo, texto, f"REQ-M1-05: falta método/contrato '{metodo}' en HUDView.luau")

    def test_req_m1_06_client_init_monta_screen_scaler_y_hud_view(self) -> None:
        texto = _leer_texto(CLIENT_INIT)
        self.assertIn("MageiaRealmsHUD", texto)
        self.assertIn("DeviceSafeInsets", texto)
        self.assertIn("ResetOnSpawn = false", texto)
        self.assertIn("ScreenScaler", texto)
        self.assertIn("HUDView", texto)
        self.assertNotIn("return screenGui", texto, "REQ-M1-06: LocalScript no debe retornar screenGui")

    def test_req_m1_07_modulos_m1_cumplen_estricto_legibilidad_y_cero_tokens_hardcodeados(self) -> None:
        rutas = [SCREEN_SCALE_MATH, *MODULOS_UI_M1, CLIENT_INIT, UI_ANIMATOR, UI_THEME]
        faltantes = [str(ruta.relative_to(RAIZ)) for ruta in rutas if not ruta.is_file()]
        self.assertEqual(faltantes, [], f"REQ-M1-07: faltan módulos M1: {faltantes}")

        res_strict = auditar_estricto_y_contratos(rutas, strict_required=True)
        self.assertTrue(res_strict.ok, f"REQ-M1-07 strict: {res_strict.mensaje}")

        res_leg = auditar_legibilidad(rutas)
        self.assertTrue(res_leg.ok, f"REQ-M1-07 legibilidad/anti-UI: {res_leg.mensaje}")

    def test_req_m1_08_uianimator_corrige_f05_y_expone_primitivos_m1(self) -> None:
        texto = _leer_texto(UI_ANIMATOR)
        self.assertIn("isHovered", texto, "REQ-M1-08: UIAnimator debe rastrear isHovered para touch/móvil")
        self.assertNotRegex(
            texto,
            r"local\s+target\s*=\s*mask\.Size",
            "REQ-M1-08: animateCooldownSweep no debe capturar mask.Size en vuelo; usar UDim2.fromScale(1, 0)",
        )
        self.assertIn("UDim2.fromScale(1, 0)", texto, "REQ-M1-08: cooldown sweep debe terminar en UDim2.fromScale(1, 0)")
        self.assertNotIn("EasingStyle.Back", texto.split("openModal")[0], "REQ-M1-08: Back prohibido en botones")
        for metodo in (
            "function UIAnimator.pulseReady",
            "function UIAnimator.shakeRejected",
            "function UIAnimator.tweenBarFill",
        ):
            self.assertIn(metodo, texto, f"REQ-M1-08: falta '{metodo}' en UIAnimator.luau")

    def test_req_m1_09_uitheme_tres_pesos_tipograficos_y_tokens_de_barras(self) -> None:
        texto = _leer_texto(UI_THEME)
        self.assertIn("FontWeight.Bold", texto, "REQ-M1-09: FontDisplay debe usar Enum.FontWeight.Bold")
        self.assertIn("FontWeight.Regular", texto, "REQ-M1-09: FontBody debe usar Enum.FontWeight.Regular")
        self.assertTrue(
            "FontWeight.Medium" in texto or "FontWeight.SemiBold" in texto,
            "REQ-M1-09: FontLabel debe usar Enum.FontWeight.Medium o SemiBold",
        )
        for token in ("HealthFill", "ManaFill", "GhostFill", "table.freeze"):
            self.assertIn(token, texto, f"REQ-M1-09: falta token '{token}' en UITheme.luau")

    def test_req_m1_10_spec_lune_de_escala_presente(self) -> None:
        self.assertTrue(LUNE_SPEC.is_file(), "REQ-M1-10: falta tests/luau/m1_scale.spec.luau")
        texto = _leer_texto(LUNE_SPEC)
        self.assertTrue(texto.startswith("--!strict"))
        self.assertIn("ScreenScaleMath", texto)
        self.assertTrue(bool(re.search(r"assert\(", texto)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
