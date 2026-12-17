"""Pruebas de los 3 Sub-tests obligatorios de `Mageia Realms`.

TDD: Se escriben PRIMERO contra un módulo `auditor` que aún no existe.
Cada prueba verifica un comportamiento observable con rutas y datos reales.
"""

from __future__ import annotations

import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from auditor import (
    auditar_legibilidad,
    auditar_seguridad,
    auditar_estricto_y_contratos,
    verificar_integridad_documental,
)


class TestSubtest1ContratosEstritos(unittest.TestCase):
    def test_archivo_luau_sin_strict_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Mal.luau"
            ruta.write_text("local x = 1\nreturn x\n", encoding="utf-8")
            resultado = auditar_estricto_y_contratos([ruta], strict_required=True)
            self.assertFalse(resultado.ok)
            self.assertIn("--!strict", resultado.mensaje)

    def test_archivo_luau_con_strict_y_tabla_exportada_pasa(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Bien.luau"
            ruta.write_text(
                "--!strict\nexport type SpellId = string\nlocal M = {}\nreturn M\n",
                encoding="utf-8",
            )
            resultado = auditar_estricto_y_contratos([ruta], strict_required=True)
            self.assertTrue(resultado.ok, resultado.mensaje)

    def test_valores_invalidos_de_hechizo_se_detectan(self) -> None:
        datos = [
            {"id": "Fire_1", "slot": 1, "manaCost": 10, "cooldownSeconds": 1, "baseDamage": 20},
            {"id": "Fire_2", "slot": 9, "manaCost": 0, "cooldownSeconds": -3, "baseDamage": -5},
        ]
        resultado = auditar_estricto_y_contratos([], spells=datos)
        self.assertFalse(resultado.ok)
        self.assertIn("Fire_2", resultado.mensaje)


class TestSubtest2SeguridadAntiExploit(unittest.TestCase):
    def test_invoke_client_prohocacion_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Server.luau"
            ruta.write_text(
                "--!strict\nlocal ok = game:GetService("  # placeholder
                "\nRemote:InvokeClient(player)\n",
                encoding="utf-8",
            )
            resultado = auditar_seguridad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("InvokeClient", resultado.mensaje)

    def test_on_server_event_sin_validacion_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Handler.luau"
            ruta.write_text(
                "--!strict\nRemote.OnServerEvent:Connect(function(player, payload)\n"
                "  player.Character.Humanoid.Health = 0\nend)\n",
                encoding="utf-8",
            )
            resultado = auditar_seguridad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("OnServerEvent", resultado.mensaje)

    def test_on_server_event_con_validacion_pasa(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Handler.luau"
            ruta.write_text(
                "--!strict\nRemote.OnServerEvent:Connect(function(player, payload)\n"
                "  if typeof(payload) ~= \"table\" then return end\n"
                "  if payload.value ~= payload.value then return end\nend)\n",
                encoding="utf-8",
            )
            resultado = auditar_seguridad([ruta])
            self.assertTrue(resultado.ok, resultado.mensaje)

    def test_tween_visual_en_servidor_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "ServerOnly.luau"
            ruta.write_text(
                "--!strict\nTweenService:Create(part, TweenInfo.new(1), { Transparency = 1 }):Play()\n",
                encoding="utf-8",
            )
            resultado = auditar_seguridad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("TweenService", resultado.mensaje)


class TestSubtest3LegibilidadAntiUI(unittest.TestCase):
    def test_funcion_de_35_lineas_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            lineas = ["--!strict", "local function larga()"]
            lineas += ["  local a = 1"] * 35
            lineas += ["end", "return larga"]
            ruta = Path(tmp) / "Larga.luau"
            ruta.write_text("\n".join(lineas), encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("30", resultado.mensaje)

    def test_archivo_de_221_lineas_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Gigante.luau"
            ruta.write_text(
                "--!strict\n" + "\n".join(f"local v{i} = {i}" for i in range(220)),
                encoding="utf-8",
            )
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("220", resultado.mensaje)

    def test_color_hardcodeado_fuera_de_uitheme_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "HUDView.luau"
            ruta.write_text(
                "--!strict\nlocal c = Color3.fromRGB(25, 25, 25)\nreturn c\n",
                encoding="utf-8",
            )
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("Color3.fromRGB", resultado.mensaje)

    def test_nombre_critico_tmp_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Nombres.luau"
            ruta.write_text("--!strict\nlocal tmp = 1\nreturn tmp\n", encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("tmp", resultado.mensaje)

    def test_modulo_limpio_pasa(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Limpio.luau"
            ruta.write_text(
                "--!strict\nlocal UITheme = require(script.Parent.UITheme)\n"
                "local function aplicarTema(frame)\n"
                "  frame.BackgroundColor3 = UITheme.SurfacePanel\n"
                "end\nreturn aplicarTema\n",
                encoding="utf-8",
            )
            resultado = auditar_legibilidad([ruta])
            self.assertTrue(resultado.ok, resultado.mensaje)


class TestIntegridadDocumental(unittest.TestCase):
    def test_faltan_documentos_oficiales_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            base = Path(tmp)
            (base / "kb").mkdir()
            resultado = verificar_integridad_documental(base)
            self.assertFalse(resultado.ok)
            self.assertIn("kb", resultado.mensaje)


if __name__ == "__main__":
    unittest.main(verbosity=2)
