"""Generador reproducible 2D RGBA (4x supersampling) para el HUD Compuesto 3 Partes y Emblemas Magitec (Bloque 3B).

Produce en assets_src/exports/:
  - hud_endcap_left.png (256x256 RGBA)
  - hud_endcap_right.png (256x256 RGBA)
  - hud_octagon_medallion.png (512x512 RGBA)
  - hud_arcane_crest_emblem.png (256x256 RGBA blanco tintable ImageColor3)
  - hud_element_core_sigil.png (256x256 RGBA blanco/gradiente tintable ImageColor3)
"""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

EXPORTS = Path(__file__).resolve().parents[2] / "exports"
EXPORTS.mkdir(parents=True, exist_ok=True)

OBSIDIAN_DEEP = (11, 14, 21, 255)
OBSIDIAN_MID = (22, 28, 42, 255)
OBSIDIAN_LIGHT = (40, 50, 72, 255)
GOLD_BRIGHT = (246, 216, 140, 255)
GOLD_MAIN = (224, 186, 102, 255)
GOLD_DARK = (132, 102, 48, 255)
GOLD_SHADOW = (74, 54, 22, 255)
CYAN_CORE = (228, 254, 255, 255)
CYAN_GEM = (126, 232, 250, 255)
CYAN_DARK = (38, 128, 168, 255)


def _draw_gem(draw: ImageDraw.ImageDraw, cx: float, cy: float, rx: float, ry: float) -> None:
    outer = [(cx, cy - ry * 1.28), (cx + rx * 1.28, cy), (cx, cy + ry * 1.28), (cx - rx * 1.28, cy)]
    mid = [(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)]
    core = [(cx, cy - ry * 0.50), (cx + rx * 0.50, cy), (cx, cy + ry * 0.50), (cx - rx * 0.50, cy)]
    draw.polygon(outer, fill=GOLD_DARK)
    draw.polygon(mid, fill=CYAN_DARK)
    draw.polygon([(cx, cy - ry), (cx + rx, cy), (cx, cy), (cx - rx * 0.4, cy - ry * 0.4)], fill=CYAN_GEM)
    draw.polygon(core, fill=CYAN_CORE)


def build_endcap_left() -> Image.Image:
    ss = 4
    w, h = 256 * ss, 256 * ss
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cy = h * 0.5

    # Top and bottom slim golden hooks + dark obsidian prongs (1:1 silhouette with image_9c7095ac.png)
    for sign in (-1, 1):
        outer_hook = [
            (w * 0.88, cy + sign * h * 0.29),
            (w * 0.50, cy + sign * h * 0.34),
            (w * 0.30, cy + sign * h * 0.28),
            (w * 0.52, cy + sign * h * 0.23),
            (w * 0.88, cy + sign * h * 0.22),
        ]
        d.polygon(outer_hook, fill=GOLD_BRIGHT if sign < 0 else GOLD_MAIN, outline=GOLD_SHADOW)

        mid_prong = [
            (w * 0.78, cy + sign * h * 0.19),
            (w * 0.18, cy + sign * h * 0.16),
            (w * 0.40, cy + sign * h * 0.08),
            (w * 0.78, cy + sign * h * 0.09),
        ]
        d.polygon(mid_prong, fill=OBSIDIAN_MID, outline=GOLD_MAIN)

    # Center sharp golden spear tip pointing left
    d.polygon([(w * 0.72, cy - h * 0.095), (w * 0.04, cy), (w * 0.72, cy + h * 0.095)], fill=GOLD_DARK)
    d.polygon([(w * 0.72, cy - h * 0.090), (w * 0.04, cy), (w * 0.72, cy)], fill=GOLD_BRIGHT)

    # Faceted obsidian body housing the cyan gem
    plate = [
        (w * 0.85, cy - h * 0.23),
        (w * 0.54, cy - h * 0.20),
        (w * 0.35, cy),
        (w * 0.54, cy + h * 0.20),
        (w * 0.85, cy + h * 0.23),
    ]
    d.polygon(plate, fill=OBSIDIAN_DEEP, outline=GOLD_MAIN)
    inner = [
        (w * 0.83, cy - h * 0.17),
        (w * 0.57, cy - h * 0.15),
        (w * 0.43, cy),
        (w * 0.57, cy + h * 0.15),
        (w * 0.83, cy + h * 0.17),
    ]
    d.polygon(inner, fill=OBSIDIAN_LIGHT)

    # Right golden vertical bracket pillar (joins seamlessly with bar track)
    cx0, cx1 = w * 0.84, w * 0.98
    cy0, cy1 = cy - h * 0.30, cy + h * 0.30
    d.rounded_rectangle([cx0, cy0, cx1, cy1], radius=7 * ss, fill=GOLD_DARK, outline=GOLD_BRIGHT, width=2 * ss)
    d.rectangle([cx0 + 3 * ss, cy0 + 6 * ss, cx1 - 4 * ss, cy], fill=GOLD_MAIN)
    for sy in (cy0 - 5 * ss, cy1 - 7 * ss):
        d.rounded_rectangle([cx0 - 4 * ss, sy, cx1 + 2 * ss, sy + 12 * ss], radius=4 * ss, fill=GOLD_BRIGHT, outline=GOLD_SHADOW, width=2 * ss)

    _draw_gem(d, w * 0.65, cy, w * 0.082, h * 0.112)
    return img.resize((256, 256), Image.Resampling.LANCZOS)


def _oct_pts(cx: float, cy: float, r: float, rot_deg: float = 22.5) -> list[tuple[float, float]]:
    return [
        (cx + r * math.cos(math.radians(rot_deg + k * 45.0)), cy + r * math.sin(math.radians(rot_deg + k * 45.0)))
        for k in range(8)
    ]


def build_octagon_medallion() -> Image.Image:
    ss = 3
    size = 512 * ss
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx = cy = size * 0.5

    for k in range(4):
        ang = math.radians(45.0 + k * 90.0)
        px, py = cx + math.cos(ang) * size * 0.445, cy + math.sin(ang) * size * 0.445
        perp = ang + math.pi * 0.5
        b_r, bw = size * 0.34, size * 0.042
        b1 = (cx + math.cos(ang) * b_r + math.cos(perp) * bw, cy + math.sin(ang) * b_r + math.sin(perp) * bw)
        b2 = (cx + math.cos(ang) * b_r - math.cos(perp) * bw, cy + math.sin(ang) * b_r - math.sin(perp) * bw)
        d.polygon([b1, (px, py), b2], fill=GOLD_MAIN, outline=GOLD_SHADOW)

    d.polygon(_oct_pts(cx, cy, size * 0.395), fill=GOLD_DARK)
    d.polygon(_oct_pts(cx, cy, size * 0.382), fill=GOLD_BRIGHT)
    d.polygon(_oct_pts(cx, cy, size * 0.365), fill=OBSIDIAN_MID)
    d.polygon(_oct_pts(cx, cy, size * 0.322), fill=GOLD_MAIN)
    d.polygon(_oct_pts(cx, cy, size * 0.306), fill=OBSIDIAN_DEEP)

    r_in = size * 0.255
    d.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], fill=(8, 10, 16, 255), outline=GOLD_SHADOW, width=3 * ss)

    for k in range(4):
        ang = math.radians(k * 90.0 - 90.0)
        tip = (cx + math.cos(ang) * size * 0.485, cy + math.sin(ang) * size * 0.485)
        perp = ang + math.pi * 0.5
        base_r, bw = size * 0.335, size * 0.062
        b1 = (cx + math.cos(ang) * base_r + math.cos(perp) * bw, cy + math.sin(ang) * base_r + math.sin(perp) * bw)
        b2 = (cx + math.cos(ang) * base_r - math.cos(perp) * bw, cy + math.sin(ang) * base_r - math.sin(perp) * bw)
        mid = (cx + math.cos(ang) * (base_r * 0.92), cy + math.sin(ang) * (base_r * 0.92))
        d.polygon([b1, tip, b2, mid], fill=GOLD_DARK, outline=GOLD_SHADOW)
        d.polygon([b1, tip, mid], fill=GOLD_BRIGHT)
        _draw_gem(d, cx + math.cos(ang) * size * 0.388, cy + math.sin(ang) * size * 0.388, size * 0.018, size * 0.018)

    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    rg = size * 0.24
    gd.ellipse([cx - rg, cy - rg, cx + rg, cy + rg], outline=(224, 186, 102, 70), width=6 * ss)
    glow = glow.filter(ImageFilter.GaussianBlur(radius=5 * ss))
    return Image.alpha_composite(img, glow).resize((512, 512), Image.Resampling.LANCZOS)


def build_arcane_crest_emblem() -> Image.Image:
    """Emblema astrolábico blanco puro (#FFFFFF con niveles de alfa) para teñir con ImageColor3."""
    ss = 4
    s = 256 * ss
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx = cy = s * 0.5

    # Outer runic ring + inner ring
    for r, width, alpha in ((s * 0.38, 5 * ss, 220), (s * 0.29, 3 * ss, 165)):
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(255, 255, 255, alpha), width=width)

    # 4 cardinal star spears + 4 minor rays
    for k in range(8):
        ang = math.radians(k * 45.0 - 90.0)
        is_major = (k % 2 == 0)
        tip_r = s * (0.47 if is_major else 0.35)
        in_r = s * 0.14
        bw = s * (0.052 if is_major else 0.028)
        perp = ang + math.pi * 0.5
        tip = (cx + math.cos(ang) * tip_r, cy + math.sin(ang) * tip_r)
        p1 = (cx + math.cos(ang) * in_r + math.cos(perp) * bw, cy + math.sin(ang) * in_r + math.sin(perp) * bw)
        p2 = (cx + math.cos(ang) * in_r - math.cos(perp) * bw, cy + math.sin(ang) * in_r - math.sin(perp) * bw)
        d.polygon([p1, tip, p2], fill=(255, 255, 255, 245 if is_major else 175))

    # Central hollow octagon & bright core jewel
    d.polygon(_oct_pts(cx, cy, s * 0.17), fill=(255, 255, 255, 80), outline=(255, 255, 255, 255))
    cr = s * 0.075
    d.polygon([(cx, cy - cr), (cx + cr, cy), (cx, cy + cr), (cx - cr, cy)], fill=(255, 255, 255, 255))
    return img.resize((256, 256), Image.Resampling.LANCZOS)


def build_element_core_sigil() -> Image.Image:
    """Llama/sello arcano multicapa blanco tintable (centro del ElementMedallion)."""
    ss = 4
    s = 256 * ss
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx = s * 0.5

    # Outer flame crown silhouette (3 tongues like image_9c7095ac.png)
    outer = [
        (cx, s * 0.10),
        (cx + s * 0.15, s * 0.34),
        (cx + s * 0.25, s * 0.28),
        (cx + s * 0.28, s * 0.56),
        (cx + s * 0.18, s * 0.78),
        (cx, s * 0.88),
        (cx - s * 0.18, s * 0.78),
        (cx - s * 0.28, s * 0.56),
        (cx - s * 0.25, s * 0.28),
        (cx - s * 0.15, s * 0.34),
    ]
    d.polygon(outer, fill=(255, 255, 255, 195))
    mid = [
        (cx, s * 0.22),
        (cx + s * 0.17, s * 0.54),
        (cx + s * 0.11, s * 0.75),
        (cx, s * 0.84),
        (cx - s * 0.11, s * 0.75),
        (cx - s * 0.17, s * 0.54),
    ]
    d.polygon(mid, fill=(255, 255, 255, 235))
    core = [
        (cx, s * 0.42),
        (cx + s * 0.085, s * 0.64),
        (cx, s * 0.80),
        (cx - s * 0.085, s * 0.64),
    ]
    d.polygon(core, fill=(255, 255, 255, 255))
    return img.resize((256, 256), Image.Resampling.LANCZOS)


def main() -> None:
    left = build_endcap_left()
    right = left.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    medallion = build_octagon_medallion()
    crest = build_arcane_crest_emblem()
    sigil = build_element_core_sigil()

    files = {
        "hud_endcap_left.png": left,
        "hud_endcap_right.png": right,
        "hud_octagon_medallion.png": medallion,
        "hud_arcane_crest_emblem.png": crest,
        "hud_element_core_sigil.png": sigil,
    }
    for name, im in files.items():
        im.save(EXPORTS / name, "PNG")
        print(f"[OK] {name} {im.size}")


if __name__ == "__main__":
    main()
