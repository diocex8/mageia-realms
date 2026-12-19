"""
Mageia Realms — M5 Reference-First UI Concept Sheet
Generates assets_src/exports/ref_m5_ui_concepts.png (1600x900) comparing 3 clean layouts
for EconomyDockView (Top-Right) & RuneForgeModal using strict Obsidian + Celestial Gold palette:
  #0B0E15 / #141924 / #202738 / #E0BA66 / #846630 / #7EE8FA
Typography: FELIXTI.TTF + Constantia + Palatino Italic.
"""

import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT_PNG = os.path.join(REPO_ROOT, "assets_src", "exports", "ref_m5_ui_concepts.png")

BG_DEEP = (11, 14, 21, 255)
SURFACE = (20, 25, 36, 245)
ELEVATED = (32, 39, 56, 255)
GOLD = (224, 186, 102, 255)
GOLD_DARK = (132, 102, 48, 255)
CRYSTAL = (126, 232, 250, 255)
TEXT_PRI = (244, 241, 232, 255)
TEXT_MUTED = (155, 165, 184, 255)
RARE_BLUE = (64, 148, 236, 255)
EPIC_VIOLET = (124, 77, 255, 255)
STROKE_NEUTRAL = (64, 74, 98, 255)


def font_display(sz: int):
    for p in ["C:/Windows/Fonts/FELIXTI.TTF", "C:/Windows/Fonts/CASTELAR.TTF"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    raise RuntimeError("Missing FELIXTI.TTF")


def font_hud(sz: int, bold: bool = False):
    cands = ["C:/Windows/Fonts/constanb.ttf"] if bold else ["C:/Windows/Fonts/constan.ttf"]
    for p in cands:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    raise RuntimeError("Missing Constantia")


def font_lore(sz: int):
    for p in ["C:/Windows/Fonts/palai.ttf", "C:/Windows/Fonts/constani.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    raise RuntimeError("Missing Palatino Italic")


def draw_diamond(d: ImageDraw.ImageDraw, cx: int, cy: int, r: int, fill, outline=None):
    pts = [(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)]
    d.polygon(pts, fill=fill, outline=outline)


def draw_grad_rect(img: Image.Image, box, radius: int, c_top, c_bot, border_col, border_w: int = 1):
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    grad = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for y in range(h):
        t = y / max(1, h - 1)
        col = tuple(int(c_top[i] + (c_bot[i] - c_top[i]) * t) for i in range(4))
        gd.line([(0, y), (w, y)], fill=col)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius=radius, fill=255)
    img.paste(grad, (x0, y0), mask)
    od = ImageDraw.Draw(img)
    od.rounded_rectangle((x0, y0, x1 - 1, y1 - 1), radius=radius, outline=border_col, width=border_w)
    # Subtle top metallic highlight
    od.line([(x0 + radius, y0 + 1), (x1 - radius, y0 + 1)], fill=(255, 245, 214, 90), width=1)


def make_canvas() -> Image.Image:
    base = Image.new("RGBA", (1600, 900), (9, 12, 18, 255))
    d = ImageDraw.Draw(base)
    for y in range(900):
        t = y / 899.0
        d.line([(0, y), (1600, y)], fill=(int(9 + 8 * t), int(12 + 10 * t), int(18 + 16 * t), 255))
    glow = Image.new("RGBA", (1600, 900), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((80, 120, 980, 820), fill=(224, 186, 102, 18))
    gd.ellipse((900, 80, 1560, 520), fill=(126, 232, 250, 14))
    return Image.alpha_composite(base, glow.filter(ImageFilter.GaussianBlur(radius=90)))


def draw_variant_a(canvas: Image.Image):
    d = ImageDraw.Draw(canvas)
    fx, fy, fw, fh = 44, 106, 940, 728
    draw_grad_rect(canvas, (fx, fy, fx + fw, fy + fh), 8, (18, 24, 36, 245), (10, 13, 20, 255), GOLD, 2)
    d.text((fx + 22, fy + 16), "VARIANT A  ·  SELECTED  ·  TWIN RELIC BAR + EDITORIAL ALTAR", font=font_hud(14, True), fill=GOLD)
    d.text((fx + 22, fy + 38), "100% native Luau · Matches Relic Health/Mana aesthetic · Top-Right leaves combat center clear", font=font_lore(12), fill=TEXT_MUTED)

    # Simulated viewport background
    vx, vy, vw, vh = fx + 22, fy + 68, fw - 44, fh - 90
    draw_grad_rect(canvas, (vx, vy, vx + vw, vy + vh), 6, (22, 30, 44, 255), (12, 16, 24, 255), STROKE_NEUTRAL, 1)
    # Soft horizon line representing combat arena (masked above modal)
    d.text((vx + 20, vy + 18), "ARENA VIEWPORT (TOP-RIGHT ANCHOR)", font=font_hud(11), fill=(132, 148, 172, 170))

    # --- Top-Right EconomyDockView (CurrencyStrip + ActionRail) ---
    dx, dy, dw = vx + vw - 448, vy + 18, 430
    # Row 1: CurrencyStrip
    draw_grad_rect(canvas, (dx, dy, dx + dw, dy + 38), 6, ELEVATED, BG_DEEP, GOLD_DARK, 1)
    draw_diamond(d, dx + 22, dy + 19, 6, GOLD)
    d.text((dx + 34, dy + 10), "Essences 100", font=font_display(14), fill=GOLD)
    d.line([(dx + 158, dy + 8), (dx + 158, dy + 30)], fill=GOLD_DARK, width=1)
    runes = [("B", "100", TEXT_MUTED), ("I", "0", CRYSTAL), ("M", "0", EPIC_VIOLET), ("A", "0", GOLD)]
    for i, (tag, val, col) in enumerate(runes):
        rx = dx + 174 + i * 62
        draw_diamond(d, rx, dy + 19, 5, col)
        d.text((rx + 10, dy + 11), f"{tag} {val}", font=font_hud(12, True), fill=TEXT_PRI)

    # Row 2: ActionRail
    ay = dy + 46
    btn_w = 138
    for i, name in enumerate(["GRIMOIRE", "ALTAR", "SHOP"]):
        bx = dx + i * (btn_w + 8)
        bcol = GOLD if name == "ALTAR" else GOLD_DARK
        draw_grad_rect(canvas, (bx, ay, bx + btn_w, ay + 36), 5, ELEVATED, BG_DEEP, bcol, 1)
        draw_diamond(d, bx + 18, ay + 18, 4, CRYSTAL if name == "ALTAR" else GOLD)
        d.text((bx + 30, ay + 10), name, font=font_display(13), fill=GOLD if name == "ALTAR" else TEXT_PRI)

    # --- RuneForgeModal Open (centered on backdrop) ---
    veil = Image.new("RGBA", (vw, vh - 120), (11, 14, 21, 125))
    canvas.alpha_composite(veil, (vx, vy + 120))
    mx, my, mw, mh = vx + 168, vy + 168, 560, 384
    draw_grad_rect(canvas, (mx, my, mx + mw, my + mh), 8, (28, 35, 50, 252), BG_DEEP, GOLD, 2)
    d.text((mx + 26, my + 22), "RUNE FORGE & RELIC ALTAR", font=font_display(20), fill=GOLD)
    draw_grad_rect(canvas, (mx + mw - 102, my + 18, mx + mw - 24, my + 50), 5, ELEVATED, BG_DEEP, GOLD_DARK, 1)
    d.text((mx + mw - 84, my + 26), "CLOSE", font=font_display(12), fill=TEXT_PRI)
    d.line([(mx + 26, my + 62), (mx + mw - 26, my + 62)], fill=GOLD_DARK, width=1)

    d.text((mx + 26, my + 74), "RELIC ROLL ODDS  ·  MAX ±10% COMBAT DELTA", font=font_hud(11, True), fill=CRYSTAL)

    # 4 Rarity Cards
    cards = [
        ("COMMON", "55%", STROKE_NEUTRAL, TEXT_PRI),
        ("RARE", "30%", RARE_BLUE, CRYSTAL),
        ("EPIC", "12%", EPIC_VIOLET, (200, 178, 255, 255)),
        ("MYTHIC", "3%", GOLD, GOLD),
    ]
    cw = 118
    for i, (label, pct, border, tc) in enumerate(cards):
        cx = mx + 26 + i * (cw + 12)
        cy = my + 100
        draw_grad_rect(canvas, (cx, cy, cx + cw, cy + 88), 6, ELEVATED, (14, 18, 27, 255), border, 2)
        draw_diamond(d, cx + cw // 2, cy + 22, 7, tc)
        lbl_bb = d.textbbox((0, 0), label, font=font_hud(11, True))
        d.text((cx + (cw - (lbl_bb[2] - lbl_bb[0])) // 2, cy + 38), label, font=font_hud(11, True), fill=tc)
        pct_bb = d.textbbox((0, 0), pct, font=font_display(18))
        d.text((cx + (cw - (pct_bb[2] - pct_bb[0])) // 2, cy + 56), pct, font=font_display(18), fill=TEXT_PRI)

    # Pity Progress Bar
    py = my + 214
    d.text((mx + 26, py), "PITY: 4 / 10  (MYTHIC GUARANTEE)", font=font_hud(12, True), fill=GOLD)
    d.text((mx + mw - 210, py + 1), "Equipped Trait: None", font=font_lore(12), fill=TEXT_MUTED)
    draw_grad_rect(canvas, (mx + 26, py + 24, mx + mw - 26, py + 44), 4, (10, 13, 19, 255), (16, 20, 29, 255), GOLD_DARK, 1)
    fill_w = int((mw - 56) * 0.4)
    draw_grad_rect(canvas, (mx + 28, py + 26, mx + 28 + fill_w, py + 42), 3, GOLD, GOLD_DARK, GOLD, 1)

    # 2 Bottom Action Buttons
    by = my + 292
    draw_grad_rect(canvas, (mx + 26, by, mx + 268, by + 58), 6, ELEVATED, BG_DEEP, CRYSTAL, 2)
    f_btn = font_display(16)
    f1_bb = d.textbbox((0, 0), "FORGE 5 > 1", font=f_btn)
    d.text((mx + 26 + (242 - (f1_bb[2] - f1_bb[0])) // 2, by + 19), "FORGE 5 > 1", font=f_btn, fill=CRYSTAL)
    draw_grad_rect(canvas, (mx + 292, by, mx + mw - 26, by + 58), 6, (56, 44, 24, 255), (26, 20, 12, 255), GOLD, 2)
    f2_bb = d.textbbox((0, 0), "RELIC ROLL", font=f_btn)
    d.text((mx + 292 + (242 - (f2_bb[2] - f2_bb[0])) // 2, by + 19), "RELIC ROLL", font=f_btn, fill=GOLD)

    # Mini note simulating bottom-left Relic Bars continuity
    d.text((vx + 22, vy + vh - 32), "Matches approved Obsidian/Gold Relic Bars (0% capsule corners, 0% neon slop)", font=font_lore(12), fill=TEXT_MUTED)


def draw_variant_b(canvas: Image.Image):
    d = ImageDraw.Draw(canvas)
    fx, fy, fw, fh = 1004, 106, 552, 352
    draw_grad_rect(canvas, (fx, fy, fx + fw, fy + fh), 8, (18, 24, 36, 240), (10, 13, 20, 255), STROKE_NEUTRAL, 1)
    d.text((fx + 22, fy + 16), "VARIANT B  ·  REJECTED  ·  ULTRA-THIN ICON BAR", font=font_hud(13, True), fill=TEXT_MUTED)
    d.text((fx + 22, fy + 38), "Icon-only buttons lack immediate readability for first-time players.", font=font_lore(12), fill=TEXT_MUTED)

    bx, by, bw = fx + 88, fy + 96, 420
    draw_grad_rect(canvas, (bx, by, bx + bw, by + 44), 6, ELEVATED, BG_DEEP, STROKE_NEUTRAL, 1)
    draw_diamond(d, bx + 22, by + 22, 6, GOLD)
    d.text((bx + 36, by + 14), "100", font=font_hud(13, True), fill=GOLD)
    for i in range(4):
        draw_diamond(d, bx + 110 + i * 44, by + 22, 5, [TEXT_MUTED, CRYSTAL, EPIC_VIOLET, GOLD][i])
        d.text((bx + 120 + i * 44, by + 15), "0", font=font_hud(11), fill=TEXT_MUTED)
    for i in range(3):
        ix = bx + 296 + i * 38
        draw_grad_rect(canvas, (ix, by + 7, ix + 30, by + 37), 5, SURFACE, BG_DEEP, GOLD_DARK, 1)
        draw_diamond(d, ix + 15, by + 22, 5, GOLD)
    d.text((fx + 22, fy + 190), "Pros: Minimal screen footprint.", font=font_hud(12), fill=TEXT_PRI)
    d.text((fx + 22, fy + 216), "Cons: No text labels for GRIMOIRE / ALTAR / SHOP.", font=font_hud(12), fill=(214, 108, 108, 255))
    d.text((fx + 22, fy + 242), "       Runes crowded on narrow mobile screens.", font=font_hud(12), fill=(214, 108, 108, 255))


def draw_variant_c(canvas: Image.Image):
    d = ImageDraw.Draw(canvas)
    fx, fy, fw, fh = 1004, 482, 552, 352
    draw_grad_rect(canvas, (fx, fy, fx + fw, fy + fh), 8, (18, 24, 36, 240), (10, 13, 20, 255), STROKE_NEUTRAL, 1)
    d.text((fx + 22, fy + 16), "VARIANT C  ·  REJECTED  ·  SPLIT CORNER DOCK", font=font_hud(13, True), fill=TEXT_MUTED)
    d.text((fx + 22, fy + 38), "Splits currencies (top) & actions (bottom-right), fighting touch controls.", font=font_lore(12), fill=TEXT_MUTED)

    vx, vy, vw, vh = fx + 22, fy + 76, fw - 44, 152
    draw_grad_rect(canvas, (vx, vy, vx + vw, vy + vh), 6, (14, 18, 28, 255), (10, 13, 20, 255), STROKE_NEUTRAL, 1)
    draw_grad_rect(canvas, (vx + vw - 220, vy + 12, vx + vw - 12, vy + 42), 5, ELEVATED, BG_DEEP, GOLD_DARK, 1)
    d.text((vx + vw - 196, vy + 19), "Essences 100  ·  B 100", font=font_hud(11), fill=GOLD)
    draw_grad_rect(canvas, (vx + vw - 180, vy + vh - 46, vx + vw - 12, vy + vh - 12), 5, ELEVATED, BG_DEEP, (214, 68, 82, 200), 1)
    d.text((vx + vw - 160, vy + vh - 36), "GRIM · ALTAR · SHOP", font=font_hud(11), fill=TEXT_PRI)
    d.text((fx + 22, fy + 250), "Pros: Clear separation of read-only vs clickable.", font=font_hud(12), fill=TEXT_PRI)
    d.text((fx + 22, fy + 276), "Cons: Collides with mobile jump / dash thumb area.", font=font_hud(12), fill=(214, 108, 108, 255))
    d.text((fx + 22, fy + 302), "       Eyes jump across full height of viewport.", font=font_hud(12), fill=(214, 108, 108, 255))


def main():
    canvas = make_canvas()
    d = ImageDraw.Draw(canvas)
    f_title = font_display(30)
    d.text((44, 24), "MAGEIA REALMS", font=f_title, fill=GOLD)
    tb = d.textbbox((44, 24), "MAGEIA REALMS", font=f_title)
    d.text(
        (tb[2] + 22, 34),
        "M5 REFERENCE-FIRST UI CONCEPTS  ·  ECONOMYDOCKVIEW & RUNEFORGEMODAL  ·  OBSIDIAN + CELESTIAL GOLD",
        font=font_hud(13),
        fill=(172, 184, 202, 240),
    )
    d.line([(44, 74), (1556, 74)], fill=(224, 186, 102, 85), width=1)

    draw_variant_a(canvas)
    draw_variant_b(canvas)
    draw_variant_c(canvas)

    d.line([(44, 850), (1556, 850)], fill=(224, 186, 102, 70), width=1)
    d.text(
        (44, 862),
        "SELECTED: VARIANT A   ·   PALETTE: #0B0E15 / #141924 / #202738 / #E0BA66 / #846630 / #7EE8FA   ·   UICORNER(0, 5..8)   ·   100% NATIVE LUAU",
        font=font_hud(12),
        fill=GOLD,
    )
    os.makedirs(os.path.dirname(OUT_PNG), exist_ok=True)
    canvas.save(OUT_PNG, "PNG")
    print(f"[OK] Saved concept sheet -> {OUT_PNG} ({canvas.size[0]}x{canvas.size[1]})")


if __name__ == "__main__":
    main()
