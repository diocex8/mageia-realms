"""
Mageia Realms M7 Fase 3 — Procedural Layered VFX Texture Pipeline (7VQpF5ERE0M / Photocraft pattern).
Generates:
  - 8 crisp 1024x1024 RGBA 4x4 Flipbooks (256x256/cell, strict radial alpha=0 border fade — zero white quads)
  - 4 tileable 512x512 RGBA UV-Scrolling textures for ForceField meshes, Beams & Trails
  - 1 dark-backed visual audit contact sheet (`contact_sheet_f3.png`) inspected via read_file before upload
"""

from __future__ import annotations

import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
FLIP_DIR = os.path.join(REPO, "assets_src", "exports", "flipbooks")
UV_DIR = os.path.join(REPO, "assets_src", "exports", "vfx_textures")
os.makedirs(FLIP_DIR, exist_ok=True)
os.makedirs(UV_DIR, exist_ok=True)

CELL = 256
GRID = 4
FLIP_SIZE = CELL * GRID  # 1024
UV_SIZE = 512

_lin = np.linspace(-1.0, 1.0, CELL, dtype=np.float32)
XX, YY = np.meshgrid(_lin, _lin)
RR = np.sqrt(XX * XX + YY * YY)
AA = np.arctan2(YY, XX)
# Strict soft border mask guaranteeing alpha == 0 on outer 10 px of every cell
BORDER_MASK = np.clip((0.92 - np.maximum(np.abs(XX), np.abs(YY))) / 0.14, 0.0, 1.0)
RADIAL_MASK = np.clip((0.95 - RR) / 0.18, 0.0, 1.0) * BORDER_MASK


def _fbm(x: np.ndarray, y: np.ndarray, seed: float = 0.0, octaves: int = 5) -> np.ndarray:
    v = np.zeros_like(x, dtype=np.float32)
    amp, freq = 0.55, 2.2
    for i in range(octaves):
        p = seed * 1.9 + i * 2.41
        n = np.sin(x * freq + p) * np.cos(y * freq - p * 0.67)
        n += 0.55 * np.sin((x * 0.72 - y * 0.69) * freq * 1.38 + p * 1.31)
        v += n * amp
        freq *= 2.04
        amp *= 0.48
    return v


def _tile_fbm(u: np.ndarray, v: np.ndarray, seed: float = 0.0) -> np.ndarray:
    """Periodic noise seamlessly tileable across u,v in [0, 1]."""
    out = np.zeros_like(u, dtype=np.float32)
    amp = 0.52
    for k, (fu, fv) in enumerate([(2, 2), (4, 3), (7, 5), (11, 8), (16, 13)]):
        p = seed * 1.7 + k * 1.91
        a = u * math.tau * fu + p
        b = v * math.tau * fv - p * 0.6
        out += (np.sin(a) * np.cos(b) + 0.5 * np.sin(a + b * 0.8 + k)) * amp
        amp *= 0.52
    return out


def _ramp(val: np.ndarray, stops: list[tuple[float, tuple[int, int, int]]]) -> np.ndarray:
    v = np.clip(val, 0.0, 1.0)
    rgb = np.zeros(v.shape + (3,), dtype=np.float32)
    for i in range(len(stops) - 1):
        p0, c0 = stops[i]
        p1, c1 = stops[i + 1]
        m = (v >= p0) & (v <= p1) if i < len(stops) - 2 else (v >= p0)
        if np.any(m):
            t = np.clip((v[m] - p0) / max(p1 - p0, 1e-5), 0.0, 1.0)[:, None]
            rgb[m] = np.array(c0, np.float32) * (1.0 - t) + np.array(c1, np.float32) * t
    return np.clip(rgb, 0, 255).astype(np.uint8)


def _rgba(rgb: np.ndarray, alpha: np.ndarray) -> Image.Image:
    a = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    arr = np.dstack([rgb, a])
    return Image.fromarray(arr, mode="RGBA")


def _env(t: float) -> float:
    return (0.55 + 0.45 * (t / 0.14)) if t < 0.14 else (max(0.0, 1.0 - (t - 0.14) / 0.86) ** 1.18)


def _flame_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    rad = 0.20 + 0.68 * (t ** 0.58)
    n = _fbm(XX * 2.4 - t * 1.1, YY * 2.4 + t * 1.8, seed=1.1 + t * 2.8)
    tongues = 0.16 * np.sin(AA * 7.0 + n * 3.1) + 0.09 * np.cos(AA * 12.0 - t * 7.0)
    dist = RR - (rad + tongues)
    body = np.clip(-dist / 0.20, 0.0, 1.0)
    hollow = np.clip((RR - rad * max(0.0, (t - 0.30) * 1.28)) / 0.20, 0.0, 1.0)
    core = np.clip(1.0 - RR / max(rad * 0.58, 0.08), 0.0, 1.0) * (1.0 - t * 0.55)
    alpha = np.clip((body * hollow + core * 0.85) * env * RADIAL_MASK, 0.0, 1.0)
    heat = np.clip(core * 0.95 + body * 0.62 + n * 0.22 - t * 0.28, 0.0, 1.0)
    rgb = _ramp(heat, [(0.0, (90, 18, 6)), (0.35, (235, 72, 16)), (0.72, (255, 195, 58)), (1.0, (255, 252, 232))])
    return _rgba(rgb, alpha)


def _puff_cloud(t: float, seed: int, puffs: int, soft: float, base_alpha: float, ramp_stops):
    rng = np.random.default_rng(seed)
    field = np.zeros((CELL, CELL), dtype=np.float32)
    env = (0.45 + 0.55 * (t / 0.20)) if t < 0.20 else (max(0.0, 1.0 - (t - 0.20) / 0.80) ** 1.15)
    for _ in range(puffs):
        ang = float(rng.uniform(0.0, math.tau))
        dist = float(rng.uniform(0.06, 0.42)) * (0.45 + 0.75 * (t ** 0.55))
        cx, cy = math.cos(ang) * dist, math.sin(ang) * dist
        rad = float(rng.uniform(0.20, 0.36)) * (0.75 + 0.55 * (t ** 0.6))
        d2 = (XX - cx) ** 2 + (YY - cy) ** 2
        blob = np.exp(-d2 / max(rad * rad * soft, 1e-4))
        field = np.maximum(field, blob * float(rng.uniform(0.75, 1.05)))
    # Slight smooth directional swirl shading (no plaid grid!)
    shade = np.clip(0.50 + field * 0.45 - YY * 0.22 - t * 0.14, 0.0, 1.0)
    alpha = np.clip((field - 0.16) / 0.52, 0.0, 1.0) * env * base_alpha * RADIAL_MASK
    rgb = _ramp(shade, ramp_stops)
    return _rgba(rgb, alpha)


def _smoke_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    return _puff_cloud(
        t, seed=401, puffs=14, soft=0.95, base_alpha=0.88,
        ramp_stops=[(0.0, (52, 56, 68)), (0.5, (132, 138, 154)), (1.0, (226, 232, 244))],
    )


def _lightning_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    img = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    rng = np.random.default_rng(700 + idx * 31)
    bolts = 5 if t < 0.55 else 3
    for b in range(bolts):
        ang = (b / bolts) * math.tau + float(rng.uniform(-0.35, 0.35)) + t * 1.2
        r_max = (0.52 + 0.36 * (1.0 - t * 0.2)) * (CELL * 0.45)
        pts = [(CELL / 2, CELL / 2)]
        steps = 8
        for s in range(1, steps + 1):
            frac = s / steps
            jit = float(rng.uniform(-22, 22)) * (1.0 - 0.35 * frac)
            cx = CELL / 2 + math.cos(ang) * r_max * frac - math.sin(ang) * jit
            cy = CELL / 2 + math.sin(ang) * r_max * frac + math.cos(ang) * jit
            pts.append((cx, cy))
        draw.line(pts, fill=(130, 215, 255, int(190 * env)), width=9)
        draw.line(pts, fill=(245, 252, 255, int(255 * env)), width=3)
    glow = img.filter(ImageFilter.GaussianBlur(5))
    comp = Image.alpha_composite(glow, img)
    arr = np.array(comp, dtype=np.float32)
    arr[:, :, 3] *= RADIAL_MASK
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def _water_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    rad = 0.16 + 0.68 * (t ** 0.62)
    n = _fbm(XX * 2.8, YY * 2.8 - t * 1.8, seed=9.4 + t * 2.2)
    ring = np.exp(-((RR - rad) / 0.16) ** 2) * (0.75 + 0.45 * np.sin(AA * 9.0 + n * 3.5))
    droplets = np.clip(n - (0.38 - 0.16 * (1.0 - t)), 0.0, 1.0) * np.clip(1.0 - np.abs(RR - rad * 1.05) / 0.28, 0.0, 1.0)
    alpha = np.clip((ring * 0.92 + droplets * 1.4) * env * RADIAL_MASK, 0.0, 1.0)
    foam = np.clip(ring * 0.8 + droplets * 1.1, 0.0, 1.0)
    rgb = _ramp(foam, [(0.0, (24, 108, 198)), (0.5, (92, 206, 255)), (1.0, (240, 252, 255))])
    return _rgba(rgb, alpha)


def _wind_slash_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    # Crisp anime crescent sweeping counter-clockwise
    a_shift = (AA - (t * 2.4 - 1.2) + math.pi) % math.tau - math.pi
    arc_len = 1.65 - 0.45 * t
    arc_mask = np.clip(1.0 - np.abs(a_shift) / arc_len, 0.0, 1.0) ** 0.65
    rad = 0.50 + 0.28 * (t ** 0.55)
    thick = 0.14 * (1.0 - 0.42 * t)
    band = np.exp(-((RR - rad) / max(thick, 0.04)) ** 2)
    streaks = 0.7 + 0.3 * np.sin(a_shift * 14.0 - RR * 26.0 + t * 8.0)
    alpha = np.clip(arc_mask * band * streaks * env * 1.25 * RADIAL_MASK, 0.0, 1.0)
    rgb = _ramp(band * arc_mask * 1.15, [(0.0, (125, 228, 198)), (0.55, (215, 255, 240)), (1.0, (255, 255, 255))])
    return _rgba(rgb, alpha)


def _ice_shatter_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    img = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    rng = np.random.default_rng(1300)
    # 10 sharp crystalline shards bursting outward with rotation
    for s in range(10):
        ang = (s / 10) * math.tau + float(rng.uniform(-0.18, 0.18))
        spd = float(rng.uniform(0.65, 1.05))
        dist = (10 + 82 * (t ** 0.62) * spd)
        sz = float(rng.uniform(14, 26)) * (1.0 - 0.45 * t)
        cx = CELL / 2 + math.cos(ang) * dist
        cy = CELL / 2 + math.sin(ang) * dist
        rot = ang + t * float(rng.uniform(-1.8, 1.8))
        pts = [
            (cx + math.cos(rot) * sz, cy + math.sin(rot) * sz),
            (cx + math.cos(rot + 1.9) * sz * 0.42, cy + math.sin(rot + 1.9) * sz * 0.42),
            (cx - math.cos(rot) * sz * 0.85, cy - math.sin(rot) * sz * 0.85),
            (cx + math.cos(rot - 1.9) * sz * 0.42, cy + math.sin(rot - 1.9) * sz * 0.42),
        ]
        draw.polygon(pts, fill=(175, 232, 255, int(235 * env)), outline=(255, 255, 255, int(255 * env)))
    arr = np.array(img, dtype=np.float32)
    arr[:, :, 3] *= RADIAL_MASK
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def _mist_cloud_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    return _puff_cloud(
        t, seed=809, puffs=16, soft=1.35, base_alpha=0.74,
        ramp_stops=[(0.0, (118, 142, 174)), (0.55, (192, 212, 236)), (1.0, (244, 250, 255))],
    )


def _arcane_impact_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    rad = 0.14 + 0.72 * (t ** 0.52)
    ring = np.exp(-((RR - rad) / (0.10 + 0.05 * t)) ** 2)
    star = np.clip(np.abs(np.cos(AA * 4.0)), 0.0, 1.0) ** 6.0 * np.exp(-RR * (2.6 + 2.8 * t))
    core = np.exp(-(RR / max(0.28 * (1.0 - t * 0.68), 0.05)) ** 2)
    alpha = np.clip((ring * 0.95 + star * 0.85 + core * 1.15) * env * RADIAL_MASK, 0.0, 1.0)
    energy = np.clip(core + star * 0.8 + ring * 0.65, 0.0, 1.0)
    rgb = _ramp(energy, [(0.0, (120, 185, 255)), (0.5, (235, 220, 170)), (1.0, (255, 255, 255))])
    return _rgba(rgb, alpha)


def build_flipbook(name: str, fn) -> str:
    sheet = Image.new("RGBA", (FLIP_SIZE, FLIP_SIZE), (0, 0, 0, 0))
    for i in range(16):
        r, c = divmod(i, GRID)
        sheet.paste(fn(i), (c * CELL, r * CELL))
    path = os.path.join(FLIP_DIR, f"{name}.png")
    sheet.save(path, "PNG")
    return path


def build_uv_textures() -> list[tuple[str, str]]:
    lin = np.linspace(0.0, 1.0, UV_SIZE, endpoint=False, dtype=np.float32)
    u, v = np.meshgrid(lin, lin)
    results = []

    # 1. EnergyFlow_UV (seamless glowing directional streaks for ForceField cones/pillars/rings)
    n1 = _tile_fbm(u, v, seed=1.5)
    n2 = _tile_fbm(u * 2.0 % 1.0, v, seed=5.3)
    bands = 0.5 + 0.5 * np.sin((v * 5.0 + n1 * 0.85) * math.tau)
    fine = 0.5 + 0.5 * np.sin((u * 8.0 + v * 3.0 + n2 * 0.6) * math.tau)
    alpha = np.clip((bands ** 1.7) * 0.78 + (fine ** 2.6) * 0.42, 0.0, 1.0)
    rgb = np.full(u.shape + (3,), 255, dtype=np.uint8)
    p = os.path.join(UV_DIR, "EnergyFlow_UV.png")
    _rgba(rgb, alpha).save(p, "PNG")
    results.append(("EnergyFlow_UV", p))

    # 2. AnimeSlash_UV (sleek razor arc along U with smooth leading highlight & tapered wispy tail)
    lead = np.exp(-((v - 0.76) / 0.075) ** 2) * 1.25
    sub_edge = np.exp(-((v - 0.52) / 0.14) ** 2) * (0.55 + 0.45 * np.sin(u * math.tau * 3.0))
    tail_glow = np.exp(-((v - 0.34) / 0.24) ** 2) * 0.48
    arc_taper = np.sin(u * math.pi) ** 0.78
    speed_lines = 0.72 + 0.28 * np.sin(v * math.tau * 8.0 + u * math.tau * 2.0)
    a2 = np.clip((lead + sub_edge * 0.78 + tail_glow * 0.55) * arc_taper * speed_lines, 0.0, 1.0)
    p2 = os.path.join(UV_DIR, "AnimeSlash_UV.png")
    _rgba(rgb, a2).save(p2, "PNG")
    results.append(("AnimeSlash_UV", p2))

    # 3. BeamCore_UV (blazing horizontal energy core for Beams & Trails)
    cy = np.abs(v - 0.5) * 2.0
    core = np.exp(-(cy / 0.22) ** 2)
    halo = np.exp(-(cy / 0.62) ** 2) * 0.62
    ripple = 0.80 + 0.20 * np.sin((u * 6.0 + _tile_fbm(u, v, 8.1) * 0.7) * math.tau)
    a3 = np.clip((core + halo) * ripple, 0.0, 1.0)
    p3 = os.path.join(UV_DIR, "BeamCore_UV.png")
    _rgba(rgb, a3).save(p3, "PNG")
    results.append(("BeamCore_UV", p3))

    # 4. RunicShield_UV (true hexagonal honeycomb wireframe SDF + luminous rim & concentric arcane ring)
    scale = 7.2
    px, py = u * scale, v * scale
    r_x, r_y = 1.0, 1.7320508
    gx = (px % r_x) - 0.5 * r_x
    gy = (py % r_y) - 0.5 * r_y
    hx = ((px + 0.5 * r_x) % r_x) - 0.5 * r_x
    hy = ((py + 0.5 * r_y) % r_y) - 0.5 * r_y
    use_a = (gx * gx + gy * gy) < (hx * hx + hy * hy)
    ax = np.abs(np.where(use_a, gx, hx))
    ay = np.abs(np.where(use_a, gy, hy))
    hex_dist = np.maximum(ax * 0.8660254 + ay * 0.5, ay)
    wire = np.exp(-((hex_dist - 0.48) / 0.042) ** 2)
    dr = np.sqrt((u - 0.5) ** 2 + (v - 0.5) ** 2)
    rim = np.exp(-((dr - 0.46) / 0.055) ** 2) * 1.15
    inner_ring = np.exp(-((dr - 0.26) / 0.018) ** 2) * 0.92
    a4 = np.clip(wire * 0.82 + rim + inner_ring + 0.08, 0.0, 1.0)
    p4 = os.path.join(UV_DIR, "RunicShield_UV.png")
    _rgba(rgb, a4).save(p4, "PNG")
    results.append(("RunicShield_UV", p4))
    return results


def build_contact_sheet(flip_paths: list[tuple[str, str]], uv_paths: list[tuple[str, str]]) -> str:
    cols, tw, th = 4, 240, 240
    rows = 3
    canvas = Image.new("RGB", (cols * tw, rows * (th + 24)), (20, 24, 34))
    draw = ImageDraw.Draw(canvas)
    items = flip_paths + uv_paths
    for idx, (label, path) in enumerate(items):
        r, c = divmod(idx, cols)
        x, y = c * tw, r * (th + 24)
        im = Image.open(path).convert("RGBA").resize((tw - 10, th - 10), Image.Resampling.LANCZOS)
        # Checker-tinted dark background behind transparent image
        bg = Image.new("RGBA", im.size, (28, 33, 46, 255))
        comp = Image.alpha_composite(bg, im).convert("RGB")
        canvas.paste(comp, (x + 5, y + 20))
        draw.rectangle([x + 4, y + 19, x + tw - 5, y + th + 10], outline=(80, 95, 120), width=1)
        draw.text((x + 8, y + 4), label, fill=(240, 210, 120))
    out = os.path.join(UV_DIR, "contact_sheet_f3.png")
    canvas.save(out, "PNG")
    return out


def main() -> None:
    specs = [
        ("FlameBurst_4x4", _flame_frame),
        ("SmokePuff_4x4", _smoke_frame),
        ("LightningArc_4x4", _lightning_frame),
        ("WaterSplash_4x4", _water_frame),
        ("WindSlash_4x4", _wind_slash_frame),
        ("IceShatter_4x4", _ice_shatter_frame),
        ("MistCloud_4x4", _mist_cloud_frame),
        ("ArcaneImpact_4x4", _arcane_impact_frame),
    ]
    flip_paths = [(name, build_flipbook(name, fn)) for name, fn in specs]
    uv_paths = build_uv_textures()
    sheet = build_contact_sheet(flip_paths, uv_paths)
    print(f"OK generated {len(flip_paths)} flipbooks + {len(uv_paths)} UV textures")
    print(f"CONTACT SHEET: {sheet}")


if __name__ == "__main__":
    main()
