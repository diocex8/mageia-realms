"""
Mageia Realms — UI Pilot Pack Verification & Composite Mockup Generator
Verifies all 4 Blender-rendered PNGs and produces:
  assets_src/exports/preview_hud_mockup.png (1600x900)
"""

import math
import os
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports")

BAR_PATH = os.path.join(EXPORT_DIR, "relic_bar_frame_9slice.png")
SLOT_PATH = os.path.join(EXPORT_DIR, "relic_slot_frame.png")
RING_OUTER_PATH = os.path.join(EXPORT_DIR, "arcane_loading_ring_outer.png")
RING_INNER_PATH = os.path.join(EXPORT_DIR, "arcane_loading_ring_inner.png")
MOCKUP_PATH = os.path.join(EXPORT_DIR, "preview_hud_mockup.png")


def load_font(size: int, bold: bool = False):
    candidates = (
        ["C:/Windows/Fonts/georgiab.ttf", "C:/Windows/Fonts/timesbd.ttf", "C:/Windows/Fonts/segoeuib.ttf"]
        if bold
        else ["C:/Windows/Fonts/georgia.ttf", "C:/Windows/Fonts/segoeui.ttf", "C:/Windows/Fonts/arial.ttf"]
    )
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def load_sans(size: int, bold: bool = False):
    candidates = (
        ["C:/Windows/Fonts/segoeuib.ttf", "C:/Windows/Fonts/arialbd.ttf"]
        if bold
        else ["C:/Windows/Fonts/segoeui.ttf", "C:/Windows/Fonts/arial.ttf"]
    )
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def audit_pngs():
    print("=== AUDIT: BLENDER SCULPT-TO-2D UI PILOT PACK ===")
    expected = [
        (BAR_PATH, (1024, 256)),
        (SLOT_PATH, (512, 512)),
        (RING_OUTER_PATH, (1024, 1024)),
        (RING_INNER_PATH, (1024, 1024)),
    ]
    loaded = {}
    for path, exp_size in expected:
        assert os.path.exists(path), f"Missing file: {path}"
        im = Image.open(path)
        assert im.size == exp_size, f"{os.path.basename(path)}: expected {exp_size}, got {im.size}"
        assert im.mode == "RGBA", f"{os.path.basename(path)}: expected RGBA, got {im.mode}"
        bbox = im.getbbox()
        assert bbox is not None, f"{os.path.basename(path)}: image is completely empty"
        print(f"  [OK] {os.path.basename(path):30s} {im.size[0]}x{im.size[1]} {im.mode}  alpha_bbox={bbox}")
        loaded[path] = im

    # 1. Verify Relic Bar cutout is 100% transparent between the 25/50/75% notches
    bar = loaded[BAR_PATH]
    bar_px = bar.load()
    bar_cutout_regions = [
        ("0-25%", 170, 315, 86, 170),
        ("25-50%", 350, 495, 86, 170),
        ("50-75%", 530, 675, 86, 170),
        ("75-100%", 710, 855, 86, 170),
    ]
    for label, x0, x1, y0, y1 in bar_cutout_regions:
        max_a = max(bar_px[x, y][3] for y in range(y0, y1) for x in range(x0, x1))
        assert max_a == 0, f"Bar cutout {label} not transparent (max alpha={max_a})"
    print("  [OK] Relic Bar interior cutout 100% transparent in all 4 quarters (0-25-50-75-100%)")

    # Find exact cutout X/Y limits on the bar (scanning across y=128 away from notches)
    x_left_edge = max(x for x in range(0, 200) if bar_px[x, 128][3] > 200) + 1
    x_right_edge = min(x for x in range(820, 1024) if bar_px[x, 128][3] > 200)
    y_top_edge = max(y for y in range(0, 100) if bar_px[240, y][3] > 200) + 1
    y_bot_edge = min(y for y in range(155, 256) if bar_px[240, y][3] > 200)
    # Find notch centers along y=128
    notch_xs = []
    in_run = False
    start = 0
    for x in range(x_left_edge + 5, x_right_edge - 5):
        a = bar_px[x, 128][3]
        if a > 128 and not in_run:
            in_run = True
            start = x
        elif a <= 128 and in_run:
            in_run = False
            notch_xs.append(round((start + x - 1) / 2.0, 1))
    print(f"  [INFO] Bar inner cutout: x=[{x_left_edge}, {x_right_edge}] ({x_right_edge - x_left_edge}px), y=[{y_top_edge}, {y_bot_edge}] ({y_bot_edge - y_top_edge}px)")
    print(f"  [INFO] Bar divider notch centers: {notch_xs}  (expected 25/50/75%: ~332, 512, 692)")

    # 2. Verify Relic Slot interior cutout is 100% transparent
    slot = loaded[SLOT_PATH]
    slot_px = slot.load()
    max_slot_a = max(slot_px[x, y][3] for y in range(100, 412) for x in range(100, 412))
    assert max_slot_a == 0, f"Slot cutout not transparent (max alpha={max_slot_a})"
    sx_l = max(x for x in range(0, 120) if slot_px[x, 256][3] > 200) + 1
    sx_r = min(x for x in range(390, 512) if slot_px[x, 256][3] > 200)
    sy_t = max(y for y in range(0, 120) if slot_px[256, y][3] > 200) + 1
    sy_b = min(y for y in range(390, 512) if slot_px[256, y][3] > 200)
    print(f"  [OK] Relic Slot interior cutout 100% transparent: x=[{sx_l}, {sx_r}] ({sx_r - sx_l}px), y=[{sy_t}, {sy_b}] ({sy_b - sy_t}px)")

    # 3. Verify Arcane Rings are pure #FFFFFF on all opaque pixels (alpha >= 250) and hollow center
    for rpath in (RING_OUTER_PATH, RING_INNER_PATH):
        rim = loaded[rpath]
        w, h = rim.size
        rpx = rim.load()
        opaque_count = 0
        min_rgb = 255
        for y in range(h):
            for x in range(w):
                r, g, b, a = rpx[x, y]
                if a >= 250:
                    opaque_count += 1
                    m = min(r, g, b)
                    if m < min_rgb:
                        min_rgb = m
        assert opaque_count > 1000, f"{os.path.basename(rpath)}: too few opaque pixels ({opaque_count})"
        assert min_rgb == 255, f"{os.path.basename(rpath)}: non-white opaque pixel found (min RGB={min_rgb})"
        # Check hollow center
        r_check = 300 if rpath == RING_OUTER_PATH else 150
        center_max_a = max(
            rpx[x, y][3]
            for y in range(h // 2 - r_check, h // 2 + r_check, 4)
            for x in range(w // 2 - r_check, w // 2 + r_check, 4)
            if (x - w // 2) ** 2 + (y - h // 2) ** 2 <= r_check ** 2
        )
        assert center_max_a == 0, f"{os.path.basename(rpath)}: center not hollow (max alpha={center_max_a})"
        print(f"  [OK] {os.path.basename(rpath):30s} pure #FFFFFF ({opaque_count} opaque px, min_rgb=255), hollow center r<={r_check}px")

    # Recommended SliceCenter rects (in source image pixels)
    # Bar: protects left/right sculpted spearheads & end caps (x in [0..176] and [848..1024]),
    #      plus top/bottom sculpted beveled rails (y in [0..78] and [178..256]).
    #      NOTE: Because the 3 divider notches live at x=332, 512, 692, Roblox should stretch uniformly
    #      across the interior band [176, 848] so the notches stay evenly distributed at 25/50/75%!
    bar_slice = (176, 78, 848, 178)
    # Slot: protects all 4 ornate golden corner clasps & L-brackets (outer ~134px on every corner)
    slot_slice = (134, 134, 378, 378)
    print(f"  [SLICE] relic_bar_frame_9slice.png -> Rect.new({bar_slice[0]}, {bar_slice[1]}, {bar_slice[2]}, {bar_slice[3]})")
    print(f"  [SLICE] relic_slot_frame.png       -> Rect.new({slot_slice[0]}, {slot_slice[1]}, {slot_slice[2]}, {slot_slice[3]})")
    return loaded, bar_slice, slot_slice, (x_left_edge, y_top_edge, x_right_edge, y_bot_edge)


def tint_white_png(img: Image.Image, hex_color: str, alpha_mult: float = 1.0) -> Image.Image:
    h = hex_color.lstrip("#")
    tr, tg, tb = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    r, g, b, a = img.split()
    out_r = Image.new("L", img.size, tr)
    out_g = Image.new("L", img.size, tg)
    out_b = Image.new("L", img.size, tb)
    if alpha_mult != 1.0:
        a = a.point(lambda v: int(min(255, v * alpha_mult)))
    return Image.merge("RGBA", (out_r, out_g, out_b, a))


def render_9slice(src: Image.Image, slice_rect, target_w: int, target_h: int) -> Image.Image:
    """True 9-Slice scaling matching Roblox ImageLabel.ScaleType = Slice behavior."""
    x1, y1, x2, y2 = slice_rect
    sw, sh = src.size
    # Keep corner aspect proportionally capped if target is smaller than left+right
    lw = x1
    rw = sw - x2
    th = y1
    bh = sh - y2
    scale_x = min(1.0, target_w / float(lw + rw)) if (lw + rw) > 0 else 1.0
    scale_y = min(1.0, target_h / float(th + bh)) if (th + bh) > 0 else 1.0
    s = min(scale_x, scale_y)
    # Use uniform scale for corners (match Roblox SliceScale behavior)
    if target_h < sh:
        s = target_h / float(sh)
    dlw, drw = int(round(lw * s)), int(round(rw * s))
    dth, dbh = int(round(th * s)), int(round(bh * s))
    dcw = max(1, target_w - dlw - drw)
    dch = max(1, target_h - dth - dbh)

    xs = [0, x1, x2, sw]
    ys = [0, y1, y2, sh]
    dxs = [0, dlw, dlw + dcw, target_w]
    dys = [0, dth, dth + dch, target_h]

    out = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    for gy in range(3):
        for gx in range(3):
            patch = src.crop((xs[gx], ys[gy], xs[gx + 1], ys[gy + 1]))
            pw = dxs[gx + 1] - dxs[gx]
            ph = dys[gy + 1] - dys[gy]
            if pw > 0 and ph > 0 and patch.size[0] > 0 and patch.size[1] > 0:
                resized = patch.resize((pw, ph), Image.Resampling.LANCZOS)
                out.paste(resized, (dxs[gx], dys[gy]), resized)
    return out


def make_gradient_bg(w: int, h: int) -> Image.Image:
    base = Image.new("RGBA", (w, h), (11, 14, 21, 255))
    draw = ImageDraw.Draw(base)
    # Subtle vertical obsidian-to-twilight valley gradient
    for y in range(h):
        t = y / float(h - 1)
        r = int(11 + 14 * (t ** 1.4))
        g = int(14 + 18 * (t ** 1.4))
        b = int(21 + 29 * (t ** 1.3))
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))

    # Subtle radial warm arcane spotlight behind left HUD and cool behind right Loading
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((-120, 60, 880, 820), fill=(216, 178, 92, 16))
    gd.ellipse((860, 40, 1660, 840), fill=(126, 232, 250, 18))
    gd.ellipse((980, 160, 1540, 720), fill=(216, 178, 92, 22))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=95))
    base = Image.alpha_composite(base, glow)

    # Subtle floating essence sparks
    rng = random.Random(42)
    sp = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sp)
    for _ in range(90):
        x = rng.randint(20, w - 20)
        y = rng.randint(40, h - 40)
        rad = rng.choice([1, 1, 2, 2, 3])
        col = rng.choice([(216, 178, 92, 85), (126, 232, 250, 75), (244, 241, 232, 65)])
        sd.ellipse((x - rad, y - rad, x + rad, y + rad), fill=col)
    sp = sp.filter(ImageFilter.GaussianBlur(radius=0.8))
    return Image.alpha_composite(base, sp)


def draw_liquid_bar(canvas: Image.Image, bar_frame_src: Image.Image, slice_rect, cutout_px,
                    pos_xy, target_w: int, target_h: int, fill_ratio: float, ghost_ratio: float,
                    col_top, col_bot, label_text: str, font_val):
    x0, y0 = pos_xy
    # Scale cutout proportionally inside target box
    scale_y = target_h / float(bar_frame_src.size[1])
    ix0 = x0 + int(round(cutout_px[0] * scale_y))
    ix1 = x0 + target_w - int(round((bar_frame_src.size[0] - cutout_px[2]) * scale_y))
    iy0 = y0 + int(round(cutout_px[1] * scale_y))
    iy1 = y0 + target_h - int(round((bar_frame_src.size[1] - cutout_px[3]) * scale_y))
    iw = ix1 - ix0
    ih = iy1 - iy0

    draw = ImageDraw.Draw(canvas)
    # Recessed dark backing behind liquid
    draw.rectangle((ix0, iy0, ix1, iy1), fill=(9, 11, 16, 245))

    # Ghost damage bar (soft ivory trailing bar)
    if ghost_ratio > fill_ratio:
        gw = int(round(iw * ghost_ratio))
        draw.rectangle((ix0, iy0, ix0 + gw, iy1), fill=(244, 241, 232, 160))

    # Liquid fill with crisp vertical gradient + glossy top highlight
    fw = max(1, int(round(iw * fill_ratio)))
    fill_img = Image.new("RGBA", (fw, ih), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fill_img)
    for y in range(ih):
        t = y / float(max(1, ih - 1))
        r = int(col_top[0] * (1 - t) + col_bot[0] * t)
        g = int(col_top[1] * (1 - t) + col_bot[1] * t)
        b = int(col_top[2] * (1 - t) + col_bot[2] * t)
        fd.line([(0, y), (fw, y)], fill=(r, g, b, 255))
    # Subtle top specular band & inner bottom shadow (alpha-composited so liquid alpha stays 255!)
    fx_overlay = Image.new("RGBA", (fw, ih), (0, 0, 0, 0))
    fxd = ImageDraw.Draw(fx_overlay)
    fxd.rectangle((0, 0, fw, max(2, ih // 5)), fill=(255, 255, 255, 48))
    fxd.rectangle((0, ih - max(3, ih // 4), fw, ih), fill=(0, 0, 0, 82))
    fill_img = Image.alpha_composite(fill_img, fx_overlay)
    canvas.alpha_composite(fill_img, (ix0, iy0))

    # Crisp 9-Slice Sculpted Frame overlay on top (dividers & bevels sit over the liquid!)
    frame_img = render_9slice(bar_frame_src, slice_rect, target_w, target_h)
    canvas.alpha_composite(frame_img, (x0, y0))

    # Centered value readout in warm ivory (#F4F1E8) with subtle shadow
    tw_bbox = draw.textbbox((0, 0), label_text, font=font_val)
    tw = tw_bbox[2] - tw_bbox[0]
    th = tw_bbox[3] - tw_bbox[1]
    tx = ix0 + (iw - tw) // 2
    ty = iy0 + (ih - th) // 2 - 2
    draw.text((tx + 1, ty + 2), label_text, font=font_val, fill=(0, 0, 0, 200))
    draw.text((tx, ty), label_text, font=font_val, fill=(244, 241, 232, 255))


def draw_element_crest_medallion(canvas: Image.Image, cx: int, cy: int, radius: int):
    """Octagonal obsidian & celestial gold crest anchoring the left of HP/MP bars."""
    d = ImageDraw.Draw(canvas)
    pts_outer = []
    pts_inner = []
    for i in range(8):
        ang = math.radians(i * 45 + 22.5)
        pts_outer.append((cx + math.cos(ang) * radius, cy + math.sin(ang) * radius))
        pts_inner.append((cx + math.cos(ang) * (radius - 7), cy + math.sin(ang) * (radius - 7)))
    d.polygon(pts_outer, fill=(216, 178, 92, 255))
    d.polygon(pts_inner, fill=(18, 22, 32, 255))
    # Subtle stylized solar-triangle Fire sigil inside medallion
    r_s = radius * 0.50
    tri = [
        (cx, cy - r_s),
        (cx + r_s * 0.88, cy + r_s * 0.65),
        (cx - r_s * 0.88, cy + r_s * 0.65),
    ]
    d.polygon(tri, outline=(255, 160, 80, 255), fill=(255, 87, 34, 90))
    d.ellipse((cx - 8, cy - 4, cx + 8, cy + 12), fill=(255, 224, 150, 255))


def draw_stylized_slot_icon(slot_bg: Image.Image, kind: str, accent_hex: str):
    d = ImageDraw.Draw(slot_bg)
    cx, cy = slot_bg.size[0] // 2, slot_bg.size[1] // 2
    h = accent_hex.lstrip("#")
    col = (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)
    col_soft = (col[0], col[1], col[2], 70)
    # Soft elemental backdrop glow
    glow = Image.new("RGBA", slot_bg.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((cx - 28, cy - 28, cx + 28, cy + 28), fill=col_soft)
    glow = glow.filter(ImageFilter.GaussianBlur(radius=10))
    slot_bg.alpha_composite(glow)
    d = ImageDraw.Draw(slot_bg)
    if kind == "fire":
        d.polygon([(cx, cy - 24), (cx + 16, cy + 10), (cx, cy + 22), (cx - 16, cy + 10)], fill=col)
        d.polygon([(cx, cy - 10), (cx + 7, cy + 10), (cx, cy + 17), (cx - 7, cy + 10)], fill=(255, 243, 196, 255))
    elif kind == "water":
        d.polygon([(cx, cy - 22), (cx + 14, cy + 6), (cx, cy + 22), (cx - 14, cy + 6)], fill=col)
        d.arc((cx - 18, cy - 4, cx + 18, cy + 20), 190, 350, fill=(224, 247, 255, 255), width=3)
    elif kind == "wind":
        d.arc((cx - 22, cy - 18, cx + 18, cy + 18), 210, 45, fill=col, width=4)
        d.arc((cx - 14, cy - 10, cx + 22, cy + 22), 20, 210, fill=(240, 255, 249, 240), width=3)
    elif kind == "lightning":
        d.polygon([(cx + 5, cy - 24), (cx - 11, cy + 2), (cx, cy + 2), (cx - 5, cy + 24), (cx + 12, cy - 3), (cx + 1, cy - 3)], fill=col)
    elif kind == "ult":
        d.polygon([(cx, cy - 23), (cx + 21, cy), (cx, cy + 23), (cx - 21, cy)], outline=(216, 178, 92, 255), width=3)
        d.ellipse((cx - 10, cy - 10, cx + 10, cy + 10), fill=col)
        d.ellipse((cx - 4, cy - 4, cx + 4, cy + 4), fill=(255, 255, 255, 255))


def build_mockup(loaded, bar_slice, slot_slice, cutout_px):
    W, H = 1600, 900
    canvas = make_gradient_bg(W, H)
    d = ImageDraw.Draw(canvas)

    f_title = load_font(34, bold=True)
    f_logo = load_font(32, bold=True)
    f_sub = load_sans(15, bold=False)
    f_lbl = load_sans(13, bold=True)
    f_val = load_sans(19, bold=True)
    f_tiny = load_sans(12, bold=False)
    f_key = load_sans(12, bold=True)

    # Top header bar (subtle editorial style inspired by Wukong)
    d.text((48, 30), "MAGEIA REALMS", font=f_title, fill=(216, 178, 92, 255))
    tb_title = d.textbbox((48, 30), "MAGEIA REALMS", font=f_title)
    d.text((tb_title[2] + 18, 44), "·   UI SCULPT-TO-2D PILOT PACK  (BLENDER 3.6 LTS)", font=f_sub, fill=(155, 165, 184, 255))
    d.line([(48, 82), (W - 48, 82)], fill=(216, 178, 92, 70), width=1)

    # Vertical subtle divider separating HUD Preview (left) & Loading Screen Preview (right)
    d.line([(872, 114), (872, 818)], fill=(216, 178, 92, 50), width=1)

    # ---------------- LEFT PANEL: IN-GAME COMBAT HUD ----------------
    d.text((56, 108), "IN-GAME COMBAT HUD  ·  9-SLICE RELIC BARS & HOTBAR", font=f_lbl, fill=(216, 178, 92, 220))
    d.text((56, 130), "Simulated combat backdrop with dynamic liquid fill, ghost damage & elemental crest", font=f_tiny, fill=(155, 165, 184, 220))

    # Subtle rounded play-view card on left so frames contrast cleanly against realistic arena tones
    arena_box = Image.new("RGBA", (778, 636), (13, 17, 25, 220))
    ad = ImageDraw.Draw(arena_box)
    for y in range(636):
        t = y / 635.0
        ad.line([(0, y), (778, y)], fill=(int(18 + 20 * t), int(24 + 22 * t), int(36 + 26 * t), 225))
    ad.rectangle((0, 0, 777, 635), outline=(216, 178, 92, 65), width=1)
    # Subtle stylized floor horizon + distant arch silhouette in arena card
    ad.line([(0, 320), (778, 320)], fill=(126, 232, 250, 22), width=1)
    ad.arc((270, 140, 508, 430), 180, 360, fill=(216, 178, 92, 28), width=2)
    canvas.alpha_composite(arena_box, (56, 166))

    # Left Elemental Crest Medallion + HP/MP Bars positioned like live HUD bottom-center
    hud_x = 152
    hp_y = 446
    mp_y = 564
    bar_img = loaded[BAR_PATH]

    draw_liquid_bar(
        canvas, bar_img, bar_slice, cutout_px,
        pos_xy=(hud_x + 48, hp_y), target_w=588, target_h=126,
        fill_ratio=0.78, ghost_ratio=0.86,
        col_top=(216, 56, 66), col_bot=(132, 22, 34),
        label_text="562 / 720", font_val=f_val,
    )
    draw_liquid_bar(
        canvas, bar_img, bar_slice, cutout_px,
        pos_xy=(hud_x + 48, mp_y), target_w=516, target_h=102,
        fill_ratio=0.64, ghost_ratio=0.64,
        col_top=(46, 152, 235), col_bot=(16, 76, 162),
        label_text="320 / 500", font_val=load_sans(17, bold=True),
    )
    draw_element_crest_medallion(canvas, hud_x - 16, hp_y + 72, 46)

    # Bar labels (clean English UI, clear breathing room above outer gold rail)
    d.text((hud_x + 146, hp_y - 2), "HEALTH", font=load_sans(11, bold=True), fill=(216, 178, 92, 225))
    d.text((hud_x + 134, mp_y - 4), "MANA", font=load_sans(11, bold=True), fill=(126, 232, 250, 225))

    # Close-up 1:1 raw cutout check badge at top of arena card (proves 100% hollow center)
    d.text((84, 192), "RAW 1024×256 FRAME  (SCALED 55%  ·  25 / 50 / 75% NOTCHES)", font=load_sans(11, bold=True), fill=(155, 165, 184, 210))
    raw_preview = bar_img.resize((564, 141), Image.Resampling.LANCZOS)
    canvas.alpha_composite(raw_preview, (158, 218))
    # Tiny marker ticks below raw preview pointing at 25%, 50%, 75%
    for pct, x_off in (("25%", 158 + int(332 * 564 / 1024)), ("50%", 158 + int(512 * 564 / 1024)), ("75%", 158 + int(692 * 564 / 1024))):
        d.text((x_off - 12, 362), pct, font=load_sans(11, bold=True), fill=(216, 178, 92, 220))

    # 5-Slot Hotbar at bottom of arena card
    slot_img = loaded[SLOT_PATH]
    slots_meta = [
        ("1", "fire", "#FF5722", "EMBER"),
        ("2", "water", "#1E88E5", "TIDE"),
        ("3", "wind", "#26C69A", "GALE"),
        ("4", "lightning", "#7C4DFF", "BOLT"),
        ("5", "ult", "#D8B25C", "NOVA"),
    ]
    slot_sz = 92
    gap = 16
    total_hw = 5 * slot_sz + 4 * gap
    sx_start = 56 + (778 - total_hw) // 2
    sy = 674
    slot_9 = render_9slice(slot_img, slot_slice, slot_sz, slot_sz)
    for idx, (key_txt, kind, accent, sname) in enumerate(slots_meta):
        sx = sx_start + idx * (slot_sz + gap)
        tile = Image.new("RGBA", (slot_sz, slot_sz), (13, 16, 23, 240))
        # Mask icon slightly inside frame bevel
        inner = Image.new("RGBA", (slot_sz - 16, slot_sz - 16), (16, 21, 30, 235))
        draw_stylized_slot_icon(inner, kind, accent)
        tile.alpha_composite(inner, (8, 8))
        tile.alpha_composite(slot_9, (0, 0))
        canvas.alpha_composite(tile, (sx, sy))

        # Key badge breaking top-left corner subtly
        d.ellipse((sx - 4, sy - 4, sx + 22, sy + 22), fill=(18, 22, 32, 255), outline=(216, 178, 92, 255), width=2)
        d.text((sx + 5, sy + 1), key_txt, font=f_key, fill=(244, 241, 232, 255))
        nb = d.textbbox((0, 0), sname, font=load_sans(10, bold=True))
        d.text((sx + (slot_sz - (nb[2] - nb[0])) // 2, sy + slot_sz + 4), sname, font=load_sans(10, bold=True), fill=(155, 165, 184, 220))

    # Subtle keybind legend aligned cleanly in lower-right corner of arena card
    kb_txt = "Q DASH  ·  F PARRY"
    kb_b = d.textbbox((0, 0), kb_txt, font=load_sans(11, bold=True))
    d.text((56 + 778 - (kb_b[2] - kb_b[0]) - 22, 774), kb_txt, font=load_sans(11, bold=True), fill=(155, 165, 184, 210))

    # ---------------- RIGHT PANEL: ARCANE LOADING SCREEN ----------------
    d.text((912, 108), "ARCANE LOADING SCREEN  ·  TINTED #FFFFFF RINGS", font=f_lbl, fill=(126, 232, 250, 220))
    d.text((912, 130), "Counter-rotating concentric layers (ImageColor3 tintable in Roblox Studio)", font=f_tiny, fill=(155, 165, 184, 220))

    load_card = Image.new("RGBA", (636, 636), (11, 14, 21, 255))
    ld = ImageDraw.Draw(load_card)
    ld.rectangle((0, 0, 635, 635), outline=(216, 178, 92, 65), width=1)

    ring_outer_gold = tint_white_png(loaded[RING_OUTER_PATH], "#D8B25C", 0.94)
    ring_inner_cyan = tint_white_png(loaded[RING_INNER_PATH], "#7EE8FA", 0.88).rotate(15, resample=Image.Resampling.BICUBIC)

    ring_disp = 528
    ro = ring_outer_gold.resize((ring_disp, ring_disp), Image.Resampling.LANCZOS)
    ri = ring_inner_cyan.resize((ring_disp, ring_disp), Image.Resampling.LANCZOS)
    rx = (636 - ring_disp) // 2
    ry = (588 - ring_disp) // 2
    load_card.alpha_composite(ro, (rx, ry))
    load_card.alpha_composite(ri, (rx, ry))

    # Subtle dark center medallion backing for clean title readability
    c_mask = Image.new("RGBA", (636, 636), (0, 0, 0, 0))
    ImageDraw.Draw(c_mask).ellipse((212, 188, 424, 400), fill=(11, 14, 21, 195))
    c_mask = c_mask.filter(ImageFilter.GaussianBlur(radius=16))
    load_card = Image.alpha_composite(load_card, c_mask)
    ld = ImageDraw.Draw(load_card)

    t1 = "MAGEIA"
    t2 = "REALMS"
    b1 = ld.textbbox((0, 0), t1, font=f_logo)
    b2 = ld.textbbox((0, 0), t2, font=f_logo)
    ld.text(((636 - (b1[2] - b1[0])) // 2, 256), t1, font=f_logo, fill=(244, 241, 232, 255))
    ld.text(((636 - (b2[2] - b2[0])) // 2, 294), t2, font=f_logo, fill=(216, 178, 92, 255))

    # Bottom sculpted mini progress bar inside loading screen card
    sub_msg = "AWAKENING CONTINENTAL VALLEY..."
    sb = ld.textbbox((0, 0), sub_msg, font=load_sans(11, bold=True))
    ld.text(((636 - (sb[2] - sb[0])) // 2, 566), sub_msg, font=load_sans(11, bold=True), fill=(155, 165, 184, 220))
    ld.rectangle((148, 592, 488, 602), fill=(22, 27, 38, 255), outline=(216, 178, 92, 160), width=1)
    ld.rectangle((150, 594, 382, 600), fill=(216, 178, 92, 255))
    canvas.alpha_composite(load_card, (912, 166))

    # ---------------- FOOTER METADATA ----------------
    d.line([(48, 832), (W - 48, 832)], fill=(216, 178, 92, 60), width=1)
    footer = (
        f"BAR 1024×256 SliceCenter: Rect.new({bar_slice[0]}, {bar_slice[1]}, {bar_slice[2]}, {bar_slice[3]})   ·   "
        f"SLOT 512×512 SliceCenter: Rect.new({slot_slice[0]}, {slot_slice[1]}, {slot_slice[2]}, {slot_slice[3]})   ·   "
        f"RINGS 1024×1024 Pure #FFFFFF RGBA"
    )
    d.text((56, 848), footer, font=f_sub, fill=(155, 165, 184, 235))

    canvas.save(MOCKUP_PATH, "PNG")
    print(f"[OK] Saved composite mockup -> {MOCKUP_PATH} ({canvas.size[0]}x{canvas.size[1]})")


if __name__ == "__main__":
    imgs, bar_sl, slot_sl, cutout = audit_pngs()
    build_mockup(imgs, bar_sl, slot_sl, cutout)
