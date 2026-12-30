#!/usr/bin/env python3
"""Build Google Play store graphics from raw 1080x1920 captures and bundled art.

Usage: python tools/make_store_assets.py <raw_capture_dir>
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "launch" / "assets"
DISPLAY = ROOT / "assets" / "fonts" / "CormorantGaramond-SemiBold.ttf"
UI = ROOT / "assets" / "fonts" / "SourceSans3-Regular.ttf"
PAPER = (0x0F, 0x15, 0x14)
INK = (0xE6, 0xBD, 0x5A)
CINNABAR = (0xC8, 0x40, 0x2F)
TITLE = "Ninefold Ascension"
TAGLINE = "Each life ends. The Dao remembers."

SHOTS = [
    ("cultivate", "Breathe. Gather qi. Break through."),
    ("combat", "Guard, parry and chain the elements"),
    ("heart", "Survive Heaven's tribulation"),
    ("event", "Meet friends and rivals on the road"),
    ("alchemy", "Brew pills, and mind the poison"),
    ("sect", "Join a sect and rise in rank"),
    ("realm", "Descend into Secret Realms"),
    ("newlife", "Begin again with a new spirit root"),
]


def font(path: Path, size: int, weight: int) -> ImageFont.FreeTypeFont:
    face = ImageFont.truetype(str(path), size)
    face.set_variation_by_axes([weight])
    return face


def framed(raw: Path, caption: str) -> Image.Image:
    band = 230
    canvas = Image.new("RGB", (1080, 1920), PAPER)
    draw = ImageDraw.Draw(canvas)
    size = 76
    face = font(DISPLAY, size, 650)
    while draw.textlength(caption, font=face) > 980:
        size -= 2
        face = font(DISPLAY, size, 650)
    draw.text((540, band // 2 - 8), caption, font=face, fill=INK, anchor="mm")
    draw.rectangle((480, band - 42, 600, band - 37), fill=CINNABAR)
    height = 1920 - band - 30
    width = round(height * 1080 / 1920)
    shot = Image.open(raw).convert("RGB").resize((width, height), Image.Resampling.LANCZOS)
    left = (1080 - width) // 2
    draw.rectangle((left - 3, band - 3, left + width + 2, band + height + 2), fill=(0xB8, 0x8A, 0x2E))
    canvas.paste(shot, (left, band))
    return canvas


def feature() -> Image.Image:
    canvas = Image.new("RGB", (1024, 500), PAPER)
    art = Image.open(ROOT / "assets" / "ui" / "night" / "azure_peaks.webp").convert("RGB")
    art = art.resize((620, round(art.height * 620 / art.width)), Image.Resampling.LANCZOS)
    art = art.crop((0, 260, 620, 760))
    mask = Image.new("L", art.size, 255)
    draw = ImageDraw.Draw(mask)
    for x in range(260):
        draw.line((x, 0, x, 500), fill=round(255 * (x / 260) ** 1.5))
    canvas.paste(art, (440, 0), mask)
    draw = ImageDraw.Draw(canvas)
    first, second = TITLE.split(" ", 1) if " " in TITLE else (TITLE, "")
    draw.text((90, 120), first, font=font(DISPLAY, 104, 700), fill=INK)
    draw.text((90, 215), second, font=font(DISPLAY, 104, 700), fill=INK)
    draw.rectangle((94, 345, 194, 350), fill=CINNABAR)
    draw.text((92, 368), TAGLINE, font=font(UI, 28, 500), fill=INK)
    return canvas


def main() -> None:
    raw_dir = Path(sys.argv[1])
    (OUT / "screenshots").mkdir(parents=True, exist_ok=True)
    for index, (name, caption) in enumerate(SHOTS, start=1):
        framed(raw_dir / f"{name}.png", caption).save(
            OUT / "screenshots" / f"{index:02d}_{name}.jpg", quality=92
        )
    feature().save(OUT / "feature_1024x500.png", optimize=True)
    icon = Image.open(ROOT / "assets" / "ui" / "app_icon.png").convert("RGBA")
    icon.resize((512, 512), Image.Resampling.LANCZOS).save(OUT / "icon_512.png", optimize=True)
    print(f"wrote store assets to {OUT}")


if __name__ == "__main__":
    main()
