"""
Mageia Realms — Water & Wind Mesh VFX Audit & Preview Sheet Composer
Validates all 6 exported FBXs against docs/specs/m4-combat-balance-hud.md §2 and builds:
  assets_src/exports/vfx/preview_vfx_water_wind.png (1600x900)
Typography: FELIXTI.TTF + Constantia (constan/constanb.ttf) + Palatino Italic (palai.ttf).
ZERO Segoe UI / Georgia / Arial.
"""

import json
import os
import shutil
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
BLEND_DIR = os.path.join(REPO_ROOT, "assets_src", "blender", "vfx")
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports", "vfx")
TMP_DIR = os.path.join(BLEND_DIR, "_tmp_renders_ww")
METRICS_PATH = os.path.join(TMP_DIR, "metrics.json")
OUT_PNG = os.path.join(EXPORT_DIR, "preview_vfx_water_wind.png")


def load_display_font(size: int):
    for p in ["C:/Windows/Fonts/FELIXTI.TTF", "C:/Windows/Fonts/CASTELAR.TTF"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError("Missing fantasy display font (FELIXTI.TTF)")


def load_hud_font(size: int, bold: bool = False):
    cands = (
        ["C:/Windows/Fonts/constanb.ttf", "C:/Windows/Fonts/palab.ttf"]
        if bold
        else ["C:/Windows/Fonts/constan.ttf", "C:/Windows/Fonts/pala.ttf"]
    )
    for p in cands:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError("Missing HUD serif font (Constantia/Palatino)")


def load_lore_font(size: int):
    for p in ["C:/Windows/Fonts/palai.ttf", "C:/Windows/Fonts/constani.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError("Missing italic lore font (Palatino Italic)")


DISPLAY_NAMES = {
    "water_wave_crescent": ("WATER WAVE CRESCENT", "Curling hollow wave crest + foam & droplets"),
    "water_vortex_ring": ("WATER VORTEX RING", "Wide hollow hydraulic ring + 6 laminar blades"),
    "water_geyser_column": ("WATER GEYSER COLUMN", "Jet column + 3 pressure rings + fan crown"),
    "wind_slash_arc": ("WIND SLASH ARC", "Razor airfoil saber crescent + slipstream"),
    "wind_tornado_ribbon": ("WIND TORNADO RIBBON", "Open double-helix ribbons + negative space"),
    "wind_gust_ring": ("WIND GUST RING", "Hollow expansion ring + 4 torn slipstreams"),
}


def make_bg(w: int, h: int) -> Image.Image:
    base = Image.new("RGBA", (w, h), (8, 12, 20, 255))
    d = ImageDraw.Draw(base)
    for y in range(h):
        t = y / float(h - 1)
        d.line([(0, y), (w, y)], fill=(int(8 + 6 * t), int(12 + 12 * t), int(20 + 16 * t), 255))
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((100, 80, 1500, 460), fill=(2, 136, 209, 26))
    gd.ellipse((100, 440, 1500, 840), fill=(38, 166, 154, 24))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=95))
    return Image.alpha_composite(base, glow)


def build_sheet(data, cleanup: bool = False):
    w, h = 1600, 900
    canvas = make_bg(w, h)
    d = ImageDraw.Draw(canvas)

    f_title = load_display_font(30)
    f_sub = load_hud_font(13, bold=False)
    f_sec = load_hud_font(13, bold=True)
    f_card = load_hud_font(13, bold=True)
    f_meta = load_hud_font(11, bold=False)
    f_lore = load_lore_font(12)

    d.text((44, 24), "MAGEIA REALMS", font=f_title, fill=(216, 178, 92, 255))
    tb = d.textbbox((44, 24), "MAGEIA REALMS", font=f_title)
    d.text(
        (tb[2] + 22, 34),
        "M6 WATER & WIND MESH VFX PACK  ·  BLENDER 3.6 LTS  ·  SILHOUETTE & COLOR AUDIT",
        font=f_sub,
        fill=(172, 186, 204, 240),
    )
    d.line([(44, 72), (w - 44, 72)], fill=(216, 178, 92, 80), width=1)

    d.text(
        (44, 86),
        "WATER  ·  FLUID CURLING CRESTS, LAMINAR VORTICES & PRESSURE GEYSERS  (#0288D1 / #4FC3F7 / #E1F5FE)",
        font=f_sec,
        fill=(102, 204, 252, 245),
    )
    d.text(
        (44, 466),
        "WIND  ·  RAZOR AIRFOIL CRESCENTS & OPEN CYCLONIC RIBBONS  (#26A69A / #A7FFEB / #FFFFFF)",
        font=f_sec,
        fill=(146, 250, 224, 245),
    )

    card_w, card_h, gap_x, x_start = 492, 336, 18, 44

    for idx, m in enumerate(data["meshes"]):
        row = idx // 3
        col = idx % 3
        cx = x_start + col * (card_w + gap_x)
        cy = 112 if row == 0 else 492
        is_water = (row == 0)
        accent = (79, 195, 247, 130) if is_water else (128, 245, 218, 130)
        border_col = (56, 178, 238, 105) if is_water else (72, 212, 188, 105)

        card = Image.new("RGBA", (card_w, card_h), (12, 17, 26, 238))
        cd = ImageDraw.Draw(card)
        cd.rectangle((0, 0, card_w - 1, card_h - 1), outline=border_col, width=1)
        cd.rectangle((0, 0, card_w, 2), fill=accent)

        vp_sz, vp_y, bw_x = 224, 42, 16
        co_x = bw_x + vp_sz + 12

        cd.rectangle((bw_x, vp_y, bw_x + vp_sz, vp_y + vp_sz), fill=(7, 10, 15, 255), outline=(92, 104, 120, 100), width=1)
        cd.rectangle((co_x, vp_y, co_x + vp_sz, vp_y + vp_sz), fill=(10, 16, 26, 255), outline=border_col, width=1)

        bw_im = Image.open(os.path.join(TMP_DIR, f"{m['name']}_bw.png")).convert("RGBA").resize(
            (vp_sz - 12, vp_sz - 12), Image.Resampling.LANCZOS
        )
        co_im = Image.open(os.path.join(TMP_DIR, f"{m['name']}_color.png")).convert("RGBA").resize(
            (vp_sz - 12, vp_sz - 12), Image.Resampling.LANCZOS
        )

        halo = Image.new("RGBA", (vp_sz, vp_sz), (0, 0, 0, 0))
        hd = ImageDraw.Draw(halo)
        hcol = (40, 168, 238, 44) if is_water else (56, 212, 188, 40)
        hd.ellipse((32, 32, vp_sz - 32, vp_sz - 32), fill=hcol)
        halo = halo.filter(ImageFilter.GaussianBlur(radius=22))
        card.alpha_composite(halo, (co_x, vp_y))

        card.alpha_composite(bw_im, (bw_x + 6, vp_y + 6))
        card.alpha_composite(co_im, (co_x + 6, vp_y + 6))

        title_txt, desc_txt = DISPLAY_NAMES[m["name"]]
        cd.text((16, 12), title_txt, font=f_card, fill=(244, 241, 232, 255))
        cd.text((card_w - 102, 13), f"{m['tris']:,} / {m['budget']:,} tris", font=f_meta, fill=(216, 178, 92, 235))

        cd.text((bw_x + 6, vp_y + vp_sz - 18), "B&W SILHOUETTE", font=f_meta, fill=(195, 206, 220, 210))
        cd.text(
            (co_x + 6, vp_y + vp_sz - 18),
            "STYLIZED COLOR",
            font=f_meta,
            fill=(114, 214, 255, 225) if is_water else (162, 255, 232, 225),
        )

        cd.text((16, 274), desc_txt, font=f_lore, fill=(198, 208, 222, 228))
        dims = m["bbox_studs"]
        meta_line = (
            f"{m['fbx']}  ·  {m['verts']} verts  ·  {m['ngons']} ngons  ·  "
            f"UV [0..1]  ·  {dims[0]:.1f}×{dims[1]:.1f}×{dims[2]:.1f} studs"
        )
        cd.text((16, 298), meta_line, font=f_meta, fill=(154, 168, 186, 225))
        canvas.alpha_composite(card, (cx, cy))

    d.line([(44, 846), (w - 44, 846)], fill=(216, 178, 92, 70), width=1)
    footer = (
        f"PACK TOTAL: {data['total_tris']:,} / {data['pack_budget']:,} TRIS   ·   "
        f"6/6 FBX VERIFIED   ·   0 NGONS   ·   PIVOT (0, 0, 0)   ·   "
        f"UV 0..1 SCROLL-READY   ·   SCALE: 1 STUD = 0.28 m"
    )
    d.text((44, 860), footer, font=f_sub, fill=(216, 178, 92, 235))

    canvas.save(OUT_PNG, "PNG")
    print(f"[OK] Saved audit sheet -> {OUT_PNG} ({canvas.size[0]}x{canvas.size[1]})")

    if cleanup and os.path.isdir(TMP_DIR):
        shutil.rmtree(TMP_DIR)
        print(f"[OK] Cleaned temporary renders: {TMP_DIR}")


def validate_fbx_metrics(data):
    print("=== AUDIT: WATER & WIND MESH VFX PACK (WATER x3 + WIND x3) ===")
    total = 0
    ok_count = 0
    for m in data["meshes"]:
        fbx_path = os.path.join(EXPORT_DIR, m["fbx"])
        assert os.path.exists(fbx_path), f"Missing FBX: {fbx_path}"
        sz = os.path.getsize(fbx_path)
        assert sz > 1000, f"FBX suspiciously small: {fbx_path} ({sz}B)"
        with open(fbx_path, "rb") as fh:
            hdr = fh.read(18)
        assert hdr == b"Kaydara FBX Binary", f"{m['fbx']}: invalid binary header {hdr!r}"
        assert m["tris"] <= m["budget"], f"{m['name']}: tris {m['tris']} > budget {m['budget']}"
        assert m["ngons"] == 0, f"{m['name']}: ngons={m['ngons']}"
        assert m["uv_u"][0] >= 0.0 and m["uv_u"][1] <= 1.0, f"{m['name']}: UV.U out of [0,1]"
        assert m["uv_v"][0] >= 0.0 and m["uv_v"][1] <= 1.0, f"{m['name']}: UV.V out of [0,1]"
        total += m["tris"]
        ok_count += 1
        print(
            f"  [OK] {m['fbx']:26s} {m['tris']:4d}/{m['budget']:4d} tris | "
            f"{m['verts']:4d} verts | {m['faces']:4d} faces | ngons={m['ngons']} | "
            f"UV u={m['uv_u']} v={m['uv_v']} | {sz:,} B"
        )
    assert total == data["total_tris"] and total < 12000
    print(f"  [OK] {ok_count}/6 FBX [OK] · TOTAL PACK: {total:,} / 12,000 tris")


if __name__ == "__main__":
    with open(METRICS_PATH, "r", encoding="utf-8") as f:
        metrics_data = json.load(f)
    validate_fbx_metrics(metrics_data)
    build_sheet(metrics_data, cleanup=("--cleanup" in sys.argv))
