#!/usr/bin/env python3
"""Draw white dry-brush 9-slice masks for buttons, tabs, and bars. The theme tints them."""

from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[1] / "assets" / "ui"


def _wave(rng: random.Random, n: int, amp: float) -> list[float]:
    parts = [(rng.uniform(0.01, 0.09), rng.uniform(0, 6.3), rng.uniform(0.4, 1.0)) for _ in range(5)]
    total = sum(p[2] for p in parts)
    return [amp * sum(a * math.sin(i * f + ph) for f, ph, a in parts) / total for i in range(n)]


def _clamp(v: float) -> float:
    return max(0.0, min(1.0, v))


def stroke(name: str, w: int, h: int, edge: float, fray: float, streaks: float, seed: int,
           tail: float = 1.0, round_r: float = 0.0) -> None:
    """One horizontal brush stroke. `fray` is how deep the bristle ends reach."""
    rng = random.Random(seed)
    top = _wave(rng, w, edge)
    bottom = _wave(rng, w, edge)
    left_w = _wave(rng, h, fray * 0.5)
    right_w = _wave(rng, h, fray * 0.5)
    img = Image.new("RGBA", (w, h))
    px = img.load()
    grain = 0.0
    for y in range(h):
        grain = grain * 0.55 + rng.uniform(-1, 1) * 0.45
        v = (y + 0.5) / h
        curve = abs(v - 0.5) * 2
        bend = round_r * curve ** 4
        left = 1 + bend + fray * 0.5 + left_w[y] * 0.6 + rng.uniform(0, fray * 0.35)
        right = w - 1 - bend - (fray * 0.5 + right_w[y] * 0.6 + rng.uniform(0, fray * 0.6)) * tail
        dry = rng.random() < 0.35
        dry_len = rng.uniform(0.5, 1.6) * fray * 2.2
        for x in range(w):
            t = 1 + edge + top[x]
            b = h - 1 - edge + bottom[x]
            a = _clamp(y + 1 - t) * _clamp(b - y) * _clamp(x + 1 - left) * _clamp(right - x)
            if a <= 0:
                continue
            shade = 1.0 - streaks * (grain + 0.6) * 0.5
            if dry:
                d = right - x
                if d < dry_len:
                    a *= 0.35 + 0.65 * _clamp(d / dry_len)
            c = int(255 * _clamp(shade))
            px[x, y] = (c, c, c, int(255 * _clamp(a)))
    img.save(OUT / f"{name}.png", optimize=True)


def main() -> None:
    stroke("button_frame", 320, 96, edge=3.0, fray=9, streaks=0.05, seed=11, round_r=10)
    stroke("tab_frame", 200, 96, edge=3.5, fray=8, streaks=0.07, seed=23, round_r=16, tail=1.2)
    stroke("bar_frame", 256, 28, edge=1.6, fray=5, streaks=0.22, seed=37, round_r=4, tail=1.6)
    stroke("bar_track", 256, 28, edge=1.2, fray=3, streaks=0.06, seed=41, round_r=4)


if __name__ == "__main__":
    main()
