#!/usr/bin/env python3
"""Bake night-toned copies of the paintings and parallax layers for the home scene.

Usage: python tools/make_night.py
Output goes to assets/ui/night/. The tone curve matches tools/make_mockups.py.
"""

from __future__ import annotations

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "ui" / "night"
STOPS = [0, 0.35, 0.7, 1]
TONES = [(7, 12, 12), (20, 32, 31), (44, 68, 65), (78, 111, 104)]
TINTS = {"blackwind_canyon": (1.25, 0.95, 0.8), "frostpeak_ruins": (0.9, 1.0, 1.2), "tribulation": (1.15, 0.9, 1.05)}
HOMES = ["misty_woods", "azure_peaks", "blackwind_canyon", "sunken_jade", "frostpeak_ruins"]


def tone(img: Image.Image, name: str) -> np.ndarray:
    a = np.clip((np.asarray(img.convert("L"), float) / 255 - 0.08) / 0.84, 0, 1)
    rgb = np.stack([np.interp(a, STOPS, [c[i] for c in TONES]) for i in range(3)], -1)
    return np.clip(rgb * np.array(TINTS.get(name, (1, 1, 1))), 0, 255)


def near(img: Image.Image, name: str) -> Image.Image:
    """Lower half of the painting with the paper cut away, for a drifting near layer."""
    w, h = img.size
    crop = img.crop((0, int(h * 0.45), w, h))
    lum = np.asarray(crop.convert("L").filter(ImageFilter.GaussianBlur(3)), float) / 255
    rows = np.linspace(0, 1, crop.size[1])[:, None]
    alpha = np.clip((0.78 - lum) * 3.0, 0, 1) * np.clip(rows * 3, 0, 1)
    rgb = tone(crop, name) * 0.8
    return Image.fromarray(np.dstack([rgb, alpha * 255]).astype("uint8"), "RGBA")


def sky() -> Image.Image:
    rng = np.random.default_rng(9)
    img = Image.new("RGBA", (1080, 900), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for _ in range(140):
        x, y, r = rng.uniform(0, 1080), rng.uniform(0, 900), rng.uniform(1, 3)
        d.ellipse((x - r, y - r, x + r, y + r), fill=(242, 235, 217, int(rng.uniform(60, 220) * (1 - y / 1100))))
    return img


def pine() -> Image.Image:
    """Silhouette of a pine leaning in from the left edge."""
    rng = np.random.default_rng(4)
    s = 2
    img = Image.new("L", (520 * s, 760 * s), 0)
    d = ImageDraw.Draw(img)
    trunk = [(-20, 760), (60, 600), (50, 460), (120, 330), (150, 200), (240, 120)]
    for i in range(len(trunk) - 1):
        (x0, y0), (x1, y1) = trunk[i], trunk[i + 1]
        width = int((46 - i * 7) * s)
        d.line((x0 * s, y0 * s, x1 * s, y1 * s), fill=255, width=width)
        d.ellipse(((x1) * s - width / 2, y1 * s - width / 2, x1 * s + width / 2, y1 * s + width / 2), fill=255)
    pads = [(250, 110, 150, 2), (330, 250, 130, 3), (90, 230, 120, 3), (260, 400, 110, 2), (60, 120, 100, 4)]
    for x, y, r, at in pads:
        bx, by = trunk[min(at + 1, 5)] if y < 300 else trunk[2]
        d.line((bx * s, by * s, x * s, y * s), fill=255, width=12 * s)
        for _ in range(260):
            a = rng.uniform(0, math.tau)
            k = math.sqrt(rng.uniform(0, 1))
            px, py = x + math.cos(a) * r * k, y + math.sin(a) * r * 0.32 * k
            for _ in range(5):
                b = rng.uniform(math.pi, math.tau)
                ln = rng.uniform(10, 24)
                d.line((px * s, py * s, (px + math.cos(b) * ln) * s, (py + math.sin(b) * ln) * s), fill=255, width=3 * s)
    mask = img.resize((520, 760), Image.LANCZOS)
    out = Image.new("RGBA", mask.size, (10, 17, 16, 255))
    out.putalpha(mask)
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for path in sorted((ROOT / "assets" / "bg").glob("*.webp")):
        img = Image.open(path)
        Image.fromarray(tone(img, path.stem).astype("uint8")).save(OUT / f"{path.stem}.webp", quality=82)
        if path.stem in HOMES:
            near(img, path.stem).save(OUT / f"{path.stem}_near.webp", quality=80)
    sky().save(OUT / "stars.webp", quality=85)
    pine().save(OUT / "pine.webp", quality=85)


if __name__ == "__main__":
    main()
