"""Tests de aceptación por requerimientos de M6 (ADR-004: Feature Acceptance Gate).

Escritos por el Arquitecto en estado ROJO ANTES de implementar M6.
PROHIBIDO suavizar, omitir o modificar estas aserciones para "hacer pasar" M6.
Si una prueba falla, la implementación de M6 se rechaza y se corrige/rehace.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from auditor import (
    auditar_estricto_y_contratos,
    auditar_legibilidad,
    auditar_paridad_catalogos,
    auditar_seguridad,
)

RAIZ = Path(__file__).resolve().parent.parent
SRC = RAIZ / "src"

TYPES_FILE = SRC / "Shared" / "Types.luau"
CATALOG_V1 = SRC / "Shared" / "ElementCatalogV1.luau"
SPELLS_FILE = SRC / "Shared" / "SpellDefinitions.luau"
UI_THEME = SRC / "Shared" / "UITheme.luau"
VFX_PROFILE = SRC / "Shared" / "ElementVFXProfile.luau"
ASSET_MANIFEST = SRC / "Shared" / "AssetManifest.luau"
MASTERY_MATH = SRC / "Shared" / "Logic" / "MasteryFusionMath.luau"
COMBAT_RULES = SRC / "Shared" / "Logic" / "CombatRules.luau"
STATUS_SERVICE = SRC / "Server" / "StatusEffectService.luau"
MASTERY_SERVICE = SRC / "Server" / "MasteryService.luau"
FUSION_SERVICE = SRC / "Server" / "FusionService.luau"
SERVER_INIT = SRC / "Server" / "Init.server.luau"
GRIMOIRE_MODAL = SRC / "Client" / "UI" / "GrimoireModal.luau"
FUSION_MODAL = SRC / "Client" / "UI" / "FusionAltarModal.luau"
CLIENT_INIT = SRC / "Client" / "Init.client.luau"
LUNE_SPEC_M6 = RAIZ / "tests" / "luau" / "m6_catalog_mastery.spec.luau"

MODULOS_M6 = (
    TYPES_FILE,
    CATALOG_V1,
    SPELLS_FILE,
    UI_THEME,
    VFX_PROFILE,
    ASSET_MANIFEST,
    MASTERY_MATH,
    COMBAT_RULES,
    STATUS_SERVICE,
    MASTERY_SERVICE,
    FUSION_SERVICE,
    SERVER_INIT,
    GRIMOIRE_MODAL,
    FUSION_MODAL,
    CLIENT_INIT,
)

ELEMENTOS_V1 = ("Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm")
NUEVOS_ELEMENTOS_M6 = ("Water", "Wind", "Ice", "Mist", "Storm")
MESHES_WATER_WIND = (
    "WaterWaveCrescent",
    "WaterVortexRing",
    "WaterGeyserColumn",
    "WindSlashArc",
    "WindTornadoRibbon",
    "WindGustRing",
)


def _leer_texto(ruta: Path) -> str:
    return ruta.read_text(encoding="utf-8", errors="replace")


class TestReqM6CatalogMasteryFusionAcceptance(unittest.TestCase):
    """Cubre REQ-M6-01 a REQ-M6-10 definidos en docs/specs/m6-catalog-mastery-fusion.md."""

    def test_req_m6_01_catalogo_v1_35_hechizos_y_tipos_ampliados(self) -> None:
        tipos = _leer_texto(TYPES_FILE)
        for elemento in ELEMENTOS_V1:
            self.assertIn(f'"{elemento}"', tipos, f"REQ-M6-01: falta ElementId '{elemento}' en Types.luau")
        self.assertIn('"Wet"', tipos, "REQ-M6-01: falta StatusKind 'Wet' en Types.luau")

        self.assertTrue(CATALOG_V1.is_file(), "REQ-M6-01: falta src/Shared/ElementCatalogV1.luau")
        catalogo = _leer_texto(CATALOG_V1)
        self.assertTrue(catalogo.startswith("--!strict"), "REQ-M6-01: falta --!strict en ElementCatalogV1.luau")
        self.assertNotIn("game:GetService", catalogo, "REQ-M6-01: ElementCatalogV1 debe ser puro para Lune")
        self.assertNotIn("script.Parent", catalogo, "REQ-M6-01: ElementCatalogV1 no debe usar script.Parent para correr en Lune")
        self.assertIn("table.freeze", catalogo, "REQ-M6-01: falta table.freeze en ElementCatalogV1.luau")

        for elemento in NUEVOS_ELEMENTOS_M6:
            for slot in range(1, 6):
                spell_id = f"{elemento}_{slot}"
                self.assertIn(spell_id, catalogo, f"REQ-M6-01: falta hechizo '{spell_id}' en ElementCatalogV1.luau")

        spells = _leer_texto(SPELLS_FILE)
        self.assertIn("ElementCatalogV1", spells, "REQ-M6-01: SpellDefinitions.luau debe integrar ElementCatalogV1")

    def test_req_m6_02_paridad_7_elementos_35_iconos_y_meshes_v1(self) -> None:
        tema = _leer_texto(UI_THEME)
        vfx = _leer_texto(VFX_PROFILE)
        manifest = _leer_texto(ASSET_MANIFEST)

        for elemento in ELEMENTOS_V1:
            self.assertRegex(
                tema,
                rf"\b{elemento}\s*=\s*\{{",
                f"REQ-M6-02: falta paleta '{elemento}' en UITheme.luau",
            )
            self.assertRegex(
                vfx,
                rf"\b{elemento}\s*=\s*\{{",
                f"REQ-M6-02: falta perfil VFX '{elemento}' en ElementVFXProfile.luau",
            )

        for elemento in ELEMENTOS_V1:
            for slot in range(1, 6):
                spell_id = f"{elemento}_{slot}"
                self.assertRegex(
                    manifest,
                    rf"\b{spell_id}\s*=\s*['\"]rbxassetid",
                    f"REQ-M6-02: falta icono '{spell_id}' en AssetManifest.luau",
                )

        for mesh_name in MESHES_WATER_WIND:
            self.assertIn(mesh_name, manifest, f"REQ-M6-02: falta registro de mesh aprobado '{mesh_name}' en AssetManifest.luau")

        paridad = auditar_paridad_catalogos(RAIZ)
        self.assertTrue(paridad.ok, f"REQ-M6-02 paridad: {paridad.mensaje}")

    def test_req_m6_03_mastery_fusion_math_puro_3_ramas_y_bifurcaciones(self) -> None:
        self.assertTrue(MASTERY_MATH.is_file(), "REQ-M6-03: falta src/Shared/Logic/MasteryFusionMath.luau")
        texto = _leer_texto(MASTERY_MATH)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M6-03: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M6-03: MasteryFusionMath debe ser puro para Lune")
        self.assertNotIn("script.Parent", texto, "REQ-M6-03: MasteryFusionMath debe ser puro sin script.Parent")
        for simbolo in (
            "MAX_MASTERY_LEVEL",
            "FUSION_MASTERY_REQUIREMENT",
            "HARD_TIER_CEILING",
            "AFFINITY_DISCOUNT_RATE",
            "MASTERY_BRANCHES",
            "FUSION_RECIPES",
            "ASCENSION_TIERS",
            "Offensive",
            "Tactical",
            "Kinetic",
            "Ice",
            "Mist",
            "Storm",
            "function MasteryFusionMath.computeMasteryLevel",
            "function MasteryFusionMath.computeBranchModifiers",
            "function MasteryFusionMath.computeCircleVisualTier",
            "function MasteryFusionMath.canUnlockFusion",
            "function MasteryFusionMath.computeKitSustainedDps",
            "math.clamp",
            "table.freeze",
        ):
            self.assertIn(simbolo, texto, f"REQ-M6-03: falta '{simbolo}' en MasteryFusionMath.luau")

    def test_req_m6_04_reacciones_elementales_v1_y_estado_wet(self) -> None:
        reglas = _leer_texto(COMBAT_RULES)
        for obligatorio in ("Firestorm", "Superconduct", "Shatter", "VaporBurst", '"Wet"'):
            self.assertIn(obligatorio, reglas, f"REQ-M6-04: falta '{obligatorio}' en CombatRules.luau")

        status = _leer_texto(STATUS_SERVICE)
        for obligatorio in (
            '"Wet"',
            "CombatRules",
            "resolveReaction",
            "function StatusEffectService.resolveIncomingReaction",
        ):
            self.assertIn(obligatorio, status, f"REQ-M6-04: falta '{obligatorio}' en StatusEffectService.luau")

    def test_req_m6_05_mastery_service_server_authoritative_y_adr005(self) -> None:
        self.assertTrue(MASTERY_SERVICE.is_file(), "REQ-M6-05: falta src/Server/MasteryService.luau")
        texto = _leer_texto(MASTERY_SERVICE)
        for obligatorio in (
            "PlayerDataService",
            "MasteryFusionMath",
            "MasteryUpgradeRequest",
            "MasteryStateSync",
            "function MasteryService.init",
            "function MasteryService.awardMasteryXp",
            "function MasteryService.getVisualTier",
            "PlayerRemoving",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M6-05: falta '{obligatorio}' en MasteryService.luau")
        self.assertNotIn("DataStoreService", texto, "REQ-M6-05: ADR-005 prohíbe DataStoreService fuera de PlayerDataService")
        self.assertNotIn("TweenService", texto, "REQ-M6-05: servidor sin TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M6-05: servidor sin ParticleEmitter")
        self.assertNotIn("InvokeClient", texto, "REQ-M6-05: prohibido RemoteFunction:InvokeClient")

    def test_req_m6_06_fusion_service_bifurcado_y_contrato_ascensiones(self) -> None:
        self.assertTrue(FUSION_SERVICE.is_file(), "REQ-M6-06: falta src/Server/FusionService.luau")
        texto = _leer_texto(FUSION_SERVICE)
        for obligatorio in (
            "PlayerDataService",
            "MasteryFusionMath",
            "FusionUnlockRequest",
            "FusionStateSync",
            "canUnlockFusion",
            "Intermediate",
            "ASCENSION_TIERS",
            "function FusionService.init",
            "PlayerRemoving",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M6-06: falta '{obligatorio}' en FusionService.luau")
        self.assertNotIn("DataStoreService", texto, "REQ-M6-06: ADR-005 prohíbe DataStoreService fuera de PlayerDataService")
        self.assertNotIn("TweenService", texto, "REQ-M6-06: servidor sin TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M6-06: servidor sin ParticleEmitter")
        self.assertNotIn("InvokeClient", texto, "REQ-M6-06: prohibido RemoteFunction:InvokeClient")

    def test_req_m6_07_grimoire_modal_ingles_ramas_y_regla_error_19(self) -> None:
        self.assertTrue(GRIMOIRE_MODAL.is_file(), "REQ-M6-07: falta src/Client/UI/GrimoireModal.luau")
        texto = _leer_texto(GRIMOIRE_MODAL)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "MasteryFusionMath",
            "MasteryUpgradeRequest",
            "MasteryStateSync",
            "SelectElementRequest",
            "CanvasGroup",
            "Surface",
            "GRIMOIRE",
            "OFFENSIVE",
            "TACTICAL",
            "KINETIC",
            "function GrimoireModal.mount",
            "function GrimoireModal.setVisible",
            "function GrimoireModal.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M6-07: falta '{obligatorio}' en GrimoireModal.luau")
        self.assertNotRegex(
            texto,
            r"Color3\.(fromRGB|new|fromHSV)\s*\(",
            "REQ-M6-07: prohibido Color3 literal en GrimoireModal",
        )

    def test_req_m6_08_fusion_altar_modal_bifurcado_y_regla_error_19(self) -> None:
        self.assertTrue(FUSION_MODAL.is_file(), "REQ-M6-08: falta src/Client/UI/FusionAltarModal.luau")
        texto = _leer_texto(FUSION_MODAL)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "MasteryFusionMath",
            "FusionUnlockRequest",
            "FusionStateSync",
            "CanvasGroup",
            "Surface",
            "FUSION ALTAR",
            "Ice",
            "Mist",
            "Storm",
            "function FusionAltarModal.mount",
            "function FusionAltarModal.setVisible",
            "function FusionAltarModal.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M6-08: falta '{obligatorio}' en FusionAltarModal.luau")
        self.assertNotRegex(
            texto,
            r"Color3\.(fromRGB|new|fromHSV)\s*\(",
            "REQ-M6-08: prohibido Color3 literal en FusionAltarModal",
        )

    def test_req_m6_09_inits_19_remotes_y_todos_los_modulos_m6_cumplen_gate(self) -> None:
        srv = _leer_texto(SERVER_INIT)
        for obligatorio in (
            "MasteryService",
            "FusionService",
            "MasteryUpgradeRequest",
            "MasteryStateSync",
            "FusionUnlockRequest",
            "FusionStateSync",
        ):
            self.assertIn(obligatorio, srv, f"REQ-M6-09: falta '{obligatorio}' en src/Server/Init.server.luau")

        cli = _leer_texto(CLIENT_INIT)
        for obligatorio in ("MageiaRealmsHUD", "GrimoireModal", "FusionAltarModal"):
            self.assertIn(obligatorio, cli, f"REQ-M6-09: falta '{obligatorio}' en src/Client/Init.client.luau")

        faltantes = [str(ruta.relative_to(RAIZ)) for ruta in MODULOS_M6 if not ruta.is_file()]
        self.assertEqual(faltantes, [], f"REQ-M6-09: faltan módulos M6: {faltantes}")

        res_strict = auditar_estricto_y_contratos(list(MODULOS_M6), strict_required=True)
        self.assertTrue(res_strict.ok, f"REQ-M6-09 strict: {res_strict.mensaje}")

        res_sec = auditar_seguridad(list(MODULOS_M6))
        self.assertTrue(res_sec.ok, f"REQ-M6-09 seguridad: {res_sec.mensaje}")

        res_leg = auditar_legibilidad(list(MODULOS_M6))
        self.assertTrue(res_leg.ok, f"REQ-M6-09 legibilidad: {res_leg.mensaje}")

    def test_req_m6_10_spec_lune_de_m6_presente(self) -> None:
        self.assertTrue(LUNE_SPEC_M6.is_file(), "REQ-M6-10: falta tests/luau/m6_catalog_mastery.spec.luau")
        texto = _leer_texto(LUNE_SPEC_M6)
        self.assertTrue(texto.startswith("--!strict"))
        self.assertIn("ElementCatalogV1", texto)
        self.assertIn("MasteryFusionMath", texto)
        self.assertIn("CombatRules", texto)
        self.assertTrue(bool(re.search(r"assert\(", texto)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
