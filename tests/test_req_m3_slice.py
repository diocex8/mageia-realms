"""Tests de aceptación por requerimientos de M3 (ADR-004: Feature Acceptance Gate).

Escritos por el Arquitecto en estado ROJO ANTES de implementar M3.
PROHIBIDO suavizar, omitir o modificar estas aserciones para "hacer pasar" M3.
Si una prueba falla, la implementación de M3 se rechaza y se corrige/rehace.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from auditor import auditar_estricto_y_contratos, auditar_legibilidad, auditar_seguridad

RAIZ = Path(__file__).resolve().parent.parent
SRC = RAIZ / "src"

ARCANE_FLOW_MATH = SRC / "Shared" / "Logic" / "ArcaneFlowMath.luau"
AUDIO_CTRL = SRC / "Client" / "AudioController.luau"
VFX_CTRL = SRC / "Client" / "VFXController.luau"
INPUT_CTRL = SRC / "Client" / "InputController.luau"
CLIENT_INIT = SRC / "Client" / "Init.client.luau"
SURGE_SERVICE = SRC / "Server" / "SurgeBoonService.luau"
SERVER_INIT = SRC / "Server" / "Init.server.luau"
LUNE_SPEC_M3 = RAIZ / "tests" / "luau" / "m3_slice.spec.luau"

MODULOS_M3 = (
    ARCANE_FLOW_MATH,
    AUDIO_CTRL,
    VFX_CTRL,
    INPUT_CTRL,
    CLIENT_INIT,
    SURGE_SERVICE,
    SERVER_INIT,
)


def _leer_texto(ruta: Path) -> str:
    return ruta.read_text(encoding="utf-8", errors="replace")


class TestReqM3VerticalSliceAcceptance(unittest.TestCase):
    """Cubre REQ-M3-01 a REQ-M3-10 definidos en docs/specs/m3-vertical-slice.md."""

    def test_req_m3_01_arcane_flow_math_puro_y_completo(self) -> None:
        self.assertTrue(ARCANE_FLOW_MATH.is_file(), "REQ-M3-01: falta src/Shared/Logic/ArcaneFlowMath.luau")
        texto = _leer_texto(ARCANE_FLOW_MATH)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M3-01: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M3-01: lógica pura no debe usar game:GetService")
        for simbolo in (
            "function ArcaneFlowMath.computePitch",
            "function ArcaneFlowMath.computeShakeIntensity",
            "function ArcaneFlowMath.canTriggerManaStep",
            "function ArcaneFlowMath.pickSurgeBoons",
            "table.freeze",
        ):
            self.assertIn(simbolo, texto, f"REQ-M3-01: falta '{simbolo}' en ArcaneFlowMath.luau")

    def test_req_m3_02_arcane_flow_math_guardias_y_cotas(self) -> None:
        self.assertTrue(ARCANE_FLOW_MATH.is_file(), "REQ-M3-02: falta ArcaneFlowMath.luau")
        texto = _leer_texto(ARCANE_FLOW_MATH)
        self.assertIn("25", texto, "REQ-M3-02: atenuación de CameraShake debe usar divisor de distancia 25")
        self.assertIn("math.clamp", texto, "REQ-M3-02: pitch y shake deben estar acotados con math.clamp")
        self.assertRegex(texto, r"==\s*[A-Za-z_]\w*|~=\s*[A-Za-z_]\w*", "REQ-M3-02: faltan guardias anti-NaN")

    def test_req_m3_03_audio_controller_pitch_y_limpieza(self) -> None:
        self.assertTrue(AUDIO_CTRL.is_file(), "REQ-M3-03: falta src/Client/AudioController.luau")
        texto = _leer_texto(AUDIO_CTRL)
        for obligatorio in (
            "ElementVFXProfile",
            "AssetManifest",
            "ArcaneFlowMath",
            "PlaybackSpeed",
            "function AudioController.playSpellPhase",
            "function AudioController.playUiSfx",
            "function AudioController.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M3-03: falta '{obligatorio}' en AudioController.luau")
        self.assertNotRegex(
            texto,
            r"rbxassetid://[1-9]\d*",
            "REQ-M3-03: prohibido hardcodear IDs rbxassetid:// fuera de AssetManifest/ElementVFXProfile",
        )

    def test_req_m3_04_vfx_controller_cuatro_fases_pool_y_shake(self) -> None:
        self.assertTrue(VFX_CTRL.is_file(), "REQ-M3-04: falta src/Client/VFXController.luau")
        texto = _leer_texto(VFX_CTRL)
        for obligatorio in (
            "ElementVFXProfile",
            "ArcaneFlowMath",
            "TweenService",
            "ReplicateSpellVFX",
            "Windup",
            "Release",
            "Travel",
            "Impact",
            "Highlight",
            "function VFXController.init",
            "function VFXController.playPhase",
            "function VFXController.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M3-04: falta '{obligatorio}' en VFXController.luau")
        self.assertRegex(texto, r"pool|Pool", "REQ-M3-04: VFXController debe implementar object pooling")
        self.assertNotRegex(
            texto,
            r"Color3\.(fromRGB|new|fromHSV)\s*\(",
            "REQ-M3-04: VFXController debe leer colores exclusivamente desde ElementVFXProfile",
        )

    def test_req_m3_05_input_controller_cas_prediccion_y_limpieza(self) -> None:
        self.assertTrue(INPUT_CTRL.is_file(), "REQ-M3-05: falta src/Client/InputController.luau")
        texto = _leer_texto(INPUT_CTRL)
        for obligatorio in (
            "ContextActionService",
            "CastSpellRequest",
            "CombatStateSync",
            "CombatRules",
            "ArcaneFlowMath",
            "VFXController",
            "AudioController",
            "UnbindAction",
            "function InputController.init",
            "function InputController.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M3-05: falta '{obligatorio}' en InputController.luau")

    def test_req_m3_06_client_init_monta_vertical_slice(self) -> None:
        texto = _leer_texto(CLIENT_INIT)
        for obligatorio in ("MageiaRealmsHUD", "ScreenScaler", "HUDView", "VFXController", "InputController"):
            self.assertIn(obligatorio, texto, f"REQ-M3-06: falta '{obligatorio}' en src/Client/Init.client.luau")

    def test_req_m3_07_surge_boon_service_autoritativo_y_bloqueado_en_ranked(self) -> None:
        self.assertTrue(SURGE_SERVICE.is_file(), "REQ-M3-07: falta src/Server/SurgeBoonService.luau")
        texto = _leer_texto(SURGE_SERVICE)
        for obligatorio in (
            "ArcaneFlowMath",
            "Ranked",
            "1.25",
            "PlayerRemoving",
            ".Destroying",
            "function SurgeBoonService.init",
            "function SurgeBoonService.offerBoons",
            "function SurgeBoonService.getActiveMultiplier",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M3-07: falta '{obligatorio}' en SurgeBoonService.luau")
        self.assertNotIn("TweenService", texto, "REQ-M3-07: el servidor jamás usa TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M3-07: el servidor jamás instancia partículas")
        self.assertNotIn("InvokeClient", texto, "REQ-M3-07: prohibido RemoteFunction:InvokeClient")

    def test_req_m3_08_server_init_registra_surge_boons(self) -> None:
        texto = _leer_texto(SERVER_INIT)
        for obligatorio in ("CombatService", "SurgeBoonService", "SurgeBoonOffer", "SurgeBoonSelect"):
            self.assertIn(obligatorio, texto, f"REQ-M3-08: falta '{obligatorio}' en src/Server/Init.server.luau")
        self.assertNotRegex(
            texto,
            r"Instance\.new\s*\([^,)]+,",
            "REQ-M3-08: prohibido Instance.new de 2 argumentos (Selene parent_property)",
        )

    def test_req_m3_09_modulos_m3_cumplen_seguridad_y_legibilidad(self) -> None:
        faltantes = [str(ruta.relative_to(RAIZ)) for ruta in MODULOS_M3 if not ruta.is_file()]
        self.assertEqual(faltantes, [], f"REQ-M3-09: faltan módulos M3: {faltantes}")

        res_strict = auditar_estricto_y_contratos(list(MODULOS_M3), strict_required=True)
        self.assertTrue(res_strict.ok, f"REQ-M3-09 strict: {res_strict.mensaje}")

        res_sec = auditar_seguridad(list(MODULOS_M3))
        self.assertTrue(res_sec.ok, f"REQ-M3-09 seguridad: {res_sec.mensaje}")

        res_leg = auditar_legibilidad(list(MODULOS_M3))
        self.assertTrue(res_leg.ok, f"REQ-M3-09 legibilidad: {res_leg.mensaje}")

    def test_req_m3_10_spec_lune_de_m3_presente(self) -> None:
        self.assertTrue(LUNE_SPEC_M3.is_file(), "REQ-M3-10: falta tests/luau/m3_slice.spec.luau")
        texto = _leer_texto(LUNE_SPEC_M3)
        self.assertTrue(texto.startswith("--!strict"))
        self.assertIn("ArcaneFlowMath", texto)
        self.assertTrue(bool(re.search(r"assert\(", texto)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
