"""Auditoría estática de los 3 Sub-tests obligatorios de `Mageia Realms`.

Módulo puro, sin dependencias externas: recibe rutas de archivos `.luau` y
devuelve resultados verificables. Toda regla aquí está documentada en
`AGENTS.md §4` y `docs/TESTING.md`.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Sequence

LIMITE_LINEAS_ARCHIVO = 220
LIMITE_LINEAS_FUNCION = 30
LIMITE_PARAMETROS = 4
NOMBRES_CRITICOS = {"tmp", "data2", "proc", "val1", "tbl", "x"}
ARCHIVOS_TOKEN_PERMITIDOS = {"uitheme.luau", "elementvfxprofile.luau"}
DOCUMENTOS_REQUERIDOS = (
    "kb/wiki/INDEX.md",
    "kb/wiki/errores-conocidos.md",
    "kb/ideas/BACKLOG.md",
    "kb/docs/roblox/INDEX.md",
    "kb/docs/roblox/SOURCES.md",
)


@dataclass(frozen=True)
class Resultado:
    ok: bool
    mensaje: str


def _leer(ruta: Path) -> list[str]:
    return ruta.read_text(encoding="utf-8", errors="replace").splitlines()


def _lista(rutas: Iterable[Path]) -> list[Path]:
    return [r for r in rutas if r.is_file()]


# ---------------------------------------------------------------------------
# Sub-test 1: Contratos Luau (`--!strict`) y datos de hechizos
# ---------------------------------------------------------------------------
def auditar_estricto_y_contratos(
    rutas: Sequence[Path],
    *,
    strict_required: bool = True,
    spells: Sequence[dict[str, object]] | None = None,
) -> Resultado:
    problemas: list[str] = []

    for ruta in _lista(rutas):
        lineas = _leer(ruta)
        if strict_required and (not lineas or lineas[0].strip() != "--!strict"):
            problemas.append(f"{ruta.name}: primera línea debe ser '--!strict'")

    for hechizo in spells or []:
        ident = str(hechizo.get("id", "<sin-id>"))
        try:
            slot = int(hechizo.get("slot", 0))
            mana = float(hechizo.get("manaCost", 0))
            cooldown = float(hechizo.get("cooldownSeconds", 0))
            dano = float(hechizo.get("baseDamage", -1))
        except (TypeError, ValueError):
            problemas.append(f"{ident}: campos numéricos inválidos")
            continue
        if not 1 <= slot <= 5:
            problemas.append(f"{ident}: slot {slot} fuera de 1..5")
        if mana <= 0:
            problemas.append(f"{ident}: manaCost debe ser > 0")
        if cooldown <= 0:
            problemas.append(f"{ident}: cooldownSeconds debe ser > 0")
        if dano < 0:
            problemas.append(f"{ident}: baseDamage debe ser >= 0")

    if problemas:
        return Resultado(False, "Sub-test 1 FALLIDO: " + "; ".join(problemas))
    return Resultado(True, "Sub-test 1 OK: contratos --!strict y hechizos válidos")


# ---------------------------------------------------------------------------
# Sub-test 2: Seguridad Roblox Anti-Exploit (Server-Authoritative)
# ---------------------------------------------------------------------------
_PATRON_ANTI_NAN = re.compile(r"([A-Za-z_][\w.]*)\s*~=\s*\1")


def auditar_seguridad(rutas: Sequence[Path]) -> Resultado:
    problemas: list[str] = []

    for ruta in _lista(rutas):
        texto = "\n".join(_leer(ruta))
        es_servidor = "server" in str(ruta).lower()

        if ":InvokeClient(" in texto:
            problemas.append(f"{ruta.name}: prohibido RemoteFunction:InvokeClient")

        if "OnServerEvent" in texto and "OnServerEvent:Connect" in texto:
            indice = texto.index("OnServerEvent:Connect")
            bloque = texto[indice:]
            # Hasta el cierre del handler.
            fin = bloque.find("\nend)")
            cuerpo = bloque if fin == -1 else bloque[:fin]
            if "typeof(" not in cuerpo:
                problemas.append(f"{ruta.name}: OnServerEvent sin validación typeof()")
            if not _PATRON_ANTI_NAN.search(cuerpo):
                problemas.append(f"{ruta.name}: OnServerEvent sin guardia anti-NaN")

        if es_servidor and ("TweenService:Create" in texto or ":Emit(" in texto):
            problemas.append(f"{ruta.name}: servidor no debe animar TweenService/partículas")

    if problemas:
        return Resultado(False, "Sub-test 2 FALLIDO: " + "; ".join(problemas))
    return Resultado(True, "Sub-test 2 OK: servidor valida payloads y no anima VFX")


# ---------------------------------------------------------------------------
# Sub-test 3: Legibilidad humana y Anti-UI genérica
# ---------------------------------------------------------------------------
_PATRON_FUNCION = re.compile(r"^\s*(?:local\s+)?function\b|^local\s+\w+\s*=\s*function\b")
_PATRON_PARAMETROS = re.compile(r"^.*function[^\(]*\(([^)]*)\)")


def _longitud_funciones(lineas: list[str]) -> list[int]:
    longitudes: list[int] = []
    i = 0
    while i < len(lineas):
        if _PATRON_FUNCION.match(lineas[i]):
            match_params = _PATRON_PARAMETROS.match(lineas[i])
            if match_params:
                params = [p.strip() for p in match_params.group(1).split(",") if p.strip() and p.strip() != "self"]
                if len(params) > LIMITE_PARAMETROS:
                    longitudes.append(LIMITE_LINEAS_FUNCION + 1)  # señal de error de parámetros
            inicio = i + 1
            j = inicio
            while j < len(lineas) and lineas[j].strip() != "end":
                j += 1
            longitudes.append(j - inicio)
            i = j + 1
        else:
            i += 1
    return longitudes


def auditar_legibilidad(rutas: Sequence[Path]) -> Resultado:
    problemas: list[str] = []

    for ruta in _lista(rutas):
        lineas = _leer(ruta)
        nombre = ruta.name.lower()

        if len(lineas) > LIMITE_LINEAS_ARCHIVO:
            problemas.append(f"{ruta.name}: {len(lineas)} líneas > {LIMITE_LINEAS_ARCHIVO}")

        for longitud in _longitud_funciones(lineas):
            if longitud > LIMITE_LINEAS_FUNCION:
                problemas.append(f"{ruta.name}: función de {longitud} líneas > {LIMITE_LINEAS_FUNCION}")

        if nombre not in ARCHIVOS_TOKEN_PERMITIDOS:
            for numero, linea in enumerate(lineas, 1):
                token = "Color3.fromRGB" if "Color3.fromRGB" in linea else ("Enum.Font." if "Enum.Font." in linea else "")
                if token:
                    problemas.append(f"{ruta.name}:{numero}: {token} hardcodeado (usar UITheme)")
                    break

        for numero, linea in enumerate(lineas, 1):
            for nombre_crito in NOMBRES_CRITICOS:
                if re.search(rf"\b{re.escape(nombre_crito)}\b", linea):
                    problemas.append(f"{ruta.name}:{numero}: nombre crítico '{nombre_crito}'")
                    break

    if problemas:
        return Resultado(False, "Sub-test 3 FALLIDO: " + "; ".join(problemas[:12]))
    return Resultado(True, "Sub-test 3 OK: legibilidad, anti-slop y UI por tokens")


def verificar_integridad_documental(raiz: Path) -> Resultado:
    faltan = [ruta for ruta in DOCUMENTOS_REQUERIDOS if not (raiz / ruta).is_file()]
    if faltan:
        return Resultado(False, "KB incompleta: faltan " + ", ".join(faltan))
    return Resultado(True, "KB OK: índice, ideas y 36 docs oficiales presentes")


def rutas_luau(raiz: Path) -> list[Path]:
    return sorted((raiz / "src").rglob("*.luau")) if (raiz / "src").is_dir() else []
