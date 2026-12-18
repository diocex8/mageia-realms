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

    def test_req_m1_11_layout_sin_cajas_blancas_ni_superposicion_y_barras_funcionales(self) -> None:
        hud = _leer_texto(HUD_VIEW)
        bar = _leer_texto(RESOURCE_BAR)
        slot = _leer_texto(HOTBAR_SLOT)
        theme = _leer_texto(UI_THEME)

        # Cero cajas blancas por defecto en CanvasGroup contenedores
        for nombre, texto in (("HUDView", hud), ("ResourceBar", bar), ("HotbarSlot", slot)):
            self.assertIn(
                "BackgroundTransparency = 1",
                texto,
                f"REQ-M1-11: {nombre}.luau debe fijar BackgroundTransparency = 1 en CanvasGroup contenedores (evita cajas blancas opacas)",
            )

        # Apilamiento vertical real en HUDView para prohibir superposición entre barras y hotbar
        self.assertIn(
            "Enum.FillDirection.Vertical",
            hud,
            "REQ-M1-11: HUDView debe usar UIListLayout Vertical para apilar ResourceBars y Hotbar sin superposición",
        )

        # ResourceBar.update debe localizar Fill y GhostFill dentro de Surface (no FindFirstChild superficial)
        self.assertRegex(
            bar,
            r'FindFirstChild\("Fill"\s*,\s*true\)|surface:FindFirstChild\("Fill"\)',
            'REQ-M1-11: ResourceBar.update debe buscar "Fill" recursivamente (o desde Surface); FindFirstChild("Fill") en group siempre da nil',
        )
        self.assertRegex(
            bar,
            r'FindFirstChild\("GhostFill"\s*,\s*true\)|surface:FindFirstChild\("GhostFill"\)',
            'REQ-M1-11: ResourceBar.update debe localizar y animar "GhostFill" al actualizar el recurso',
        )

        # HUDView.setElement debe actualizar realmente las ranuras con el nuevo elemento (no solo pulseReady)
        set_el_match = re.search(r"function\s+HUDView\.setElement\b(.*?)\nend\b", hud, re.DOTALL)
        self.assertIsNotNone(set_el_match, "REQ-M1-11: falta HUDView.setElement")
        set_el_body = set_el_match.group(1) if set_el_match else ""
        self.assertTrue(
            "spellIdFor" in set_el_body or "setSpell" in set_el_body or "updateSpell" in set_el_body,
            "REQ-M1-11: HUDView.setElement debe actualizar los hechizos/paletas de las 5 ranuras al cambiar de elemento",
        )

        # Paleta divina limpia de docs/ART_DIRECTION.md §5 disponible en UITheme
        for token in ("DivineGold", "RunicCrystal"):
            self.assertIn(
                token,
                theme,
                f"REQ-M1-11: UITheme debe incluir '{token}' de docs/ART_DIRECTION.md §5 (Obsidiana + Oro Celestial)",
            )

    def test_req_m1_12_idempotencia_limpia_camara_reactiva_y_animaciones_sobre_surface(self) -> None:
        init_client = _leer_texto(CLIENT_INIT)
        scaler = _leer_texto(SCREEN_SCALER)
        slot = _leer_texto(HOTBAR_SLOT)
        hud = _leer_texto(HUD_VIEW)

        # Prohibido escribir atributos en ReplicatedStorage desde cliente
        self.assertNotIn(
            'ReplicatedStorage:SetAttribute',
            init_client,
            "REQ-M1-12: Init.client.luau no debe mutar atributos en ReplicatedStorage; usar guard sobre PlayerGui:FindFirstChild('MageiaRealmsHUD')",
        )
        self.assertIn(
            'FindFirstChild("MageiaRealmsHUD")',
            init_client,
            'REQ-M1-12: Init.client.luau debe verificar idempotencia local en PlayerGui con FindFirstChild("MageiaRealmsHUD")',
        )

        # ScreenScaler debe reconectar ViewportSize al cambiar CurrentCamera
        self.assertGreaterEqual(
            scaler.count('GetPropertyChangedSignal("ViewportSize")'),
            1,
            "REQ-M1-12: ScreenScaler debe observar ViewportSize",
        )
        self.assertRegex(
            scaler,
            r"local\s+function\s+bindCamera|connectCamera|watchCamera",
            "REQ-M1-12: ScreenScaler debe encapsular la reconexión de ViewportSize cuando cambia workspace.CurrentCamera",
        )

        # HotbarSlot debe aplicar animaciones sobre Surface (no sobre el hijo directo del UIListLayout ni TextButton invisible)
        self.assertRegex(
            slot,
            r"pulseReady\(\s*surface\b|shakeRejected\(\s*surface\b|FindFirstChild\(\"Surface\"\)",
            "REQ-M1-12: HotbarSlot debe dirigir pulseReady/shakeRejected a la capa Surface (UIListLayout bloquea Position en el Slot raíz)",
        )
        # Cuenta regresiva real en HotbarSlot.setCooldown (no un texto congelado)
        self.assertTrue(
            "task.spawn" in slot or "Heartbeat" in slot or "task.delay" in slot,
            "REQ-M1-12: HotbarSlot.setCooldown debe actualizar/limpiar la cuenta regresiva %.1fs hasta terminar",
        )
        # HUDView tipado explícitamente (sin `view: table`)
        self.assertNotRegex(
            hud,
            r":\s*table\b",
            "REQ-M1-12: HUDView debe usar un `export type HUDViewHandle` estricto en vez de `: table` genérico",
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
