"""Tests de aceptación por requerimientos de M2 (ADR-004: Feature Acceptance Gate).

Escritos por el Arquitecto en estado ROJO ANTES de implementar M2.
PROHIBIDO suavizar, omitir o modificar estas aserciones para "hacer pasar" M2.
Si una prueba falla, la implementación de M2 se rechaza y se corrige/rehace.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from auditor import auditar_estricto_y_contratos, auditar_legibilidad, auditar_seguridad

RAIZ = Path(__file__).resolve().parent.parent
SRC = RAIZ / "src"

COMBAT_RULES = SRC / "Shared" / "Logic" / "CombatRules.luau"
STATUS_SERVICE = SRC / "Server" / "StatusEffectService.luau"
HITBOX_SERVICE = SRC / "Server" / "HitboxService.luau"
COMBAT_SERVICE = SRC / "Server" / "CombatService.luau"
SERVER_INIT = SRC / "Server" / "Init.server.luau"
LUNE_SPEC_M2 = RAIZ / "tests" / "luau" / "m2_combat.spec.luau"

MODULOS_M2 = (COMBAT_RULES, STATUS_SERVICE, HITBOX_SERVICE, COMBAT_SERVICE, SERVER_INIT)


def _leer_texto(ruta: Path) -> str:
    return ruta.read_text(encoding="utf-8", errors="replace")


class TestReqM2CombatAcceptance(unittest.TestCase):
    """Cubre REQ-M2-01 a REQ-M2-10 definidos en docs/specs/m2-combat.md."""

    def test_req_m2_01_combat_rules_puro_y_completo(self) -> None:
        self.assertTrue(COMBAT_RULES.is_file(), "REQ-M2-01: falta src/Shared/Logic/CombatRules.luau")
        texto = _leer_texto(COMBAT_RULES)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M2-01: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M2-01: lógica pura no debe usar game:GetService")
        for simbolo in (
            "function CombatRules.canCast",
            "function CombatRules.computeManaRegen",
            "function CombatRules.computeDiminishingReturn",
            "function CombatRules.resolveParry",
            "function CombatRules.resolveReaction",
            "table.freeze",
        ):
            self.assertIn(simbolo, texto, f"REQ-M2-01: falta '{simbolo}' en CombatRules.luau")

    def test_req_m2_02_diminishing_returns_constantes_y_guardias(self) -> None:
        self.assertTrue(COMBAT_RULES.is_file(), "REQ-M2-02: falta CombatRules.luau")
        texto = _leer_texto(COMBAT_RULES)
        self.assertIn("0.5", texto, "REQ-M2-02: 2.º CC debe aplicar factor 0.5")
        self.assertIn("8", texto, "REQ-M2-02: ventana DR debe ser de 8 segundos")
        self.assertIn("4", texto, "REQ-M2-02: inmunidad al 3.º CC debe ser de 4 segundos")

    def test_req_m2_03_parry_y_guardia_en_combat_rules(self) -> None:
        self.assertTrue(COMBAT_RULES.is_file(), "REQ-M2-03: falta CombatRules.luau")
        texto = _leer_texto(COMBAT_RULES)
        self.assertIn("0.28", texto, "REQ-M2-03: ventana de parry perfecto debe ser <= 0.28s")
        self.assertIn("0.45", texto, "REQ-M2-03: guardia sostenida debe mitigar 55% (factor 0.45)")
        self.assertIn("deflected", texto, "REQ-M2-03: resolveParry debe devolver campo deflected")

    def test_req_m2_04_reacciones_elementales_acotadas(self) -> None:
        self.assertTrue(COMBAT_RULES.is_file(), "REQ-M2-04: falta CombatRules.luau")
        texto = _leer_texto(COMBAT_RULES)
        for reaccion in ("Firestorm", "Superconduct", "Shatter"):
            self.assertIn(reaccion, texto, f"REQ-M2-04: falta reacción '{reaccion}' en CombatRules.luau")

    def test_req_m2_05_status_effect_service_con_dr_y_limpieza(self) -> None:
        self.assertTrue(STATUS_SERVICE.is_file(), "REQ-M2-05: falta src/Server/StatusEffectService.luau")
        texto = _leer_texto(STATUS_SERVICE)
        for obligatorio in (
            "CombatRules",
            "Burn",
            "Stun",
            "Freeze",
            "Knockback",
            "function StatusEffectService.applyStatus",
            "function StatusEffectService.isStunned",
            "function StatusEffectService.getActiveStatuses",
            "function StatusEffectService.clearPlayer",
            "PlayerRemoving",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M2-05: falta '{obligatorio}' en StatusEffectService.luau")

    def test_req_m2_06_hitbox_service_server_authoritative(self) -> None:
        self.assertTrue(HITBOX_SERVICE.is_file(), "REQ-M2-06: falta src/Server/HitboxService.luau")
        texto = _leer_texto(HITBOX_SERVICE)
        for obligatorio in (
            "OverlapParams",
            "RaycastParams",
            "FilterDescendantsInstances",
            "Humanoid",
            "function HitboxService.queryTargets",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M2-06: falta '{obligatorio}' en HitboxService.luau")
        self.assertRegex(
            texto,
            r"GetPartBoundsInRadius|GetPartBoundsInBox",
            "REQ-M2-06: HitboxService debe usar consultas espaciales nativas (GetPartBoundsInRadius/Box)",
        )
        self.assertIn(":Raycast(", texto, "REQ-M2-06: HitboxService debe usar workspace:Raycast para proyectiles/dashes")

    def test_req_m2_07_combat_service_orquesta_validacion_y_replicacion_vfx(self) -> None:
        self.assertTrue(COMBAT_SERVICE.is_file(), "REQ-M2-07: falta src/Server/CombatService.luau")
        texto = _leer_texto(COMBAT_SERVICE)
        for obligatorio in (
            "SpellDefinitions",
            "CombatRules",
            "HitboxService",
            "StatusEffectService",
            "CombatStateSync",
            "ReplicateSpellVFX",
            "FireClient",
            "FireAllClients",
            "PlayerRemoving",
            ".Destroying",
            "function CombatService.init",
            "function CombatService.handleCastRequest",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M2-07: falta '{obligatorio}' en CombatService.luau")
        self.assertNotIn("TweenService", texto, "REQ-M2-07: el servidor JAMÁS instancia TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M2-07: el servidor JAMÁS instancia partículas")

    def test_req_m2_08_server_init_conecta_combat_service(self) -> None:
        texto = _leer_texto(SERVER_INIT)
        self.assertIn("CombatService", texto, "REQ-M2-08: Init.server.luau debe requerir e inicializar CombatService")
        self.assertIn("CombatService.init", texto, "REQ-M2-08: Init.server.luau debe invocar CombatService.init()")
        self.assertIn(
            "handleCastRequest",
            texto,
            "REQ-M2-08: Init.server.luau debe conectar SpellRequestService.connect con CombatService.handleCastRequest",
        )

    def test_req_m2_09_modulos_m2_cumplen_seguridad_y_legibilidad(self) -> None:
        faltantes = [str(ruta.relative_to(RAIZ)) for ruta in MODULOS_M2 if not ruta.is_file()]
        self.assertEqual(faltantes, [], f"REQ-M2-09: faltan módulos M2: {faltantes}")

        res_strict = auditar_estricto_y_contratos(list(MODULOS_M2), strict_required=True)
        self.assertTrue(res_strict.ok, f"REQ-M2-09 strict: {res_strict.mensaje}")

        res_sec = auditar_seguridad(list(MODULOS_M2))
        self.assertTrue(res_sec.ok, f"REQ-M2-09 seguridad: {res_sec.mensaje}")

        res_leg = auditar_legibilidad(list(MODULOS_M2))
        self.assertTrue(res_leg.ok, f"REQ-M2-09 legibilidad: {res_leg.mensaje}")

    def test_req_m2_10_spec_lune_de_combate_presente(self) -> None:
        self.assertTrue(LUNE_SPEC_M2.is_file(), "REQ-M2-10: falta tests/luau/m2_combat.spec.luau")
        texto = _leer_texto(LUNE_SPEC_M2)
        self.assertTrue(texto.startswith("--!strict"))
        self.assertIn("CombatRules", texto)
        self.assertTrue(bool(re.search(r"assert\(", texto)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
