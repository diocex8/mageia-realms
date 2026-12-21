"""Pruebas unitarias de los Guardrails en Código (ARCH-01..05) de Mageia Realms.

Valida que el motor de auditoría bloquee antipatrones reales antes de escribir features:
- ARCH-01: WaitForChild sin timeout, Init sin pcall y LoadingScreen sin failsafe (#35).
- ARCH-02: Primitivas UI sueltas (UICorner/UIStroke/UIGradient) y addDiamond fuera de Kits.
- ARCH-03: BuilderSans prohibido en UITheme.FontDisplay.
- ARCH-04: SpellCombatProfile obligatorio con 5 fases estructurales y paridad de hechizos.
- ARCH-05: Mutación de Motor6D.C0 prohibida (#36); exige PreSimulation .Transform + AnimationPriority.
"""

from __future__ import annotations

import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from auditor import (
    auditar_animacion_dinamica,
    auditar_bloqueo_design_system,
    auditar_bootstrap_sin_bloqueo,
    auditar_contrato_fases_combate,
    auditar_tipografia_arcana,
)


class TestArchGuardrails(unittest.TestCase):
    def test_arch01_detecta_wait_sin_timeout_y_pasa_con_failsafe(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            ui = raiz / "src" / "Client" / "UI"
            ui.mkdir(parents=True)
            (ui / "LoadingScreen.luau").write_text("--!strict\nreturn {}\n", encoding="utf-8")
            (raiz / "src" / "Client" / "Init.client.luau").write_text(
                "--!strict\nlocal r = game:WaitForChild('Remotes')\n",
                encoding="utf-8",
            )
            malo = auditar_bootstrap_sin_bloqueo(raiz)
            self.assertFalse(malo.ok)
            self.assertIn("WaitForChild", malo.mensaje)

            (ui / "LoadingScreen.luau").write_text(
                "--!strict\ntask.delay(3.5, function() end)\nreturn {}\n",
                encoding="utf-8",
            )
            (raiz / "src" / "Client" / "Init.client.luau").write_text(
                "--!strict\nlocal ok = pcall(function() local r = game:WaitForChild('Remotes', 5) end)\n",
                encoding="utf-8",
            )
            bueno = auditar_bootstrap_sin_bloqueo(raiz)
            self.assertTrue(bueno.ok, bueno.mensaje)

    def test_arch02_bloquea_primitivas_y_diamantes_fuera_de_kits(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            ui = raiz / "src" / "Client" / "UI"
            ui.mkdir(parents=True)
            vista = ui / "LobbyMenuView.luau"
            vista.write_text(
                "--!strict\nlocal c = Instance.new('UICorner')\nModalKit.addDiamond(card)\n",
                encoding="utf-8",
            )
            malo = auditar_bloqueo_design_system(raiz)
            self.assertFalse(malo.ok)
            self.assertIn("UICorner", malo.mensaje)
            self.assertIn("addDiamond", malo.mensaje)

            vista.write_text("--!strict\nMagitecKit.applyRunicPanel(card)\n", encoding="utf-8")
            (ui / "MagitecKit.luau").write_text(
                "--!strict\nlocal c = Instance.new('UICorner')\nlocal s = Instance.new('UIStroke')\n",
                encoding="utf-8",
            )
            bueno = auditar_bloqueo_design_system(raiz)
            self.assertTrue(bueno.ok, bueno.mensaje)

    def test_arch03_bloquea_buildersans_en_font_display(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            shared = raiz / "src" / "Shared"
            shared.mkdir(parents=True)
            theme = shared / "UITheme.luau"
            theme.write_text(
                "--!strict\nUITheme.FontDisplay = Font.new('rbxasset://fonts/families/BuilderSans.json')\n",
                encoding="utf-8",
            )
            malo = auditar_tipografia_arcana(raiz)
            self.assertFalse(malo.ok)
            self.assertIn("BuilderSans", malo.mensaje)

            theme.write_text(
                "--!strict\nUITheme.FontDisplay = Font.new('rbxasset://fonts/families/Cinzel.json')\n",
                encoding="utf-8",
            )
            bueno = auditar_tipografia_arcana(raiz)
            self.assertTrue(bueno.ok, bueno.mensaje)

    def test_arch04_exige_spell_combat_profile_con_5_fases(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            shared = raiz / "src" / "Shared"
            shared.mkdir(parents=True)
            (shared / "SpellDefinitions.luau").write_text(
                "--!strict\nSpells.Fire_1 = { Id = 'Fire_1' }\nreturn table.freeze(Spells)\n",
                encoding="utf-8",
            )
            faltante = auditar_contrato_fases_combate(raiz)
            self.assertFalse(faltante.ok)
            self.assertIn("SpellCombatProfile", faltante.mensaje)

            (shared / "SpellCombatProfile.luau").write_text(
                "--!strict\nlocal Profiles = {\n"
                "  Fire_1 = { Anticipation = 0.16, Active = 0.20, Recovery = 0.14, AnimationKey = 'CastLight', Counterplay = 'Parryable' },\n"
                "}\nreturn table.freeze(Profiles)\n",
                encoding="utf-8",
            )
            bueno = auditar_contrato_fases_combate(raiz)
            self.assertTrue(bueno.ok, bueno.mensaje)

    def test_arch05_bloquea_c0_estatico_y_exige_presimulation_transform(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            client = raiz / "src" / "Client"
            client.mkdir(parents=True)
            anim = client / "CharacterAnimationController.luau"
            anim.write_text(
                "--!strict\nTweenService:Create(joint, info, { C0 = target }):Play()\n",
                encoding="utf-8",
            )
            malo = auditar_animacion_dinamica(raiz)
            self.assertFalse(malo.ok)
            self.assertIn("Motor6D.C0", malo.mensaje)

            anim.write_text(
                "--!strict\ntrack.Priority = Enum.AnimationPriority.Action2\n"
                "RunService.PreSimulation:Connect(function(dt) joint.Transform = offset end)\n",
                encoding="utf-8",
            )
            bueno = auditar_animacion_dinamica(raiz)
            self.assertTrue(bueno.ok, bueno.mensaje)


if __name__ == "__main__":
    unittest.main(verbosity=2)
