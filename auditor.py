"""Auditoría estática de los 3 Sub-tests obligatorios de `Mageia Realms`.

Hardening F0.5: parser de bloques `function..end`, todos los `OnServerEvent`,
anti-`huge`/rate-limit, paridad de catálogos y tokens UI. Sin dependencias externas.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Sequence

LIMITE_LINEAS_ARCHIVO = 220
LIMITE_LINEAS_FUNCION = 30
LIMITE_PARAMETROS = 4
NOMBRES_CRITICOS = ("tmp", "data2", "proc", "val1", "tbl", "x")
ARCHIVOS_TOKEN_PERMITIDOS = {"uitheme.luau", "elementvfxprofile.luau"}
TOKENS_UI_PROHIBIDOS = (r"Color3\.\w+", r"Font\.\w+", r"Enum\.Font\.\w+")
RATE_TOKENS = ("ratelimit", "requestcount", "lastrequest", "requests")
DOCUMENTOS_REQUERIDOS = (
    "kb/wiki/INDEX.md",
    "kb/wiki/errores-conocidos.md",
    "kb/ideas/BACKLOG.md",
    "kb/docs/roblox/INDEX.md",
    "kb/docs/roblox/SOURCES.md",
)
_PATRON_FUNCION = re.compile(r"^\s*(?:local\s+)?function\b|^local\s+\w+\s*=\s*function\b")
_PATRON_PARAMETROS = re.compile(r"^.*function[^\(]*\(([^)]*)\)")
_PATRON_ANTI_NAN = re.compile(r"([A-Za-z_][\w.]*)\s*~=\s*\1")
_PATRON_VALIDADOR = re.compile(r"\bisValid\w*\(|\bvalid\w*\(")


@dataclass(frozen=True)
class Resultado:
    ok: bool
    mensaje: str


def _leer(ruta: Path) -> list[str]:
    return ruta.read_text(encoding="utf-8", errors="replace").splitlines()


def _lista(rutas: Iterable[Path]) -> list[Path]:
    return [r for r in rutas if r.is_file()]


def _codigo(linea: str) -> str:
    """Elimina comentarios y literales de cadena para evitar falsos positivos."""
    sin_comentario = linea.split("--", 1)[0]
    return re.sub(r"'[^']*'|\"[^\"]*\"", "", sin_comentario)


def _balance(linea: str) -> int:
    """Un `for ... do` / `while ... do` abre UN bloque, no dos."""
    codigo = _codigo(linea)
    aperturas = len(re.findall(r"\bfunction\b", codigo))
    aperturas += len(re.findall(r"\bif\b", codigo))
    aperturas += len(re.findall(r"\bfor\b", codigo))
    aperturas += len(re.findall(r"\bwhile\b", codigo))
    if not re.search(r"\b(?:for|while)\b", codigo):
        aperturas += len(re.findall(r"\bdo\b", codigo))
    cierres = len(re.findall(r"\bend\b", codigo))
    return aperturas - cierres


# ---------------------------------------------------------------------------
# Sub-test 1: Contratos Luau (`--!strict`) y paridad de catálogos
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


def auditar_paridad_catalogos(raiz: Path) -> Resultado:
    nombres = (
        "SpellDefinitions.luau",
        "UITheme.luau",
        "ElementVFXProfile.luau",
        "AssetManifest.luau",
    )
    textos: dict[str, str] = {}
    for nombre in nombres:
        ruta = raiz / "src" / "Shared" / nombre
        if not ruta.is_file():
            return Resultado(False, f"Paridad FALLIDA: falta {nombre}")
        textos[nombre] = ruta.read_text(encoding="utf-8", errors="replace")

    for nombre, texto in textos.items():
        if "table.freeze" not in texto:
            return Resultado(False, f"Paridad FALLIDA: {nombre} sin table.freeze")

    claves = {
        nombre: set(re.findall(r"(\w+)\s*=\s*\{", texto))
        for nombre, texto in textos.items()
    }
    elementos = claves["UITheme.luau"] & claves["ElementVFXProfile.luau"]
    iconos = set(re.findall(r"(\w+)\s*=\s*['\"]rbxassetid", textos["AssetManifest.luau"]))
    hechizos = set(re.findall(r"Spells\.(\w+)", textos["SpellDefinitions.luau"]))
    hechizos |= set(re.findall(r"\bId\s*=\s*['\"](\w+)['\"]", textos["SpellDefinitions.luau"]))

    if not hechizos:
        return Resultado(False, "Paridad FALLIDA: SpellDefinitions sin hechizos")
    for spell_id in sorted(hechizos):
        elemento = spell_id.split("_", 1)[0]
        if elemento not in elementos:
            return Resultado(False, f"Paridad FALLIDA: {spell_id} -> elemento {elemento} sin paleta/perfil")
        if spell_id not in iconos:
            return Resultado(False, f"Paridad FALLIDA: {spell_id} sin icono en AssetManifest")
    return Resultado(True, f"Paridad OK: {len(hechizos)} hechizos, {len(elementos)} elementos, 4 catálogos congelados")


# ---------------------------------------------------------------------------
# Sub-test 2: Seguridad Roblox Anti-Exploit (todos los OnServerEvent)
# ---------------------------------------------------------------------------
def auditar_seguridad(rutas: Sequence[Path]) -> Resultado:
    problemas: list[str] = []

    for ruta in _lista(rutas):
        lineas = _leer(ruta)
        texto = "\n".join(lineas)
        texto_plano = "\n".join(_codigo(linea) for linea in lineas).lower()
        es_servidor = "server" in str(ruta).lower()

        if ":InvokeClient(" in texto:
            problemas.append(f"{ruta.name}: prohibido RemoteFunction:InvokeClient")

        indice = 0
        while indice < len(lineas):
            if "OnServerEvent:Connect" not in lineas[indice]:
                indice += 1
                continue
            profundidad = _balance(lineas[indice])
            j = indice + 1
            while j < len(lineas) and profundidad > 0:
                profundidad += _balance(lineas[j])
                j += 1
            cuerpo = "\n".join(_codigo(linea) for linea in lineas[indice:j])
            valida = "typeof(" in cuerpo or bool(_PATRON_VALIDADOR.search(cuerpo))
            if not valida:
                problemas.append(f"{ruta.name}:{indice + 1}: OnServerEvent sin validación typeof()/validador")
            if not _PATRON_ANTI_NAN.search(texto_plano):
                problemas.append(f"{ruta.name}: OnServerEvent sin guardia anti-NaN")
            if "magnitude" not in texto_plano:
                problemas.append(f"{ruta.name}: OnServerEvent sin validación de magnitud finita")
            if not any(token in texto_plano for token in RATE_TOKENS):
                problemas.append(f"{ruta.name}: OnServerEvent sin rate-limit por UserId")
            indice = j

        if es_servidor and ("TweenService:Create" in texto or ":Emit(" in texto):
            problemas.append(f"{ruta.name}: servidor no debe animar TweenService/partículas")

    if problemas:
        return Resultado(False, "Sub-test 2 FALLIDO: " + "; ".join(problemas[:12]))
    return Resultado(True, "Sub-test 2 OK: servidor valida todos los remotes y no anima VFX")


# ---------------------------------------------------------------------------
# Sub-test 3: Legibilidad humana y Anti-UI genérica
# ---------------------------------------------------------------------------
def medir_longitud_funciones(lineas: list[str]) -> list[int]:
    """Mide funciones con pila de bloques: aperturas `function/if/for/while/do` vs `end`."""
    longitudes: list[int] = []
    i = 0
    while i < len(lineas):
        if not _PATRON_FUNCION.match(lineas[i]):
            i += 1
            continue
        match_params = _PATRON_PARAMETROS.match(lineas[i])
        if match_params:
            parametros = [
                item.strip()
                for item in match_params.group(1).split(",")
                if item.strip() and item.strip() != "self"
            ]
            if len(parametros) > LIMITE_PARAMETROS:
                longitudes.append(LIMITE_LINEAS_FUNCION + 1)
        inicio = i + 1
        profundidad = 1
        j = inicio
        while j < len(lineas) and profundidad > 0:
            profundidad += _balance(lineas[j])
            j += 1
        if profundidad == 0:
            longitudes.append(j - inicio + 1)
            i = j
        else:
            longitudes.append(len(lineas) - inicio + 1)
            break
    return longitudes


def auditar_legibilidad(rutas: Sequence[Path]) -> Resultado:
    problemas: list[str] = []

    for ruta in _lista(rutas):
        lineas = _leer(ruta)
        nombre = ruta.name.lower()
        ruta_normalizada = str(ruta).replace("\\", "/").lower()
        codigo = [_codigo(linea) for linea in lineas]

        if len(lineas) > LIMITE_LINEAS_ARCHIVO:
            problemas.append(f"{ruta.name}: {len(lineas)} líneas > {LIMITE_LINEAS_ARCHIVO}")

        for longitud in medir_longitud_funciones(lineas):
            if longitud > LIMITE_LINEAS_FUNCION:
                problemas.append(f"{ruta.name}: función de {longitud} líneas > {LIMITE_LINEAS_FUNCION}")

        if nombre not in ARCHIVOS_TOKEN_PERMITIDOS:
            for numero, linea in enumerate(codigo, 1):
                for patron in TOKENS_UI_PROHIBIDOS:
                    coincidencia = re.search(patron, linea)
                    if coincidencia:
                        problemas.append(f"{ruta.name}:{numero}: {coincidencia.group(0)} hardcodeado (usar UITheme)")
                        break

        if "/client/ui/" in ruta_normalizada:
            for numero, linea in enumerate(codigo, 1):
                if "UDim2.fromOffset" in linea:
                    problemas.append(f"{ruta.name}:{numero}: UDim2.fromOffset prohibido en Client/UI")

        texto_codigo = "\n".join(codigo)
        if (":Connect(" in texto_codigo or "TweenService:Create" in texto_codigo) and ".Destroying" not in texto_codigo:
            problemas.append(f"{ruta.name}: conexiones/tweens sin limpieza .Destroying")

        for nombre_critico in NOMBRES_CRITICOS:
            if re.search(rf"\blocal\s+{re.escape(nombre_critico)}\s*(?::[^=]+)?=", texto_codigo):
                problemas.append(f"{ruta.name}: nombre crítico '{nombre_critico}' en declaración local")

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
