"""
Mageia Realms M7 Fase 5B — 28 Per-Element Unique VFX Textures (7VQpF5ERE0M pattern).
Generates:
  - 1 primary 4x4 flipbook (1024x1024): StormVortex_4x4
  - 7 secondary sparks/debris 4x4 flipbooks (1024x1024):
      FireEmbers_4x4, WaterDroplets_4x4, WindFeathers_4x4, LightningSparks_4x4,
      IceCrystals_4x4, MistWisps_4x4, StormCrackles_4x4
  - 5 aftermath/vapor 4x4 flipbooks (1024x1024):
      WaterFoam_4x4, WindSwirl_4x4, LightningIon_4x4, IceFrostFog_4x4, StormNimbus_4x4
      (Fire keeps SmokePuff_4x4, Mist keeps MistCloud_4x4 exclusively.)
  - 7 seamless UV scrolling textures (512x512):
      FireMagma_UV, WaterTide_UV, WindGale_UV, LightningBolt_UV,
      IceCrystal_UV, MistVeil_UV, StormTempest_UV
  - 7 unique M1/melee slash arc textures (512x512):
      FireSlash_UV, WaterSlash_UV, WindSlash_UV, LightningSlash_UV,
      IceSlash_UV, MistSlash_UV, StormSlash_UV
  - 1 clean BeamCore_UV_v2 (512x512) replacing 108994304887768.
  - 2 dark-backed contact sheets for visual audit via read_file.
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

CELL, GRID = 256, 4
FLIP_SIZE = CELL * GRID  # 1024
UV_SIZE = 512

_lin = np.linspace(-1.0, 1.0, CELL, dtype=np.float32)
XX, YY = np.meshgrid(_lin, _lin)
RR = np.sqrt(XX * XX + YY * YY)
AA = np.arctan2(YY, XX)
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
    return Image.fromarray(np.dstack([rgb, a]), mode="RGBA")


def _env(t: float) -> float:
    return (0.52 + 0.48 * (t / 0.14)) if t < 0.14 else (max(0.0, 1.0 - (t - 0.14) / 0.86) ** 1.15)


def _mask_pil(img: Image.Image) -> Image.Image:
    arr = np.array(img, dtype=np.float32)
    arr[:, :, 3] *= RADIAL_MASK
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def _puff_cloud(t: float, seed: int, puffs: int, soft: float, base_alpha: float, stops, swirl: float = 0.0) -> Image.Image:
    rng = np.random.default_rng(seed)
    field = np.zeros((CELL, CELL), dtype=np.float32)
    env = (0.48 + 0.52 * (t / 0.18)) if t < 0.18 else (max(0.0, 1.0 - (t - 0.18) / 0.82) ** 1.12)
    for _ in range(puffs):
        ang = float(rng.uniform(0.0, math.tau)) + swirl * t
        dist = float(rng.uniform(0.06, 0.44)) * (0.45 + 0.72 * (t ** 0.55))
        cx, cy = math.cos(ang) * dist, math.sin(ang) * dist
        rad = float(rng.uniform(0.18, 0.34)) * (0.78 + 0.52 * (t ** 0.6))
        d2 = (XX - cx) ** 2 + (YY - cy) ** 2
        field = np.maximum(field, np.exp(-d2 / max(rad * rad * soft, 1e-4)) * float(rng.uniform(0.75, 1.05)))
    shade = np.clip(0.48 + field * 0.48 - YY * 0.2 - t * 0.12, 0.0, 1.0)
    alpha = np.clip((field - 0.17) / 0.50, 0.0, 1.0) * env * base_alpha * RADIAL_MASK
    return _rgba(_ramp(shade, stops), alpha)


# ---- 1. PRIMARY: StormVortex_4x4 ----
def _storm_vortex_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    swirl = np.sin(AA * 4.0 - RR * 9.5 + t * 10.5)
    swirl2 = np.cos(AA * 7.0 - RR * 14.0 + t * 13.0)
    rad = 0.22 + 0.64 * (t ** 0.56)
    band = np.exp(-((RR - rad) / 0.22) ** 2) * (0.68 + 0.35 * swirl + 0.18 * swirl2)
    core = np.exp(-(RR / max(0.28 * (1.0 - t * 0.52), 0.07)) ** 2)
    alpha = np.clip((band + core * 0.95) * env * RADIAL_MASK, 0.0, 1.0)
    energy = np.clip(core + band * 0.72 + swirl2 * 0.15, 0.0, 1.0)
    rgb = _ramp(energy, [(0.0, (64, 34, 128)), (0.4, (148, 102, 245)), (0.75, (215, 200, 255)), (1.0, (255, 255, 255))])
    im = _rgba(rgb, alpha)
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(9100 + idx * 17)
    for b in range(4):
        ang = (b / 4) * math.tau + t * 3.1
        pts = [(CELL / 2 + math.cos(ang) * 14, CELL / 2 + math.sin(ang) * 14)]
        for s in range(1, 6):
            frac = s / 5.0
            r = (22 + 86 * frac) * (0.6 + 0.4 * (1 - t * 0.3))
            jit = float(rng.uniform(-16, 16))
            pts.append((CELL / 2 + math.cos(ang + frac * 0.8) * r - math.sin(ang) * jit,
                        CELL / 2 + math.sin(ang + frac * 0.8) * r + math.cos(ang) * jit))
        draw.line(pts, fill=(240, 232, 255, int(235 * env)), width=3)
    return _mask_pil(im)


# ---- 2. SECONDARY SPARKS / DEBRIS (7/7 UNIQUE) ----
def _fire_embers_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2100)
    for s in range(14):
        ang = (s / 14) * math.tau + float(rng.uniform(-0.22, 0.22))
        spd = float(rng.uniform(0.55, 1.05))
        dist = 14 + 88 * (t ** 0.58) * spd
        drift_y = -24 * t * float(rng.uniform(0.5, 1.2))
        cx = CELL / 2 + math.cos(ang) * dist
        cy = CELL / 2 + math.sin(ang) * dist + drift_y
        ln = float(rng.uniform(10, 24)) * (1.0 - 0.35 * t)
        w = max(2, int(float(rng.uniform(4, 9)) * (1.0 - 0.45 * t)))
        tx, ty = cx - math.cos(ang) * ln, cy - math.sin(ang) * ln + 6 * t
        draw.line([(tx, ty), (cx, cy)], fill=(255, 108, 18, int(210 * env)), width=w + 3)
        draw.ellipse([cx - w, cy - w, cx + w, cy + w], fill=(255, 224, 110, int(255 * env)))
    return _mask_pil(Image.alpha_composite(im.filter(ImageFilter.GaussianBlur(2)), im))


def _water_droplets_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2200)
    for s in range(12):
        ang = (s / 12) * math.tau + float(rng.uniform(-0.2, 0.2))
        dist = 12 + 86 * (t ** 0.62) * float(rng.uniform(0.6, 1.0))
        arc_y = 26 * t * t
        cx = CELL / 2 + math.cos(ang) * dist
        cy = CELL / 2 + math.sin(ang) * dist + arc_y
        r = float(rng.uniform(6, 13)) * (1.0 - 0.38 * t)
        pts = [
            (cx - math.cos(ang) * r * 1.9, cy - math.sin(ang) * r * 1.9),
            (cx - math.sin(ang) * r * 0.78, cy + math.cos(ang) * r * 0.78),
            (cx + math.cos(ang) * r * 0.85, cy + math.sin(ang) * r * 0.85),
            (cx + math.sin(ang) * r * 0.78, cy - math.cos(ang) * r * 0.78),
        ]
        draw.polygon(pts, fill=(84, 204, 255, int(225 * env)))
        draw.ellipse([cx - r * 0.35, cy - r * 0.35, cx + r * 0.35, cy + r * 0.35], fill=(238, 252, 255, int(250 * env)))
    return _mask_pil(im)


def _wind_feathers_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2300)
    for s in range(10):
        ang = (s / 10) * math.tau + t * 2.2 + float(rng.uniform(-0.18, 0.18))
        r_mid = 22 + 74 * (t ** 0.55) * float(rng.uniform(0.65, 1.0))
        pts = []
        for k in range(7):
            a = ang + (k - 3) * 0.12
            rr = r_mid + math.sin(k * 0.9) * 8.0
            pts.append((CELL / 2 + math.cos(a) * rr, CELL / 2 + math.sin(a) * rr))
        draw.line(pts, fill=(132, 240, 202, int(205 * env)), width=max(2, int(7 * (1 - 0.35 * t))))
        draw.line(pts[1:-1], fill=(242, 255, 248, int(250 * env)), width=2)
    return _mask_pil(Image.alpha_composite(im.filter(ImageFilter.GaussianBlur(1.5)), im))


def _lightning_sparks_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2400 + idx * 23)
    for s in range(8):
        ang = (s / 8) * math.tau + float(rng.uniform(-0.3, 0.3))
        r0 = 16 + 34 * t
        r1 = r0 + float(rng.uniform(30, 58)) * (1.0 - 0.25 * t)
        pts = [(CELL / 2 + math.cos(ang) * r0, CELL / 2 + math.sin(ang) * r0)]
        for k in range(1, 5):
            fr = k / 4.0
            rr = r0 + (r1 - r0) * fr
            jit = float(rng.uniform(-14, 14))
            pts.append((CELL / 2 + math.cos(ang) * rr - math.sin(ang) * jit,
                        CELL / 2 + math.sin(ang) * rr + math.cos(ang) * jit))
        draw.line(pts, fill=(118, 198, 255, int(225 * env)), width=6)
        draw.line(pts, fill=(248, 252, 255, int(255 * env)), width=2)
    return _mask_pil(Image.alpha_composite(im.filter(ImageFilter.GaussianBlur(2.5)), im))


def _ice_crystals_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2500)
    for s in range(10):
        ang = (s / 10) * math.tau + float(rng.uniform(-0.2, 0.2))
        dist = 14 + 80 * (t ** 0.62) * float(rng.uniform(0.6, 1.0))
        cx, cy = CELL / 2 + math.cos(ang) * dist, CELL / 2 + math.sin(ang) * dist
        sz = float(rng.uniform(10, 19)) * (1.0 - 0.35 * t)
        rot = ang + t * float(rng.uniform(-2.0, 2.0))
        pts = [(cx + math.cos(rot + k * math.tau / 6) * sz * (1.0 if k % 2 == 0 else 0.45),
                cy + math.sin(rot + k * math.tau / 6) * sz * (1.0 if k % 2 == 0 else 0.45)) for k in range(6)]
        draw.polygon(pts, fill=(176, 232, 255, int(235 * env)), outline=(255, 255, 255, int(255 * env)))
    return _mask_pil(im)


def _mist_wisps_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2600)
    for s in range(7):
        ang = (s / 7) * math.tau + t * 1.1
        dist = 14 + 54 * (t ** 0.55)
        cx, cy = CELL / 2 + math.cos(ang) * dist, CELL / 2 + math.sin(ang) * dist
        r = float(rng.uniform(18, 30)) * (0.8 + 0.4 * t)
        draw.ellipse([cx - r, cy - r * 0.55, cx + r, cy + r * 0.55], fill=(214, 228, 248, int(145 * env)))
    return _mask_pil(im.filter(ImageFilter.GaussianBlur(7)))


def _storm_crackles_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(2700 + idx * 19)
    for s in range(7):
        ang = (s / 7) * math.tau + t * 2.5
        r0, r1 = 16 + 22 * t, 46 + 56 * (t ** 0.58)
        pts = [(CELL / 2 + math.cos(ang) * r0, CELL / 2 + math.sin(ang) * r0)]
        for k in range(1, 5):
            rr = r0 + (r1 - r0) * (k / 4.0)
            jit = float(rng.uniform(-16, 16))
            pts.append((CELL / 2 + math.cos(ang + 0.14 * k) * rr - math.sin(ang) * jit,
                        CELL / 2 + math.sin(ang + 0.14 * k) * rr + math.cos(ang) * jit))
        draw.line(pts, fill=(164, 118, 255, int(230 * env)), width=7)
        draw.line(pts, fill=(246, 240, 255, int(255 * env)), width=2)
    return _mask_pil(Image.alpha_composite(im.filter(ImageFilter.GaussianBlur(3)), im))


# ---- 3. VAPOR / AFTERMATH (5 NEW + SmokePuff_4x4 Fire + MistCloud_4x4 Mist) ----
def _water_foam_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    im = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(3100)
    for b in range(26):
        ang = float(rng.uniform(0, math.tau))
        r = (26 + 68 * (t ** 0.58)) * float(rng.uniform(0.75, 1.15))
        cx, cy = CELL / 2 + math.cos(ang) * r, CELL / 2 + math.sin(ang) * r
        sz = float(rng.uniform(8, 22)) * (0.7 + 0.5 * t)
        draw.ellipse([cx - sz, cy - sz, cx + sz, cy + sz], fill=(165, 228, 255, int(135 * env)), outline=(245, 252, 255, int(205 * env)))
    return _mask_pil(im.filter(ImageFilter.GaussianBlur(2.2)))


def _wind_swirl_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    spiral = (np.sin(AA * 3.0 - RR * 11.0 + t * 8.0) * 0.5 + 0.5) ** 1.6
    ring = np.exp(-((RR - (0.30 + 0.48 * t)) / 0.24) ** 2)
    alpha = np.clip(spiral * ring * 1.25 * env * 0.78 * RADIAL_MASK, 0.0, 1.0)
    rgb = _ramp(spiral * ring, [(0.0, (112, 212, 184)), (0.6, (206, 250, 234)), (1.0, (250, 255, 252))])
    return _rgba(rgb, alpha)


def _lightning_ion_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    env = _env(t)
    rad = 0.20 + 0.62 * (t ** 0.55)
    ring = np.exp(-((RR - rad) / 0.14) ** 2)
    haze = np.exp(-(RR / 0.55) ** 2) * 0.30
    val = np.clip(ring * 0.92 + haze, 0.0, 1.0)
    rgb = _ramp(val, [(0.0, (44, 72, 168)), (0.55, (148, 206, 255)), (1.0, (242, 250, 255))])
    im = _rgba(rgb, val * env * 0.78 * RADIAL_MASK)
    draw = ImageDraw.Draw(im)
    rng = np.random.default_rng(5500 + idx * 13)
    for _ in range(14):
        ang = float(rng.uniform(0, math.tau))
        rr = (rad + float(rng.uniform(-0.14, 0.14))) * (CELL * 0.48)
        cx, cy = CELL / 2 + math.cos(ang) * rr, CELL / 2 + math.sin(ang) * rr
        r_dot = float(rng.uniform(2, 6))
        draw.ellipse([cx - r_dot, cy - r_dot, cx + r_dot, cy + r_dot], fill=(235, 248, 255, int(230 * env)))
    return _mask_pil(im.filter(ImageFilter.GaussianBlur(1.4)))


def _ice_frost_fog_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    return _puff_cloud(
        t, seed=511, puffs=15, soft=1.25, base_alpha=0.72,
        stops=[(0.0, (92, 148, 206)), (0.55, (182, 224, 255)), (1.0, (248, 253, 255))],
    )


def _storm_nimbus_frame(idx: int) -> Image.Image:
    t = idx / 15.0
    return _puff_cloud(
        t, seed=619, puffs=16, soft=1.05, base_alpha=0.84, swirl=1.4,
        stops=[(0.0, (42, 32, 68)), (0.5, (108, 86, 164)), (1.0, (216, 202, 248))],
    )


def build_flipbook(name: str, fn) -> str:
    sheet = Image.new("RGBA", (FLIP_SIZE, FLIP_SIZE), (0, 0, 0, 0))
    for i in range(16):
        r, c = divmod(i, GRID)
        sheet.paste(fn(i), (c * CELL, r * CELL))
    path = os.path.join(FLIP_DIR, f"{name}.png")
    sheet.save(path, "PNG")
    return path


def _build_uv_flows(u: np.ndarray, v: np.ndarray, rgb: np.ndarray) -> list[tuple[str, str]]:
    out = []

    def save(name: str, alpha: np.ndarray) -> None:
        p = os.path.join(UV_DIR, f"{name}.png")
        _rgba(rgb, np.clip(alpha, 0.0, 1.0)).save(p, "PNG")
        out.append((name, p))

    # FireMagma_UV: roaring upward magma tongues (strictly periodic, zero seam)
    n = _tile_fbm(u, v, 1.1)
    n2 = _tile_fbm(u, v, 2.9)
    tongue = (0.5 + 0.5 * np.sin((u * 6.0 + n * 1.1) * math.tau)) ** 1.5
    save("FireMagma_UV", tongue * 0.72 + np.clip(0.45 + 0.55 * n2, 0, 1) * 0.52)

    # WaterTide_UV: caustic ocean wave crests
    w1 = np.abs(np.sin((u * 4.0 + v * 2.0 + _tile_fbm(u, v, 3.2) * 0.7) * math.pi))
    w2 = np.abs(np.sin((u * 3.0 - v * 5.0 + _tile_fbm(u, v, 4.9) * 0.6) * math.pi))
    save("WaterTide_UV", np.exp(-(np.minimum(w1, w2) / 0.16) ** 2) * 0.92 + 0.14)

    # WindGale_UV: crisp diagonal slipstream streaks
    diag = np.sin(((u * 3.0 + v * 6.0) + _tile_fbm(u, v, 5.1) * 0.35) * math.tau)
    fine = np.sin(((u * 5.0 + v * 12.0)) * math.tau)
    save("WindGale_UV", np.clip(diag, 0, 1) ** 2.1 * 0.85 + np.clip(fine, 0, 1) ** 4.0 * 0.45)

    # LightningBolt_UV: branching jagged electric veins
    e1 = np.abs(np.sin((u * 3.0 + _tile_fbm(u, v, 6.7) * 0.95) * math.pi))
    e2 = np.abs(np.sin((v * 4.0 + _tile_fbm(u * 2 % 1, v, 7.9) * 0.85) * math.pi))
    save("LightningBolt_UV", np.exp(-(e1 / 0.085) ** 2) * 1.15 + np.exp(-(e2 / 0.12) ** 2) * 0.55)

    # IceCrystal_UV: sharp angular glacial facets
    f1 = np.abs(np.sin((u * 5.0 + v * 3.0) * math.pi))
    f2 = np.abs(np.sin((u * 2.0 - v * 6.0) * math.pi))
    f3 = np.abs(np.sin((u * 4.0 - v * 2.0) * math.pi))
    ridge = np.minimum(np.minimum(f1, f2), f3)
    save("IceCrystal_UV", np.exp(-(ridge / 0.09) ** 2) * 1.05 + 0.16 * (1.0 - f1 * f2))

    # MistVeil_UV: silky layered phantom fog drapes
    m1 = 0.5 + 0.5 * np.sin((v * 2.0 + _tile_fbm(u, v, 8.8) * 0.9) * math.tau)
    m2 = 0.5 + 0.5 * np.cos((u * 2.0 - v * 3.0 + _tile_fbm(u, v, 9.5) * 0.7) * math.tau)
    save("MistVeil_UV", (m1 * 0.6 + m2 * 0.4) ** 1.35 * 0.72)

    # StormTempest_UV: violent braided vortex streaks + lightning crackles
    st = (0.5 + 0.5 * np.sin((u * 5.0 - v * 7.0 + _tile_fbm(u, v, 10.4) * 0.8) * math.tau)) ** 1.9
    bolt = np.exp(-(np.abs(np.sin((u * 2.0 + _tile_fbm(u, v, 11.2) * 1.05) * math.pi)) / 0.075) ** 2)
    save("StormTempest_UV", st * 0.78 + bolt * 0.85)

    # BeamCore_UV_v2: ultra-clean blazing beam core replacing 108994304887768
    cy = np.abs(v - 0.5) * 2.0
    core = np.exp(-(cy / 0.18) ** 2) * 1.25
    halo = np.exp(-(cy / 0.58) ** 2) * 0.62
    ripple = 0.84 + 0.16 * np.sin((u * 6.0 + _tile_fbm(u, v, 12.6) * 0.5) * math.tau)
    save("BeamCore_UV_v2", (core + halo) * ripple)

    return out


def _build_uv_slashes(u: np.ndarray, v: np.ndarray, rgb: np.ndarray) -> list[tuple[str, str]]:
    out = []
    taper = np.sin(u * math.pi) ** 0.75

    def save(name: str, alpha: np.ndarray) -> None:
        p = os.path.join(UV_DIR, f"{name}.png")
        _rgba(rgb, np.clip(alpha * taper, 0.0, 1.0)).save(p, "PNG")
        out.append((name, p))

    # FireSlash_UV: asymmetric licking flame blade
    wobble = 0.07 * np.sin(u * math.tau * 3.0 + _tile_fbm(u, v, 1.7) * 2.2)
    wisps = np.clip(_tile_fbm(u, v, 4.4) * 0.75 + 0.45, 0, 1)
    save("FireSlash_UV", np.exp(-((v - 0.70 - wobble * 0.5) / 0.11) ** 2) * 1.2 + np.exp(-((v - 0.44) / 0.25) ** 2) * wisps * 0.78)

    # WaterSlash_UV: wide foaming crest wave
    crest = np.exp(-((v - 0.72) / 0.085) ** 2) * 1.2
    foam = np.exp(-((v - 0.46) / 0.24) ** 2) * (0.45 + 0.55 * np.sin(u * math.tau * 2.0 + _tile_fbm(u, v, 3.3) * 1.6))
    save("WaterSlash_UV", crest + foam * 0.78)

    # WindSlash_UV: razor-thin triple air slice
    save("WindSlash_UV", np.exp(-((v - 0.76) / 0.045) ** 2) * 1.2 + np.exp(-((v - 0.56) / 0.038) ** 2) * 0.9
         + np.exp(-((v - 0.38) / 0.055) ** 2) * 0.55)

    # LightningSlash_UV: organic branching electric arc
    jag = 0.065 * _tile_fbm(u, v, 7.1)
    save("LightningSlash_UV", np.exp(-((v - 0.68 - jag) / 0.042) ** 2) * 1.35 + np.exp(-((v - 0.56 + jag * 0.8) / 0.032) ** 2) * 0.85
         + np.exp(-((v - 0.62) / 0.20) ** 2) * 0.36)

    # IceSlash_UV: sharp glacial swept edge with subtle jagged shards
    chip = 0.04 * _tile_fbm(u, v, 9.2)
    save("IceSlash_UV", np.exp(-((v - 0.72) / 0.055) ** 2) * 1.25 + np.exp(-((v - 0.52 - chip) / 0.14) ** 2) * 0.58)

    # MistSlash_UV: silky double spectral ribbon
    save("MistSlash_UV", np.exp(-((v - 0.66 - 0.06 * np.sin(u * math.tau * 2.0)) / 0.16) ** 2) * 0.85
         + np.exp(-((v - 0.38 + 0.06 * np.sin(u * math.tau * 2.0)) / 0.18) ** 2) * 0.65)

    # StormSlash_UV: roaring twin wind blade laced with erratic lightning vein
    jag2 = 0.08 * _tile_fbm(u, v, 11.7)
    save("StormSlash_UV", np.exp(-((v - 0.74) / 0.05) ** 2) * 1.2
         + np.exp(-((v - 0.54 - jag2) / 0.038) ** 2) * 1.1
         + np.exp(-((v - 0.36) / 0.16) ** 2) * 0.48)

    return out


def _contact_sheet(items: list[tuple[str, str]], cols: int, out_name: str) -> str:
    tw, th = 220, 220
    rows = math.ceil(len(items) / cols)
    canvas = Image.new("RGB", (cols * tw, rows * (th + 24)), (16, 20, 30))
    draw = ImageDraw.Draw(canvas)
    for idx, (label, path) in enumerate(items):
        r, c = divmod(idx, cols)
        x, y = c * tw, r * (th + 24)
        im = Image.open(path).convert("RGBA").resize((tw - 10, th - 10), Image.Resampling.LANCZOS)
        bg = Image.new("RGBA", im.size, (26, 30, 44, 255))
        canvas.paste(Image.alpha_composite(bg, im).convert("RGB"), (x + 5, y + 20))
        draw.rectangle([x + 4, y + 19, x + tw - 5, y + th + 10], outline=(82, 98, 126), width=1)
        draw.text((x + 8, y + 4), label, fill=(242, 212, 120))
    out = os.path.join(UV_DIR, out_name)
    canvas.save(out, "PNG")
    return out


def main() -> None:
    flip_specs = [
        ("StormVortex_4x4", _storm_vortex_frame),
        ("FireEmbers_4x4", _fire_embers_frame),
        ("WaterDroplets_4x4", _water_droplets_frame),
        ("WindFeathers_4x4", _wind_feathers_frame),
        ("LightningSparks_4x4", _lightning_sparks_frame),
        ("IceCrystals_4x4", _ice_crystals_frame),
        ("MistWisps_4x4", _mist_wisps_frame),
        ("StormCrackles_4x4", _storm_crackles_frame),
        ("WaterFoam_4x4", _water_foam_frame),
        ("WindSwirl_4x4", _wind_swirl_frame),
        ("LightningIon_4x4", _lightning_ion_frame),
        ("IceFrostFog_4x4", _ice_frost_fog_frame),
        ("StormNimbus_4x4", _storm_nimbus_frame),
    ]
    flip_items = [(n, build_flipbook(n, fn)) for n, fn in flip_specs]

    lin = np.linspace(0.0, 1.0, UV_SIZE, endpoint=False, dtype=np.float32)
    u, v = np.meshgrid(lin, lin)
    white = np.full(u.shape + (3,), 255, dtype=np.uint8)
    uv_items = _build_uv_flows(u, v, white) + _build_uv_slashes(u, v, white)

    s1 = _contact_sheet(flip_items, 4, "contact_sheet_f5b_flipbooks.png")
    s2 = _contact_sheet(uv_items, 5, "contact_sheet_f5b_uvs.png")
    print(f"OK generated {len(flip_items)} flipbooks + {len(uv_items)} UV textures = {len(flip_items) + len(uv_items)} total")
    print(f"SHEET_FLIPS: {s1}")
    print(f"SHEET_UVS:   {s2}")


if __name__ == "__main__":
    main()
