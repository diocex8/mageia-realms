"""Sincronizador y verificador del espejo curado de Roblox Creator Docs (CC-BY 4.0).

Descarga las 36 guías oficiales más críticas de `Roblox/creator-docs` (rama `main`)
para arquitectura del DataModel, UI/UX, animación, VFX, audio, input, seguridad
anti-exploit, DataStores, Studio MCP y optimización de rendimiento.
"""

from __future__ import annotations

import concurrent.futures
import hashlib
import sys
import urllib.request
from datetime import date
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DOCS_DIR = REPO_ROOT / "kb" / "docs" / "roblox"
RAW_BASE = "https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/"

CURATED_PAGES: list[tuple[str, str, str, str]] = [
    # (slug_local, ruta_en_creator_docs, categoria, resumen_uso)
    ("projects-data-model.md", "projects/data-model.md", "Arquitectura & DataModel", "Jerarquía del DataModel y servicios raíz de Roblox Studio"),
    ("projects-client-server.md", "projects/client-server.md", "Arquitectura & DataModel", "Modelo Cliente-Servidor, replicación y fronteras de autoridad"),
    ("projects-cross-platform.md", "projects/cross-platform.md", "Arquitectura & DataModel", "Diseño cross-platform para PC, Móvil, Tablet y Consola"),
    ("projects-file-based-workflows.md", "projects/file-based-workflows.md", "Arquitectura & DataModel", "Flujos basados en archivos externos (Rojo, Git, CI)"),
    ("studio-mcp.md", "studio/mcp.md", "Studio MCP & Testing", "Servidor MCP nativo de Roblox Studio para agentes de IA"),
    ("studio-mcp-open-cloud.md", "studio/mcp-open-cloud.md", "Studio MCP & Testing", "Integración MCP con Open Cloud y herramientas externas"),
    ("studio-testing-modes.md", "studio/testing-modes.md", "Studio MCP & Testing", "Modos de prueba en Studio (Play, Run, Multi-Client Server)"),
    ("studio-device-simulator.md", "studio/device-simulator.md", "Studio MCP & Testing", "Emulador de dispositivos móviles, resoluciones y controles táctiles"),
    ("studio-network-simulator.md", "studio/network-simulator.md", "Studio MCP & Testing", "Simulador de latencia de red y pérdida de paquetes"),
    ("luau-type-checking.md", "luau/type-checking.md", "Luau & Scripting", "Tipado estricto (--!strict), tipos exportados y refinamiento en Luau"),
    ("scripting-locations.md", "scripting/locations.md", "Luau & Scripting", "Dónde ubicar Server Scripts, LocalScripts y ModuleScripts"),
    ("scripting-module.md", "scripting/module.md", "Luau & Scripting", "Arquitectura modular con ModuleScripts, caché y carga"),
    ("scripting-scheduler.md", "scripting/scheduler.md", "Luau & Scripting", "Task Scheduler (Heartbeat, RenderStepped, Stepped) y presupuesto por frame"),
    ("scripting-attributes.md", "scripting/attributes.md", "Luau & Scripting", "Atributos replicados en instancias y configuración declarativa"),
    ("scripting-debounce.md", "scripting/debounce.md", "Luau & Scripting", "Patrones de debounce y cooldown para prevenir spam de eventos"),
    ("events-remote.md", "scripting/events/remote.md", "Networking & Seguridad", "RemoteEvents, UnreliableRemoteEvents y comunicación Cliente-Servidor"),
    ("events-bindable.md", "scripting/events/bindable.md", "Networking & Seguridad", "BindableEvents y desacoplamiento dentro de la misma frontera"),
    ("security-tactics.md", "scripting/security/security-tactics.md", "Networking & Seguridad", "Tácticas oficiales anti-exploit y validación en el servidor"),
    ("security-client-server-boundary.md", "scripting/security/client-server-boundary.md", "Networking & Seguridad", "Protección de la frontera Cliente-Servidor y datos autoritativos"),
    ("security-defensive-design.md", "scripting/security/defensive-design.md", "Networking & Seguridad", "Diseño defensivo para combate, economía y validación geométrica"),
    ("security-network-ownership.md", "scripting/security/network-ownership.md", "Networking & Seguridad", "Network Ownership de física y prevención de exploits de movimiento"),
    ("ui-on-screen-containers.md", "ui/on-screen-containers.md", "UI/UX & Motion", "ScreenGui, ScreenInsets (DeviceSafeInsets), DisplayOrder y ResetOnSpawn"),
    ("ui-position-and-size.md", "ui/position-and-size.md", "UI/UX & Motion", "UDim2 (Scale vs Offset), AnchorPoint y posicionamiento responsive"),
    ("ui-size-modifiers.md", "ui/size-modifiers.md", "UI/UX & Motion", "UIScale, UIAspectRatioConstraint y UISizeConstraint"),
    ("ui-appearance-modifiers.md", "ui/appearance-modifiers.md", "UI/UX & Motion", "UIGradient, UIStroke, UICorner y capas visuales ricas"),
    ("ui-list-flex-layouts.md", "ui/list-flex-layouts.md", "UI/UX & Motion", "UIListLayout y UIFlexItem para hotbars y barras adaptables"),
    ("ui-animation.md", "ui/animation.md", "UI/UX & Motion", "TweenService, EasingStyles (Back, Quad, Quint) y microinteracciones UI"),
    ("ui-buttons.md", "ui/buttons.md", "UI/UX & Motion", "TextButton, ImageButton, estados interactivos y feedback táctil"),
    ("ui-9-slice.md", "ui/9-slice.md", "UI/UX & Motion", "9-Slice design para marcos ornamentados escalables sin distorsión"),
    ("effects-particle-emitters.md", "effects/particle-emitters.md", "VFX, Animación & Audio", "ParticleEmitter, curvas NumberSequence/ColorSequence y ráfagas Emit()"),
    ("effects-beams.md", "effects/beams.md", "VFX, Animación & Audio", "Beams entre Attachments para rayos, láseres y canalizaciones"),
    ("effects-highlighting.md", "effects/highlighting.md", "VFX, Animación & Audio", "Instancia Highlight para feedback de impacto (hit-flash) y siluetas"),
    ("sound-objects.md", "sound/objects.md", "VFX, Animación & Audio", "Sonidos 2D (UI) y 3D posicionales (Attachments/Parts), PlaybackSpeed y RollOff"),
    ("input-action-system.md", "input/input-action-system.md", "Input, DataStores & Performance", "Sistema de acciones de entrada multiplataforma (Teclado, Táctil, Gamepad)"),
    ("datastores-best-practices.md", "cloud-services/data-stores/best-practices.md", "Input, DataStores & Performance", "Buenas prácticas de DataStoreService, caché, session-lock y límites"),
    ("performance-design.md", "performance-optimization/design.md", "Input, DataStores & Performance", "Diseño para 60+ FPS, presupuesto de memoria, instancias y red"),
]


def _fetch_one(entry: tuple[str, str, str, str]) -> tuple[str, str, str, str, str]:
    local_name, remote_path, category, summary = entry
    url = RAW_BASE + remote_path
    req = urllib.request.Request(url, headers={"User-Agent": "mageia-realms-doc-sync/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        raw_bytes = resp.read()
    text = raw_bytes.decode("utf-8", errors="replace")
    target = DOCS_DIR / local_name
    target.write_text(text, encoding="utf-8")
    digest = hashlib.sha256(text.encode("utf-8")).hexdigest()[:12]
    return local_name, remote_path, category, summary, digest


def sync_all() -> int:
    DOCS_DIR.mkdir(parents=True, exist_ok=True)
    today = date.today().isoformat()
    results: list[tuple[str, str, str, str, str]] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        futures = {pool.submit(_fetch_one, item): item for item in CURATED_PAGES}
        for fut in concurrent.futures.as_completed(futures):
            results.append(fut.result())

    order_map = {item[0]: idx for idx, item in enumerate(CURATED_PAGES)}
    results.sort(key=lambda r: order_map[r[0]])

    sources_lines = [
        "# Fuentes Oficiales de Roblox Creator Docs (`kb/docs/roblox/`)",
        "",
        f"> **Repositorio origen:** `https://github.com/Roblox/creator-docs` (Licencia **CC-BY 4.0**)",
        f"> **Fecha de sincronización:** `{today}` · **Total de guías curadas:** `{len(results)}`",
        "",
        "| Archivo Local | Ruta Oficial (`content/en-us/`) | Categoría | SHA-256 (12c) |",
        "|---|---|---|---|",
    ]
    for local_name, remote_path, category, _, digest in results:
        sources_lines.append(
            f"| `{local_name}` | `{remote_path}` | {category} | `{digest}` |"
        )
    (DOCS_DIR / "SOURCES.md").write_text("\n".join(sources_lines) + "\n", encoding="utf-8")

    index_lines = [
        "# 📚 Índice de Documentación Oficial de Roblox (`kb/docs/roblox/`)",
        "",
        "> Espejo curado de **36 guías oficiales** de `Roblox/creator-docs` (CC-BY 4.0) seleccionadas específicamente para construir `Mageia Realms`.",
        "> Ver trazabilidad y hashes en [[docs/roblox/SOURCES]].",
        "",
    ]
    by_cat: dict[str, list[tuple[str, str, str]]] = {}
    for local_name, remote_path, category, summary, _ in results:
        by_cat.setdefault(category, []).append((local_name, remote_path, summary))

    for category, items in by_cat.items():
        index_lines.append(f"## {category}")
        for local_name, remote_path, summary in items:
            index_lines.append(f"- [[docs/roblox/{local_name[:-3]}]] (`{remote_path}`) — {summary}.")
        index_lines.append("")

    (DOCS_DIR / "INDEX.md").write_text("\n".join(index_lines), encoding="utf-8")
    print(f"[OK] Sincronizadas {len(results)} guías oficiales de Roblox en kb/docs/roblox/")
    return 0


def verify_all() -> int:
    missing = [item[0] for item in CURATED_PAGES if not (DOCS_DIR / item[0]).is_file()]
    if not (DOCS_DIR / "INDEX.md").is_file() or not (DOCS_DIR / "SOURCES.md").is_file():
        missing.append("INDEX.md/SOURCES.md")
    if missing:
        print(f"[FAIL] Faltan documentos oficiales en kb/docs/roblox/: {missing}")
        return 1
    print(f"[OK] Verificadas {len(CURATED_PAGES)} guías oficiales de Roblox + INDEX.md + SOURCES.md")
    return 0


if __name__ == "__main__":
    if "--verify" in sys.argv:
        raise SystemExit(verify_all())
    raise SystemExit(sync_all())
