"""Punto de entrada del gate de calidad de `Mageia Realms` (Python 3.14 stdlib).

Uso:
    python main.py --check   → ejecuta los 3 Sub-tests sobre src/ + kb/
    python main.py --test    → ejecuta la suite unittest de tests/
"""

from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

from auditor import (
    Resultado,
    auditar_estricto_y_contratos,
    auditar_legibilidad,
    auditar_seguridad,
    rutas_luau,
    verificar_integridad_documental,
)

RAIZ = Path(__file__).resolve().parent


def _cargar_hechizos() -> list[dict[str, object]]:
    """Extrae los hechizos declarados en SpellDefinitions.luau sin ejecutar Luau."""
    ruta = RAIZ / "src" / "Shared" / "SpellDefinitions.luau"
    if not ruta.is_file():
        return []
    texto = ruta.read_text(encoding="utf-8", errors="replace")
    hechizos: list[dict[str, object]] = []
    actual: dict[str, object] | None = None
    for linea in texto.splitlines():
        if "Slot" in linea and "=" in linea and "manaCost" not in linea:
            if actual:
                hechizos.append(actual)
            actual = {"id": "<hechizo>"}
        if actual is None:
            continue
        for clave, patron in (
            ("slot", "Slot"),
            ("manaCost", "ManaCost"),
            ("cooldownSeconds", "Cooldown"),
            ("baseDamage", "Damage"),
        ):
            if patron in linea and "=" in linea:
                valor = linea.split("=", 1)[1].strip().rstrip(",").split("--")[0].strip()
                try:
                    actual[clave] = float(valor)
                except ValueError:
                    pass
    if actual:
        hechizos.append(actual)
    return hechizos


def ejecutar_check() -> int:
    rutas = rutas_luau(RAIZ)
    resultados: list[tuple[str, Resultado]] = [
        ("Sub-test 1 · Contratos --!strict", auditar_estricto_y_contratos(rutas, spells=_cargar_hechizos())),
        ("Sub-test 2 · Seguridad Anti-Exploit", auditar_seguridad(rutas)),
        ("Sub-test 3 · Legibilidad y Anti-UI", auditar_legibilidad(rutas)),
        ("Integridad documental kb/", verificar_integridad_documental(RAIZ)),
    ]

    print("=" * 72)
    print("MAGEIA REALMS · GATE DE CALIDAD (3 SUB-TESTS)")
    print("=" * 72)
    for nombre, resultado in resultados:
        marca = "PASS" if resultado.ok else "FAIL"
        print(f"[{marca}] {nombre}: {resultado.mensaje}")

    fallidos = [nombre for nombre, resultado in resultados if not resultado.ok]
    if fallidos:
        print(f"\nRESULTADO: FALLIDO ({len(fallidos)} de {len(resultados)} gates)")
        return 1
    print("\nRESULTADO: TODO VERDE (0 errores)")
    return 0


def ejecutar_tests() -> int:
    suite = unittest.defaultTestLoader.discover(
        start_dir=str(RAIZ / "tests"), pattern="test_*.py", top_level_dir=str(RAIZ)
    )
    resultado = unittest.TextTestRunner(verbosity=2).run(suite)
    return 0 if resultado.wasSuccessful() else 1


def main(argv: list[str]) -> int:
    if "--test" in argv:
        return ejecutar_tests()
    if "--json" in argv:
        rutas = rutas_luau(RAIZ)
        datos = {
            "subtest_1": auditar_estricto_y_contratos(rutas, spells=_cargar_hechizos()).__dict__,
            "subtest_2": auditar_seguridad(rutas).__dict__,
            "subtest_3": auditar_legibilidad(rutas).__dict__,
            "kb": verificar_integridad_documental(RAIZ).__dict__,
        }
        print(json.dumps(datos, ensure_ascii=False, indent=2))
        return 0
    return ejecutar_check()


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
