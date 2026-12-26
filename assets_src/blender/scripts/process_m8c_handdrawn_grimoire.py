"""Chroma-key verde (#00FF00) + despill + recorte/redimensionado para assets dibujados a mano M8C.

Uso:
    python process_m8c_handdrawn_grimoire.py <open_book_src> <turning_leaf_src> <wordmark_src>
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
OUT_UI = ROOT / "assets_src" / "exports" / "ui"
OUT_BRAND = ROOT / "assets_src" / "exports" / "branding"


def remove_chroma_green(img: Image.Image) -> Image.Image:
    """Elimina fondo verde chroma puro con despill suave en bordes y preserva el alfa."""
    rgba = np.array(img.convert("RGBA"), dtype=np.float32)
    r, g, b = rgba[..., 0], rgba[..., 1], rgba[..., 2]

    # Medir dominancia verde (distancia al verde chroma puro)
    green_excess = g - np.maximum(r, b)
    alpha = np.ones_like(g) * 255.0

    # Fondo duro + rampa suave de antialias
    hard_bg = (green_excess > 48.0) & (g > 110.0)
    soft_bg = (green_excess > 12.0) & (g > 90.0) & (~hard_bg)
    alpha[hard_bg] = 0.0

    if np.any(soft_bg):
        t = np.clip((green_excess[soft_bg] - 12.0) / 36.0, 0.0, 1.0)
        alpha[soft_bg] = (1.0 - t) * 255.0

    # Despill suave en píxeles de borde para evitar halo verdoso
    spill = (green_excess > 2.0) & (alpha > 0.0)
    if np.any(spill):
        cap = np.maximum(r[spill], b[spill]) + 2.0
        g[spill] = np.minimum(g[spill], cap)

    rgba[..., 1] = g
    rgba[..., 3] = alpha
    return Image.fromarray(np.clip(rgba, 0, 255).astype(np.uint8), "RGBA")


def trim_and_fit(img: Image.Image, target_w: int, target_h: int, pad_ratio: float = 0.025) -> Image.Image:
    """Recorta márgenes transparentes vacíos y centra preservando relación de aspecto."""
    bbox = img.getbbox()
    if bbox:
        img = img.crop(bbox)
    usable_w = max(1, int(target_w * (1.0 - pad_ratio * 2)))
    usable_h = max(1, int(target_h * (1.0 - pad_ratio * 2)))
    scale = min(usable_w / img.width, usable_h / img.height)
    nw, nh = max(1, int(round(img.width * scale))), max(1, int(round(img.height * scale)))
    resized = img.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    canvas.paste(resized, ((target_w - nw) // 2, (target_h - nh) // 2), resized)
    return canvas


def build_contact_sheet(book: Image.Image, leaf: Image.Image, wordmark: Image.Image, out_path: Path) -> None:
    """Genera hoja de contacto sobre fondo oscuro (#0B0E15) y claro (#DDD7CA) para auditar alfa/contraste."""
    sheet = Image.new("RGBA", (1400, 920), (11, 14, 21, 255))
    draw = ImageDraw.Draw(sheet)

    # Fondo oscuro (arriba)
    draw.rectangle([0, 0, 1400, 460], fill=(11, 14, 21, 255))
    draw.rectangle([0, 460, 1400, 920], fill=(210, 202, 186, 255))

    for y_off, label in ((0, "DARK BG (#0B0E15)"), (460, "LIGHT BG (#D2CABA)")):
        fill_txt = (238, 214, 140, 255) if y_off == 0 else (36, 22, 14, 255)
        draw.text((20, y_off + 10), label, fill=fill_txt)
        wm_prev = wordmark.resize((680, 170), Image.Resampling.LANCZOS)
        sheet.paste(wm_prev, (20, y_off + 36), wm_prev)
        bk_prev = book.resize((420, 279), Image.Resampling.LANCZOS)
        sheet.paste(bk_prev, (720, y_off + 140), bk_prev)
        lf_prev = leaf.resize((200, 266), Image.Resampling.LANCZOS)
        sheet.paste(lf_prev, (1170, y_off + 145), lf_prev)

    sheet.convert("RGB").save(out_path, "PNG")


def main() -> int:
    args = sys.argv[1:]
    keep_wm = "--keep-wordmark" in args
    args = [a for a in args if a != "--keep-wordmark"]
    if len(args) not in (2, 3):
        print("Uso: process_m8c_handdrawn_grimoire.py <open_book> <turning_leaf> [wordmark] [--keep-wordmark]")
        return 1

    OUT_UI.mkdir(parents=True, exist_ok=True)
    OUT_BRAND.mkdir(parents=True, exist_ok=True)

    book_raw = remove_chroma_green(Image.open(args[0]))
    leaf_raw = remove_chroma_green(Image.open(args[1]))

    book_out = trim_and_fit(book_raw, 1024, 680, pad_ratio=0.015)
    leaf_out = trim_and_fit(leaf_raw, 512, 680, pad_ratio=0.02)

    p_book = OUT_UI / "GrimoireOpenBook_HandDrawn.png"
    p_leaf = OUT_UI / "GrimoireTurningLeaf_HandDrawn.png"
    p_wm = OUT_BRAND / "wordmark_grimoire_handdrawn.png"
    p_sheet = OUT_UI / "contact_sheet_m8c_handdrawn.png"

    if keep_wm or len(args) == 2:
        wm_out = Image.open(p_wm).convert("RGBA")
    else:
        wm_out = trim_and_fit(remove_chroma_green(Image.open(args[2])), 1024, 256, pad_ratio=0.03)
        wm_out.save(p_wm, "PNG")

    book_out.save(p_book, "PNG")
    leaf_out.save(p_leaf, "PNG")
    build_contact_sheet(book_out, leaf_out, wm_out, p_sheet)

    for p in (p_book, p_leaf, p_wm, p_sheet):
        print(f"SAVED {p.name}: {p.stat().st_size} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
