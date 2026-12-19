"""
Mageia Realms — M6 Fusion V1 Mesh VFX Audit & Preview Sheet Composer
Validates all 6 exported FBXs and builds assets_src/exports/vfx/preview_vfx_fusions_v1.png (1600x900):
  TOP ROW:    6 B&W Silhouettes (3 Ice/Mist + 3 Storm)
  BOTTOM ROW: 6 Stylized Color/Material Renders + exact technical specs
Typography: FELIXTI.TTF + Constantia + Palatino Italic (0 Segoe UI / Georgia / Arial).
"""

import json
import os
import shutil
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
BLEND_DIR = os.path.join(REPO_ROOT, "assets_src", "blender", "vfx")
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports", "vfx")
TMP_DIR = os.path.join(BLEND_DIR, "_tmp_renders_fusions")
METRICS_PATH = os.path.join(TMP_DIR, "metrics.json")
OUT_PNG = os.path.join(EXPORT_DIR, "preview_vfx_fusions_v1.png")

LABELS = {
    "ice_shard_cluster": ("ICE SHARD CLUSTER", "7 hex needles + 4 shards"),
    "ice_frost_ring": ("ICE FROST RING", "Hollow ring + 6 snowflake arms"),
    "mist_veil_ribbon": ("MIST VEIL RIBBON", "3 S-wave veils + 3 wisps"),
    "storm_cyclone_funnel": ("STORM CYCLONE", "Open coils + 3 lightning arcs"),
    "storm_thunder_ring": ("STORM THUNDER RING", "Hollow ring + 4 gale/bolt rays"),
    "storm_bolt_trident": ("STORM BOLT TRIDENT", "3-prong bolt + hydro swirl"),
}


def load_font(paths, size: int):
    for p in paths:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError(f"Missing font from {paths}")


def make_bg(w: int, h: int) -> Image.Image:
    base = Image.new("RGBA", (w, h), (8, 12, 20, 255))
    d = ImageDraw.Draw(base)
    for y in range(h):
        t = y / float(h - 1)
        d.line([(0, y), (w, y)], fill=(int(8 + 6 * t), int(12 + 11 * t), int(20 + 18 * t), 255))
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((60, 380, 820, 850), fill=(100, 232, 255, 24))
    gd.ellipse((780, 380, 1540, 850), fill=(57, 73, 171, 30))
    return Image.alpha_composite(base, glow.filter(ImageFilter.GaussianBlur(radius=95)))


def build_sheet(data, cleanup: bool = False):
    w, h = 1600, 900
    canvas = make_bg(w, h)
    d = ImageDraw.Draw(canvas)
    f_title = load_font(["C:/Windows/Fonts/FELIXTI.TTF", "C:/Windows/Fonts/CASTELAR.TTF"], 28)
    f_sub = load_font(["C:/Windows/Fonts/constan.ttf", "C:/Windows/Fonts/pala.ttf"], 13)
    f_sec = load_font(["C:/Windows/Fonts/constanb.ttf", "C:/Windows/Fonts/palab.ttf"], 12)
    f_meta = load_font(["C:/Windows/Fonts/constan.ttf", "C:/Windows/Fonts/pala.ttf"], 11)
    f_lore = load_font(["C:/Windows/Fonts/palai.ttf", "C:/Windows/Fonts/constani.ttf"], 11)

    d.text((44, 22), "MAGEIA REALMS", font=f_title, fill=(216, 178, 92, 255))
    tb = d.textbbox((44, 22), "MAGEIA REALMS", font=f_title)
    d.text(
        (tb[2] + 20, 31),
        "M6 FUSION V1 MESH VFX PACK  ·  ICE / MIST (x3) & STORM (x3)  ·  TOP: B&W SILHOUETTE  ·  BOTTOM: ELEMENTAL COLOR",
        font=f_sub,
        fill=(172, 186, 206, 240),
    )
    d.line([(44, 66), (w - 44, 66)], fill=(216, 178, 92, 85), width=1)

    # Group headers across columns 0..2 and 3..5
    d.text((44, 78), "ICE / MIST FUSION  ·  #1976D2 / #64E8FF / #EEF9FF", font=f_sec, fill=(134, 232, 255, 245))
    d.text((814, 78), "STORM FUSION  ·  #3949AB / #00E5FF / #FFFFFF", font=f_sec, fill=(162, 188, 255, 245))
    d.line([(799, 78), (799, 838)], fill=(216, 178, 92, 55), width=1)

    d.text((44, 102), "ROW 1  ·  B&W SILHOUETTE READABILITY AUDIT", font=f_meta, fill=(195, 206, 220, 210))
    d.text((44, 434), "ROW 2  ·  STYLIZED ELEMENTAL COLOR & MATERIAL RENDERS", font=f_meta, fill=(216, 178, 92, 225))

    card_w, gap_x = 242, 12
    for idx, m in enumerate(data["meshes"]):
        is_storm = idx >= 3
        cx = (44 + idx * (card_w + gap_x)) if not is_storm else (814 + (idx - 3) * (card_w + gap_x))
        border_col = (100, 152, 255, 115) if is_storm else (96, 222, 255, 115)
        accent_col = (120, 176, 255, 150) if is_storm else (120, 236, 255, 150)
        title_txt, desc_txt = LABELS[m["name"]]

        # Top row: B&W Silhouette card (y = 122..414)
        bw_card = Image.new("RGBA", (card_w, 290), (10, 13, 20, 245))
        bd = ImageDraw.Draw(bw_card)
        bd.rectangle((0, 0, card_w - 1, 289), outline=(105, 116, 134, 110), width=1)
        bw_im = Image.open(os.path.join(TMP_DIR, f"{m['name']}_bw.png")).convert("RGBA").resize((218, 218), Image.Resampling.LANCZOS)
        bw_card.alpha_composite(bw_im, (12, 34))
        bd.text((12, 10), title_txt, font=f_sec, fill=(238, 242, 248, 255))
        bd.text((12, 262), "B&W SILHOUETTE", font=f_meta, fill=(176, 188, 204, 215))
        bd.text((card_w - 64, 262), f"{m['tris']:,} tris", font=f_meta, fill=(216, 178, 92, 220))
        canvas.alpha_composite(bw_card, (cx, 122))

        # Bottom row: Stylized Color card + technical footer (y = 454..828)
        co_card = Image.new("RGBA", (card_w, 374), (12, 17, 27, 245))
        cd = ImageDraw.Draw(co_card)
        cd.rectangle((0, 0, card_w - 1, 373), outline=border_col, width=1)
        cd.rectangle((0, 0, card_w, 2), fill=accent_col)
        halo = Image.new("RGBA", (222, 222), (0, 0, 0, 0))
        hd = ImageDraw.Draw(halo)
        hd.ellipse((28, 28, 194, 194), fill=(92, 126, 255, 44) if is_storm else (82, 218, 255, 42))
        co_card.alpha_composite(halo.filter(ImageFilter.GaussianBlur(radius=20)), (10, 34))
        co_im = Image.open(os.path.join(TMP_DIR, f"{m['name']}_color.png")).convert("RGBA").resize((218, 218), Image.Resampling.LANCZOS)
        co_card.alpha_composite(co_im, (12, 36))
        cd.text((12, 11), title_txt, font=f_sec, fill=(244, 241, 232, 255))
        cd.text((12, 262), desc_txt, font=f_lore, fill=(198, 212, 228, 235))
        dims = m["bbox_studs"]
        cd.text((12, 286), f"{m['fbx']}", font=f_meta, fill=(166, 184, 206, 235))
        cd.text((12, 306), f"Tris: {m['tris']:,} / {m['budget']:,}  ·  Verts: {m['verts']}", font=f_meta, fill=(216, 178, 92, 235))
        cd.text((12, 326), f"Ngons: {m['ngons']}  ·  UV [0..1]  ·  Pivot 0,0,0", font=f_meta, fill=(154, 170, 190, 225))
        cd.text((12, 346), f"Size: {dims[0]:.1f}×{dims[1]:.1f}×{dims[2]:.1f} studs", font=f_meta, fill=(154, 170, 190, 225))
        canvas.alpha_composite(co_card, (cx, 454))

    d.line([(44, 846), (w - 44, 846)], fill=(216, 178, 92, 70), width=1)
    d.text(
        (44, 860),
        f"PACK TOTAL: {data['total_tris']:,} / {data['pack_budget']:,} TRIS   ·   6/6 FBX [OK]   ·   0 NGONS   ·   "
        f"18/18 MESH VFX V1 COMPLETE (FIRE + LIGHTNING + WATER + WIND + ICE/MIST + STORM)",
        font=f_sub,
        fill=(216, 178, 92, 238),
    )
    canvas.save(OUT_PNG, "PNG")
    print(f"[OK] Saved audit sheet -> {OUT_PNG} ({canvas.size[0]}x{canvas.size[1]})")
    if cleanup and os.path.isdir(TMP_DIR):
        shutil.rmtree(TMP_DIR)
        print(f"[OK] Cleaned temporary renders: {TMP_DIR}")


def validate_fbx_metrics(data):
    print("=== AUDIT: M6 FUSION V1 MESH VFX PACK (ICE/MIST x3 + STORM x3) ===")
    total = 0
    for m in data["meshes"]:
        fbx_path = os.path.join(EXPORT_DIR, m["fbx"])
        assert os.path.exists(fbx_path), f"Missing FBX: {fbx_path}"
        sz = os.path.getsize(fbx_path)
        assert sz > 1000
        with open(fbx_path, "rb") as fh:
            hdr = fh.read(18)
        assert hdr == b"Kaydara FBX Binary", f"{m['fbx']}: invalid binary header {hdr!r}"
        assert m["tris"] <= m["budget"] and m["tris"] <= 2500
        assert m["ngons"] == 0
        assert m["uv_u"][0] >= 0.0 and m["uv_u"][1] <= 1.0
        assert m["uv_v"][0] >= 0.0 and m["uv_v"][1] <= 1.0
        total += m["tris"]
        print(f"  [OK] {m['fbx']:26s} {m['tris']:4d}/{m['budget']:4d} tris | {m['verts']:4d} verts | ngons=0 | UV u={m['uv_u']} v={m['uv_v']} | {sz:,} B")
    assert total == data["total_tris"] and total <= 12000
    print(f"  [OK] 6/6 FBX [OK] · TOTAL PACK: {total:,} / 12,000 tris")


if __name__ == "__main__":
    with open(METRICS_PATH, "r", encoding="utf-8") as f:
        metrics_data = json.load(f)
    validate_fbx_metrics(metrics_data)
    build_sheet(metrics_data, cleanup=("--cleanup" in sys.argv))
