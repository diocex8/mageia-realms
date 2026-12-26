"""
Mageia Realms M8 — 2 Ancestral Grimoire Textures (1024x1024 RGBA) + visual contact sheet:
  1. GrimoireCover_Ancestral.png      (obsidian-mahogany leather, gold filigree border, runic astrolabe)
  2. GrimoireParchment_Ancestral.png  (dark aged vellum, burned edges, subtle arcane geometry)
"""

from __future__ import annotations

import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
OUT_DIR = os.path.join(REPO, "assets_src", "exports", "ui")
os.makedirs(OUT_DIR, exist_ok=True)
SIZE = 1024


def _noise(w: int, h: int, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    base = rng.normal(0.0, 1.0, (h // 8, w // 8)).astype(np.float32)
    fine = rng.normal(0.0, 1.0, (h, w)).astype(np.float32)
    im = Image.fromarray(np.clip((base * 0.25 + 0.5) * 255, 0, 255).astype(np.uint8)).resize((w, h), Image.Resampling.BICUBIC)
    coarse = (np.array(im, dtype=np.float32) / 255.0 - 0.5) * 2.0
    return coarse * 0.72 + fine * 0.28


def _draw_astrolabe(draw: ImageDraw.ImageDraw, cx: int, cy: int, rad: int, gold: tuple[int, int, int, int]) -> None:
    for r, w in [(rad, 6), (int(rad * 0.84), 3), (int(rad * 0.62), 4), (int(rad * 0.34), 3)]:
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=gold, width=w)
    for k in range(12):
        a = (k / 12.0) * math.tau
        r0, r1 = int(rad * 0.62), int(rad * 0.84)
        draw.line([(cx + math.cos(a) * r0, cy + math.sin(a) * r0), (cx + math.cos(a) * r1, cy + math.sin(a) * r1)], fill=gold, width=3)
    for k in range(8):
        a = (k / 8.0) * math.tau
        pts = [
            (cx + math.cos(a) * rad * 0.56, cy + math.sin(a) * rad * 0.56),
            (cx + math.cos(a + math.pi / 4) * rad * 0.20, cy + math.sin(a + math.pi / 4) * rad * 0.20),
        ]
        draw.line(pts, fill=gold, width=2)
    # Central star sigil
    star = []
    for k in range(16):
        a = (k / 16.0) * math.tau - math.pi / 2
        rr = rad * (0.30 if k % 2 == 0 else 0.11)
        star.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    draw.polygon(star, outline=gold, fill=(gold[0], gold[1], gold[2], 70))


def build_cover() -> str:
    n = _noise(SIZE, SIZE, 41)
    lin = np.linspace(-1.0, 1.0, SIZE, dtype=np.float32)
    xx, yy = np.meshgrid(lin, lin)
    vig = np.clip(1.0 - (xx * xx + yy * yy) * 0.36, 0.42, 1.0)
    r = np.clip((38.0 + n * 10.0) * vig, 10, 82)
    g = np.clip((26.0 + n * 7.0) * vig, 8, 60)
    b = np.clip((30.0 + n * 8.0) * vig, 10, 68)
    img = Image.fromarray(np.dstack([r, g, b, np.full_like(r, 255)]).astype(np.uint8), mode="RGBA")
    draw = ImageDraw.Draw(img)
    gold = (224, 186, 102, 240)
    gold_dim = (146, 114, 54, 195)
    # Ornate borders
    draw.rectangle([28, 28, SIZE - 28, SIZE - 28], outline=gold, width=10)
    draw.rectangle([58, 58, SIZE - 58, SIZE - 58], outline=gold_dim, width=4)
    draw.rectangle([76, 76, SIZE - 76, SIZE - 76], outline=gold, width=3)
    # Corner filigree plates
    for sx in (0, 1):
        for sy in (0, 1):
            px = 28 if sx == 0 else SIZE - 210
            py = 28 if sy == 0 else SIZE - 210
            draw.rectangle([px, py, px + 182, py + 182], outline=gold, width=6)
            cx = px + 91
            cy = py + 91
            draw.ellipse([cx - 38, cy - 38, cx + 38, cy + 38], outline=gold_dim, width=4)
            draw.ellipse([cx - 12, cy - 12, cx + 12, cy + 12], fill=gold)
    _draw_astrolabe(draw, SIZE // 2, SIZE // 2, 290, gold)
    out = os.path.join(OUT_DIR, "GrimoireCover_Ancestral.png")
    img.save(out, "PNG")
    return out


def build_parchment() -> str:
    n = _noise(SIZE, SIZE, 83)
    n2 = _noise(SIZE, SIZE, 107)
    lin = np.linspace(-1.0, 1.0, SIZE, dtype=np.float32)
    xx, yy = np.meshgrid(lin, lin)
    edge = np.maximum(np.abs(xx), np.abs(yy))
    burn = np.clip(1.0 - np.clip((edge - 0.68) / 0.32, 0.0, 1.0) ** 1.6 * 0.58, 0.35, 1.0)
    r = np.clip((52.0 + n * 10.0 + n2 * 6.0) * burn, 14, 92)
    g = np.clip((43.0 + n * 8.0 + n2 * 5.0) * burn, 12, 76)
    b = np.clip((33.0 + n * 6.0 + n2 * 4.0) * burn, 10, 60)
    img = Image.fromarray(np.dstack([r, g, b, np.full_like(r, 255)]).astype(np.uint8), mode="RGBA")
    overlay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    gold = (214, 178, 98, 120)
    gold_soft = (182, 148, 82, 62)
    draw.rectangle([42, 42, SIZE - 42, SIZE - 42], outline=gold, width=4)
    draw.rectangle([62, 62, SIZE - 62, SIZE - 62], outline=gold_soft, width=2)
    # Subtle arcane ruled lines
    for y in range(140, SIZE - 120, 64):
        draw.line([(92, y), (SIZE - 92, y)], fill=(182, 152, 92, 26), width=1)
    # Faint watermark compass
    _draw_astrolabe(draw, SIZE // 2, SIZE // 2, 260, (214, 178, 98, 46))
    # Corner diamond flourishes
    for cx, cy in [(62, 62), (SIZE - 62, 62), (62, SIZE - 62), (SIZE - 62, SIZE - 62)]:
        draw.polygon([(cx, cy - 16), (cx + 16, cy), (cx, cy + 16), (cx - 16, cy)], fill=gold)
    comp = Image.alpha_composite(img, overlay.filter(ImageFilter.GaussianBlur(0.4)))
    out = os.path.join(OUT_DIR, "GrimoireParchment_Ancestral.png")
    comp.save(out, "PNG")
    return out


def main() -> None:
    p1 = build_cover()
    p2 = build_parchment()
    sheet = Image.new("RGB", (1040, 560), (14, 17, 24))
    draw = ImageDraw.Draw(sheet)
    for idx, (lbl, path) in enumerate([("GrimoireCover_Ancestral", p1), ("GrimoireParchment_Ancestral", p2)]):
        im = Image.open(path).convert("RGB").resize((500, 500), Image.Resampling.LANCZOS)
        x = 12 + idx * 516
        sheet.paste(im, (x, 42))
        draw.text((x + 6, 14), lbl, fill=(238, 198, 112))
    out = os.path.join(OUT_DIR, "contact_sheet_m8_grimoire.png")
    sheet.save(out, "PNG")
    print(f"OK cover={p1}")
    print(f"OK parchment={p2}")
    print(f"CONTACT SHEET: {out}")


if __name__ == "__main__":
    main()
