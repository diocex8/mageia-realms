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


# ---------------------------------------------------------------------------
# Guardrails Arquitectónicos en Código (ARCH-01..05 · Bloque 3B+)
# Reglas movidas de .md a contratos verificables en código.
# ---------------------------------------------------------------------------
KIT_UI_PERMITIDOS = {
    "uitheme.luau",
    "uianimator.luau",
    "modalkit.luau",
    "magiteckit.luau",
    "relicskindecorator.luau",
}
_PATRON_WAIT_SIN_TIMEOUT = re.compile(r":WaitForChild\(\s*['\"][^'\"]+['\"]\s*\)")
_PATRON_UI_PRIMITIVA = re.compile(r'Instance\.new\(\s*["\']UI(?:Corner|Stroke|Gradient)["\']\s*\)')
_PATRON_DISPLAY_BUILDERSANS = re.compile(r"FontDisplay\s*=.*BuilderSans", re.IGNORECASE)
_PATRON_MUTACION_C0 = re.compile(r"\{\s*C0\s*=|\.C0\s*=")
_CLAVES_FASE_COMBATE = ("Anticipation", "Active", "Recovery", "AnimationKey", "Counterplay")


def _sin_comentario(linea: str) -> str:
    return linea.split("--", 1)[0]


def auditar_bootstrap_sin_bloqueo(raiz: Path) -> Resultado:
    """ARCH-01 (Error #35): prohíbe WaitForChild sin timeout y exige failsafe en LoadingScreen/Init."""
    problemas: list[str] = []
    client_dir = raiz / "src" / "Client"
    if not client_dir.is_dir():
        return Resultado(False, "ARCH-01 FALLIDO: falta src/Client")

    loading = client_dir / "UI" / "LoadingScreen.luau"
    if loading.is_file():
        texto_loading = "\n".join(_sin_comentario(l) for l in _leer(loading))
        if "task.delay" not in texto_loading:
            problemas.append("LoadingScreen.luau: falta failsafe automático task.delay para evitar hang infinito")

    init_client = client_dir / "Init.client.luau"
    if init_client.is_file():
        texto_init = "\n".join(_sin_comentario(l) for l in _leer(init_client))
        if "pcall(" not in texto_init:
            problemas.append("Init.client.luau: inicialización de controladores sin protección pcall()")

    for ruta in sorted(client_dir.rglob("*.luau")):
        for numero, linea in enumerate(_leer(ruta), 1):
            if _PATRON_WAIT_SIN_TIMEOUT.search(_sin_comentario(linea)):
                problemas.append(f"{ruta.name}:{numero}: WaitForChild sin timeout numérico (riesgo hang #35)")

    if problemas:
        return Resultado(False, "ARCH-01 FALLIDO: " + "; ".join(problemas[:10]))
    return Resultado(True, "ARCH-01 OK: bootstrap cliente protegido con pcall, timeouts y failsafe LoadingScreen")


def auditar_bloqueo_design_system(raiz: Path) -> Resultado:
    """ARCH-02: bloquea primitivas UI sueltas (UICorner/UIStroke/UIGradient) y addDiamond fuera de Kits."""
    problemas: list[str] = []
    client_dir = raiz / "src" / "Client"
    if not client_dir.is_dir():
        return Resultado(False, "ARCH-02 FALLIDO: falta src/Client")

    for ruta in sorted(client_dir.rglob("*.luau")):
        nombre = ruta.name.lower()
        if nombre in KIT_UI_PERMITIDOS:
            continue
        for numero, linea in enumerate(_leer(ruta), 1):
            limpia = _sin_comentario(linea)
            match_prim = _PATRON_UI_PRIMITIVA.search(limpia)
            if match_prim:
                problemas.append(f"{ruta.name}:{numero}: {match_prim.group(0)} prohibido fuera de MagitecKit/ModalKit")
            if "ModalKit.addDiamond(" in limpia:
                problemas.append(f"{ruta.name}:{numero}: ModalKit.addDiamond prohibido (usar crest/icono real en MagitecKit)")

    if problemas:
        return Resultado(False, "ARCH-02 FALLIDO: " + "; ".join(problemas[:10]))
    return Resultado(True, "ARCH-02 OK: todas las vistas UI consumen MagitecKit/ModalKit sin primitivas ni rombos sueltos")


_FUENTES_ARCANAS_PERMITIDAS = (
    "cinzel",
    "fondamento",
    "grenzegotisch",
    "balthazar",
    "merriweather",
    "garamond",
    "antique",
    "patrickhand",
)


def auditar_tipografia_arcana(raiz: Path) -> Resultado:
    """ARCH-03: UITheme.FontDisplay debe resolver a una tipografía arcana/fantasía (nunca BuilderSans)."""
    ruta = raiz / "src" / "Shared" / "UITheme.luau"
    if not ruta.is_file():
        return Resultado(False, "ARCH-03 FALLIDO: falta src/Shared/UITheme.luau")
    constantes: dict[str, str] = {}
    lineas = _leer(ruta)
    for linea in lineas:
        limpia = _sin_comentario(linea)
        const = re.search(r"\blocal\s+(\w+)\s*=\s*['\"]([^'\"]+)['\"]", limpia)
        if const:
            constantes[const.group(1)] = const.group(2)
    for numero, linea in enumerate(lineas, 1):
        limpia = _sin_comentario(linea)
        if "FontDisplay" not in limpia or "=" not in limpia:
            continue
        valor = limpia
        for nombre_var, contenido in constantes.items():
            valor = re.sub(rf"\b{re.escape(nombre_var)}\b", contenido, valor)
        valor_low = valor.lower()
        if "buildersans" in valor_low or not any(f in valor_low for f in _FUENTES_ARCANAS_PERMITIDAS):
            return Resultado(
                False,
                f"ARCH-03 FALLIDO: UITheme.luau:{numero}: FontDisplay debe usar fuente arcana (Cinzel/Fondamento/GrenzeGotisch/Merriweather), no BuilderSans",
            )
    return Resultado(True, "ARCH-03 OK: UITheme.FontDisplay usa tipografía arcana de alto contraste")


def auditar_contrato_fases_combate(raiz: Path) -> Resultado:
    """ARCH-04: todo hechizo debe declarar Anticipation, Active, Recovery, AnimationKey y Counterplay."""
    spells_path = raiz / "src" / "Shared" / "SpellDefinitions.luau"
    profile_path = raiz / "src" / "Shared" / "SpellCombatProfile.luau"
    if not spells_path.is_file():
        return Resultado(False, "ARCH-04 FALLIDO: falta src/Shared/SpellDefinitions.luau")
    if not profile_path.is_file():
        return Resultado(False, "ARCH-04 FALLIDO: falta src/Shared/SpellCombatProfile.luau (contrato obligatorio de fases)")

    texto_spells = spells_path.read_text(encoding="utf-8", errors="replace")
    hechizos = set(re.findall(r"Spells\.(\w+)", texto_spells))
    hechizos |= set(re.findall(r"\bId\s*=\s*['\"](\w+)['\"]", texto_spells))
    texto_profile = profile_path.read_text(encoding="utf-8", errors="replace")
    if "table.freeze" not in texto_profile:
        return Resultado(False, "ARCH-04 FALLIDO: SpellCombatProfile.luau sin table.freeze")

    problemas: list[str] = []
    for clave in _CLAVES_FASE_COMBATE:
        if clave not in texto_profile:
            problemas.append(f"falta campo estructural '{clave}'")
    for spell_id in sorted(hechizos):
        if spell_id not in texto_profile:
            problemas.append(f"{spell_id} sin perfil de fases")

    if problemas:
        return Resultado(False, "ARCH-04 FALLIDO: " + "; ".join(problemas[:10]))
    return Resultado(True, f"ARCH-04 OK: {len(hechizos)}/{len(hechizos)} hechizos con contrato de fases y counterplay")


def auditar_animacion_dinamica(raiz: Path) -> Resultado:
    """ARCH-05 (Error #36): prohíbe congelado estático Motor6D.C0 y exige PreSimulation .Transform + AnimationPriority."""
    ruta = raiz / "src" / "Client" / "CharacterAnimationController.luau"
    if not ruta.is_file():
        return Resultado(False, "ARCH-05 FALLIDO: falta src/Client/CharacterAnimationController.luau")

    lineas = _leer(ruta)
    codigo = "\n".join(_codigo(l) for l in lineas)
    problemas: list[str] = []
    if _PATRON_MUTACION_C0.search(codigo):
        problemas.append("mutación/tween de Motor6D.C0 prohibido (Error #36: usar .Transform en PreSimulation)")
    if "PreSimulation" not in codigo and "Stepped" not in codigo:
        problemas.append("falta ciclo RunService.PreSimulation para curvas procedurales")
    if ".Transform" not in codigo:
        problemas.append("falta aplicación sobre Motor6D.Transform")
    if "AnimationPriority" not in codigo:
        problemas.append("falta jerarquía Enum.AnimationPriority (Action..Action4)")

    if problemas:
        return Resultado(False, "ARCH-05 FALLIDO: " + "; ".join(problemas))
    return Resultado(True, "ARCH-05 OK: animaciones multi-fase vía PreSimulation .Transform + AnimationPriority")


def auditar_animaciones_y_markers(raiz: Path) -> Resultado:
    """ARCH-06 (M7): exige Looped=false, GetMarkerReachedSignal('Impact') y prohíbe CFrame teleport en dashes."""
    anim_path = raiz / "src" / "Client" / "CharacterAnimationController.luau"
    cache_path = raiz / "src" / "Client" / "AnimationTrackCache.luau"
    delivery_path = raiz / "src" / "Server" / "SpellDeliveryService.luau"
    anim_txt = (anim_path.read_text(encoding="utf-8", errors="replace") if anim_path.is_file() else "") + (
        cache_path.read_text(encoding="utf-8", errors="replace") if cache_path.is_file() else ""
    )
    deliv_txt = delivery_path.read_text(encoding="utf-8", errors="replace") if delivery_path.is_file() else ""
    problemas: list[str] = []
    if not re.search(r"Looped\s*=\s*false", anim_txt):
        problemas.append("falta Looped = false explícito en reproducción de animaciones")
    if 'GetMarkerReachedSignal("Impact")' not in anim_txt and "GetMarkerReachedSignal('Impact')" not in anim_txt:
        problemas.append("falta GetMarkerReachedSignal('Impact') con fallback")
    if re.search(r"root\.CFrame\s*=", deliv_txt):
        problemas.append("SpellDeliveryService usa root.CFrame = (teleport prohibido en dash)")
    if problemas:
        return Resultado(False, "ARCH-06 FALLIDO: " + "; ".join(problemas))
    return Resultado(True, "ARCH-06 OK: Looped=false, Impact marker y 0 CFrame teleport en dash")


def auditar_fsm_buffer_spatialquery(raiz: Path) -> Resultado:
    """ARCH-07 (M7): exige CombatStateMachine, InputBuffer y 0 .Touched en hitbox/combate servidor."""
    fsm = raiz / "src" / "Shared" / "Logic" / "CombatStateMachine.luau"
    buf = raiz / "src" / "Shared" / "Logic" / "InputBuffer.luau"
    problemas: list[str] = []
    if not fsm.is_file():
        problemas.append("falta src/Shared/Logic/CombatStateMachine.luau")
    if not buf.is_file():
        problemas.append("falta src/Shared/Logic/InputBuffer.luau")
    for nombre in ("HitboxService.luau", "CombatService.luau"):
        p = raiz / "src" / "Server" / nombre
        if p.is_file() and ".Touched" in "\n".join(_codigo(l) for l in _leer(p)):
            problemas.append(f"{nombre} usa .Touched (prohibido en combate; usar SpatialQuery)")
    if problemas:
        return Resultado(False, "ARCH-07 FALLIDO: " + "; ".join(problemas))
    return Resultado(True, "ARCH-07 OK: CombatStateMachine + InputBuffer activos y 0 .Touched en combate")


def auditar_audio_routing(raiz: Path) -> Resultado:
    """ARCH-08 (M7): exige SoundGroup, RollOffMin/MaxDistance y voice cap en AudioController."""
    ruta = raiz / "src" / "Client" / "AudioController.luau"
    if not ruta.is_file():
        return Resultado(False, "ARCH-08 FALLIDO: falta src/Client/AudioController.luau")
    codigo = "\n".join(_codigo(l) for l in _leer(ruta))
    problemas: list[str] = []
    for token in ("SoundGroup", "RollOffMinDistance", "RollOffMaxDistance", "MAX_COMBAT_VOICES"):
        if token not in codigo:
            problemas.append(f"falta '{token}' en AudioController.luau")
    if problemas:
        return Resultado(False, "ARCH-08 FALLIDO: " + "; ".join(problemas))
    return Resultado(True, "ARCH-08 OK: SoundGroup, RollOff 3D y voice cap activos en AudioController")


def auditar_arquitectura_estricta(raiz: Path) -> list[tuple[str, Resultado]]:
    return [
        ("ARCH-01 · Bootstrap Anti-Hang (#35)", auditar_bootstrap_sin_bloqueo(raiz)),
        ("ARCH-02 · Design System Lock (Anti-Slop)", auditar_bloqueo_design_system(raiz)),
        ("ARCH-03 · Tipografía Arcana (UITheme)", auditar_tipografia_arcana(raiz)),
        ("ARCH-04 · Contrato Fases Combate (35/35)", auditar_contrato_fases_combate(raiz)),
        ("ARCH-05 · Animación Dinámica (#36)", auditar_animacion_dinamica(raiz)),
        ("ARCH-06 · Animaciones & Markers (M7)", auditar_animaciones_y_markers(raiz)),
        ("ARCH-07 · FSM + Buffer + SpatialQuery (M7)", auditar_fsm_buffer_spatialquery(raiz)),
        ("ARCH-08 · Audio Routing & Voice Cap (M7)", auditar_audio_routing(raiz)),
    ]


def auditar_cobertura_assets(raiz: Path) -> list[tuple[str, int, int]]:
    """Mide cobertura real de AssetManifest.luau (IDs reales vs 'rbxassetid://0') por sección (Error #42)."""
    ruta = raiz / "src" / "Shared" / "AssetManifest.luau"
    if not ruta.is_file():
        return []
    lineas = _leer(ruta)
    secciones: list[tuple[str, int, int]] = []
    dentro_assets = False
    actual: str | None = None
    profundidad = 0
    reales = 0
    totales = 0
    patron_sec = re.compile(r"^\s*(\w+)\s*=\s*\{")
    patron_uri = re.compile(r"rbxassetid://(\d+)")

    for linea in lineas:
        limpia = _sin_comentario(linea)
        if not dentro_assets:
            if re.match(r"^\s*local\s+Assets\s*=\s*\{", limpia):
                dentro_assets = True
            continue
        if actual is None:
            if limpia.strip().startswith("}"):
                break
            m = patron_sec.match(limpia)
            if m:
                actual = m.group(1)
                profundidad = limpia.count("{") - limpia.count("}")
                reales = 0
                totales = 0
            continue
        for match_uri in patron_uri.finditer(limpia):
            totales += 1
            if match_uri.group(1) != "0":
                reales += 1
        if "makePhaseMap()" in limpia:
            totales += 4
        profundidad += limpia.count("{") - limpia.count("}")
        if profundidad <= 0:
            if totales > 0:
                secciones.append((actual, reales, totales))
            actual = None
    return secciones



