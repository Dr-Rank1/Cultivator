#!/usr/bin/env python3
"""Build launcher and adaptive icon layers from the seal app icon."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets" / "ui" / "app_icon.png"
OUT = ROOT / "assets" / "ui"
PAPER = (243, 237, 226, 255)


def _knockout(image: Image.Image) -> Image.Image:
    pixels = image.load()
    for y in range(image.size[1]):
        for x in range(image.size[0]):
            r, g, b, a = pixels[x, y]
            ink = r > 110 and r > g + 36 and r > b + 36
            if not ink:
                pixels[x, y] = (r, g, b, 0)
            else:
                pixels[x, y] = (r, g, b, a)
    return image


def main() -> None:
    seal = _knockout(Image.open(SRC).convert("RGBA"))
    bg = Image.new("RGBA", (432, 432), PAPER)
    bg.save(OUT / "icon_bg.png")
    fitted = seal.resize((280, 280), Image.Resampling.LANCZOS)
    fg = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    fg.paste(fitted, (76, 76), fitted)
    fg.save(OUT / "icon_fg.png")
    mono_stamp = Image.new("RGBA", fitted.size, (0, 0, 0, 0))
    src_px = fitted.load()
    dst_px = mono_stamp.load()
    for y in range(fitted.size[1]):
        for x in range(fitted.size[0]):
            _r, _g, _b, alpha = src_px[x, y]
            if alpha > 24:
                dst_px[x, y] = (255, 255, 255, alpha)
    mono = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    mono.paste(mono_stamp, (76, 76), mono_stamp)
    mono.save(OUT / "icon_mono.png")
    main_icon = Image.open(SRC).convert("RGBA").resize((192, 192), Image.Resampling.LANCZOS)
    main_icon.save(OUT / "icon_192.png")
    print("wrote adaptive icon layers")


if __name__ == "__main__":
    main()
