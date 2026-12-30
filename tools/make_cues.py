#!/usr/bin/env python3
"""Synthesize the interface cues and write data/audio.json.

Usage: python tools/make_cues.py
Output: assets/audio/cues/*.wav (original, generated in code).
"""

from __future__ import annotations

import json
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "audio" / "cues"
RATE = 22050
RNG = np.random.default_rng(9)


def t(sec):
    return np.arange(int(RATE * sec)) / RATE


def tone(f, sec, decay=8.0, partials=((1, 1.0),), attack=0.004):
    x = t(sec)
    y = sum(a * np.sin(2 * np.pi * f * m * x) * np.exp(-decay * (0.7 + 0.3 * m) * x) for m, a in partials)
    return y * np.minimum(x / attack, 1)


def wood(f, sec=0.09):
    return tone(f, sec, 55, ((1, 1), (2.7, 0.4), (4.1, 0.15)), 0.001)


def bell(f, sec=1.0, decay=5):
    return tone(f, sec, decay, ((1, 1), (2.0, 0.35), (2.76, 0.3), (5.4, 0.1)))


def gong(f, sec=2.2):
    return tone(f, sec, 2.0, ((1, 1), (1.48, 0.6), (2.03, 0.5), (2.41, 0.35), (3.1, 0.25), (4.2, 0.12)), 0.01)


def pluck(f, sec=0.7):
    return tone(f, sec, 6, ((1, 1), (2, 0.5), (3, 0.3), (4, 0.15)))


def sweep(f0, f1, sec, decay=3.0):
    x = t(sec)
    f = f0 * (f1 / f0) ** (x / sec)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-decay * x) * np.minimum(x / 0.01, 1)


def noise(sec, smooth=8, decay=0.0):
    x = t(sec)
    n = np.convolve(RNG.standard_normal(len(x)), np.ones(smooth) / smooth, "same")
    env = np.exp(-decay * x) if decay else np.sin(np.pi * x / sec) ** 2
    return n * env


def mix(*parts):
    end = max(int(at * RATE) + len(p) for at, p in parts)
    y = np.zeros(end)
    for at, p in parts:
        i = int(at * RATE)
        y[i:i + len(p)] += p
    return y


def arp(notes, gap, voice=pluck):
    return mix(*[(i * gap, voice(f)) for i, f in enumerate(notes)])


CUES = {
    "tap": (wood(620), 0.5),
    "back": (wood(400, 0.11), 0.5),
    "toggle": (mix((0, wood(520)), (0.06, wood(780))), 0.5),
    "sheet_open": (mix((0, noise(0.2, 6)), (0.02, sweep(200, 320, 0.15, 14) * 0.15)), 0.3),
    "sheet_close": (mix((0, noise(0.16, 10)), (0, sweep(300, 180, 0.14, 16) * 0.2)), 0.3),
    "claim": (arp([1046, 1318, 1568], 0.07, lambda f: bell(f, 0.6, 8)), 0.5),
    "deny": (mix((0, wood(180, 0.12)), (0.1, wood(160, 0.12))), 0.6),
    "tick": (wood(1400, 0.04), 0.25),
    "level_up": (arp([392, 440, 523, 587, 784], 0.08), 0.6),
    "rare_reveal": (mix((0, gong(196, 1.6)), (0.05, bell(784, 1.2) * 0.4)), 0.7),
    "rare_mortal": (wood(500, 0.12), 0.5),
    "rare_spirit": (arp([880, 1175], 0.09, lambda f: bell(f, 0.8, 6)), 0.5),
    "rare_earth": (mix((0, bell(523, 1.4, 3.5)), (0.1, bell(784, 1.2, 4) * 0.5)), 0.6),
    "rare_heaven": (mix((0, gong(147)), (0.15, arp([587, 880, 1175], 0.1, bell) * 0.35)), 0.75),
    "rare_immortal": (mix((0, gong(131, 2.6)), (0.1, sweep(260, 1040, 1.0, 1.5) * 0.3),
                          (0.5, arp([523, 659, 784, 1046, 1318], 0.1, bell) * 0.4)), 0.8),
    "breakthrough_hit": (mix((0, sweep(140, 38, 1.2, 3.5) * 1.4), (0, noise(0.8, 20, 6) * 2.5),
                             (0.02, gong(110, 1.8) * 0.5), (0.1, bell(660, 1.4, 3) * 0.25)), 0.9),
    "tribulation_gong": (mix((0, gong(98, 2.8)), (0, noise(1.5, 40, 2.5) * 2)), 0.85),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    cues = {}
    for name, (y, peak) in CUES.items():
        y = y / np.max(np.abs(y)) * peak
        tail = min(len(y), 200)
        y[-tail:] *= np.linspace(1, 0, tail)
        with wave.open(str(OUT / f"{name}.wav"), "w") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes((y * 32767).astype("<i2").tobytes())
        cues[name] = f"res://assets/audio/cues/{name}.wav"
    cues.update({k: f"res://assets/audio/{k}.wav" for k in ("hit", "guard", "parry", "pill", "thunder")})
    (ROOT / "data" / "audio.json").write_text(json.dumps({"voices": 8, "cues": cues}, indent=2) + "\n",
                                              encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
