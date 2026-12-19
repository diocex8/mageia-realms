"""Tests de aceptación por requerimientos de M5 (ADR-004: Feature Acceptance Gate).

Escritos por el Arquitecto en estado ROJO ANTES de implementar M5.
PROHIBIDO suavizar, omitir o modificar estas aserciones para "hacer pasar" M5.
Si una prueba falla, la implementación de M5 se rechaza y se corrige/rehace.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from auditor import auditar_estricto_y_contratos, auditar_legibilidad, auditar_seguridad

RAIZ = Path(__file__).resolve().parent.parent
SRC = RAIZ / "src"

PROFILE_SCHEMA = SRC / "Shared" / "Logic" / "ProfileSchema.luau"
ECONOMY_MATH = SRC / "Shared" / "Logic" / "EconomyForgeMath.luau"
PLAYER_DATA = SRC / "Server" / "PlayerDataService.luau"
ARENA_DROP = SRC / "Server" / "ArenaDropService.luau"
RUNE_FORGE = SRC / "Server" / "RuneForgeService.luau"
QUEST_SERVICE = SRC / "Server" / "QuestService.luau"
SERVER_INIT = SRC / "Server" / "Init.server.luau"
ECONOMY_DOCK = SRC / "Client" / "UI" / "EconomyDockView.luau"
RUNE_FORGE_MODAL = SRC / "Client" / "UI" / "RuneForgeModal.luau"
CLIENT_INIT = SRC / "Client" / "Init.client.luau"
LUNE_SPEC_M5 = RAIZ / "tests" / "luau" / "m5_economy.spec.luau"

MODULOS_M5 = (
    PROFILE_SCHEMA,
    ECONOMY_MATH,
    PLAYER_DATA,
    ARENA_DROP,
    RUNE_FORGE,
    QUEST_SERVICE,
    SERVER_INIT,
    ECONOMY_DOCK,
    RUNE_FORGE_MODAL,
    CLIENT_INIT,
)


def _leer_texto(ruta: Path) -> str:
    return ruta.read_text(encoding="utf-8", errors="replace")


class TestReqM5PersistenceEconomyForgeAcceptance(unittest.TestCase):
    """Cubre REQ-M5-01 a REQ-M5-10 definidos en docs/specs/m5-persistence-economy-forge.md."""

    def test_req_m5_01_profile_schema_puro_y_completo(self) -> None:
        self.assertTrue(PROFILE_SCHEMA.is_file(), "REQ-M5-01: falta src/Shared/Logic/ProfileSchema.luau")
        texto = _leer_texto(PROFILE_SCHEMA)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M5-01: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M5-01: ProfileSchema debe ser puro para Lune")
        for simbolo in (
            "SCHEMA_VERSION",
            "Essences",
            "Basic",
            "Intermediate",
            "Master",
            "Arcane",
            "BuildPresets",
            "Traits",
            "Auras",
            "PityCounter",
            "Mastery",
            "LoginStreak",
            "function ProfileSchema.createDefault",
            "function ProfileSchema.migrate",
            "function ProfileSchema.validateCurrencyDelta",
            "table.freeze",
        ):
            self.assertIn(simbolo, texto, f"REQ-M5-01: falta '{simbolo}' en ProfileSchema.luau")

    def test_req_m5_02_economy_forge_math_puro_odds_pity_y_antifarm(self) -> None:
        self.assertTrue(ECONOMY_MATH.is_file(), "REQ-M5-02: falta src/Shared/Logic/EconomyForgeMath.luau")
        texto = _leer_texto(ECONOMY_MATH)
        self.assertTrue(texto.startswith("--!strict"), "REQ-M5-02: falta --!strict")
        self.assertNotIn("game:GetService", texto, "REQ-M5-02: EconomyForgeMath debe ser puro para Lune")
        for simbolo in (
            "RUNE_TIERS",
            "FORGE_COST",
            "PITY_GUARANTEE_THRESHOLD",
            "MAX_TRAIT_POWER_DELTA",
            "RELIC_ROLL_ODDS",
            "function EconomyForgeMath.canAfford",
            "function EconomyForgeMath.computeForgeUpgrade",
            "function EconomyForgeMath.rollRelicTrait",
            "function EconomyForgeMath.computeQuestProgress",
            "function EconomyForgeMath.computeLoginStreakReward",
            "function EconomyForgeMath.computeAfkRewardScale",
            "math.clamp",
            "table.freeze",
        ):
            self.assertIn(simbolo, texto, f"REQ-M5-02: falta '{simbolo}' en EconomyForgeMath.luau")

    def test_req_m5_03_player_data_service_session_lock_y_bind_to_close(self) -> None:
        self.assertTrue(PLAYER_DATA.is_file(), "REQ-M5-03: falta src/Server/PlayerDataService.luau")
        texto = _leer_texto(PLAYER_DATA)
        for obligatorio in (
            "DataStoreService",
            "ProfileSchema",
            "UpdateAsync",
            "pcall",
            "PlayerRemoving",
            "BindToClose",
            "EconomyStateSync",
            "function PlayerDataService.init",
            "function PlayerDataService.getProfile",
            "function PlayerDataService.isLoaded",
            "function PlayerDataService.addEssences",
            "function PlayerDataService.addRunes",
            "function PlayerDataService.saveBuildPreset",
            "function PlayerDataService.syncClient",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M5-03: falta '{obligatorio}' en PlayerDataService.luau")
        self.assertNotIn("TweenService", texto, "REQ-M5-03: el servidor jamás usa TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M5-03: el servidor jamás instancia partículas")
        self.assertNotIn("InvokeClient", texto, "REQ-M5-03: prohibido RemoteFunction:InvokeClient")

    def test_req_m5_04_arena_drop_service_autoritativo_y_anti_afk(self) -> None:
        self.assertTrue(ARENA_DROP.is_file(), "REQ-M5-04: falta src/Server/ArenaDropService.luau")
        texto = _leer_texto(ARENA_DROP)
        for obligatorio in (
            "PlayerDataService",
            "EconomyForgeMath",
            "DropPickupRequest",
            "function ArenaDropService.init",
            "function ArenaDropService.spawnDrop",
            "PlayerRemoving",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M5-04: falta '{obligatorio}' en ArenaDropService.luau")
        self.assertNotIn("DataStoreService", texto, "REQ-M5-04: ADR-005 prohíbe DataStoreService fuera de PlayerDataService")
        self.assertNotIn("TweenService", texto, "REQ-M5-04: servidor sin TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M5-04: servidor sin ParticleEmitter")
        self.assertNotIn("InvokeClient", texto, "REQ-M5-04: prohibido RemoteFunction:InvokeClient")

    def test_req_m5_05_rune_forge_service_5a1_y_relic_trait_roll(self) -> None:
        self.assertTrue(RUNE_FORGE.is_file(), "REQ-M5-05: falta src/Server/RuneForgeService.luau")
        texto = _leer_texto(RUNE_FORGE)
        for obligatorio in (
            "PlayerDataService",
            "EconomyForgeMath",
            "RuneForgeRequest",
            "RelicRollRequest",
            "computeForgeUpgrade",
            "rollRelicTrait",
            "function RuneForgeService.init",
            "PlayerRemoving",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M5-05: falta '{obligatorio}' en RuneForgeService.luau")
        self.assertNotIn("DataStoreService", texto, "REQ-M5-05: ADR-005 prohíbe DataStoreService fuera de PlayerDataService")
        self.assertNotIn("TweenService", texto, "REQ-M5-05: servidor sin TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M5-05: servidor sin ParticleEmitter")
        self.assertNotIn("InvokeClient", texto, "REQ-M5-05: prohibido RemoteFunction:InvokeClient")

    def test_req_m5_06_quest_service_fail_forward_y_login_streaks(self) -> None:
        self.assertTrue(QUEST_SERVICE.is_file(), "REQ-M5-06: falta src/Server/QuestService.luau")
        texto = _leer_texto(QUEST_SERVICE)
        for obligatorio in (
            "PlayerDataService",
            "EconomyForgeMath",
            "QuestClaimRequest",
            "QuestStateSync",
            "computeQuestProgress",
            "computeLoginStreakReward",
            "function QuestService.init",
            "function QuestService.recordAction",
            "PlayerRemoving",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M5-06: falta '{obligatorio}' en QuestService.luau")
        self.assertNotIn("DataStoreService", texto, "REQ-M5-06: ADR-005 prohíbe DataStoreService fuera de PlayerDataService")
        self.assertNotIn("TweenService", texto, "REQ-M5-06: servidor sin TweenService visual")
        self.assertNotIn("ParticleEmitter", texto, "REQ-M5-06: servidor sin ParticleEmitter")
        self.assertNotIn("InvokeClient", texto, "REQ-M5-06: prohibido RemoteFunction:InvokeClient")

    def test_req_m5_07_economy_dock_view_en_ingles_y_por_tokens(self) -> None:
        self.assertTrue(ECONOMY_DOCK.is_file(), "REQ-M5-07: falta src/Client/UI/EconomyDockView.luau")
        texto = _leer_texto(ECONOMY_DOCK)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "EconomyStateSync",
            "GRIMOIRE",
            "ALTAR",
            "SHOP",
            "Essences",
            "function EconomyDockView.mount",
            "function EconomyDockView.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M5-07: falta '{obligatorio}' en EconomyDockView.luau")
        self.assertNotRegex(
            texto,
            r"Color3\.(fromRGB|new|fromHSV)\s*\(",
            "REQ-M5-07: prohibido Color3 literal en EconomyDockView",
        )

    def test_req_m5_08_rune_forge_modal_con_odds_visibles_y_pity(self) -> None:
        self.assertTrue(RUNE_FORGE_MODAL.is_file(), "REQ-M5-08: falta src/Client/UI/RuneForgeModal.luau")
        texto = _leer_texto(RUNE_FORGE_MODAL)
        for obligatorio in (
            "UITheme",
            "UIAnimator",
            "EconomyForgeMath",
            "RELIC_ROLL_ODDS",
            "PITY_GUARANTEE_THRESHOLD",
            "RuneForgeRequest",
            "RelicRollRequest",
            "EconomyStateSync",
            "CanvasGroup",
            "function RuneForgeModal.mount",
            "function RuneForgeModal.setVisible",
            "function RuneForgeModal.destroy",
            ".Destroying",
        ):
            self.assertIn(obligatorio, texto, f"REQ-M5-08: falta '{obligatorio}' en RuneForgeModal.luau")
        self.assertNotRegex(
            texto,
            r"Color3\.(fromRGB|new|fromHSV)\s*\(",
            "REQ-M5-08: prohibido Color3 literal en RuneForgeModal",
        )

    def test_req_m5_09_inits_y_todos_los_modulos_m5_cumplen_gate(self) -> None:
        srv = _leer_texto(SERVER_INIT)
        for obligatorio in (
            "PlayerDataService",
            "ArenaDropService",
            "RuneForgeService",
            "QuestService",
            "EconomyStateSync",
            "RuneForgeRequest",
            "RelicRollRequest",
            "DropPickupRequest",
            "QuestStateSync",
            "QuestClaimRequest",
        ):
            self.assertIn(obligatorio, srv, f"REQ-M5-09: falta '{obligatorio}' en src/Server/Init.server.luau")

        cli = _leer_texto(CLIENT_INIT)
        for obligatorio in ("MageiaRealmsHUD", "EconomyDockView", "RuneForgeModal"):
            self.assertIn(obligatorio, cli, f"REQ-M5-09: falta '{obligatorio}' en src/Client/Init.client.luau")

        faltantes = [str(ruta.relative_to(RAIZ)) for ruta in MODULOS_M5 if not ruta.is_file()]
        self.assertEqual(faltantes, [], f"REQ-M5-09: faltan módulos M5: {faltantes}")

        res_strict = auditar_estricto_y_contratos(list(MODULOS_M5), strict_required=True)
        self.assertTrue(res_strict.ok, f"REQ-M5-09 strict: {res_strict.mensaje}")

        res_sec = auditar_seguridad(list(MODULOS_M5))
        self.assertTrue(res_sec.ok, f"REQ-M5-09 seguridad: {res_sec.mensaje}")

        res_leg = auditar_legibilidad(list(MODULOS_M5))
        self.assertTrue(res_leg.ok, f"REQ-M5-09 legibilidad: {res_leg.mensaje}")

    def test_req_m5_10_spec_lune_de_m5_presente(self) -> None:
        self.assertTrue(LUNE_SPEC_M5.is_file(), "REQ-M5-10: falta tests/luau/m5_economy.spec.luau")
        texto = _leer_texto(LUNE_SPEC_M5)
        self.assertTrue(texto.startswith("--!strict"))
        self.assertIn("ProfileSchema", texto)
        self.assertIn("EconomyForgeMath", texto)
        self.assertTrue(bool(re.search(r"assert\(", texto)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
