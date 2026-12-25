"""
Mageia Realms — Layered 44.1 kHz 16-bit PCM SFX Synthesizer (38 real game SFX).
Generates:
  - 10 UI / Combat SFX (`AssetManifest.Audio`)
  - 28 Elemental Phase SFX (`AssetManifest.SpellPhases`, 7 elements x 4 phases)
Output: assets_src/audio/<Name>.wav (peak normalized to -1.5 dBFS, click-free fades).
"""

from __future__ import annotations

import os
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, sosfilt

SR = 44100
OUT_DIR = Path(__file__).resolve().parents[2] / "audio"
PEAK_LINEAR = 10 ** (-2.5 / 20.0)  # -2.5 dBFS (headroom cálido sin clipping)
WARM_LP_HZ = 6500.0  # Corte global cálido < 7 kHz (elimina estridencia aguda)


def _t(dur: float) -> np.ndarray:
    return np.linspace(0.0, dur, max(1, int(round(SR * dur))), endpoint=False, dtype=np.float64)


def _noise(n: int, rng: np.random.Generator) -> np.ndarray:
    return rng.standard_normal(n)


def _bp(x: np.ndarray, lo: float, hi: float, order: int = 3) -> np.ndarray:
    lo_n = max(20.0, min(lo, SR * 0.45))
    hi_n = max(lo_n + 40.0, min(hi, SR * 0.48))
    sos = butter(order, [lo_n / (SR * 0.5), hi_n / (SR * 0.5)], btype="band", output="sos")
    return sosfilt(sos, x)


def _lp(x: np.ndarray, cutoff: float, order: int = 3) -> np.ndarray:
    c = max(25.0, min(cutoff, SR * 0.48))
    sos = butter(order, c / (SR * 0.5), btype="low", output="sos")
    return sosfilt(sos, x)


def _hp(x: np.ndarray, cutoff: float, order: int = 3) -> np.ndarray:
    c = max(25.0, min(cutoff, SR * 0.45))
    sos = butter(order, c / (SR * 0.5), btype="high", output="sos")
    return sosfilt(sos, x)


def _chirp(t: np.ndarray, f0: float, f1: float, exp_curve: bool = True) -> np.ndarray:
    if len(t) == 0:
        return t
    u = t / max(t[-1], 1e-6)
    if exp_curve and f0 > 0 and f1 > 0:
        freqs = f0 * ((f1 / f0) ** u)
    else:
        freqs = f0 + (f1 - f0) * u
    phase = 2.0 * np.pi * np.cumsum(freqs) / SR
    return np.sin(phase)


def _env_ad(t: np.ndarray, attack: float, decay_pow: float = 2.5) -> np.ndarray:
    dur = max(t[-1], 1e-6)
    a = np.clip(t / max(attack, 1e-4), 0.0, 1.0)
    d = np.clip(1.0 - np.maximum(0.0, t - attack) / max(dur - attack, 1e-4), 0.0, 1.0) ** decay_pow
    return np.where(t < attack, a, d)


def _env_swell(t: np.ndarray, peak_frac: float = 0.72) -> np.ndarray:
    u = t / max(t[-1], 1e-6)
    up = np.clip(u / max(peak_frac, 1e-3), 0.0, 1.0) ** 1.6
    dn = np.clip((1.0 - u) / max(1.0 - peak_frac, 1e-3), 0.0, 1.0) ** 1.4
    return np.where(u < peak_frac, up, dn)


def _sweep_bp(noise: np.ndarray, f0: float, f1: float, q_ratio: float = 1.6) -> np.ndarray:
    """Time-varying bandpass via 4 crossfaded frequency slices."""
    n = len(noise)
    out = np.zeros(n, dtype=np.float64)
    chunks = 5
    edges = np.linspace(0, n, chunks + 1, dtype=int)
    for i in range(chunks):
        frac = (i + 0.5) / chunks
        fc = f0 * ((f1 / f0) ** frac) if (f0 > 0 and f1 > 0) else (f0 + (f1 - f0) * frac)
        lo, hi = fc / q_ratio, fc * q_ratio
        band = _bp(noise, lo, hi, order=2)
        win = np.zeros(n, dtype=np.float64)
        s0, s1 = edges[i], edges[i + 1]
        win[s0:s1] = 1.0
        # Soft triangle overlap
        pad = min(int(SR * 0.03), n // 6)
        if i > 0 and s0 - pad >= 0:
            win[s0 - pad : s0] = np.linspace(0.0, 1.0, pad)
        if i < chunks - 1 and s1 + pad <= n:
            win[s1 : s1 + pad] = np.linspace(1.0, 0.0, pad)
        out += band * win
    return out


def _soft_clip(x: np.ndarray, drive: float = 1.3) -> np.ndarray:
    return np.tanh(x * drive) / np.tanh(drive)


def _finalize(x: np.ndarray, stereo_spread: float = 0.0) -> np.ndarray:
    """Warm LP < 6.5 kHz, remove DC, apply micro fades, peak normalize to -2.5 dBFS."""
    sig = _lp(x - np.mean(x, axis=0), WARM_LP_HZ, order=4)
    # Suave realce cálido en medios-graves (120–420 Hz) para cuerpo sin fatiga
    sig = sig + 0.14 * _bp(sig, 95.0, 420.0, order=2)
    fade_in = min(int(SR * 0.005), len(sig) // 8)
    fade_out = min(int(SR * 0.022), len(sig) // 5)
    if fade_in > 0:
        sig[:fade_in] *= np.linspace(0.0, 1.0, fade_in)
    if fade_out > 0:
        sig[-fade_out:] *= np.linspace(1.0, 0.0, fade_out)
    peak = float(np.max(np.abs(sig)))
    if peak > 1e-8:
        sig = sig * (PEAK_LINEAR / peak)
    if stereo_spread > 0.0:
        shift = max(1, int(SR * stereo_spread))
        right = np.roll(sig, shift)
        right[:shift] = 0.0
        stereo = np.stack([sig, right], axis=1)
        return np.clip(stereo * 32767.0, -32768, 32767).astype(np.int16)
    return np.clip(sig * 32767.0, -32768, 32767).astype(np.int16)


def _save_wav(name: str, pcm: np.ndarray) -> Path:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    path = OUT_DIR / f"{name}.wav"
    channels = 1 if pcm.ndim == 1 else pcm.shape[1]
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(channels)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    return path


def _sparkle_chime(t: np.ndarray, freqs: list[float], delays: list[float], decay: float = 5.5) -> np.ndarray:
    out = np.zeros_like(t)
    for f, d in zip(freqs, delays):
        dt = np.maximum(0.0, t - d)
        mask = t >= d
        tone = np.sin(2 * np.pi * f * dt) + 0.32 * np.sin(2 * np.pi * f * 2.005 * dt) + 0.14 * np.sin(2 * np.pi * f * 3.0 * dt)
        out += mask * tone * np.exp(-decay * dt) * np.clip(dt / 0.004, 0.0, 1.0)
    return out


# ---------------- 10 UI & COMBAT SFX ----------------


def build_ui_combat(rng: np.random.Generator) -> dict[str, np.ndarray]:
    out: dict[str, np.ndarray] = {}

    t = _t(0.22)
    tick = _bp(_noise(len(t), rng), 2400, 6200) * np.exp(-90.0 * t)
    chime = _sparkle_chime(t, [1480.0, 2220.0], [0.0, 0.012], decay=24.0)
    out["InterfaceClick"] = _finalize(0.55 * tick + 0.65 * chime)

    t = _t(0.32)
    thud = _chirp(t, 130.0, 58.0) * _env_ad(t, 0.008, 3.2)
    buzz = (np.sin(2 * np.pi * 174.0 * t) + 0.7 * np.sin(2 * np.pi * 186.0 * t)) * np.exp(-11.0 * t)
    out["InterfaceError"] = _finalize(_soft_clip(0.75 * thud + 0.35 * _lp(buzz, 900.0)))

    t = _t(0.48)
    parchment = _sweep_bp(_noise(len(t), rng), 900.0, 3800.0, 1.5) * _env_swell(t, 0.38)
    snap = _bp(_noise(len(t), rng), 2200.0, 6500.0) * np.exp(-32.0 * np.abs(t - 0.14))
    shimmer = _sparkle_chime(t, [1320.0, 1980.0], [0.16, 0.24], decay=10.0) * 0.22
    out["BookFlip"] = _finalize(0.7 * parchment + 0.35 * snap + shimmer, stereo_spread=0.002)

    t = _t(0.55)
    out["CurrencyGain"] = _finalize(_sparkle_chime(t, [1046.5, 1318.5, 1568.0, 2093.0], [0.0, 0.055, 0.11, 0.17], decay=9.0), stereo_spread=0.004)

    t = _t(1.60)
    harp = _sparkle_chime(t, [523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0], [0.0, 0.07, 0.14, 0.22, 0.31, 0.42], decay=3.2)
    bell = (np.sin(2 * np.pi * 523.25 * t) + 0.45 * np.sin(2 * np.pi * 1046.5 * t) + 0.22 * np.sin(2 * np.pi * 1568.0 * t)) * np.exp(-2.1 * t) * np.clip(t / 0.02, 0, 1)
    pad = _lp(np.sin(2 * np.pi * 261.6 * t) + 0.5 * np.sin(2 * np.pi * 392.0 * t), 900.0) * _env_swell(t, 0.45) * 0.28
    out["LevelUp"] = _finalize(0.55 * harp + 0.45 * bell + pad, stereo_spread=0.008)

    # M1 combo hits (progressively heavier)
    t = _t(0.26)
    whoosh = _sweep_bp(_noise(len(t), rng), 2600.0, 520.0, 1.5) * _env_ad(t, 0.006, 3.0)
    punch = _chirp(t, 240.0, 72.0) * _env_ad(t, 0.004, 4.5)
    out["Hit1"] = _finalize(_soft_clip(0.62 * whoosh + 0.72 * punch, 1.5))

    t = _t(0.30)
    whoosh = _sweep_bp(_noise(len(t), rng), 2100.0, 380.0, 1.5) * _env_ad(t, 0.008, 2.8)
    punch = _chirp(t, 210.0, 56.0) * _env_ad(t, 0.005, 4.0)
    spark = _bp(_noise(len(t), rng), 3200.0, 8200.0) * np.exp(-26.0 * t) * 0.35
    out["Hit2"] = _finalize(_soft_clip(0.58 * whoosh + 0.85 * punch + spark, 1.65))

    t = _t(0.45)
    boom = _chirp(t, 180.0, 38.0) * _env_ad(t, 0.006, 2.6)
    crack = _bp(_noise(len(t), rng), 900.0, 5800.0) * np.exp(-18.0 * t)
    sub = np.sin(2 * np.pi * 52.0 * t) * np.exp(-5.5 * t) * 0.55
    out["Hit3"] = _finalize(_soft_clip(0.88 * boom + 0.65 * crack + sub, 1.9), stereo_spread=0.003)

    t = _t(0.52)
    ring = _sparkle_chime(t, [880.0, 1345.0, 1912.0, 2670.0, 3420.0], [0.0, 0.002, 0.004, 0.006, 0.008], decay=7.5)
    clang = _hp(_noise(len(t), rng), 1800.0) * np.exp(-42.0 * t) * 0.55
    out["Parry"] = _finalize(_soft_clip(0.75 * ring + clang, 1.3), stereo_spread=0.004)

    t = _t(0.75)
    whoosh = _sweep_bp(_noise(len(t), rng), 2400.0, 280.0, 1.7) * _env_swell(t, 0.32)
    chime = _sparkle_chime(t, [784.0, 523.25], [0.08, 0.20], decay=5.0) * 0.55
    out["ReturnMenu"] = _finalize(0.52 * whoosh + chime, stereo_spread=0.006)

    return out


# ---------------- 28 ELEMENTAL PHASE SFX (7 x 4) ----------------


def _crackles(n: int, rng: np.random.Generator, density: float = 0.004) -> np.ndarray:
    imp = (rng.random(n) < density).astype(np.float64) * (rng.random(n) * 2.0 - 1.0)
    return _bp(imp, 1400.0, 5600.0, order=2) * 2.4


def _gen_fire(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.65)
        roar = _sweep_bp(_noise(len(t), rng), 180.0, 1400.0, 1.7) * _env_swell(t, 0.78)
        crackle = _crackles(len(t), rng, 0.005) * _env_swell(t, 0.75)
        hum = _chirp(t, 90.0, 220.0) * _env_swell(t, 0.8) * 0.25
        return _finalize(_soft_clip(roar + 0.5 * crackle + hum, 1.4), 0.004)
    if phase == "Release":
        t = _t(0.55)
        ignite = _sweep_bp(_noise(len(t), rng), 1900.0, 260.0, 1.8) * _env_ad(t, 0.012, 2.5)
        punch = _chirp(t, 175.0, 52.0) * _env_ad(t, 0.006, 4.0) * 0.8
        return _finalize(_soft_clip(ignite + punch + 0.35 * _crackles(len(t), rng, 0.006), 1.65), 0.003)
    if phase == "Travel":
        t = _t(0.90)
        flame = _sweep_bp(_noise(len(t), rng), 320.0, 980.0, 1.6) * (0.65 + 0.35 * np.sin(2 * np.pi * 6.5 * t))
        return _finalize(flame * _env_swell(t, 0.45) + 0.25 * _crackles(len(t), rng, 0.004), 0.005)
    t = _t(1.05)
    boom = _chirp(t, 140.0, 34.0) * _env_ad(t, 0.008, 2.4)
    blast = _lp(_noise(len(t), rng), 1400.0) * np.exp(-3.6 * t)
    sparks = _crackles(len(t), rng, 0.008) * np.exp(-2.8 * t) * 0.6
    return _finalize(_soft_clip(0.95 * boom + 0.85 * blast + sparks, 1.9), 0.006)


def _gen_lightning(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.60)
        fm = np.sin(2 * np.pi * (140 + 480 * (t / t[-1])) * t + 3.2 * np.sin(2 * np.pi * 48.0 * t))
        buzz = _bp(_noise(len(t), rng), 2400.0, 9000.0) * _env_swell(t, 0.82) * 0.55
        return _finalize(_soft_clip(0.45 * fm * _env_swell(t, 0.82) + buzz, 1.6), 0.003)
    if phase == "Release":
        t = _t(0.50)
        snap = _hp(_noise(len(t), rng), 1800.0) * np.exp(-16.0 * t)
        zap = _chirp(t, 2800.0, 220.0) * _env_ad(t, 0.002, 4.2) * 0.7
        return _finalize(_soft_clip(snap + zap, 1.8), 0.002)
    if phase == "Travel":
        t = _t(0.80)
        mod = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 24.0 * t + 2.0 * np.sin(2 * np.pi * 5.0 * t)))
        arc = _bp(_noise(len(t), rng), 1600.0, 8200.0) * (0.35 + 0.65 * mod)
        hum = np.sin(2 * np.pi * 120.0 * t) * 0.25
        return _finalize((arc + hum) * _env_swell(t, 0.45), 0.005)
    t = _t(1.10)
    crack = _hp(_noise(len(t), rng), 1200.0) * np.exp(-14.0 * t) * 1.1
    thunder = _lp(_noise(len(t), rng), 320.0) * np.exp(-2.4 * t) * 1.2
    sub = _chirp(t, 120.0, 32.0) * _env_ad(t, 0.005, 2.2) * 0.7
    return _finalize(_soft_clip(crack + thunder + sub, 1.95), 0.008)


def _gen_water(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.65)
        lfo = 0.55 + 0.45 * np.sin(2 * np.pi * 9.0 * t)
        swirl = _sweep_bp(_noise(len(t), rng), 260.0, 1100.0, 1.6) * lfo * _env_swell(t, 0.75)
        bubbles = _sparkle_chime(t, [420, 610, 520, 740, 660], [0.05, 0.14, 0.24, 0.36, 0.46], decay=16.0) * 0.25
        return _finalize(swirl + bubbles, 0.005)
    if phase == "Release":
        t = _t(0.60)
        rush = _sweep_bp(_noise(len(t), rng), 400.0, 2200.0, 1.5) * _env_ad(t, 0.03, 2.1)
        body = _lp(_noise(len(t), rng), 480.0) * _env_ad(t, 0.02, 2.6) * 0.65
        return _finalize(rush + body, 0.004)
    if phase == "Travel":
        t = _t(0.95)
        flow = _bp(_noise(len(t), rng), 280.0, 2400.0) * (0.68 + 0.32 * np.sin(2 * np.pi * 5.2 * t))
        return _finalize(flow * _env_swell(t, 0.48), 0.007)
    t = _t(0.95)
    splash = _bp(_noise(len(t), rng), 500.0, 6500.0) * np.exp(-3.8 * t)
    thump = _chirp(t, 160.0, 48.0) * _env_ad(t, 0.01, 3.8) * 0.75
    drops = _sparkle_chime(t, [820, 1150, 960, 1420], [0.12, 0.20, 0.31, 0.42], decay=14.0) * 0.24
    return _finalize(0.8 * splash + thump + drops, 0.006)


def _gen_wind(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.60)
        inhale = _sweep_bp(_noise(len(t), rng), 220.0, 1850.0, 1.9) * _env_swell(t, 0.80)
        return _finalize(inhale, 0.006)
    if phase == "Release":
        t = _t(0.50)
        blade = _sweep_bp(_noise(len(t), rng), 3600.0, 420.0, 2.2) * _env_ad(t, 0.012, 2.6)
        whistle = _chirp(t, 1600.0, 640.0) * _env_ad(t, 0.008, 4.0) * 0.22
        return _finalize(blade + whistle, 0.004)
    if phase == "Travel":
        t = _t(0.90)
        gale = _sweep_bp(_noise(len(t), rng), 600.0, 1800.0, 2.0) * (0.62 + 0.38 * np.sin(2 * np.pi * 4.2 * t))
        return _finalize(gale * _env_swell(t, 0.45), 0.009)
    t = _t(0.70)
    gust = _sweep_bp(_noise(len(t), rng), 1900.0, 240.0, 1.6) * np.exp(-5.0 * t)
    punch = _chirp(t, 190.0, 58.0) * _env_ad(t, 0.008, 3.6) * 0.65
    return _finalize(gust + punch, 0.005)


def _gen_ice(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.65)
        frost = _sparkle_chime(t, [1760, 2349, 2793, 3520], [0.02, 0.14, 0.26, 0.38], decay=7.5)
        hiss = _hp(_noise(len(t), rng), 3200.0) * _env_swell(t, 0.78) * 0.25
        return _finalize(0.75 * frost + hiss, 0.004)
    if phase == "Release":
        t = _t(0.55)
        shard = _sparkle_chime(t, [2600, 3420, 4180], [0.0, 0.015, 0.03], decay=13.0)
        zip_ = _sweep_bp(_noise(len(t), rng), 4200.0, 1200.0, 1.8) * _env_ad(t, 0.006, 3.4) * 0.7
        return _finalize(0.65 * shard + zip_, 0.003)
    if phase == "Travel":
        t = _t(0.85)
        chill = _bp(_noise(len(t), rng), 2600.0, 7800.0) * _env_swell(t, 0.45) * 0.55
        glint = _sparkle_chime(t, [2400, 3100, 2800], [0.08, 0.28, 0.52], decay=9.0) * 0.35
        return _finalize(chill + glint, 0.006)
    t = _t(0.95)
    shatter = _sparkle_chime(t, [2150, 2940, 3580, 4220, 4860, 5400], [0.0, 0.01, 0.022, 0.04, 0.065, 0.11], decay=8.5)
    crack = _hp(_noise(len(t), rng), 2000.0) * np.exp(-15.0 * t) * 0.75
    thump = _chirp(t, 165.0, 46.0) * _env_ad(t, 0.005, 4.0) * 0.65
    return _finalize(0.8 * shatter + crack + thump, 0.005)


def _gen_mist(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.70)
        vapor = _bp(_noise(len(t), rng), 1100.0, 4600.0) * _env_swell(t, 0.75) * 0.7
        tone = (np.sin(2 * np.pi * 440.0 * t) + 0.5 * np.sin(2 * np.pi * 659.25 * t)) * _env_swell(t, 0.75) * 0.22
        return _finalize(vapor + tone, 0.008)
    if phase == "Release":
        t = _t(0.65)
        exhale = _sweep_bp(_noise(len(t), rng), 2200.0, 750.0, 1.5) * _env_swell(t, 0.28)
        shimmer = _sparkle_chime(t, [1174, 1760], [0.04, 0.12], decay=6.5) * 0.25
        return _finalize(exhale + shimmer, 0.007)
    if phase == "Travel":
        t = _t(1.00)
        drift = _bp(_noise(len(t), rng), 750.0, 3200.0) * (0.72 + 0.28 * np.sin(2 * np.pi * 2.4 * t))
        return _finalize(drift * _env_swell(t, 0.50), 0.011)
    t = _t(0.95)
    puff = _lp(_sweep_bp(_noise(len(t), rng), 1600.0, 380.0, 1.4), 2400.0) * np.exp(-2.8 * t)
    bell = _sparkle_chime(t, [587.3, 880.0], [0.0, 0.06], decay=4.5) * 0.30
    return _finalize(puff + bell, 0.009)


def _gen_storm(phase: str, rng: np.random.Generator) -> np.ndarray:
    if phase == "Windup":
        t = _t(0.78)
        rumble = _lp(_noise(len(t), rng), 260.0) * _env_swell(t, 0.80) * 0.9
        gale = _sweep_bp(_noise(len(t), rng), 340.0, 1750.0, 1.8) * _env_swell(t, 0.78) * 0.7
        arc = _crackles(len(t), rng, 0.004) * _env_swell(t, 0.85) * 0.45
        return _finalize(_soft_clip(rumble + gale + arc, 1.5), 0.008)
    if phase == "Release":
        t = _t(0.68)
        snap = _hp(_noise(len(t), rng), 1400.0) * np.exp(-12.0 * t) * 0.9
        wind = _sweep_bp(_noise(len(t), rng), 2800.0, 360.0, 1.9) * _env_ad(t, 0.015, 2.2) * 0.85
        sub = _chirp(t, 150.0, 42.0) * _env_ad(t, 0.006, 3.0) * 0.7
        return _finalize(_soft_clip(snap + wind + sub, 1.75), 0.006)
    if phase == "Travel":
        t = _t(1.05)
        vortex = _sweep_bp(_noise(len(t), rng), 260.0, 1550.0, 1.7) * (0.62 + 0.38 * np.sin(2 * np.pi * 6.0 * t))
        zaps = _crackles(len(t), rng, 0.006) * 0.45
        return _finalize((vortex + zaps) * _env_swell(t, 0.48), 0.010)
    t = _t(1.35)
    thunder = _lp(_noise(len(t), rng), 290.0) * np.exp(-1.9 * t) * 1.25
    crack = _hp(_noise(len(t), rng), 1300.0) * np.exp(-10.0 * t) * 1.05
    boom = _chirp(t, 135.0, 28.0) * _env_ad(t, 0.008, 1.9) * 0.95
    return _finalize(_soft_clip(thunder + crack + boom, 2.0), 0.011)


GENERATORS = {
    "Fire": _gen_fire,
    "Lightning": _gen_lightning,
    "Water": _gen_water,
    "Wind": _gen_wind,
    "Ice": _gen_ice,
    "Mist": _gen_mist,
    "Storm": _gen_storm,
}


def main() -> None:
    rng = np.random.default_rng(20261222)
    count = 0
    for name, pcm in build_ui_combat(rng).items():
        path = _save_wav(name, pcm)
        count += 1
        print(f"[{count:02d}/38] {path.name} ({path.stat().st_size} bytes)")
    for elem, fn in GENERATORS.items():
        for phase in ("Windup", "Release", "Travel", "Impact"):
            pcm = fn(phase, rng)
            path = _save_wav(f"{elem}_{phase}", pcm)
            count += 1
            print(f"[{count:02d}/38] {path.name} ({path.stat().st_size} bytes)")
    print(f"DONE: {count} WAV files written to {OUT_DIR}")


if __name__ == "__main__":
    main()
