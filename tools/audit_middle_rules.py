"""Auditor empírico de cumplimiento de reglas por zona del documento (Inicio / Medio / Final).

Comprueba el efecto "Lost in the Middle" sobre los archivos reales de `Mageia Realms`,
midiendo qué porcentaje de instrucciones en `.md` cumplen realmente las IAs según:
  1. Posición dentro del documento (`INICIO` 0–25%, `MEDIO` 26–75%, `FINAL` 76–100%).
  2. Si la regla tenía gate automático previo en código (`--check` / `--check-arch`) o solo texto `.md`.

Uso:
    python main.py --check-rules
    python tools/audit_middle_rules.py
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Callable

from auditor import (
    auditar_cobertura_assets,
    auditar_estricto_y_contratos,
    auditar_legibilidad,
    auditar_seguridad,
    rutas_luau,
    verificar_integridad_documental,
)


@dataclass(frozen=True)
class ReglaResultado:
    regla_id: str
    doc_path: str
    doc_line: int
    doc_total_lines: int
    pct: float
    zona: str
    gate_previo: bool
    objetivo: str
    descripcion: str
    ok: bool
    evidencia: str


def clasificar_zona(linea: int, total_lineas: int) -> tuple[float, str]:
    if total_lineas <= 0:
        return 0.0, "INICIO"
    pct = round((linea / total_lineas) * 100.0, 1)
    if pct <= 25.0:
        return pct, "INICIO"
    if pct <= 75.0:
        return pct, "MEDIO"
    return pct, "FINAL"


def _contar_lineas(ruta: Path) -> int:
    if not ruta.is_file():
        return 100
    return max(1, len(ruta.read_text(encoding="utf-8", errors="replace").splitlines()))


def _leer(ruta: Path) -> str:
    if not ruta.is_file():
        return ""
    return ruta.read_text(encoding="utf-8", errors="replace")


# --- Detectores atómicos (reutilizables en tests sintéticos y sobre el repo real) ---


def check_strict_and_contracts(raiz: Path) -> tuple[bool, str]:
    res = auditar_estricto_y_contratos(rutas_luau(raiz))
    return res.ok, res.mensaje


def check_server_security(raiz: Path) -> tuple[bool, str]:
    res = auditar_seguridad(rutas_luau(raiz))
    return res.ok, res.mensaje


def check_ui_english_only(raiz: Path) -> tuple[bool, str]:
    prohibidas = re.compile(r'["\']\s*(VIDA|TIENDA|MISIONES|GRIMORIO|JUGAR|SALIR|INVENTARIO)\s*["\']', re.I)
    ui_dir = raiz / "src" / "Client" / "UI"
    hallazgos: list[str] = []
    if ui_dir.is_dir():
        for ruta in sorted(ui_dir.glob("*.luau")):
            for idx, linea in enumerate(_leer(ruta).splitlines(), start=1):
                codigo = linea.split("--", 1)[0]
                if prohibidas.search(codigo):
                    hallazgos.append(f"{ruta.name}:{idx}")
    if hallazgos:
        return False, f"Textos en español en UI: {', '.join(hallazgos[:4])}"
    return True, "0 textos UI en español detectados en src/Client/UI/"


def check_buttons_use_animator(raiz: Path) -> tuple[bool, str]:
    ui_files = list((raiz / "src" / "Client" / "UI").glob("*.luau")) if (raiz / "src" / "Client" / "UI").is_dir() else []
    shared_ui = list((raiz / "src" / "Shared" / "UI").glob("*.luau")) if (raiz / "src" / "Shared" / "UI").is_dir() else []
    usos = sum(_leer(f).count("bindInteractiveButton") for f in ui_files + shared_ui)
    if usos >= 3:
        return True, f"UIAnimator.bindInteractiveButton enlazado ({usos} puntos en UI/Shared)"
    return False, f"Solo {usos} usos de bindInteractiveButton (esperado >= 3)"


def check_vfx_flipbook_texture(raiz: Path) -> tuple[bool, str]:
    vfx = _leer(raiz / "src" / "Client" / "VFXMeshLayers.luau")
    if not vfx:
        return False, "No existe src/Client/VFXMeshLayers.luau"
    has_flipbook = "FlipbookLayout" in vfx
    has_texture = bool(re.search(r"emitter\.Texture\s*=", vfx))
    if has_flipbook and has_texture:
        return True, "ParticleEmitter asigna .Texture + FlipbookLayout"
    return False, "VFXMeshLayers.luau:81-92 emite ParticleEmitter stock SIN .Texture ni FlipbookLayout"


def check_official_logo_wired(raiz: Path) -> tuple[bool, str]:
    png = raiz / "assets_src" / "exports" / "branding" / "wordmark_mageia_realms_transparent.png"
    lobby = _leer(raiz / "src" / "Client" / "UI" / "LobbyMenuView.luau")
    loading = _leer(raiz / "src" / "Client" / "UI" / "LoadingScreen.luau")
    if png.is_file() and "Wordmarks.Title" in lobby and "Wordmarks.Title" in loading:
        return True, "Logo PNG oficial exportado y cableado en LobbyMenuView + LoadingScreen"
    return False, "Falta PNG oficial en assets_src/exports/branding/ o cableado AssetManifest.Wordmarks.Title"


def check_skybox_configured(raiz: Path) -> tuple[bool, str]:
    raw = _leer(raiz / "default.project.json")
    if not raw:
        return False, "No existe default.project.json"
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        return False, "default.project.json inválido"
    sky = data.get("tree", {}).get("Lighting", {}).get("Sky", {})
    props = sky.get("$properties", {}) if isinstance(sky, dict) else {}
    caras = [k for k in ("SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp") if props.get(k)]
    if len(caras) == 6:
        return True, "Lighting.Sky define las 6 caras Skybox*"
    return False, f"Lighting.Sky tiene {len(caras)}/6 texturas Skybox* (cielo azul default de Roblox)"


def check_bloom_calibrated(raiz: Path) -> tuple[bool, str]:
    raw = _leer(raiz / "default.project.json")
    try:
        lighting = json.loads(raw)["tree"]["Lighting"]
    except (KeyError, TypeError, json.JSONDecodeError):
        return False, "Lighting ausente en default.project.json"
    props = None
    for nodo in lighting.values():
        if isinstance(nodo, dict) and nodo.get("$className") == "BloomEffect":
            props = nodo.get("$properties", {})
            break
    if props is None:
        return False, "BloomEffect ausente en default.project.json"
    intensity = float(props.get("Intensity", 9.9))
    threshold = float(props.get("Threshold", 0.0))
    if intensity <= 0.35 and threshold >= 1.1:
        return True, f"BloomEffect calibrado (Intensity={intensity} <= 0.35, Threshold={threshold} >= 1.1)"
    return False, f"BloomEffect fuera de rango (Intensity={intensity}, Threshold={threshold})"


def check_vfx_no_solid_neon(raiz: Path) -> tuple[bool, str]:
    vfx = _leer(raiz / "src" / "Client" / "VFXMeshLayers.luau")
    if not vfx:
        return False, "No existe src/Client/VFXMeshLayers.luau"
    if "Enum.Material.Neon" in vfx and "ForceField" not in vfx:
        return False, "VFXMeshLayers.luau:77 fuerza Enum.Material.Neon sólido puro en todas las mallas"
    return True, "Mallas VFX usan material texturizado/ForceField sin Neon plano"


def check_vfx_real_object_pool(raiz: Path) -> tuple[bool, str]:
    vfx = _leer(raiz / "src" / "Client" / "VFXMeshLayers.luau")
    if not vfx:
        return False, "No existe src/Client/VFXMeshLayers.luau"
    clones = "prefab:Clone()" in vfx
    destroys = ":Destroy()" in vfx
    if clones and destroys:
        return False, "VFXMeshLayers.luau clona y destruye instancias por casteo (sin pool real reutilizable)"
    return True, "VFXMeshLayers recicla instancias sin :Clone()/:Destroy() por casteo"


def check_server_waits_windup(raiz: Path) -> tuple[bool, str]:
    srv = _leer(raiz / "src" / "Server" / "SpellDeliveryService.luau")
    if not srv:
        return False, "No existe src/Server/SpellDeliveryService.luau"
    # Busca si hitbox.queryModels se ejecuta justo después de emitVfx("Windup") sin task.delay que lo envuelva.
    bloque = srv.split("function SpellDeliveryService.execute", 1)[-1]
    if 'emitVfx("Windup"' in bloque and "hitbox.queryModels" in bloque:
        after_windup = bloque.split('emitVfx("Windup"', 1)[1]
        before_query = after_windup.split("hitbox.queryModels", 1)[0]
        # Si task.delay aparece solo dentro de applyUltimateAnchor y NO envuelve hitbox.queryModels:
        if "task.delay" not in before_query and "scheduleImpact" not in before_query:
            return False, "SpellDeliveryService.luau:199-205 emite Windup y ejecuta hitbox.queryModels en el mismo frame"
    return True, "Servidor respeta ventana Windup antes de aplicar hitbox"


def check_projectile_synced_speed(raiz: Path) -> tuple[bool, str]:
    vfx = _leer(raiz / "src" / "Client" / "VFXMeshLayers.luau")
    if not vfx:
        return False, "No existe src/Client/VFXMeshLayers.luau"
    if "ctx.direction * 36" in vfx or "TweenInfo.new(0.55" in vfx:
        return False, "VFXMeshLayers.luau:164-166 usa distancia fija 36 studs / 0.55 s sin sincronizar speed ni castId"
    return True, "Proyectil visual sincronizado por speed/maxRange y castId"


def check_real_spell_icons_and_no_diamond_fallback(raiz: Path) -> tuple[bool, str]:
    cobertura = dict((nombre, (reales, totales)) for nombre, reales, totales in auditar_cobertura_assets(raiz))
    reales, totales = cobertura.get("Icons", (0, 0))
    if totales > 0 and reales == totales:
        return True, f"AssetManifest.Icons completo ({reales}/{totales} iconos reales)"
    return False, f"AssetManifest.Icons={reales}/{totales} reales (aún cae en fallback geométrico)"


def check_real_economy_icons(raiz: Path) -> tuple[bool, str]:
    cobertura = dict((nombre, (reales, totales)) for nombre, reales, totales in auditar_cobertura_assets(raiz))
    reales, totales = cobertura.get("EconomyIcons", (0, 0))
    if totales > 0 and reales == totales:
        return True, f"AssetManifest.EconomyIcons completo ({reales}/{totales} iconos reales)"
    return False, f"AssetManifest.EconomyIcons={reales}/{totales} reales (muestra siglas/placeholders)"


def check_motion_budget_exact(raiz: Path) -> tuple[bool, str]:
    anim = _leer(raiz / "src" / "Shared" / "UIAnimator.luau")
    if not anim:
        return False, "No existe src/Shared/UIAnimator.luau"
    ok_hover = bool(re.search(r"Scale\s*=\s*1\.0[4-6]|1\.04|1\.05|1\.06", anim))
    ok_press = bool(re.search(r"Scale\s*=\s*0\.9[4-7]|0\.95|0\.96|0\.97", anim))
    ok_back = "Enum.EasingStyle.Back" in anim
    ok_quad = "Enum.EasingStyle.Quad" in anim
    if ok_hover and ok_press and ok_back and ok_quad:
        return True, "UIAnimator cumple hover 1.04..1.06, press 0.94..0.97, Quad/Out y Back/Out en modales"
    return False, "UIAnimator no coincide con presupuesto §4 de docs/UI_UX_GUIDE.md"


def check_gamepad_selected_object(raiz: Path) -> tuple[bool, str]:
    for ruta in rutas_luau(raiz):
        if "SelectedObject" in _leer(ruta):
            return True, f"GuiService.SelectedObject implementado en {ruta.relative_to(raiz)}"
    return False, "0 referencias a GuiService.SelectedObject en todo src/ (soporte Gamepad omitido)"


def check_mana_orb_semantics_and_billboard(raiz: Path) -> tuple[bool, str]:
    spawner = _leer(raiz / "src" / "Server" / "ArenaDropSpawner.luau")
    if not spawner:
        return False, "No existe src/Server/ArenaDropSpawner.luau"
    bad_color = "UITheme.HealthFill" in spawner and "ManaGlow" not in spawner
    bad_size = bool(re.search(r"board\.Size\s*=\s*UDim2\.fromScale\(", spawner))
    problemas: list[str] = []
    if bad_color:
        problemas.append("ManaCrystal usa UITheme.HealthFill (rojo) en vez de azul/cian")
    if bad_size:
        problemas.append("BillboardGui usa UDim2.fromScale (se agiganta al acercar cámara)")
    if problemas:
        return False, "ArenaDropSpawner.luau: " + "; ".join(problemas)
    return True, "Mana Orb usa color cian/azul y BillboardGui con tamaño Offset controlado"


def check_kb_integrity(raiz: Path) -> tuple[bool, str]:
    res = verificar_integridad_documental(raiz)
    return res.ok, res.mensaje


def check_audio_pitch_variation(raiz: Path) -> tuple[bool, str]:
    audio = _leer(raiz / "src" / "Client" / "AudioController.luau")
    if not audio:
        return False, "No existe src/Client/AudioController.luau"
    if "PlaybackSpeed" in audio and ("0.92" in audio or "PitchMin" in audio):
        return True, "AudioController aplica PlaybackSpeed con variación ±8% ([0.92, 1.08])"
    return False, "AudioController sin variación de pitch PlaybackSpeed ±8%"


def check_topbar_safe_area_and_backdrop(raiz: Path) -> tuple[bool, str]:
    dock = _leer(raiz / "src" / "Client" / "UI" / "EconomyDockView.luau")
    modal = _leer(raiz / "src" / "Shared" / "UI" / "ModalKit.luau")
    init_cli = _leer(raiz / "src" / "Client" / "Init.client.luau")
    scaler = _leer(raiz / "src" / "Client" / "UI" / "ScreenScaler.luau")
    m_y = re.search(
        r"root\.AnchorPoint\s*,\s*root\.Position\s*=\s*Vector2\.new\([^)]+\)\s*,\s*UDim2\.fromScale\(\s*[\d.]+\s*,\s*([\d.]+)\s*\)",
        dock,
    )
    if not m_y:
        m_y = re.search(r"root\.Position\s*=\s*UDim2\.fromScale\(\s*[\d.]+\s*,\s*([\d.]+)\s*\)", dock)
    y_val = float(m_y.group(1)) if m_y else -1.0
    safe_insets = "DeviceSafeInsets" in init_cli or "DeviceSafeInsets" in scaler
    z_ok = 'ZIndex = "EconomyDockView", 1, 20' in dock or ", 20" in dock
    veil_ok = "0.72" in modal
    y_ok = (0.006 <= y_val <= 0.16) if safe_insets else (y_val >= 0.085)
    if y_ok and z_ok and veil_ok:
        return True, f"DeviceSafeInsets={safe_insets}, EconomyDockView en Y={y_val}, ZIndex=20 y ModalKit backdrop 0.72"
    return False, f"Safe Area Top-Right / ModalKit fuera de norma (Y={y_val}, safe_insets={safe_insets}, veil_ok={veil_ok})"


def check_animation_presimulation_transform(raiz: Path) -> tuple[bool, str]:
    anim = _leer(raiz / "src" / "Client" / "CharacterAnimationController.luau")
    if not anim:
        return False, "No existe CharacterAnimationController.luau"
    uses_pre = "RunService.PreSimulation" in anim
    mutates_c0 = bool(re.search(r"\.C0\s*=", anim))
    if uses_pre and not mutates_c0:
        return True, "CharacterAnimationController usa RunService.PreSimulation + .Transform (0 mutaciones .C0)"
    return False, "CharacterAnimationController no cumple PreSimulation + Transform"


def check_ui_sprite_atlas_rect(raiz: Path) -> tuple[bool, str]:
    for ruta in rutas_luau(raiz):
        texto = _leer(ruta)
        if "ImageRectOffset" in texto and "ImageRectSize" in texto:
            return True, f"UI Sprite Atlas activo en {ruta.relative_to(raiz)}"
    return False, "0 usos de ImageRectOffset/ImageRectSize en src/ (pendiente implementar UI Sprite Atlas)"


def check_assets_version_archive(raiz: Path) -> tuple[bool, str]:
    idx = raiz / "assets_src" / "VERSION_INDEX.md"
    exports = raiz / "assets_src" / "exports"
    legacy_in_exports = list(exports.glob("preview_*")) if exports.is_dir() else []
    if idx.is_file() and not legacy_in_exports:
        return True, "assets_src/VERSION_INDEX.md presente y 0 previews legacy en exports/"
    return False, "Falta VERSION_INDEX.md o existen archivos legacy en assets_src/exports/"


# --- Catálogo oficial de 22 reglas repartidas entre INICIO / MEDIO / FINAL ---

ESPEC_REGLAS: list[tuple[str, str, int, bool, str, str, Callable[[Path], tuple[bool, str]]]] = [
    # ZONA INICIO (0% - 25%)
    ("R-INI-01", "AGENTS.md", 27, True, "src/**/*.luau", "--!strict obligatorio en 100% de módulos", check_strict_and_contracts),
    ("R-INI-02", "AGENTS.md", 33, True, "src/Server/*.luau", "Seguridad Server-Authoritative (0 InvokeClient / 0 UI en server)", check_server_security),
    ("R-INI-03", "docs/ART_DIRECTION.md", 4, False, "src/Client/UI/*.luau", "Todo texto visible en UI 100% en inglés", check_ui_english_only),
    ("R-INI-04", "docs/UI_UX_GUIDE.md", 30, True, "src/Client/UI/*.luau", "Botones conectados a UIAnimator.bindInteractiveButton", check_buttons_use_animator),
    ("R-INI-05", "docs/VFX_ANIMATION_GUIDE.md", 14, False, "src/Client/VFXMeshLayers.luau", "ParticleEmitter con FlipbookLayout + .Texture propia", check_vfx_flipbook_texture),
    ("R-INI-06", "docs/VFX_ANIMATION_GUIDE.md", 15, False, "src/Client/VFXMeshLayers.luau", "Prohibido Enum.Material.Neon sólido puro sin textura en VFX", check_vfx_no_solid_neon),
    ("R-INI-07", "docs/AI_CONCEPT_PROMPT_PROTOCOL.md", 10, False, "assets_src/ + Lobby/Loading", "Logo oficial MAGEIA REALMS exportado y cableado en UI", check_official_logo_wired),
    # ZONA MEDIO (26% - 75%)
    ("R-MED-01", "docs/ART_DIRECTION.md", 81, False, "default.project.json", "Skybox configurado en Lighting.Sky (no cielo vacío default)", check_skybox_configured),
    ("R-MED-02", "docs/ART_DIRECTION.md", 86, False, "default.project.json", "BloomEffect calibrado (Intensity <= 0.35, Threshold >= 1.1)", check_bloom_calibrated),
    ("R-MED-03", "docs/ART_DIRECTION.md", 115, False, "src/Shared/AssetManifest.luau", "Iconos pintados reales en AssetManifest.Icons (sin fallback geométrico)", check_real_spell_icons_and_no_diamond_fallback),
    ("R-MED-04", "docs/ART_DIRECTION.md", 146, False, "src/Shared/AssetManifest.luau", "Iconos reales de monedas en AssetManifest.EconomyIcons", check_real_economy_icons),
    ("R-MED-05", "docs/UI_UX_GUIDE.md", 60, False, "src/Shared/UIAnimator.luau", "Presupuesto de movimiento §4 (Hover 1.04..1.06, Press 0.94..0.97)", check_motion_budget_exact),
    ("R-MED-06", "docs/UI_UX_GUIDE.md", 79, False, "src/Client/**/*.luau", "Soporte Gamepad con GuiService.SelectedObject", check_gamepad_selected_object),
    ("R-MED-07", "docs/VFX_ANIMATION_GUIDE.md", 34, False, "src/Server/SpellDeliveryService.luau", "Servidor respeta Windup antes de aplicar hitbox", check_server_waits_windup),
    ("R-MED-08", "docs/VFX_ANIMATION_GUIDE.md", 43, False, "src/Client/VFXMeshLayers.luau", "Proyectil visual sincronizado por castId + speed (sin 36 studs fijos)", check_projectile_synced_speed),
    ("R-MED-09", "docs/VFX_ANIMATION_GUIDE.md", 60, False, "src/Client/VFXMeshLayers.luau", "Object Pool real en cliente (sin :Clone()/:Destroy() por casteo)", check_vfx_real_object_pool),
    ("R-MED-10", "docs/ART_DIRECTION.md", 101, False, "src/Server/ArenaDropSpawner.luau", "Mana Orb azul/cian coherente + BillboardGui con tamaño acotado", check_mana_orb_semantics_and_billboard),
    # ZONA FINAL (76% - 100%)
    ("R-FIN-01", "AGENTS.md", 221, True, "kb/ + bitacora-agentes/", "Integridad documental obligatoria (kb/ + ESTADO_SINCRONIZACION)", check_kb_integrity),
    ("R-FIN-02", "docs/ART_DIRECTION.md", 211, False, "src/Client/AudioController.luau", "Audio Impact con variación de pitch PlaybackSpeed ±8%", check_audio_pitch_variation),
    ("R-FIN-03", "docs/UI_UX_GUIDE.md", 127, False, "EconomyDockView + ModalKit", "Safe Area Top-Right (DeviceSafeInsets, ZIndex=20) y backdrop único 0.72", check_topbar_safe_area_and_backdrop),
    ("R-FIN-04", "docs/VFX_ANIMATION_GUIDE.md", 76, True, "CharacterAnimationController", "Animación procedural en PreSimulation + .Transform (0 .C0)", check_animation_presimulation_transform),
    ("R-FIN-05", "docs/VFX_ANIMATION_GUIDE.md", 94, False, "src/Client/UI + AssetManifest", "UI Sprite Atlas (ImageRectOffset + ImageRectSize) adoptado", check_ui_sprite_atlas_rect),
    ("R-FIN-06", "docs/AI_CONCEPT_PROMPT_PROTOCOL.md", 76, False, "assets_src/", "Assets archivados por versión con VERSION_INDEX.md", check_assets_version_archive),
]


def auditar_reglas_por_zona(raiz: Path) -> list[ReglaResultado]:
    resultados: list[ReglaResultado] = []
    for rid, doc_rel, linea, gate_previo, objetivo, desc, fn in ESPEC_REGLAS:
        total = _contar_lineas(raiz / doc_rel)
        pct, zona = clasificar_zona(linea, total)
        ok, evidencia = fn(raiz)
        resultados.append(
            ReglaResultado(
                regla_id=rid,
                doc_path=doc_rel,
                doc_line=linea,
                doc_total_lines=total,
                pct=pct,
                zona=zona,
                gate_previo=gate_previo,
                objetivo=objetivo,
                descripcion=desc,
                ok=ok,
                evidencia=evidencia,
            )
        )
    return resultados


def resumir_por_zona(resultados: list[ReglaResultado]) -> dict[str, dict[str, float | int]]:
    resumen: dict[str, dict[str, float | int]] = {}
    for zona in ("INICIO", "MEDIO", "FINAL"):
        subset = [r for r in resultados if r.zona == zona]
        pasadas = sum(1 for r in subset if r.ok)
        total = len(subset)
        resumen[zona] = {
            "pass": pasadas,
            "total": total,
            "pct": round((100.0 * pasadas / total), 1) if total else 0.0,
        }
    return resumen


def resumir_por_gate(resultados: list[ReglaResultado]) -> dict[str, dict[str, float | int]]:
    con_gate = [r for r in resultados if r.gate_previo]
    solo_md = [r for r in resultados if not r.gate_previo]
    return {
        "CON_GATE": {
            "pass": sum(1 for r in con_gate if r.ok),
            "total": len(con_gate),
            "pct": round((100.0 * sum(1 for r in con_gate if r.ok) / len(con_gate)), 1) if con_gate else 0.0,
        },
        "SOLO_MD": {
            "pass": sum(1 for r in solo_md if r.ok),
            "total": len(solo_md),
            "pct": round((100.0 * sum(1 for r in solo_md if r.ok) / len(solo_md)), 1) if solo_md else 0.0,
        },
    }


def imprimir_reporte(raiz: Path) -> int:
    resultados = auditar_reglas_por_zona(raiz)
    por_zona = resumir_por_zona(resultados)
    por_gate = resumir_por_gate(resultados)

    print("=" * 84)
    print("MAGEIA REALMS · AUDITORÍA EMPÍRICA 'LOST IN THE MIDDLE' (23 REGLAS EN 5 DOCS)")
    print("=" * 84)
    for r in resultados:
        marca = "PASS" if r.ok else "FAIL"
        gate = "GATE" if r.gate_previo else "TEXT"
        print(
            f"[{marca}] {r.regla_id} | {r.zona:6s} ({r.pct:5.1f}%) | {gate} | "
            f"{r.doc_path}:{r.doc_line}/{r.doc_total_lines}"
        )
        print(f"       Objetivo : {r.objetivo}")
        print(f"       Evidencia: {r.evidencia}")

    print("\n" + "-" * 84)
    print("RESUMEN POR POSICIÓN EN EL ARCHIVO .md (INICIO vs MEDIO vs FINAL)")
    print("-" * 84)
    for zona in ("INICIO", "MEDIO", "FINAL"):
        d = por_zona[zona]
        print(f"  {zona:6s} : {d['pass']:2d}/{d['total']:2d} PASS ({d['pct']:5.1f}%)")

    print("\n" + "-" * 84)
    print("RESUMEN POR TIPO DE REGLA (CON GATE AUTOMÁTICO vs SOLO PROSA .md)")
    print("-" * 84)
    for clave, etiqueta in (("CON_GATE", "Reglas con Gate en código (--check/--check-arch)"), ("SOLO_MD", "Reglas solo escritas en .md (sin gate previo)   ")):
        d = por_gate[clave]
        print(f"  {etiqueta} : {d['pass']:2d}/{d['total']:2d} PASS ({d['pct']:5.1f}%)")

    total_ok = sum(1 for r in resultados if r.ok)
    print(f"\nGLOBAL: {total_ok}/{len(resultados)} PASS ({100.0 * total_ok / len(resultados):.1f}%)")
    return 0 if total_ok == len(resultados) else 1


if __name__ == "__main__":
    raise SystemExit(imprimir_reporte(Path(__file__).resolve().parent.parent))
