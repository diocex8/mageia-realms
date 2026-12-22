"""Pruebas unitarias del auditor 'Lost in the Middle' (`tools/audit_middle_rules.py`).

Verifica sobre workspaces sintéticos (compliant vs violación) que cada detector
atrapa las omisiones reales de inicio/medio/final sin falsos positivos ni negativos.
Respeta ADR-004 (archivo nuevo sin modificar pruebas preexistentes).
"""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from tools.audit_middle_rules import (
    auditar_reglas_por_zona,
    check_bloom_calibrated,
    check_gamepad_selected_object,
    check_mana_orb_semantics_and_billboard,
    check_projectile_synced_speed,
    check_server_waits_windup,
    check_skybox_configured,
    check_ui_sprite_atlas_rect,
    check_vfx_flipbook_texture,
    check_vfx_no_solid_neon,
    check_vfx_real_object_pool,
    clasificar_zona,
    resumir_por_gate,
    resumir_por_zona,
)

RAIZ_REPO = Path(__file__).resolve().parent.parent


def _escribir(base: Path, rel: str, contenido: str) -> None:
    destino = base / rel
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(contenido, encoding="utf-8")


class TestMiddleRulesCompliance(unittest.TestCase):
    def test_clasificar_zona_bordes_exactos(self) -> None:
        self.assertEqual(clasificar_zona(10, 100), (10.0, "INICIO"))
        self.assertEqual(clasificar_zona(25, 100), (25.0, "INICIO"))
        self.assertEqual(clasificar_zona(50, 100), (50.0, "MEDIO"))
        self.assertEqual(clasificar_zona(75, 100), (75.0, "MEDIO"))
        self.assertEqual(clasificar_zona(76, 100), (76.0, "FINAL"))
        self.assertEqual(clasificar_zona(100, 100), (100.0, "FINAL"))

    def test_vfx_flipbook_neon_y_pool_detectan_fallos_y_pasan_cuando_se_corrigen(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            _escribir(
                base,
                "src/Client/VFXMeshLayers.luau",
                """--!strict
local part = prefab:Clone()
part.Material = Enum.Material.Neon
local emitter = Instance.new("ParticleEmitter")
emitter:Emit(12)
part:Destroy()
local endPos = ctx.origin + ctx.direction * 36
""",
            )
            self.assertFalse(check_vfx_flipbook_texture(base)[0])
            self.assertFalse(check_vfx_no_solid_neon(base)[0])
            self.assertFalse(check_vfx_real_object_pool(base)[0])
            self.assertFalse(check_projectile_synced_speed(base)[0])

            _escribir(
                base,
                "src/Client/VFXMeshLayers.luau",
                """--!strict
local part = acquireFromPool(meshKey)
part.Material = Enum.Material.ForceField
local emitter = Instance.new("ParticleEmitter")
emitter.Texture = AssetManifest.VFXFlipbooks.FlameBurst
emitter.FlipbookLayout = Enum.FlipbookLayout.Grid4x4
emitter:Emit(12)
local travelTime = ctx.maxRange / math.max(1, ctx.speed)
""",
            )
            self.assertTrue(check_vfx_flipbook_texture(base)[0])
            self.assertTrue(check_vfx_no_solid_neon(base)[0])
            self.assertTrue(check_vfx_real_object_pool(base)[0])
            self.assertTrue(check_projectile_synced_speed(base)[0])

    def test_server_windup_detecta_hitbox_frame_cero(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            _escribir(
                base,
                "src/Server/SpellDeliveryService.luau",
                """--!strict
function SpellDeliveryService.execute(req, hitbox)
	req.emitVfx("Windup", req.origin, nil)
	for _, t in hitbox.queryModels(req.player, req.def.Id, {}) do end
end
""",
            )
            self.assertFalse(check_server_waits_windup(base)[0])

            _escribir(
                base,
                "src/Server/SpellDeliveryService.luau",
                """--!strict
function SpellDeliveryService.execute(req, hitbox)
	req.emitVfx("Windup", req.origin, nil)
	task.delay(req.def.Windup, function()
		for _, t in hitbox.queryModels(req.player, req.def.Id, {}) do end
	end)
end
""",
            )
            self.assertTrue(check_server_waits_windup(base)[0])

    def test_mana_orb_y_skybox_y_bloom(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            _escribir(
                base,
                "src/Server/ArenaDropSpawner.luau",
                """--!strict
local color = UITheme.HealthFill
board.Size = UDim2.fromScale(4.6, 1.0)
""",
            )
            self.assertFalse(check_mana_orb_semantics_and_billboard(base)[0])

            _escribir(
                base,
                "src/Server/ArenaDropSpawner.luau",
                """--!strict
local color = UITheme.ManaGlow
board.Size = UDim2.fromOffset(110, 28)
""",
            )
            self.assertTrue(check_mana_orb_semantics_and_billboard(base)[0])

            proj = {
                "tree": {
                    "Lighting": {
                        "Sky": {"$className": "Sky", "$properties": {}},
                        "BloomEffect": {"$className": "BloomEffect", "$properties": {"Intensity": 0.9, "Threshold": 0.5}},
                    }
                }
            }
            _escribir(base, "default.project.json", json.dumps(proj))
            self.assertFalse(check_skybox_configured(base)[0])
            self.assertFalse(check_bloom_calibrated(base)[0])

            proj["tree"]["Lighting"]["Sky"]["$properties"] = {
                k: "rbxassetid://12345" for k in ("SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp")
            }
            proj["tree"]["Lighting"]["BloomEffect"]["$properties"] = {"Intensity": 0.25, "Threshold": 1.2}
            _escribir(base, "default.project.json", json.dumps(proj))
            self.assertTrue(check_skybox_configured(base)[0])
            self.assertTrue(check_bloom_calibrated(base)[0])

    def test_gamepad_y_sprite_atlas_detectan_presencia_y_ausencia(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            _escribir(base, "src/Client/UI/HUDView.luau", "--!strict\nreturn {}\n")
            self.assertFalse(check_gamepad_selected_object(base)[0])
            self.assertFalse(check_ui_sprite_atlas_rect(base)[0])

            _escribir(
                base,
                "src/Client/UI/HUDView.luau",
                """--!strict
GuiService.SelectedObject = firstButton
icon.ImageRectOffset = Vector2.new(0, 0)
icon.ImageRectSize = Vector2.new(128, 128)
return {}
""",
            )
            self.assertTrue(check_gamepad_selected_object(base)[0])
            self.assertTrue(check_ui_sprite_atlas_rect(base)[0])

    def test_auditoria_real_del_repo_genera_metricas_por_zona_y_gate(self) -> None:
        resultados = auditar_reglas_por_zona(RAIZ_REPO)
        self.assertEqual(len(resultados), 23)
        por_zona = resumir_por_zona(resultados)
        por_gate = resumir_por_gate(resultados)
        # Todas las zonas deben tener cobertura suficiente para comparar empíricamente
        for zona in ("INICIO", "MEDIO", "FINAL"):
            self.assertGreaterEqual(int(por_zona[zona]["total"]), 5)
        # Reglas con gate automático en código deben mantenerse al 100%
        self.assertEqual(por_gate["CON_GATE"]["pass"], por_gate["CON_GATE"]["total"])


if __name__ == "__main__":
    unittest.main()
