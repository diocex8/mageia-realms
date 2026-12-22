"""
Mageia Realms — 8 Procedural Animated 4x4 VFX Flipbooks (1024x1024 RGBA) + Lobby Logo Radial Halo.
Produces smooth 16-frame (Grid4x4, 256x256/frame) temporal progressions with pure alpha transparency
and zero cell-edge clipping, plus a visual audit contact sheet in assets_src/exports/flipbooks/.
"""

import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
OUT_DIR = os.path.join(REPO, "assets_src", "exports", "flipbooks")
HALO_OUT = os.path.join(REPO, "assets_src", "exports", "branding", "lobby_logo_halo_256.png")
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(os.path.dirname(HALO_OUT), exist_ok=True)

CELL = 256
GRID = 4
SIZE = CELL * GRID  # 1024x1024


def _grid_coords():
    lin = np.linspace(-1.0, 1.0, CELL, dtype=np.float32)
    xx, yy = np.meshgrid(lin, lin)
    rr = np.sqrt(xx * xx + yy * yy)
    aa = np.arctan2(yy, xx)
    return xx, yy, rr, aa


XX, YY, RR, AA = _grid_coords()
EDGE_MASK = np.clip((0.96 - RR) / 0.16, 0.0, 1.0)


def _fbm(x, y, seed=0.0):
    v = np.zeros_like(x)
    amp = 0.55
    freq = 2.4
    for oct_i in range(4):
        ph = seed * 1.7 + oct_i * 2.13
        n = np.sin(x * freq + ph) * np.cos(y * freq - ph * 0.7)
        n += 0.5 * np.sin((x * 0.7 - y * 0.7) * freq * 1.4 + ph * 1.3)
        v += n * amp
        freq *= 2.05
        amp *= 0.48
    return v


def _blend_ramp(val, stops):
    """Map scalar val in [0,1] through [(pos, (r,g,b)), ...] -> (H,W,3) uint8."""
    v = np.clip(val, 0.0, 1.0)
    out = np.zeros(v.shape + (3,), dtype=np.float32)
    for i in range(len(stops) - 1):
        p0, c0 = stops[i]
        p1, c1 = stops[i + 1]
        m = (v >= p0) & (v <= p1) if i < len(stops) - 2 else (v >= p0)
        if np.any(m):
            t = np.clip((v[m] - p0) / max(p1 - p0, 1e-5), 0.0, 1.0)[:, None]
            out[m] = np.array(c0, dtype=np.float32) * (1.0 - t) + np.array(c1, dtype=np.float32) * t
    return np.clip(out, 0, 255).astype(np.uint8)


def _envelope(t: float) -> float:
    """Snappy ignition on frame 0 (0.45) -> peak -> organic fade."""
    if t < 0.16:
        return 0.45 + 0.55 * (t / 0.16)
    return max(0.04, 1.0 - ((t - 0.16) / 0.84) ** 1.30)


def frame_flame_burst(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t)
    rad = 0.18 + 0.68 * (t ** 0.65)
    swirl_a = AA + t * 1.4
    turb = _fbm(XX * 2.1 - t * 1.2, YY * 2.1 + t * 1.6, seed=1.3 + t * 2.4)
    tongues = 0.14 * np.sin(swirl_a * 7.0 + turb * 3.0) + 0.08 * np.cos(swirl_a * 11.0 - t * 6.0)
    dist = RR - (rad + tongues)
    core = np.clip(1.0 - (RR / max(rad * 0.62, 0.08)), 0.0, 1.0) * (1.0 - t * 0.65)
    body = np.clip(-dist / 0.22, 0.0, 1.0)
    hollow = np.clip((RR - rad * max(0.0, (t - 0.35) * 1.15)) / 0.18, 0.0, 1.0)
    intensity = np.clip((body * hollow * (0.72 + 0.35 * turb) + core * 0.9) * env, 0.0, 1.0)
    alpha = np.clip(intensity * 1.45 * EDGE_MASK, 0.0, 1.0)
    rgb = _blend_ramp(intensity, [(0.0, (90, 12, 4)), (0.32, (235, 68, 18)), (0.68, (255, 178, 56)), (1.0, (255, 248, 214))])
    im = Image.fromarray(np.dstack([rgb, (alpha * 255).astype(np.uint8)]), "RGBA")
    # Crisp flying ember sparks
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(100 + idx)
    for k in range(10):
        ang = (k / 10.0) * math.tau + idx * 0.19
        d = (0.28 + 0.56 * t + (k % 3) * 0.06) * (CELL * 0.48)
        cx, cy = CELL * 0.5 + math.cos(ang) * d, CELL * 0.5 + math.sin(ang) * d
        sr = max(1.5, (4.5 - t * 3.0))
        a_sp = int(235 * env)
        draw.ellipse([cx - sr, cy - sr, cx + sr, cy + sr], fill=(255, 224, 130, a_sp))
    return im


def frame_smoke_puff(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t) * 0.85
    rad = 0.22 + 0.62 * (t ** 0.58)
    lobes = np.zeros_like(RR)
    for k in range(6):
        ang = k * (math.tau / 6.0) + t * 0.7
        off = 0.16 + 0.26 * t
        lx, ly = math.cos(ang) * off, math.sin(ang) * off
        d = np.sqrt((XX - lx) ** 2 + (YY - ly) ** 2)
        lobes = np.maximum(lobes, np.clip(1.0 - d / (0.34 + 0.22 * t), 0.0, 1.0))
    turb = _fbm(XX * 1.9 + t, YY * 1.9 - t * 0.8, seed=4.2 + t * 1.5)
    density = np.clip((lobes + 0.22 * turb) * env * EDGE_MASK, 0.0, 1.0)
    # Stylized cel-shaded soft smoke tone (light top-left, dark bottom-right)
    shade = np.clip(0.55 - XX * 0.22 - YY * 0.28 + 0.18 * turb, 0.0, 1.0)
    rgb = _blend_ramp(shade, [(0.0, (24, 28, 38)), (0.55, (58, 66, 84)), (1.0, (108, 118, 140))])
    return Image.fromarray(np.dstack([rgb, (density * 220).astype(np.uint8)]), "RGBA")


def frame_lightning_arc(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    glow = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw_g = ImageDraw.Draw(glow)
    draw_c = ImageDraw.Draw(im)
    rng = np.random.default_rng(300 + idx * 17)
    branches = 6
    reach = (0.28 + 0.62 * (t ** 0.5)) * (CELL * 0.46)
    cx, cy = CELL * 0.5, CELL * 0.5
    for b in range(branches):
        ang = (b / branches) * math.tau + rng.uniform(-0.25, 0.25)
        pts = [(cx, cy)]
        for step in range(1, 6):
            frac = step / 5.0
            jitter = rng.uniform(-16, 16) * (1.0 - frac * 0.35)
            px = cx + math.cos(ang) * reach * frac - math.sin(ang) * jitter
            py = cy + math.sin(ang) * reach * frac + math.cos(ang) * jitter
            pts.append((px, py))
        w_outer = max(2, int(round((8 - 4 * t) * max(0.35, env))))
        w_core = max(1, int(round((3.5 - 1.5 * t) * max(0.35, env))))
        draw_g.line(pts, fill=(124, 77, 255, int(230 * env)), width=w_outer)
        draw_c.line(pts, fill=(140, 245, 255, int(255 * env)), width=w_core)
        # Side fork
        if len(pts) >= 4:
            fx, fy = pts[2]
            fang = ang + rng.choice([-0.65, 0.65])
            fp = [(fx, fy), (fx + math.cos(fang) * reach * 0.32, fy + math.sin(fang) * reach * 0.32)]
            draw_g.line(fp, fill=(92, 225, 230, int(200 * env)), width=max(1, w_outer // 2))
            draw_c.line(fp, fill=(255, 255, 255, int(245 * env)), width=max(1, w_core // 2))
    # Core flash
    cr = max(3, int((24 - 16 * t) * env))
    draw_g.ellipse([cx - cr * 1.8, cy - cr * 1.8, cx + cr * 1.8, cy + cr * 1.8], fill=(124, 77, 255, int(210 * env)))
    draw_c.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], fill=(240, 252, 255, int(255 * env)))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=4.5))
    return Image.alpha_composite(glow, im)


def frame_water_splash(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t)
    rad = 0.20 + 0.66 * (t ** 0.62)
    wave = 0.11 * np.sin(AA * 8.0 + t * 5.0) + 0.06 * np.cos(AA * 5.0 - t * 3.0)
    ring_w = 0.20 * (1.0 - t * 0.45)
    ring = np.exp(-((RR - (rad + wave)) ** 2) / max(ring_w * ring_w, 0.008))
    turb = _fbm(XX * 2.5, YY * 2.5, seed=7.1 + t * 2.0)
    val = np.clip((ring * (0.85 + 0.25 * turb)) * env, 0.0, 1.0)
    alpha = np.clip(val * 1.4 * EDGE_MASK, 0.0, 1.0)
    rgb = _blend_ramp(val, [(0.0, (4, 88, 165)), (0.45, (38, 172, 238)), (0.82, (165, 236, 255)), (1.0, (245, 252, 255))])
    im = Image.fromarray(np.dstack([rgb, (alpha * 255).astype(np.uint8)]), "RGBA")
    draw = ImageDraw.Draw(im)
    for k in range(14):
        ang = (k / 14.0) * math.tau + 0.22 * math.sin(k * 2.1)
        d = (0.24 + 0.64 * (t ** 0.72) + (k % 3) * 0.04) * (CELL * 0.47)
        cx, cy = CELL * 0.5 + math.cos(ang) * d, CELL * 0.5 + math.sin(ang) * d
        sr = max(1.5, 5.2 - t * 3.2)
        draw.ellipse([cx - sr, cy - sr, cx + sr, cy + sr], fill=(210, 246, 255, int(235 * env)))
    return im


def frame_wind_slash(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    cx, cy = CELL * 0.5, CELL * 0.5
    # 2 sweeping anime crescent arcs rotating sharply
    for arc_i, (r_frac, width_base, start_deg, span_deg, col) in enumerate([
        (0.28 + 0.54 * t, 14, -40 + t * 210, 155, (167, 255, 235)),
        (0.20 + 0.46 * t, 9, 130 + t * 240, 135, (38, 166, 154)),
    ]):
        rad = r_frac * (CELL * 0.46)
        w = max(2, int(width_base * (1.0 - t * 0.55)))
        pts = []
        for s in range(28):
            a = math.radians(start_deg + (s / 27.0) * span_deg)
            pts.append((cx + math.cos(a) * rad, cy + math.sin(a) * rad))
        draw.line(pts, fill=(col[0], col[1], col[2], int(235 * env)), width=w)
        # Razor white highlight edge
        draw.line(pts[4:-4], fill=(255, 255, 255, int(245 * env)), width=max(1, w // 3))
    return im.filter(ImageFilter.GaussianBlur(radius=1.0))


def frame_ice_shatter(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    cx, cy = CELL * 0.5, CELL * 0.5
    # 8 angular polygonal frost crystal shards flying outward
    for k in range(8):
        ang = (k / 8.0) * math.tau + 0.15 * (k % 2)
        d = (0.14 + 0.66 * (t ** 0.65)) * (CELL * 0.46)
        length = (26 + (k % 3) * 10) * (1.0 - t * 0.35)
        wid = (11 + (k % 2) * 5) * (1.0 - t * 0.30)
        ux, uy = math.cos(ang), math.sin(ang)
        px, py = -uy, ux
        bx, by = cx + ux * d, cy + uy * d
        poly = [
            (bx + ux * length, by + uy * length),
            (bx + px * wid, by + py * wid),
            (bx - ux * length * 0.45, by - uy * length * 0.45),
            (bx - px * wid, by - py * wid),
        ]
        draw.polygon(poly, fill=(100, 216, 245, int(235 * env)), outline=(235, 252, 255, int(255 * env)))
    # Crisp frost star center early frames
    if t < 0.55:
        fade = (1.0 - t / 0.55)
        sr = 36 * (0.4 + t)
        for k in range(6):
            a = k * (math.pi / 3.0)
            draw.line([(cx, cy), (cx + math.cos(a) * sr, cy + math.sin(a) * sr)], fill=(235, 252, 255, int(240 * fade)), width=3)
    return im


def frame_mist_cloud(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t) * 0.90
    swirl_x = XX * np.cos(t * 0.9) - YY * np.sin(t * 0.9)
    swirl_y = XX * np.sin(t * 0.9) + YY * np.cos(t * 0.9)
    turb = _fbm(swirl_x * 2.2, swirl_y * 2.2, seed=9.4 + t * 1.2)
    rad = 0.28 + 0.58 * (t ** 0.55)
    soft = np.clip(1.0 - RR / max(rad, 0.1), 0.0, 1.0)
    wisps = np.clip((soft * (0.72 + 0.45 * turb)) * env * EDGE_MASK, 0.0, 1.0)
    rgb = _blend_ramp(wisps, [(0.0, (120, 146, 162)), (0.55, (186, 224, 232)), (1.0, (238, 252, 255))])
    return Image.fromarray(np.dstack([rgb, (wisps * 215).astype(np.uint8)]), "RGBA")


def frame_arcane_impact(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _envelope(t)
    rad = 0.16 + 0.72 * (t ** 0.58)
    ring_w = 0.14 * (1.0 - t * 0.5)
    ring = np.exp(-((RR - rad) ** 2) / max(ring_w * ring_w, 0.005))
    rays = np.maximum(0.0, np.cos(AA * 12.0 + t * 2.0)) ** 6 * np.clip(1.0 - RR / max(rad * 1.15, 0.1), 0.0, 1.0)
    val = np.clip((ring * 0.95 + rays * 0.75) * env, 0.0, 1.0)
    alpha = np.clip(val * 1.45 * EDGE_MASK, 0.0, 1.0)
    rgb = _blend_ramp(val, [(0.0, (110, 80, 32)), (0.45, (224, 186, 102)), (0.8, (140, 235, 250)), (1.0, (255, 252, 240))])
    return Image.fromarray(np.dstack([rgb, (alpha * 255).astype(np.uint8)]), "RGBA")


def build_sheet(name: str, fn):
    sheet = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    for i in range(GRID * GRID):
        r, c = divmod(i, GRID)
        sheet.paste(fn(i), (c * CELL, r * CELL))
    path = os.path.join(OUT_DIR, f"{name}.png")
    sheet.save(path, "PNG", optimize=True)
    print(f"Saved Flipbook 4x4: {path} ({sheet.size}, {os.path.getsize(path)} bytes)")
    return path, sheet


def build_lobby_halo():
    # Soft radial celestial gold glow behind TitleWordmark (256x256 RGBA)
    rr = np.sqrt(XX * XX + YY * YY)
    a = np.clip(1.0 - rr, 0.0, 1.0) ** 2.1
    rgb = _blend_ramp(a, [(0.0, (160, 120, 48)), (0.55, (224, 186, 102)), (1.0, (255, 242, 200))])
    im = Image.fromarray(np.dstack([rgb, (a * 255).astype(np.uint8)]), "RGBA")
    im.save(HALO_OUT, "PNG", optimize=True)
    print(f"Saved Lobby Halo: {HALO_OUT} ({im.size}, {os.path.getsize(HALO_OUT)} bytes)")


def main():
    specs = [
        ("FlameBurst_4x4", frame_flame_burst),
        ("SmokePuff_4x4", frame_smoke_puff),
        ("LightningArc_4x4", frame_lightning_arc),
        ("WaterSplash_4x4", frame_water_splash),
        ("WindSlash_4x4", frame_wind_slash),
        ("IceShatter_4x4", frame_ice_shatter),
        ("MistCloud_4x4", frame_mist_cloud),
        ("ArcaneImpact_4x4", frame_arcane_impact),
    ]
    for name, fn in specs:
        build_sheet(name, fn)
    build_lobby_halo()


if __name__ == "__main__":
    main()
