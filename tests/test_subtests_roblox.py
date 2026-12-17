"""Pruebas de los 3 Sub-tests obligatorios y del hardening F0.5 de Mageia Realms.

TDD: los tests nuevos (AUD-01..06, AUD-09/13) se escriben ANTES del fix.
Cada prueba verifica un comportamiento observable con rutas y datos reales.
"""

from __future__ import annotations

import io
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

import main
from auditor import (
    auditar_estricto_y_contratos,
    auditar_legibilidad,
    auditar_paridad_catalogos,
    auditar_seguridad,
    medir_longitud_funciones,
    verificar_integridad_documental,
)


class TestSubtest1ContratosEstritos(unittest.TestCase):
    def test_archivo_luau_sin_strict_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Mal.luau"
            ruta.write_text("local value = 1\nreturn value\n", encoding="utf-8")
            resultado = auditar_estricto_y_contratos([ruta], strict_required=True)
            self.assertFalse(resultado.ok)
            self.assertIn("--!strict", resultado.mensaje)

    def test_archivo_luau_con_strict_y_tabla_exportada_pasa(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Bien.luau"
            ruta.write_text(
                "--!strict\nexport type SpellId = string\nlocal Module = {}\nreturn Module\n",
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


class TestAUD01LongitudConBloquesInternos(unittest.TestCase):
    def test_funcion_con_if_interno_de_35_lineas_se_detecta(self) -> None:
        lineas = ["--!strict", "local function castSpell()", "  local value = 1"]
        lineas += ["  if value > 0 then", "    value += 1", "  end"] * 12
        lineas += ["end", "return castSpell"]
        longitudes = medir_longitud_funciones(lineas)
        self.assertEqual(len(longitudes), 1)
        self.assertGreater(longitudes[0], 30)

    def test_for_do_cuenta_un_solo_bloque(self) -> None:
        lineas = [
            "--!strict",
            "local function disconnectAll(connections: { RBXScriptConnection }): ()",
            "  for _, connection in connections do",
            "    connection:Disconnect()",
            "  end",
            "end",
        ]
        self.assertEqual(medir_longitud_funciones(lineas), [5])

    def test_funcion_corta_con_if_pasa(self) -> None:
        lineas = [
            "--!strict",
            "local function canCast(mana: number): boolean",
            "  if mana > 0 then return true end",
            "  return false",
            "end",
        ]
        resultado = auditar_legibilidad([self._ruta(lineas)])
        self.assertTrue(resultado.ok, resultado.mensaje)

    @staticmethod
    def _ruta(lineas: list[str]) -> Path:
        import tempfile

        archivo = Path(tempfile.mkdtemp()) / "Corto.luau"
        archivo.write_text("\n".join(lineas), encoding="utf-8")
        return archivo


class TestAUD02SeguridadAntiExploit(unittest.TestCase):
    def test_invoke_client_prohocacion_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Server.luau"
            ruta.write_text("--!strict\nRemote:InvokeClient(player)\n", encoding="utf-8")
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
                "  if payload.value ~= payload.value then return end\n"
                "  if payload.value.Magnitude ~= payload.value.Magnitude then return end\n"
                "  if rateLimitExceeded(player.UserId) then return end\nend)\n",
                encoding="utf-8",
            )
            resultado = auditar_seguridad([ruta])
            self.assertTrue(resultado.ok, resultado.mensaje)

    def test_segundo_on_server_event_sin_validar_se_detecta(self) -> None:
        contenido = (
            "--!strict\n"
            "RemoteA.OnServerEvent:Connect(function(player, payload)\n"
            "  if typeof(payload) ~= 'table' then return end\n"
            "  if payload.value ~= payload.value then return end\n"
            "  if payload.value.Magnitude ~= payload.value.Magnitude then return end\n"
            "  if rateLimitExceeded(player.UserId) then return end\nend)\n"
            "RemoteB.OnServerEvent:Connect(function(player, payload)\n"
            "  print(payload)\nend)\n"
        )
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "DosHandlers.luau"
            ruta.write_text(contenido, encoding="utf-8")
            resultado = auditar_seguridad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("OnServerEvent", resultado.mensaje)

    def test_handler_sin_anti_huge_ni_rate_limit_se_detecta(self) -> None:
        contenido = (
            "--!strict\n"
            "Remote.OnServerEvent:Connect(function(player, payload)\n"
            "  if typeof(payload) ~= 'table' then return end\n"
            "  if payload.value ~= payload.value then return end\nend)\n"
        )
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Inseguro.luau"
            ruta.write_text(contenido, encoding="utf-8")
            resultado = auditar_seguridad([ruta])
            self.assertFalse(resultado.ok)
            self.assertTrue("Magnitude" in resultado.mensaje or "rate" in resultado.mensaje.lower())

    def test_handler_con_validador_delegado_y_rate_limit_pasa(self) -> None:
        contenido = (
            "--!strict\n"
            "local magnitude = payload.aimDirection.Magnitude\n"
            "if magnitude ~= magnitude then return false end\n"
            "if rateLimitExceeded(player.UserId) then return false end\n"
            "Remote.OnServerEvent:Connect(function(player, payload)\n"
            "  if not isValidPayload(payload) then return end\n"
            "  if isRateLimited(player.UserId) then return end\n"
            "  handle(player, payload)\nend)\n"
        )
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Delegado.luau"
            ruta.write_text(contenido, encoding="utf-8")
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


class TestAUD03AntiUIYLimpieza(unittest.TestCase):
    def test_color3_new_y_font_new_fuera_de_tokens_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "HUDView.luau"
            ruta.write_text("--!strict\nlocal color = Color3.new(1, 1, 1)\n", encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("Color3.", resultado.mensaje)
            ruta.write_text("--!strict\nlocal font = Font.fromEnum(Enum.Font.BuilderSans)\n", encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("Font.", resultado.mensaje)

    def test_udim2_from_offset_en_client_ui_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            destino = Path(tmp) / "Client" / "UI"
            destino.mkdir(parents=True)
            ruta = destino / "HUD.luau"
            ruta.write_text("--!strict\nlocal size = UDim2.fromOffset(120, 40)\n", encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("fromOffset", resultado.mensaje)

    def test_falta_destroying_con_conexiones_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            destino = Path(tmp) / "Client" / "UI"
            destino.mkdir(parents=True)
            ruta = destino / "Card.luau"
            ruta.write_text("--!strict\nbutton.MouseEnter:Connect(function() end)\n", encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("Destroying", resultado.mensaje)

    def test_nombres_criticos_en_comentarios_y_strings_no_disparan(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Limpio.luau"
            ruta.write_text(
                "--!strict\n-- local tmp = 1 (comentario)\nlocal label = 'tmp'\n"
                "local normalized = direction.x\nreturn label, normalized\n",
                encoding="utf-8",
            )
            resultado = auditar_legibilidad([ruta])
            self.assertTrue(resultado.ok, resultado.mensaje)

    def test_nombre_critico_tmp_en_declaracion_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Nombres.luau"
            ruta.write_text("--!strict\nlocal tmp = 1\nreturn tmp\n", encoding="utf-8")
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("tmp", resultado.mensaje)

    def test_archivo_de_221_lineas_se_detecta(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Gigante.luau"
            ruta.write_text(
                "--!strict\n" + "\n".join(f"local value{i} = {i}" for i in range(220)),
                encoding="utf-8",
            )
            resultado = auditar_legibilidad([ruta])
            self.assertFalse(resultado.ok)
            self.assertIn("220", resultado.mensaje)

    def test_modulo_limpio_pasa(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "Limpio.luau"
            ruta.write_text(
                "--!strict\nlocal UITheme = require(script.Parent.UITheme)\n"
                "local function applyTheme(frame)\n"
                "  frame.BackgroundColor3 = UITheme.SurfacePanel\n"
                "end\nreturn applyTheme\n",
                encoding="utf-8",
            )
            resultado = auditar_legibilidad([ruta])
            self.assertTrue(resultado.ok, resultado.mensaje)


class TestAUD06ParidadCatalogos(unittest.TestCase):
    @staticmethod
    def _catalogos(raiz: Path, *, incompleto: bool = False, sin_freeze: bool = False) -> None:
        shared = raiz / "src" / "Shared"
        shared.mkdir(parents=True)
        freeze = "return table.freeze(Spells)" if not sin_freeze else "return Spells"
        (shared / "SpellDefinitions.luau").write_text(
            "--!strict\nSpells.Fire_1 = { Id = 'Fire_1', Element = 'Fire', Slot = 1 }\n" + freeze,
            encoding="utf-8",
        )
        (shared / "UITheme.luau").write_text(
            "--!strict\nUITheme.Elements = { Fire = { Primary = Color3.fromRGB(1,1,1) } }\n"
            + ("return table.freeze(UITheme)" if not sin_freeze else "return UITheme"),
            encoding="utf-8",
        )
        profile = "--!strict\nElementVFX.Fire = { Windup = {}, Release = {}, Travel = {}, Impact = {} }\n"
        profile += "return table.freeze(ElementVFX)" if not sin_freeze else "return ElementVFX"
        (shared / "ElementVFXProfile.luau").write_text(profile, encoding="utf-8")
        iconos = "--!strict\nAssets.Icons = { Fire_1 = 'rbxassetid://0' }\n"
        iconos += "return table.freeze(Assets)" if not sin_freeze else "return Assets"
        if incompleto:
            iconos = "--!strict\nAssets.Icons = {}\nreturn table.freeze(Assets)\n"
        (shared / "AssetManifest.luau").write_text(iconos, encoding="utf-8")

    def test_paridad_completa_pasa(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            self._catalogos(raiz)
            resultado = auditar_paridad_catalogos(raiz)
            self.assertTrue(resultado.ok, resultado.mensaje)

    def test_paridad_detecta_icono_faltante(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            self._catalogos(raiz, incompleto=True)
            resultado = auditar_paridad_catalogos(raiz)
            self.assertFalse(resultado.ok)
            self.assertIn("Fire_1", resultado.mensaje)

    def test_table_freeze_requerido_en_catalogos_shared(self) -> None:
        with TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            self._catalogos(raiz, sin_freeze=True)
            resultado = auditar_paridad_catalogos(raiz)
            self.assertFalse(resultado.ok)
            self.assertIn("table.freeze", resultado.mensaje)


class TestMainContratos(unittest.TestCase):
    def test_cargar_hechizos_lee_id_real(self) -> None:
        with TemporaryDirectory() as tmp:
            ruta = Path(tmp) / "SpellDefinitions.luau"
            ruta.write_text(
                "--!strict\nSpells.Fire_1 = {\n  Id = 'Fire_1',\n  Slot = 1,\n"
                "  ManaCost = 10,\n  Cooldown = 1.2,\n  Damage = 18,\n}\n",
                encoding="utf-8",
            )
            hechizos = main._cargar_hechizos(ruta)
            self.assertEqual([str(item["id"]) for item in hechizos], ["Fire_1"])

    def test_json_retorna_exit_1_si_gate_falla(self) -> None:
        with TemporaryDirectory() as tmp:
            with patch.object(main, "RAIZ", Path(tmp)):
                salida = io.StringIO()
                with redirect_stdout(salida):
                    codigo = main.main(["--json"])
                self.assertEqual(codigo, 1)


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
