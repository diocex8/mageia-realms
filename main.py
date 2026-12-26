"""Punto de entrada del gate de calidad de `Mageia Realms` (Python 3.14 stdlib).

Uso:
    python main.py --check   → ejecuta los 3 Sub-tests + paridad sobre src/ + kb/
    python main.py --test    → ejecuta la suite unittest de tests/
    python main.py --json    → resultados como JSON (exit 1 si falla algún gate)
"""

from __future__ import annotations

import json
import re
import sys
import unittest
from pathlib import Path

from auditor import (
    Resultado,
    auditar_arquitectura_estricta,
    auditar_cobertura_assets,
    auditar_estricto_y_contratos,
    auditar_legibilidad,
    auditar_paridad_catalogos,
    auditar_seguridad,
    rutas_luau,
    verificar_integridad_documental,
)

RAIZ = Path(__file__).resolve().parent


def _cargar_hechizos(ruta: Path | None = None) -> list[dict[str, object]]:
    """Extrae IDs y valores reales de SpellDefinitions.luau sin ejecutar Luau."""
    origen = ruta or (RAIZ / "src" / "Shared" / "SpellDefinitions.luau")
    if not origen.is_file():
        return []
    texto = origen.read_text(encoding="utf-8", errors="replace")
    hechizos: list[dict[str, object]] = []
    actual: dict[str, object] | None = None

    for linea in texto.splitlines():
        codigo = linea.split("--", 1)[0]
        declaracion = re.search(r"Spells\.(\w+)", codigo)
        if declaracion and "{" in codigo:
            if actual:
                hechizos.append(actual)
            actual = {"id": declaracion.group(1)}
            continue
        if actual is None:
            continue
        identificado = re.search(r"\bId\s*=\s*['\"](\w+)['\"]", codigo)
        if identificado:
            actual["id"] = identificado.group(1)
        for clave, patron in (
            ("slot", "Slot"),
            ("manaCost", "ManaCost"),
            ("cooldownSeconds", "Cooldown"),
            ("baseDamage", "Damage"),
        ):
            if patron in codigo and "=" in codigo:
                valor = codigo.split("=", 1)[1].strip().rstrip(",").strip()
                try:
                    actual[clave] = float(valor)
                except ValueError:
                    pass
    if actual:
        hechizos.append(actual)
    return hechizos


def _resultados() -> list[tuple[str, Resultado]]:
    rutas = rutas_luau(RAIZ)
    frescos = auditar_estricto_y_contratos(rutas, spells=_cargar_hechizos())
    if frescos.ok:
        frescos = auditar_paridad_catalogos(RAIZ)
    return [
        ("Sub-test 1 · Contratos --!strict + paridad", frescos),
        ("Sub-test 2 · Seguridad Anti-Exploit", auditar_seguridad(rutas)),
        ("Sub-test 3 · Legibilidad y Anti-UI", auditar_legibilidad(rutas)),
        ("Integridad documental kb/", verificar_integridad_documental(RAIZ)),
    ]


def ejecutar_check() -> int:
    resultados = _resultados()
    print("=" * 72)
    print("MAGEIA REALMS · GATE DE CALIDAD (3 SUB-TESTS + PARIDAD)")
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


def ejecutar_check_arch() -> int:
    resultados = auditar_arquitectura_estricta(RAIZ)
    print("=" * 72)
    print(f"MAGEIA REALMS · GUARDRAILS EN CÓDIGO (ARCH-01..0{len(resultados)})")
    print("=" * 72)
    for nombre, resultado in resultados:
        marca = "PASS" if resultado.ok else "FAIL"
        print(f"[{marca}] {nombre}: {resultado.mensaje}")

    fallidos = [nombre for nombre, resultado in resultados if not resultado.ok]
    if fallidos:
        print(f"\nRESULTADO ARCH: FALLIDO ({len(fallidos)} de {len(resultados)} guardrails)")
        return 1
    print(f"\nRESULTADO ARCH: TODO VERDE ({len(resultados)}/{len(resultados)} guardrails en código)")
    return 0


def ejecutar_check_assets() -> int:
    secciones = auditar_cobertura_assets(RAIZ)
    print("=" * 72)
    print("MAGEIA REALMS · COBERTURA DE ASSETS REALES (AssetManifest.luau)")
    print("=" * 72)
    total_reales = 0
    total_entradas = 0
    for nombre, reales, totales in secciones:
        total_reales += reales
        total_entradas += totales
        pct = (100.0 * reales / totales) if totales else 100.0
        marca = "OK" if reales == totales and totales > 0 else ("PARTIAL" if reales > 0 else "EMPTY")
        print(f"[{marca:7s}] {nombre:14s}: {reales:2d}/{totales:2d} reales ({pct:5.1f}%)")
    pct_global = (100.0 * total_reales / total_entradas) if total_entradas else 0.0
    print(f"\nCOBERTURA GLOBAL DE ASSETS REALES: {total_reales}/{total_entradas} ({pct_global:.1f}%)")
    return 0 if total_reales == total_entradas and total_entradas > 0 else 1


def ejecutar_check_rules() -> int:
    from tools.audit_middle_rules import imprimir_reporte

    return imprimir_reporte(RAIZ)


def ejecutar_tests() -> int:
    suite = unittest.defaultTestLoader.discover(
        start_dir=str(RAIZ / "tests"), pattern="test_*.py", top_level_dir=str(RAIZ)
    )
    resultado = unittest.TextTestRunner(verbosity=2).run(suite)
    return 0 if resultado.wasSuccessful() else 1


def main(argv: list[str]) -> int:
    if "--test" in argv:
        return ejecutar_tests()
    if "--check-arch" in argv:
        return ejecutar_check_arch()
    if "--check-assets" in argv:
        return ejecutar_check_assets()
    if "--check-rules" in argv:
        return ejecutar_check_rules()
    if "--json" in argv:
        datos = {nombre.lower().split(" · ")[0].replace(" ", "_"): resultado.__dict__ for nombre, resultado in _resultados()}
        print(json.dumps(datos, ensure_ascii=False, indent=2))
        return 0 if all(resultado.ok for _, resultado in _resultados()) else 1
    return ejecutar_check()


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
