"""
Technical post-processing & 1024x1024 Arena Trim Sheet generator (PIL + NumPy).
1. Builds assets_src/exports/arena/arena_trim_sheet_1024.png (8 PBR-styled material tiles).
2. Extracts crisp 512x512 RGBA transparent PNGs (flood-fill chroma-key + despill + center-pad)
   for the 3 Paso 2A Style Lock samples in assets_src/exports/style_lock_v3/.
"""

import os
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
TRIM_OUT = os.path.join(REPO, "assets_src", "exports", "arena", "arena_trim_sheet_1024.png")
STYLE_OUT = os.path.join(REPO, "assets_src", "exports", "style_lock_v3")
BRAIN = r"C:\Users\USER\.gemini\antigravity\brain\a968463d-4c41-47fb-a324-b5a27d281ad5"

STYLE_SOURCES = {
    "Fire_1.png": os.path.join(BRAIN, "fire_1_raw_1797913068389.jpg"),
    "Element_Fire.png": os.path.join(BRAIN, "element_fire_raw_1797913095448.jpg"),
    "Currency_Essences.png": os.path.join(BRAIN, "currency_essences_raw_1797913112202.jpg"),
}


def _hex(h: str):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def generate_trim_sheet():
    os.makedirs(os.path.dirname(TRIM_OUT), exist_ok=True)
    W, H = 1024, 1024
    rng = np.random.default_rng(42)
    arr = np.zeros((H, W, 3), dtype=np.float32)

    # Tile grid: 2 cols x 4 rows, each 512x256
    tiles = [
        # (col, row, base_hex, hi_hex, lo_hex, kind)
        (0, 0, "#171E2C", "#242E42", "#0D111A", "stone"),     # obsidian_stone
        (1, 0, "#242E42", "#34415A", "#151B28", "stone"),     # arcane_slate
        (0, 1, "#0E131D", "#1A2233", "#07090F", "brushed"),   # deep_obsidian
        (1, 1, "#192233", "#2A364E", "#0E131D", "runic"),     # rune_slate
        (0, 2, "#D8B058", "#F4D996", "#846630", "gold"),      # celestial_gold
        (1, 2, "#7C5F2C", "#A88444", "#4A3616", "gold"),      # antique_bronze
        (0, 3, "#5EDAF4", "#D2FAFF", "#1A6EA8", "crystal"),   # runic_crystal
        (1, 3, "#F0B85A", "#FFEAB2", "#9A5B18", "crystal"),   # warm_amber
    ]

    for col, row, base_h, hi_h, lo_h, kind in tiles:
        x0, x1 = col * 512, (col + 1) * 512
        y0, y1 = row * 256, (row + 1) * 256
        base = np.array(_hex(base_h), dtype=np.float32)
        hi = np.array(_hex(hi_h), dtype=np.float32)
        lo = np.array(_hex(lo_h), dtype=np.float32)

        yy = np.linspace(0.0, 1.0, 256)[:, None, None]
        xx = np.linspace(0.0, 1.0, 512)[None, :, None]

        # Vertical light gradient + fine procedural grain
        grad = (1.0 - yy) * hi * 0.35 + base * 0.65
        grad = grad * (1.0 - yy * 0.25) + lo * (yy * 0.25)
        noise = rng.normal(0.0, 4.5, size=(256, 512, 1))
        tile = np.clip(grad + noise, 0, 255)

        if kind == "stone":
            # Subtle masonry chisel seams + bevel highlight
            for sy in (64, 128, 192):
                tile[sy - 2:sy + 2, :, :] = lo * 0.75
                tile[sy + 2:sy + 4, :, :] = hi * 0.95
            for r_idx, sy in enumerate((0, 64, 128, 192)):
                offset = 64 if r_idx % 2 else 0
                for sx in range(offset, 512, 128):
                    tile[sy:sy + 64, max(0, sx - 1):min(512, sx + 2), :] = lo * 0.8
        elif kind == "brushed":
            # Subtle vertical metallic streaks
            streak = rng.normal(0.0, 6.0, size=(1, 512, 1))
            tile = np.clip(tile + streak, 0, 255)
        elif kind == "gold":
            # Brushed horizontal metallic sheen + chamfer edge bands
            sheen = np.sin(yy * np.pi) * 28.0
            streak = rng.normal(0.0, 5.0, size=(256, 1, 1))
            tile = np.clip(tile + sheen + streak, 0, 255)
            tile[0:10, :, :] = hi
            tile[246:256, :, :] = lo
        elif kind == "crystal":
            # Diagonal faceted crystal highlights
            diag = np.abs(np.sin((xx * 3.0 + yy * 2.2) * np.pi))
            tile = np.clip(lo * 0.35 + base * 0.45 + hi * (0.35 * diag), 0, 255)

        arr[y0:y1, x0:x1, :] = tile

    img = Image.fromarray(arr.astype(np.uint8), mode="RGB")
    draw = ImageDraw.Draw(img)

    # Add geometric gold magitec filigree trim lines to rune_slate tile (col=1, row=1 -> x=512..1024, y=256..512)
    gold = _hex("#E0BA66")
    gold_dk = _hex("#846630")
    cyan = _hex("#7EE8FA")
    draw.rectangle([520, 286, 1016, 294], fill=gold)
    draw.rectangle([520, 474, 1016, 482], fill=gold)
    draw.rectangle([520, 298, 1016, 302], fill=gold_dk)
    draw.rectangle([520, 466, 1016, 470], fill=gold_dk)
    for gx in range(548, 996, 64):
        # Engraved arcane geometric frame motif
        draw.polygon([(gx, 340), (gx + 22, 384), (gx, 428), (gx - 22, 384)], outline=gold, width=3)
        draw.line([(gx - 12, 384), (gx + 12, 384)], fill=cyan, width=3)
        draw.line([(gx, 354), (gx, 414)], fill=gold_dk, width=2)

    img.save(TRIM_OUT, "PNG", optimize=True)
    print(f"Saved Trim Sheet: {TRIM_OUT} ({img.size}, {os.path.getsize(TRIM_OUT)} bytes)")


def extract_magenta_alpha(src_path: str, dst_path: str):
    """Flood-fill outer #FF00FF chroma key + magenta despill + crisp 512x512 centered RGBA."""
    im = Image.open(src_path).convert("RGB")
    data = np.array(im, dtype=np.float32)
    h, w, _ = data.shape
    r, g, b = data[:, :, 0], data[:, :, 1], data[:, :, 2]

    # Magenta chroma score: high R & B, low G
    magenta_score = np.minimum(r, b) - g

    # Flood-fill from all 4 border edges where pixel is clearly magenta
    bg_mask = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if magenta_score[y, x] > 45 and not bg_mask[y, x]:
                bg_mask[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if magenta_score[y, x] > 45 and not bg_mask[y, x]:
                bg_mask[y, x] = True
                q.append((y, x))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx]:
                if magenta_score[ny, nx] > 28:
                    bg_mask[ny, nx] = True
                    q.append((ny, nx))

    # Also catch enclosed magenta pockets with very strong chroma score (>110)
    bg_mask |= (magenta_score > 115) & (g < 85)

    # Soft alpha transition on 1-2px fringe around background mask
    fg = (~bg_mask).astype(np.uint8) * 255
    alpha_img = Image.fromarray(fg, mode="L").filter(ImageFilter.GaussianBlur(radius=0.8))
    alpha = np.array(alpha_img, dtype=np.float32)
    # Tighten crisp contour & kill weak magenta halo pixels
    fringe = (alpha > 0) & (alpha < 250) & (magenta_score > 18)
    alpha[fringe] = np.clip(alpha[fringe] * (1.0 - np.clip((magenta_score[fringe] - 18.0) / 80.0, 0.0, 1.0)), 0, 255)
    alpha[bg_mask] = 0.0

    # Despill residual magenta tint on semi-transparent boundary pixels
    edge_band = (alpha > 0) & (magenta_score > 8)
    if np.any(edge_band):
        avg_rb = np.minimum(r[edge_band], b[edge_band])
        excess = np.maximum(0.0, avg_rb - g[edge_band])
        data[edge_band, 0] = np.clip(r[edge_band] - excess * 0.55, 0, 255)
        data[edge_band, 2] = np.clip(b[edge_band] - excess * 0.55, 0, 255)

    rgba = np.dstack([data.astype(np.uint8), alpha.astype(np.uint8)])
    out_im = Image.fromarray(rgba, mode="RGBA")

    # Trim to non-transparent bounding box & center cleanly at 84% fill inside 512x512
    bbox = out_im.getbbox()
    if bbox:
        cropped = out_im.crop(bbox)
        cw, ch = cropped.size
        target = int(512 * 0.84)
        scale = min(target / cw, target / ch)
        nw, nh = max(1, int(round(cw * scale))), max(1, int(round(ch * scale)))
        resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        canvas.paste(resized, ((512 - nw) // 2, (512 - nh) // 2), resized)
    else:
        canvas = out_im.resize((512, 512), Image.Resampling.LANCZOS)

    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    canvas.save(dst_path, "PNG", optimize=True)
    print(f"Saved Style Lock PNG: {dst_path} ({canvas.size}, {os.path.getsize(dst_path)} bytes)")


def main():
    generate_trim_sheet()
    for out_name, src_path in STYLE_SOURCES.items():
        if os.path.isfile(src_path):
            extract_magenta_alpha(src_path, os.path.join(STYLE_OUT, out_name))
        else:
            print(f"MISSING source: {src_path}")


if __name__ == "__main__":
    main()
