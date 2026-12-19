"""Tests de aceptación por requerimientos de M4 (ADR-004: Feature Acceptance Gate).

Escritos por el Arquitecto en estado ROJO ANTES de implementar M4.
PROHIBIDO suavizar, omitir o modificar estas aserciones para "hacer pasar" M4.
Si una prueba falla, la implementación de M4 se rechaza y se corrige/rehace.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from auditor import auditar_estricto_y_contratos, auditar_legibilidad, auditar_seguridad

RAIZ = Path(__file__).resolve().parent.parent
SRC = RAIZ / "src"

BALANCE_MATH = SRC / "Shared" / "Logic" / "CombatBalanceMath.luau"
ASSET_MANIFEST = SRC / "Shared" / "AssetManifest.luau"
COMBAT_DEPTH = SRC / "Server" / "CombatDepthService.luau"
TRAINING_DUMMY = SRC / "Server" / "TrainingDummyService.luau"
SERVER_INIT = SRC / "Server" / "Init.server.luau"
RELIC_SKIN = SRC / "Client" / "UI" / "RelicSkinDecorator.luau"
RESOURCE_BAR = SRC / "Client" / "UI" / "ResourceBar.luau"
HOTBAR_SLOT = SRC / "Client" / "UI" / "HotbarSlot.luau"
LOADING_SCREEN = SRC / "Client" / "UI" / "LoadingScreen.luau"
DOJO_OVERLAY = SRC / "Client" / "UI" / "DojoDebugOverlay.luau"
IMPACT_JUICE = SRC / "Client" / "ImpactJuiceController.luau"
CLIENT_INIT = SRC / "Client" / "Init.client.luau"
LUNE_SPEC_M4 = RAIZ / "tests" / "luau" / "m4_balance.spec.luau"

MODULOS_M4 = (
    BALANCE_MATH,
    ASSET_MANIFEST,
    COMBAT_DEPTH,
    TRAINING_DUMMY,
    SERVER_INIT,
    RELIC_SKIN,
    RESOURCE_BAR,
    HOTBAR_SLOT,
    LOADING_SCREEN,
    DOJO_OVERLAY,
    IMPACT_JUICE,
    CLIENT_INIT,
)


def _leer_texto(ruta: Path) -> str:
    return ruta.read_text(encoding="utf-8", errors="replace")


class TestReqM4CombatBalanceHudAcceptance(unittest.TestCase):
    """Cubre REQ-M4-01 a REQ-M4-10 definidos en docs/specs/m4-combat-balance-hud.md."""

    def test_req_m4_01_combat_balance_math_puro_y_completo(self) -> None:
        self.assertTrue(BALANCE_MATH.is_file(), "REQ-M4-01: falta src/Shared/Logic/CombatBalanceMath.luau")
        texto = _leer_texto(BALANCE_MATH)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M4-01: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M4-01: lógica pura no debe usar game:GetService")
        for simbolo in (
            "function CombatBalanceMath.computeM1Step",
            "function CombatBalanceMath.canTriggerEvasive",
            "function CombatBalanceMath.canTriggerAirManaStep",
            "function CombatBalanceMath.computeSoftLockWeight",
            "function CombatBalanceMath.validateKeybind",
            "function CombatBalanceMath.computeElementTtk",
            "function CombatBalanceMath.isWithinBalanceEnvelope",
            "function CombatBalanceMath.computeRemainingCooldown",
            "table.freeze",
        ):
            self.assertIn(simbolo, texto, f"REQ-M4-01: falta '{simbolo}' en CombatBalanceMath.luau")

    def test_req_m4_02_combat_balance_math_guardias_y_reglas(self) -> None:
        self.assertTrue(BALANCE_MATH.is_file(), "REQ-M4-02: falta CombatBalanceMath.luau")
        texto = _leer_texto(BALANCE_MATH)
        self.assertIn("math.clamp", texto, "REQ-M4-02: pesos/valores deben acotarse con math.clamp")
        self.assertRegex(texto, r"==\s*[A-Za-z_]\w*|~=\s*[A-Za-z_]\w*", "REQ-M4-02: faltan guardias anti-NaN")
        for reservada in ("Space", "Escape", "LeftShift"):
            self.assertIn(reservada, texto, f"REQ-M4-02: validateKeybind debe bloquear tecla reservada '{reservada}'")

    def test_req_m4_03_asset_manifest_registra_ui_v11_y_meshes_m3(self) -> None:
        texto = _leer_texto(ASSET_MANIFEST)
        for token in (
            "UI",
            "RelicBarFrame",
            "RelicBarDividerTick",
            "RelicCrestMedallion",
            "RelicSlotFrame",
            "AstrolabeRingOuter",
            "AstrolabeRingInner",
            "VFXMeshes",
            "FireProjectileCone",
            "FireImpactRing",
            "FirePillarCrown",
            "LightningBoltArc",
            "LightningImpactStar",
            "LightningStaticRing",
            "SliceCenters",
            "Rect.new(142, 84, 882, 172)",
            "Rect.new(134, 134, 378, 378)",
        ):
            self.assertIn(token, texto, f"REQ-M4-03: falta '{token}' en src/Shared/AssetManifest.luau")

    def test_req_m4_04_combat_depth_service_m1_evasive_y_respawn_rapido(self) -> None:
        self.assertTrue(COMBAT_DEPTH.is_file(), "REQ-M4-04: falta src/Server/CombatDepthService.luau")
        texto = _leer_texto(COMBAT_DEPTH)
        for obligatorio in (
            "CombatBalanceMath",
            "StatusEffectService",
            "RespawnTime",
            "BasicAttackRequest",
            "EvasiveRequest",
            "PlayerRemoving",
            ".Destroying",
            "function CombatDepthService.init",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M4-04: falta '{obligatorio}' en CombatDepthService.luau")
        self.assertNotIn("TweenService", texto, "REQ-M4-04: el servidor jamás usa TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M4-04: el servidor jamás instancia partículas")
        self.assertNotIn("InvokeClient", texto, "REQ-M4-04: prohibido RemoteFunction:InvokeClient")

    def test_req_m4_05_training_dummy_service_autoritativo(self) -> None:
        self.assertTrue(TRAINING_DUMMY.is_file(), "REQ-M4-05: falta src/Server/TrainingDummyService.luau")
        texto = _leer_texto(TRAINING_DUMMY)
        for obligatorio in (
            "DummyTelemetrySync",
            "function TrainingDummyService.init",
            "function TrainingDummyService.recordHit",
            "function TrainingDummyService.getStats",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M4-05: falta '{obligatorio}' en TrainingDummyService.luau")
        self.assertNotIn("TweenService", texto, "REQ-M4-05: el servidor jamás usa TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M4-05: el servidor jamás instancia partículas")
        self.assertNotIn("InvokeClient", texto, "REQ-M4-05: prohibido RemoteFunction:InvokeClient")

    def test_req_m4_06_relic_skin_decorator_9slice_limpio_y_conectado(self) -> None:
        self.assertTrue(RELIC_SKIN.is_file(), "REQ-M4-06: falta src/Client/UI/RelicSkinDecorator.luau")
        skin = _leer_texto(RELIC_SKIN)
        for obligatorio in (
            "AssetManifest",
            "UITheme",
            "Enum.ScaleType.Slice",
            "SliceCenters",
            "RelicBarFrame",
            "RelicBarDividerTick",
            "RelicCrestMedallion",
            "RelicSlotFrame",
            "0.25",
            "0.5",
            "0.75",
            "function RelicSkinDecorator.applyBarSkin",
            "function RelicSkinDecorator.applySlotSkin",
        ):
            self.assertIn(obligatorio, skin, f"REQ-M4-06: falta '{obligatorio}' en RelicSkinDecorator.luau")
        self.assertIn("RelicSkinDecorator", _leer_texto(RESOURCE_BAR), "REQ-M4-06: ResourceBar debe aplicar RelicSkinDecorator")
        self.assertIn("RelicSkinDecorator", _leer_texto(HOTBAR_SLOT), "REQ-M4-06: HotbarSlot debe aplicar RelicSkinDecorator")

    def test_req_m4_07_loading_screen_astrolabe_awakening_v12(self) -> None:
        self.assertTrue(LOADING_SCREEN.is_file(), "REQ-M4-07: falta src/Client/UI/LoadingScreen.luau")
        texto = _leer_texto(LOADING_SCREEN)
        for obligatorio in (
            "UITheme",
            "AssetManifest",
            "AstrolabeRingOuter",
            "AstrolabeRingInner",
            "DeviceSafeInsets",
            "MAGEIA REALMS",
            "Fire",
            "Water",
            "Wind",
            "Lightning",
            "function LoadingScreen.mount",
            "function LoadingScreen.setProgress",
            "function LoadingScreen.dismiss",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M4-07: falta '{obligatorio}' en LoadingScreen.luau")

    def test_req_m4_08_dojo_overlay_e_impact_juice_controller(self) -> None:
        self.assertTrue(DOJO_OVERLAY.is_file(), "REQ-M4-08: falta src/Client/UI/DojoDebugOverlay.luau")
        dojo = _leer_texto(DOJO_OVERLAY)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "DummyTelemetrySync",
            "function DojoDebugOverlay.init",
            "function DojoDebugOverlay.toggle",
            "function DojoDebugOverlay.toggleHitboxes",
            "function DojoDebugOverlay.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, dojo, f"REQ-M4-08: falta '{obligatorio}' en DojoDebugOverlay.luau")

        self.assertTrue(IMPACT_JUICE.is_file(), "REQ-M4-08: falta src/Client/ImpactJuiceController.luau")
        juice = _leer_texto(IMPACT_JUICE)
        for obligatorio in (
            "ElementVFXProfile",
            "SpellDefinitions",
            "ReplicateSpellVFX",
            "ColorCorrectionEffect",
            "0.05",
            "Ultimate",
            "function ImpactJuiceController.init",
            "function ImpactJuiceController.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, juice, f"REQ-M4-08: falta '{obligatorio}' en ImpactJuiceController.luau")
        self.assertNotRegex(
            juice,
            r"Color3\.(fromRGB|new|fromHSV)\s*\(",
            "REQ-M4-08: ImpactJuiceController debe leer colores desde ElementVFXProfile",
        )

    def test_req_m4_09_inits_y_todos_los_modulos_m4_cumplen_gate(self) -> None:
        srv = _leer_texto(SERVER_INIT)
        for obligatorio in (
            "CombatDepthService",
            "TrainingDummyService",
            "BasicAttackRequest",
            "EvasiveRequest",
            "DummyTelemetrySync",
        ):
            self.assertIn(obligatorio, srv, f"REQ-M4-09: falta '{obligatorio}' en src/Server/Init.server.luau")

        cli = _leer_texto(CLIENT_INIT)
        for obligatorio in ("MageiaRealmsHUD", "DojoDebugOverlay", "ImpactJuiceController"):
            self.assertIn(obligatorio, cli, f"REQ-M4-09: falta '{obligatorio}' en src/Client/Init.client.luau")

        faltantes = [str(ruta.relative_to(RAIZ)) for ruta in MODULOS_M4 if not ruta.is_file()]
        self.assertEqual(faltantes, [], f"REQ-M4-09: faltan módulos M4: {faltantes}")

        res_strict = auditar_estricto_y_contratos(list(MODULOS_M4), strict_required=True)
        self.assertTrue(res_strict.ok, f"REQ-M4-09 strict: {res_strict.mensaje}")

        res_sec = auditar_seguridad(list(MODULOS_M4))
        self.assertTrue(res_sec.ok, f"REQ-M4-09 seguridad: {res_sec.mensaje}")

        res_leg = auditar_legibilidad(list(MODULOS_M4))
        self.assertTrue(res_leg.ok, f"REQ-M4-09 legibilidad: {res_leg.mensaje}")

    def test_req_m4_10_spec_lune_de_m4_presente(self) -> None:
        self.assertTrue(LUNE_SPEC_M4.is_file(), "REQ-M4-10: falta tests/luau/m4_balance.spec.luau")
        texto = _leer_texto(LUNE_SPEC_M4)
        self.assertTrue(texto.startswith("--!strict"))
        self.assertIn("CombatBalanceMath", texto)
        self.assertTrue(bool(re.search(r"assert\(", texto)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
