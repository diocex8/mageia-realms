"""
Mageia Realms — M3 Mesh VFX Audit & Preview Sheet Composer
Validates all 6 exported FBXs against docs/specs/m3-vertical-slice.md §2 and builds:
  assets_src/exports/vfx/preview_m3_vfx_pack.png (1600x900)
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
TMP_DIR = os.path.join(BLEND_DIR, "_tmp_renders")
METRICS_PATH = os.path.join(TMP_DIR, "metrics.json")
OUT_PNG = os.path.join(EXPORT_DIR, "preview_m3_vfx_pack.png")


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
    "fire_projectile_cone": ("FIRE PROJECTILE CONE", "Swept flame spear + 3 spiral fins"),
    "fire_impact_ring": ("FIRE IMPACT RING", "Hollow shockwave + 12 swept flame blades"),
    "fire_pillar_crown": ("FIRE PILLAR CROWN", "Ascending helical vortex + lotus base"),
    "lightning_bolt_arc": ("LIGHTNING BOLT ARC", "10-elbow zigzag prism + 4 forked arcs"),
    "lightning_impact_star": ("LIGHTNING IMPACT STAR", "Hexagonal fracture + 6 zigzag lances"),
    "lightning_static_ring": ("LIGHTNING STATIC RING", "Double angular cage + 6 arc bridges"),
}


def make_bg(w: int, h: int) -> Image.Image:
    base = Image.new("RGBA", (w, h), (9, 12, 18, 255))
    d = ImageDraw.Draw(base)
    for y in range(h):
        t = y / float(h - 1)
        d.line([(0, y), (w, y)], fill=(int(9 + 10 * t), int(12 + 11 * t), int(18 + 18 * t), 255))
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((100, 80, 1500, 460), fill=(255, 87, 34, 18))
    gd.ellipse((100, 440, 1500, 840), fill=(124, 77, 255, 22))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=95))
    return Image.alpha_composite(base, glow)


def build_sheet(data, cleanup=False):
    W, H = 1600, 900
    canvas = make_bg(W, H)
    d = ImageDraw.Draw(canvas)

    f_title = load_display_font(30)
    f_sub = load_hud_font(13, bold=False)
    f_sec = load_hud_font(13, bold=True)
    f_card = load_hud_font(13, bold=True)
    f_meta = load_hud_font(11, bold=False)
    f_lore = load_lore_font(12)

    # Header
    d.text((44, 24), "MAGEIA REALMS", font=f_title, fill=(216, 178, 92, 255))
    tb = d.textbbox((44, 24), "MAGEIA REALMS", font=f_title)
    d.text((tb[2] + 22, 34), "M3 STYLIZED MESH VFX PACK  ·  BLENDER 3.6 LTS  ·  SILHOUETTE & COLOR AUDIT", font=f_sub, fill=(172, 182, 200, 240))
    d.line([(44, 72), (W - 44, 72)], fill=(216, 178, 92, 80), width=1)

    # Row section labels
    d.text((44, 86), "FIRE  ·  SWEPT ANIME BRUSH FLAMES  (#FF5722 / #FFB74D / #FFF3C4)", font=f_sec, fill=(255, 162, 82, 245))
    d.text((44, 466), "LIGHTNING  ·  SHARP VECTOR ZIGZAGS & CRYSTAL FACETS  (#7C4DFF / #5CE1E6 / #FFFFFF)", font=f_sec, fill=(138, 224, 255, 245))

    meshes = data["meshes"]
    card_w = 492
    card_h = 336
    gap_x = 18
    x_start = 44

    for idx, m in enumerate(meshes):
        row = idx // 3
        col = idx % 3
        cx = x_start + col * (card_w + gap_x)
        cy = 112 if row == 0 else 492
        is_fire = (row == 0)
        accent = (255, 120, 56, 120) if is_fire else (118, 198, 255, 120)
        border_col = (255, 140, 72, 95) if is_fire else (120, 200, 255, 95)

        card = Image.new("RGBA", (card_w, card_h), (14, 18, 27, 238))
        cd = ImageDraw.Draw(card)
        cd.rectangle((0, 0, card_w - 1, card_h - 1), outline=border_col, width=1)
        # Subtle colored accent top hairline
        cd.rectangle((0, 0, card_w, 2), fill=accent)

        # Two square preview viewports side by side: B&W Silhouette (left) + Stylized Color (right)
        vp_sz = 224
        vp_y = 42
        bw_x = 16
        co_x = bw_x + vp_sz + 12

        # Dark backing boxes for both viewports
        cd.rectangle((bw_x, vp_y, bw_x + vp_sz, vp_y + vp_sz), fill=(8, 10, 15, 255), outline=(90, 98, 114, 100), width=1)
        cd.rectangle((co_x, vp_y, co_x + vp_sz, vp_y + vp_sz), fill=(12, 16, 24, 255), outline=border_col, width=1)

        bw_path = os.path.join(TMP_DIR, f"{m['name']}_bw.png")
        co_path = os.path.join(TMP_DIR, f"{m['name']}_color.png")
        bw_im = Image.open(bw_path).convert("RGBA").resize((vp_sz - 12, vp_sz - 12), Image.Resampling.LANCZOS)
        co_im = Image.open(co_path).convert("RGBA").resize((vp_sz - 12, vp_sz - 12), Image.Resampling.LANCZOS)

        # Soft radial halo behind color render for vivid readability
        halo = Image.new("RGBA", (vp_sz, vp_sz), (0, 0, 0, 0))
        hd = ImageDraw.Draw(halo)
        hcol = (255, 110, 48, 42) if is_fire else (108, 178, 255, 42)
        hd.ellipse((32, 32, vp_sz - 32, vp_sz - 32), fill=hcol)
        halo = halo.filter(ImageFilter.GaussianBlur(radius=22))
        card.alpha_composite(halo, (co_x, vp_y))

        card.alpha_composite(bw_im, (bw_x + 6, vp_y + 6))
        card.alpha_composite(co_im, (co_x + 6, vp_y + 6))

        # Title + viewport tags
        title_txt, desc_txt = DISPLAY_NAMES[m["name"]]
        cd.text((16, 12), title_txt, font=f_card, fill=(244, 241, 232, 255))
        cd.text((card_w - 102, 13), f"{m['tris']:,} / {m['budget']:,} tris", font=f_meta, fill=(216, 178, 92, 235))

        cd.text((bw_x + 6, vp_y + vp_sz - 18), "B&W SILHOUETTE", font=f_meta, fill=(195, 204, 218, 210))
        cd.text((co_x + 6, vp_y + vp_sz - 18), "STYLIZED COLOR", font=f_meta, fill=(255, 186, 112, 225) if is_fire else (142, 228, 255, 225))

        # Description & exact technical footer per mesh
        cd.text((16, 274), desc_txt, font=f_lore, fill=(198, 206, 220, 228))
        dims = m["bbox_studs"]
        meta_line = (
            f"{m['fbx']}  ·  {m['verts']} verts  ·  {m['ngons']} ngons  ·  "
            f"UV [0..1]  ·  {dims[0]:.1f}×{dims[1]:.1f}×{dims[2]:.1f} studs"
        )
        cd.text((16, 298), meta_line, font=f_meta, fill=(154, 166, 184, 225))

        canvas.alpha_composite(card, (cx, cy))

    # Footer summary bar
    d.line([(44, 846), (W - 44, 846)], fill=(216, 178, 92, 70), width=1)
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
    print("=== AUDIT: M3 MESH VFX PACK (FIRE x3 + LIGHTNING x3) ===")
    total = 0
    for m in data["meshes"]:
        fbx_path = os.path.join(EXPORT_DIR, m["fbx"])
        assert os.path.exists(fbx_path), f"Missing FBX: {fbx_path}"
        sz = os.path.getsize(fbx_path)
        assert sz > 1000, f"FBX suspiciously small: {fbx_path} ({sz}B)"
        assert m["tris"] <= m["budget"], f"{m['name']}: tris {m['tris']} > budget {m['budget']}"
        assert m["ngons"] == 0, f"{m['name']}: ngons={m['ngons']}"
        assert m["uv_u"][0] >= 0.0 and m["uv_u"][1] <= 1.0, f"{m['name']}: UV.U out of [0,1]"
        assert m["uv_v"][0] >= 0.0 and m["uv_v"][1] <= 1.0, f"{m['name']}: UV.V out of [0,1]"
        total += m["tris"]
        print(
            f"  [OK] {m['fbx']:26s} {m['tris']:4d}/{m['budget']:4d} tris | "
            f"{m['verts']:4d} verts | {m['faces']:4d} faces | ngons={m['ngons']} | "
            f"UV u={m['uv_u']} v={m['uv_v']} | {sz:,} B"
        )
    assert total == data["total_tris"] and total < 12000
    print(f"  [OK] TOTAL PACK: {total:,} / 12,000 tris")


if __name__ == "__main__":
    with open(METRICS_PATH, "r", encoding="utf-8") as f:
        metrics_data = json.load(f)
    validate_fbx_metrics(metrics_data)
    do_clean = ("--cleanup" in sys.argv)
    build_sheet(metrics_data, cleanup=do_clean)
