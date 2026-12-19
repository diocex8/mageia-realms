"""
Mageia Realms — UI Pilot Pack v1.1 Verification & Composite Mockup Generator
Audits all 6 Blender-rendered PNGs and produces:
  assets_src/exports/preview_hud_mockup.png (1600x900)

Typography: FELIXTI.TTF (display), constan/constanb.ttf (HUD numerals/labels),
            palai.ttf (editorial lore-tip). ZERO Segoe UI / Georgia / Arial.
"""

import math
import os
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports")

BAR_PATH = os.path.join(EXPORT_DIR, "relic_bar_frame_9slice.png")
TICK_PATH = os.path.join(EXPORT_DIR, "relic_bar_divider_tick.png")
MEDALLION_PATH = os.path.join(EXPORT_DIR, "relic_crest_medallion.png")
SLOT_PATH = os.path.join(EXPORT_DIR, "relic_slot_frame.png")
RING_OUTER_PATH = os.path.join(EXPORT_DIR, "arcane_loading_ring_outer.png")
RING_INNER_PATH = os.path.join(EXPORT_DIR, "arcane_loading_ring_inner.png")
MOCKUP_PATH = os.path.join(EXPORT_DIR, "preview_hud_mockup.png")

BAR_SLICE = (142, 84, 882, 172)
SLOT_SLICE = (134, 134, 378, 378)


def load_display_font(size: int):
    for p in ["C:/Windows/Fonts/FELIXTI.TTF", "C:/Windows/Fonts/CASTELAR.TTF", "C:/Windows/Fonts/CENTAUR.TTF"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError("Missing required fantasy display font (FELIXTI.TTF)")


def load_hud_font(size: int, bold: bool = False):
    candidates = (
        ["C:/Windows/Fonts/constanb.ttf", "C:/Windows/Fonts/palab.ttf"]
        if bold
        else ["C:/Windows/Fonts/constan.ttf", "C:/Windows/Fonts/pala.ttf"]
    )
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError("Missing required HUD serif font (Constantia/Palatino)")


def load_lore_font(size: int):
    for p in ["C:/Windows/Fonts/palai.ttf", "C:/Windows/Fonts/constani.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise RuntimeError("Missing required lore italic font (Palatino Italic)")


def audit_pngs():
    print("=== AUDIT: BLENDER SCULPT-TO-2D UI PILOT PACK v1.1 ===")
    expected = [
        (BAR_PATH, (1024, 256)),
        (TICK_PATH, (32, 128)),
        (MEDALLION_PATH, (256, 256)),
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

    # 1. Verify Relic Bar interior SliceCenter is 100% hollow (ZERO baked notches!)
    bar = loaded[BAR_PATH]
    bar_px = bar.load()
    sx0, sy0, sx1, sy1 = BAR_SLICE
    max_bar_slice_a = max(bar_px[x, y][3] for y in range(sy0, sy1) for x in range(sx0, sx1))
    assert max_bar_slice_a == 0, f"Bar SliceCenter {BAR_SLICE} NOT 100% hollow (max alpha={max_bar_slice_a})"
    left_pct = (sx0 / bar.size[0]) * 100.0
    right_pct = ((bar.size[0] - sx1) / bar.size[0]) * 100.0
    assert left_pct <= 14.0 and right_pct <= 14.0, f"Bar caps exceed 14%: L={left_pct:.2f}%, R={right_pct:.2f}%"
    print(f"  [OK] Bar SliceCenter {BAR_SLICE} is 100% alpha==0 (ZERO baked notches); caps L={left_pct:.2f}% R={right_pct:.2f}% <= 14%")

    # Find actual bar inner cutout edges at y=128
    x_l = max(x for x in range(0, 200) if bar_px[x, 128][3] > 200) + 1
    x_r = min(x for x in range(820, 1024) if bar_px[x, 128][3] > 200)
    y_t = max(y for y in range(0, 110) if bar_px[512, y][3] > 200) + 1
    y_b = min(y for y in range(145, 256) if bar_px[512, y][3] > 200)
    cutout_px = (x_l, y_t, x_r, y_b)
    print(f"  [INFO] Bar inner cutout: x=[{x_l}, {x_r}] ({x_r - x_l}px), y=[{y_t}, {y_b}] ({y_b - y_t}px)")

    # 2. Verify Divider Tick (32x128)
    tick = loaded[TICK_PATH]
    tb = tick.getbbox()
    assert tb[0] >= 1 and tb[2] <= 31 and tb[1] >= 1 and tb[3] <= 127, f"Tick clips edge: {tb}"
    print(f"  [OK] Divider tick 32x128 centered with safe margins: bbox={tb}")

    # 3. Verify Crest Medallion (256x256) hollow center r <= 60px
    med = loaded[MEDALLION_PATH]
    mpx = med.load()
    med_center_max_a = max(
        mpx[x, y][3]
        for y in range(128 - 60, 128 + 60)
        for x in range(128 - 60, 128 + 60)
        if (x - 128) ** 2 + (y - 128) ** 2 <= 60 ** 2
    )
    assert med_center_max_a == 0, f"Medallion hollow center not clear (max alpha={med_center_max_a})"
    print("  [OK] Crest medallion 256x256 hollow center r<=60px is 100% alpha==0")

    # 4. Verify Relic Slot (512x512) hollow center
    slot = loaded[SLOT_PATH]
    spx = slot.load()
    max_slot_a = max(spx[x, y][3] for y in range(100, 412) for x in range(100, 412))
    assert max_slot_a == 0, f"Slot cutout not transparent (max alpha={max_slot_a})"
    print("  [OK] Relic Slot interior cutout 100% alpha==0")

    # 5. Verify Arcane Rings (pure #FFFFFF + hollow center)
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
        assert min_rgb == 255, f"{os.path.basename(rpath)}: non-white opaque pixel (min RGB={min_rgb})"
        r_check = 300 if rpath == RING_OUTER_PATH else 150
        c_max = max(
            rpx[x, y][3]
            for y in range(h // 2 - r_check, h // 2 + r_check, 4)
            for x in range(w // 2 - r_check, w // 2 + r_check, 4)
            if (x - w // 2) ** 2 + (y - h // 2) ** 2 <= r_check ** 2
        )
        assert c_max == 0, f"{os.path.basename(rpath)}: center not hollow (max alpha={c_max})"
        print(f"  [OK] {os.path.basename(rpath):30s} pure #FFFFFF ({opaque_count} opaque px, min_rgb=255), hollow r<={r_check}px")

    print(f"  [SLICE] relic_bar_frame_9slice.png -> Rect.new{BAR_SLICE}")
    print(f"  [SLICE] relic_slot_frame.png       -> Rect.new{SLOT_SLICE}")
    return loaded, cutout_px


def tint_white_png(img: Image.Image, hex_color: str, alpha_mult: float = 1.0) -> Image.Image:
    h = hex_color.lstrip("#")
    tr, tg, tb = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    _, _, _, a = img.split()
    out_r = Image.new("L", img.size, tr)
    out_g = Image.new("L", img.size, tg)
    out_b = Image.new("L", img.size, tb)
    if alpha_mult != 1.0:
        a = a.point(lambda v: int(min(255, v * alpha_mult)))
    return Image.merge("RGBA", (out_r, out_g, out_b, a))


def render_9slice(src: Image.Image, slice_rect, target_w: int, target_h: int) -> Image.Image:
    x1, y1, x2, y2 = slice_rect
    sw, sh = src.size
    lw, rw, th, bh = x1, sw - x2, y1, sh - y2
    s = target_h / float(sh)
    if (lw + rw) * s > target_w:
        s = target_w / float(lw + rw)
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
            pw, ph = dxs[gx + 1] - dxs[gx], dys[gy + 1] - dys[gy]
            if pw > 0 and ph > 0 and patch.size[0] > 0 and patch.size[1] > 0:
                out.alpha_composite(patch.resize((pw, ph), Image.Resampling.LANCZOS), (dxs[gx], dys[gy]))
    return out


def make_page_bg(w: int, h: int) -> Image.Image:
    base = Image.new("RGBA", (w, h), (9, 12, 18, 255))
    draw = ImageDraw.Draw(base)
    for y in range(h):
        t = y / float(h - 1)
        draw.line([(0, y), (w, y)], fill=(int(9 + 11 * t), int(12 + 13 * t), int(18 + 20 * t), 255))
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((-120, 120, 820, 840), fill=(216, 178, 92, 14))
    gd.ellipse((900, 80, 1680, 820), fill=(126, 232, 250, 14))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=95))
    return Image.alpha_composite(base, glow)


def draw_liquid_bar_with_ticks(
    canvas: Image.Image, bar_src: Image.Image, tick_src: Image.Image, cutout_px,
    pos_xy, target_w: int, target_h: int, fill_ratio: float, ghost_ratio: float,
    col_top, col_bot, label_text: str = "", font_val=None, add_ticks: bool = True,
):
    x0, y0 = pos_xy
    scale_y = target_h / float(bar_src.size[1])
    ix0 = x0 + int(round(cutout_px[0] * scale_y))
    ix1 = x0 + target_w - int(round((bar_src.size[0] - cutout_px[2]) * scale_y))
    iy0 = y0 + int(round(cutout_px[1] * scale_y))
    iy1 = y0 + target_h - int(round((bar_src.size[1] - cutout_px[3]) * scale_y))
    iw, ih = ix1 - ix0, iy1 - iy0

    # Recessed obsidian liquid cavity
    backing = Image.new("RGBA", (iw, ih), (8, 10, 15, 248))
    canvas.alpha_composite(backing, (ix0, iy0))

    # Ghost damage bar (alpha-composited cleanly)
    if ghost_ratio > fill_ratio:
        gw = max(1, int(round(iw * ghost_ratio)))
        ghost = Image.new("RGBA", (gw, ih), (244, 241, 232, 165))
        canvas.alpha_composite(ghost, (ix0, iy0))

    # Liquid gradient + top specular sheen + bottom inset shadow
    fw = max(1, int(round(iw * fill_ratio)))
    fill_img = Image.new("RGBA", (fw, ih), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fill_img)
    for y in range(ih):
        t = y / float(max(1, ih - 1))
        fd.line(
            [(0, y), (fw, y)],
            fill=(
                int(col_top[0] * (1 - t) + col_bot[0] * t),
                int(col_top[1] * (1 - t) + col_bot[1] * t),
                int(col_top[2] * (1 - t) + col_bot[2] * t),
                255,
            ),
        )
    fx = Image.new("RGBA", (fw, ih), (0, 0, 0, 0))
    fxd = ImageDraw.Draw(fx)
    fxd.rectangle((0, 0, fw, max(2, ih // 4)), fill=(255, 255, 255, 42))
    fxd.rectangle((0, ih - max(3, ih // 4), fw, ih), fill=(0, 0, 0, 88))
    fxd.rectangle((fw - 2, 0, fw, ih), fill=(255, 248, 224, 150))  # crisp meniscus edge
    fill_img = Image.alpha_composite(fill_img, fx)
    canvas.alpha_composite(fill_img, (ix0, iy0))

    # Independent divider ticks placed at 25/50/75% with UNIFORM thickness (never stretched!)
    if add_ticks:
        tick_h = ih + max(4, int(round(ih * 0.14)))
        tick_w = max(8, int(round(tick_h * (tick_src.size[0] / float(tick_src.size[1])))))
        tick_img = tick_src.resize((tick_w, tick_h), Image.Resampling.LANCZOS)
        ty = iy0 - (tick_h - ih) // 2
        for frac in (0.25, 0.50, 0.75):
            tx = ix0 + int(round(iw * frac)) - tick_w // 2
            canvas.alpha_composite(tick_img, (tx, ty))

    # 9-Slice Sculpted Frame overlay (100% clean hollow interior!)
    frame_img = render_9slice(bar_src, BAR_SLICE, target_w, target_h)
    canvas.alpha_composite(frame_img, (x0, y0))

    # Centered value readout
    if label_text and font_val is not None:
        d = ImageDraw.Draw(canvas)
        bb = d.textbbox((0, 0), label_text, font=font_val)
        tx = ix0 + (iw - (bb[2] - bb[0])) // 2
        ty = iy0 + (ih - (bb[3] - bb[1])) // 2 - 2
        d.text((tx + 1, ty + 2), label_text, font=font_val, fill=(0, 0, 0, 220))
        d.text((tx, ty), label_text, font=font_val, fill=(244, 241, 232, 255))


def draw_layered_element_emblem(size: int, kind: str, accent_hex: str) -> Image.Image:
    """Rich multi-layered stylized emblem placeholder (replaces flat single polygons)."""
    tile = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx, cy = size // 2, size // 2
    h = accent_hex.lstrip("#")
    cr, cg, cb = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)

    # Soft inner ambient glow
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    r_g = int(size * 0.36)
    gd.ellipse((cx - r_g, cy - r_g, cx + r_g, cy + r_g), fill=(cr, cg, cb, 95))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=size * 0.10))
    tile = Image.alpha_composite(tile, glow)

    d = ImageDraw.Draw(tile)
    s = size / 92.0
    if kind == "fire":
        # Layered solar flame tongues + glowing ember core
        outer = [(cx, cy - 28 * s), (cx + 15 * s, cy - 4 * s), (cx + 19 * s, cy + 12 * s),
                 (cx + 8 * s, cy + 25 * s), (cx, cy + 20 * s), (cx - 8 * s, cy + 25 * s),
                 (cx - 19 * s, cy + 12 * s), (cx - 15 * s, cy - 4 * s)]
        mid = [(cx, cy - 18 * s), (cx + 10 * s, cy + 4 * s), (cx + 6 * s, cy + 18 * s),
               (cx, cy + 21 * s), (cx - 6 * s, cy + 18 * s), (cx - 10 * s, cy + 4 * s)]
        core = [(cx, cy - 4 * s), (cx + 5 * s, cy + 10 * s), (cx, cy + 16 * s), (cx - 5 * s, cy + 10 * s)]
        d.polygon(outer, fill=(cr, cg, cb, 255))
        d.polygon(mid, fill=(255, 168, 56, 255))
        d.polygon(core, fill=(255, 245, 200, 255))
    elif kind == "water":
        drop_o = [(cx, cy - 26 * s), (cx + 16 * s, cy + 4 * s), (cx + 12 * s, cy + 19 * s),
                  (cx, cy + 26 * s), (cx - 12 * s, cy + 19 * s), (cx - 16 * s, cy + 4 * s)]
        drop_i = [(cx, cy - 14 * s), (cx + 9 * s, cy + 8 * s), (cx, cy + 18 * s), (cx - 9 * s, cy + 8 * s)]
        d.polygon(drop_o, fill=(cr, cg, cb, 255))
        d.polygon(drop_i, fill=(116, 214, 255, 255))
        d.arc((cx - 21 * s, cy - 2 * s, cx + 21 * s, cy + 26 * s), 195, 345, fill=(230, 250, 255, 245), width=max(2, int(2.6 * s)))
    elif kind == "wind":
        d.arc((cx - 24 * s, cy - 22 * s, cx + 18 * s, cy + 18 * s), 200, 48, fill=(cr, cg, cb, 255), width=max(2, int(4.2 * s)))
        d.arc((cx - 16 * s, cy - 12 * s, cx + 24 * s, cy + 24 * s), 25, 220, fill=(180, 255, 236, 245), width=max(2, int(3.0 * s)))
        d.line([(cx - 18 * s, cy + 2 * s), (cx + 14 * s, cy - 14 * s)], fill=(240, 255, 249, 230), width=max(2, int(2.0 * s)))
    elif kind == "lightning":
        bolt = [(cx + 8 * s, cy - 26 * s), (cx - 12 * s, cy + 2 * s), (cx - 1 * s, cy + 2 * s),
                (cx - 8 * s, cy + 26 * s), (cx + 14 * s, cy - 4 * s), (cx + 2 * s, cy - 4 * s)]
        d.polygon(bolt, fill=(cr, cg, cb, 255))
        bolt_i = [(cx + 4 * s, cy - 16 * s), (cx - 6 * s, cy + 1 * s), (cx + 1 * s, cy + 1 * s),
                  (cx - 4 * s, cy + 15 * s), (cx + 7 * s, cy - 3 * s), (cx + 1 * s, cy - 3 * s)]
        d.polygon(bolt_i, fill=(210, 248, 255, 255))
    elif kind == "ult":
        d.polygon([(cx, cy - 25 * s), (cx + 23 * s, cy), (cx, cy + 25 * s), (cx - 23 * s, cy)], outline=(216, 178, 92, 255), width=max(2, int(2.5 * s)))
        d.polygon([(cx, cy - 17 * s), (cx + 17 * s, cy), (cx, cy + 17 * s), (cx - 17 * s, cy)], fill=(cr, cg, cb, 210))
        d.ellipse((cx - 7 * s, cy - 7 * s, cx + 7 * s, cy + 7 * s), fill=(255, 250, 232, 255))
    return tile


def make_continental_valley_backdrop(w: int, h: int) -> Image.Image:
    """Atmospheric dusk silhouette of the Continental Valley for Astrolabe Awakening."""
    bg = Image.new("RGBA", (w, h), (10, 14, 26, 255))
    d = ImageDraw.Draw(bg)
    # Sky: deep indigo zenith -> warm amber-gold twilight horizon -> obsidian valley floor
    for y in range(h):
        t = y / float(h - 1)
        if t < 0.62:
            k = t / 0.62
            r = int(10 + 46 * (k ** 2.2))
            g = int(14 + 34 * (k ** 2.0))
            b = int(28 + 26 * (k ** 1.4))
        else:
            k = (t - 0.62) / 0.38
            r = int(56 * (1 - k) + 12 * k)
            g = int(48 * (1 - k) + 13 * k)
            b = int(54 * (1 - k) + 20 * k)
        d.line([(0, y), (w, y)], fill=(r, g, b, 255))

    # Golden horizon atmospheric haze glow behind the celestial arch
    haze = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hd = ImageDraw.Draw(haze)
    hd.ellipse((int(w * 0.28), int(h * 0.22), int(w * 0.96), int(h * 0.78)), fill=(216, 178, 92, 52))
    hd.ellipse((int(w * 0.42), int(h * 0.30), int(w * 0.88), int(h * 0.68)), fill=(126, 232, 250, 28))
    haze = haze.filter(ImageFilter.GaussianBlur(radius=65))
    bg = Image.alpha_composite(bg, haze)
    d = ImageDraw.Draw(bg)

    # Distant layered mountain silhouettes
    far_ridge = [
        (0, int(h * 0.60)), (85, int(h * 0.50)), (195, int(h * 0.55)),
        (315, int(h * 0.44)), (435, int(h * 0.52)), (545, int(h * 0.46)),
        (w, int(h * 0.56)), (w, h), (0, h),
    ]
    d.polygon(far_ridge, fill=(18, 22, 34, 210))

    # Ancient celestial ruin arch silhouette rising out of the misty valley
    arch_cx, arch_base = int(w * 0.64), int(h * 0.68)
    arch_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ad = ImageDraw.Draw(arch_layer)
    ad.arc((arch_cx - 145, arch_base - 290, arch_cx + 145, arch_base), 180, 360, fill=(216, 178, 92, 75), width=8)
    ad.arc((arch_cx - 122, arch_base - 266, arch_cx + 122, arch_base - 24), 180, 360, fill=(14, 18, 28, 200), width=18)
    ad.rectangle((arch_cx - 148, arch_base - 145, arch_cx - 124, arch_base + 18), fill=(16, 20, 30, 220))
    ad.rectangle((arch_cx + 124, arch_base - 145, arch_cx + 148, arch_base + 18), fill=(16, 20, 30, 220))
    bg = Image.alpha_composite(bg, arch_layer)

    # Near valley ridge silhouette framing lower third
    d = ImageDraw.Draw(bg)
    near_ridge = [
        (0, int(h * 0.72)), (140, int(h * 0.65)), (275, int(h * 0.71)),
        (430, int(h * 0.66)), (w, int(h * 0.74)), (w, h), (0, h),
    ]
    d.polygon(near_ridge, fill=(10, 12, 19, 240))

    # Rising golden & cyan essence motes
    rng = random.Random(108)
    motes = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    md = ImageDraw.Draw(motes)
    for _ in range(70):
        mx = rng.randint(14, w - 14)
        my = rng.randint(30, h - 70)
        mr = rng.choice([1, 1, 2, 2, 3])
        col = rng.choice([(216, 178, 92, 115), (126, 232, 250, 95), (244, 241, 232, 85)])
        md.ellipse((mx - mr, my - mr, mx + mr, my + mr), fill=col)
    motes = motes.filter(ImageFilter.GaussianBlur(radius=0.8))
    bg = Image.alpha_composite(bg, motes)

    # Soft editorial dark vignette along left & bottom edges for typography contrast
    vig = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vig)
    vd.rectangle((0, 0, int(w * 0.56), h), fill=(8, 10, 16, 105))
    vd.rectangle((0, int(h * 0.72), w, h), fill=(8, 10, 16, 130))
    vig = vig.filter(ImageFilter.GaussianBlur(radius=50))
    return Image.alpha_composite(bg, vig)


def draw_cardinal_node(canvas: Image.Image, cx: int, cy: int, hex_color: str, state: str, label: str, font_lbl, lbl_offset=(0, 14)):
    """state: 'lit' | 'awakening' | 'dormant'"""
    h = hex_color.lstrip("#")
    cr, cg, cb = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    if state == "lit":
        gd.ellipse((cx - 22, cy - 22, cx + 22, cy + 22), fill=(cr, cg, cb, 160))
        glow = glow.filter(ImageFilter.GaussianBlur(radius=10))
        canvas.alpha_composite(glow)
    elif state == "awakening":
        gd.ellipse((cx - 18, cy - 18, cx + 18, cy + 18), fill=(cr, cg, cb, 95))
        glow = glow.filter(ImageFilter.GaussianBlur(radius=8))
        canvas.alpha_composite(glow)

    d = ImageDraw.Draw(canvas)
    pts = [(cx, cy - 10), (cx + 10, cy), (cx, cy + 10), (cx - 10, cy)]
    if state == "lit":
        d.polygon(pts, fill=(cr, cg, cb, 255), outline=(255, 248, 224, 255))
        d.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=(255, 255, 255, 255))
        lbl_col = (244, 241, 232, 235)
    elif state == "awakening":
        d.polygon(pts, fill=(24, 34, 42, 245), outline=(cr, cg, cb, 240))
        d.ellipse((cx - 2, cy - 2, cx + 2, cy + 2), fill=(cr, cg, cb, 220))
        lbl_col = (cr, cg, cb, 215)
    else:
        d.polygon(pts, fill=(18, 22, 32, 235), outline=(120, 128, 146, 170))
        lbl_col = (140, 148, 164, 155)

    bb = d.textbbox((0, 0), label, font=font_lbl)
    tw, th = bb[2] - bb[0], bb[3] - bb[1]
    ox, oy = lbl_offset
    lx_t = cx + ox - (tw // 2 if ox == 0 else (tw if ox < 0 else 0))
    ly_t = cy + oy - (th // 2 if oy == 0 else (th if oy < 0 else 0))
    d.text((lx_t, ly_t), label, font=font_lbl, fill=lbl_col)


def build_mockup(loaded, cutout_px):
    W, H = 1600, 900
    canvas = make_page_bg(W, H)
    d = ImageDraw.Draw(canvas)

    f_title = load_display_font(30)
    f_logo = load_display_font(40)
    f_sub = load_hud_font(14, bold=False)
    f_sec = load_hud_font(13, bold=True)
    f_val = load_hud_font(18, bold=True)
    f_tiny = load_hud_font(11, bold=True)
    f_meta = load_hud_font(12, bold=False)
    f_lore = load_lore_font(14)

    bar_img = loaded[BAR_PATH]
    tick_img = loaded[TICK_PATH]
    med_img = loaded[MEDALLION_PATH]
    slot_img = loaded[SLOT_PATH]

    # Top editorial header
    d.text((48, 30), "MAGEIA REALMS", font=f_title, fill=(216, 178, 92, 255))
    tb_h = d.textbbox((48, 30), "MAGEIA REALMS", font=f_title)
    d.text((tb_h[2] + 22, 39), "UI PILOT v1.1  ·  9-SLICE CLEAN  ·  ASTROLABE AWAKENING", font=f_sub, fill=(166, 176, 194, 240))
    d.line([(48, 80), (W - 48, 80)], fill=(216, 178, 92, 75), width=1)
    d.line([(856, 108), (856, 816)], fill=(216, 178, 92, 50), width=1)

    # =========================================================================
    # LEFT PANEL: IN-GAME COMBAT HUD v1.1
    # =========================================================================
    d.text((54, 104), "COMBAT HUD v1.1  ·  MODULAR 9-SLICE + INDEPENDENT TICKS + SCULPTED CREST", font=f_sec, fill=(216, 178, 92, 230))
    d.text((54, 126), "Zero baked notches inside SliceCenter  ·  Sleeker silhouette  ·  Compact finials <= 13.9%", font=f_meta, fill=(155, 165, 184, 225))

    arena = Image.new("RGBA", (770, 646), (14, 18, 28, 232))
    ad = ImageDraw.Draw(arena)
    for y in range(646):
        t = y / 645.0
        ad.line([(0, y), (770, y)], fill=(int(18 + 16 * t), int(23 + 18 * t), int(35 + 22 * t), 235))
    ad.rectangle((0, 0, 769, 645), outline=(216, 178, 92, 70), width=1)
    canvas.alpha_composite(arena, (54, 162))

    # Row 1: Modular PNG showcase (proves clean hollow frame, tick & medallion separately)
    d.text((78, 184), "MODULAR EXPORTS  (RAW RGBA TRANSPARENT)", font=f_tiny, fill=(155, 165, 184, 220))
    raw_bar = bar_img.resize((464, 116), Image.Resampling.LANCZOS)
    canvas.alpha_composite(raw_bar, (78, 212))
    d.text((78, 332), "relic_bar_frame_9slice.png  (1024×256 · 0 notches)", font=f_meta, fill=(166, 176, 194, 215))

    raw_tick = tick_img.resize((22, 88), Image.Resampling.LANCZOS)
    canvas.alpha_composite(raw_tick, (582, 224))
    d.text((560, 332), "tick (32×128)", font=f_meta, fill=(166, 176, 194, 215))

    raw_med = med_img.resize((104, 104), Image.Resampling.LANCZOS)
    canvas.alpha_composite(raw_med, (668, 216))
    d.text((660, 332), "crest (256×256)", font=f_meta, fill=(166, 176, 194, 215))

    d.line([(78, 368), (800, 368)], fill=(216, 178, 92, 42), width=1)

    # Row 2: Live Assembled Relic HUD Cluster (HP + MP unified by real sculpted medallion!)
    d.text((78, 386), "LIVE HUD ASSEMBLY  (TRUE 9-SLICE + TICKS @ 25 / 50 / 75% SCALE)", font=f_tiny, fill=(216, 178, 92, 210))

    bar_x = 186
    hp_y = 434
    mp_y = 532

    draw_liquid_bar_with_ticks(
        canvas, bar_img, tick_img, cutout_px,
        pos_xy=(bar_x, hp_y), target_w=594, target_h=102,
        fill_ratio=0.78, ghost_ratio=0.86,
        col_top=(216, 56, 66), col_bot=(132, 22, 34),
        label_text="562 / 720", font_val=f_val, add_ticks=True,
    )
    draw_liquid_bar_with_ticks(
        canvas, bar_img, tick_img, cutout_px,
        pos_xy=(bar_x, mp_y), target_w=492, target_h=86,
        fill_ratio=0.64, ghost_ratio=0.64,
        col_top=(46, 152, 235), col_bot=(16, 76, 162),
        label_text="320 / 500", font_val=load_hud_font(16, bold=True), add_ticks=True,
    )

    # Subtle obsidian connector bridge tying HP & Mana into the sculpted medallion
    d.text((bar_x + 88, hp_y - 2), "HEALTH", font=f_tiny, fill=(216, 178, 92, 230))
    d.text((bar_x + 76, mp_y - 4), "MANA", font=f_tiny, fill=(126, 232, 250, 230))

    # Sculpted real Blender octagonal crest medallion anchoring HP & MP together
    med_disp = 132
    med_x, med_y = 84, 464
    med_backing = Image.new("RGBA", (med_disp, med_disp), (0, 0, 0, 0))
    mbd = ImageDraw.Draw(med_backing)
    mbd.ellipse((24, 24, med_disp - 24, med_disp - 24), fill=(12, 16, 24, 250))
    canvas.alpha_composite(med_backing, (med_x, med_y))
    crest_fire = draw_layered_element_emblem(76, "fire", "#FF5722")
    canvas.alpha_composite(crest_fire, (med_x + (med_disp - 76) // 2, med_y + (med_disp - 76) // 2))
    canvas.alpha_composite(med_img.resize((med_disp, med_disp), Image.Resampling.LANCZOS), (med_x, med_y))

    # Row 3: 5-Slot Hotbar (relic_slot_frame.png + rich layered emblems)
    slots_meta = [
        ("1", "fire", "#FF5722", "EMBER"),
        ("2", "water", "#1E88E5", "TIDE"),
        ("3", "wind", "#26C69A", "GALE"),
        ("4", "lightning", "#7C4DFF", "BOLT"),
        ("5", "ult", "#D8B25C", "NOVA"),
    ]
    slot_sz = 90
    gap = 18
    sx_start = 54 + (770 - (5 * slot_sz + 4 * gap)) // 2
    sy = 668
    slot_9 = render_9slice(slot_img, SLOT_SLICE, slot_sz, slot_sz)
    for idx, (key_txt, kind, accent, sname) in enumerate(slots_meta):
        sx = sx_start + idx * (slot_sz + gap)
        tile = Image.new("RGBA", (slot_sz, slot_sz), (13, 16, 24, 246))
        emblem = draw_layered_element_emblem(slot_sz - 16, kind, accent)
        tile.alpha_composite(emblem, (8, 8))
        tile.alpha_composite(slot_9, (0, 0))
        canvas.alpha_composite(tile, (sx, sy))

        # Sculpted gold diamond key badge breaking upper-left corner
        bx, by = sx + 8, sy + 8
        d.polygon([(bx, by - 12), (bx + 12, by), (bx, by + 12), (bx - 12, by)], fill=(18, 22, 32, 255), outline=(216, 178, 92, 255))
        kb = d.textbbox((0, 0), key_txt, font=f_tiny)
        d.text((bx - (kb[2] - kb[0]) // 2, by - (kb[3] - kb[1]) // 2 - 2), key_txt, font=f_tiny, fill=(244, 241, 232, 255))
        nb = d.textbbox((0, 0), sname, font=f_tiny)
        d.text((sx + (slot_sz - (nb[2] - nb[0])) // 2, sy + slot_sz + 5), sname, font=f_tiny, fill=(166, 176, 194, 225))

    kb_txt = "Q DASH  ·  F PARRY"
    kb_b = d.textbbox((0, 0), kb_txt, font=f_tiny)
    d.text((54 + 770 - (kb_b[2] - kb_b[0]) - 22, 782), kb_txt, font=f_tiny, fill=(155, 165, 184, 210))

    # =========================================================================
    # RIGHT PANEL: ORIGINAL LOADING SCREEN "ASTROLABE AWAKENING" (v1.2 §5.3)
    # =========================================================================
    d.text((888, 104), "LOADING SCREEN  ·  ASTROLABE AWAKENING (ART_DIRECTION v1.2)", font=f_sec, fill=(126, 232, 250, 230))
    d.text((888, 126), "Continental Valley dusk  ·  Off-center reactive rings  ·  4 cardinal nodes ignite on load", font=f_meta, fill=(155, 165, 184, 225))

    lw, lh = 664, 646
    lx, ly = 888, 162
    load_card = make_continental_valley_backdrop(lw, lh)

    # Off-center reactive astrolabe on right side (clean negative space on left for title & right for WATER label!)
    ring_outer_gold = tint_white_png(loaded[RING_OUTER_PATH], "#D8B25C", 0.90)
    ring_inner_cyan = tint_white_png(loaded[RING_INNER_PATH], "#7EE8FA", 0.84).rotate(18, resample=Image.Resampling.BICUBIC)
    ring_disp = 418
    acx, acy = int(lw * 0.58), int(lh * 0.45)
    load_card.alpha_composite(ring_outer_gold.resize((ring_disp, ring_disp), Image.Resampling.LANCZOS), (acx - ring_disp // 2, acy - ring_disp // 2))
    load_card.alpha_composite(ring_inner_cyan.resize((ring_disp, ring_disp), Image.Resampling.LANCZOS), (acx - ring_disp // 2, acy - ring_disp // 2))

    # 4 Cardinal Element Nodes igniting sequentially (25% Fire -> 50% Water -> 75% Wind -> 100% Lightning)
    r_node = 191
    draw_cardinal_node(load_card, acx, acy - r_node, "#FF6E40", "lit", "FIRE", f_tiny, lbl_offset=(0, -24))
    draw_cardinal_node(load_card, acx + r_node, acy, "#40C4FF", "lit", "WATER", f_tiny, lbl_offset=(16, 0))
    draw_cardinal_node(load_card, acx, acy + r_node, "#26C69A", "awakening", "WIND", f_tiny, lbl_offset=(0, 22))
    draw_cardinal_node(load_card, acx - r_node, acy, "#9D7BFF", "dormant", "LIGHTNING", f_tiny, lbl_offset=(-16, 0))

    ld = ImageDraw.Draw(load_card)
    ld.rectangle((0, 0, lw - 1, lh - 1), outline=(216, 178, 92, 75), width=1)

    # Editorial title top-left with breathing negative space (NOT stacked over dense ring center)
    ld.text((34, 42), "MAGEIA", font=f_logo, fill=(244, 241, 232, 255))
    ld.text((34, 86), "REALMS", font=f_logo, fill=(216, 178, 92, 255))
    ld.line([(34, 134), (176, 134)], fill=(216, 178, 92, 180), width=1)
    ld.text((34, 144), "CONTINENTAL VALLEY", font=f_tiny, fill=(166, 176, 194, 225))

    # Subtle progress status badge under title
    ld.text((34, 178), "AWAKENING  ·  68%", font=f_tiny, fill=(126, 232, 250, 215))

    # Single-line tactical lore-tip bottom-left in italic Palatino
    ld.text((34, lh - 102), "Parry within 0.28s to deflect incoming spells with zero damage.", font=f_lore, fill=(244, 241, 232, 228))

    # Slim relic loading bar using real new v1.1 frame (zero notches!)
    draw_liquid_bar_with_ticks(
        load_card, bar_img, tick_img, cutout_px,
        pos_xy=(34, lh - 68), target_w=lw - 68, target_h=44,
        fill_ratio=0.68, ghost_ratio=0.68,
        col_top=(216, 178, 92), col_bot=(132, 102, 48),
        label_text="", font_val=None, add_ticks=False,
    )
    canvas.alpha_composite(load_card, (lx, ly))

    # ---------------- FOOTER METADATA ----------------
    d.line([(48, 830), (W - 48, 830)], fill=(216, 178, 92, 65), width=1)
    footer = (
        f"BAR 1024×256 SliceCenter: Rect.new{BAR_SLICE} (0 notches)   ·   "
        f"TICK 32×128   ·   CREST 256×256   ·   "
        f"SLOT 512×512 SliceCenter: Rect.new{SLOT_SLICE}   ·   RINGS 1024×1024 #FFFFFF"
    )
    d.text((54, 848), footer, font=f_meta, fill=(166, 176, 194, 235))

    canvas.save(MOCKUP_PATH, "PNG")
    print(f"[OK] Saved composite mockup v1.1 -> {MOCKUP_PATH} ({canvas.size[0]}x{canvas.size[1]})")


if __name__ == "__main__":
    imgs, cutout = audit_pngs()
    build_mockup(imgs, cutout)
