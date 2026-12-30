#!/usr/bin/env python3
"""Assemble a symmetric 9-slice frame from one corner and one edge strip.

The corner is the top-left piece. The strip is the top edge. Both are mirrored and
rotated into the other sides, so the frame is perfectly symmetric.
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageOps


def build(corner: Image.Image, strip: Image.Image, fill: tuple[int, int, int, int],
          span: int = 32) -> Image.Image:
    c = corner.width
    size = c * 2 + span
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(Image.new("RGBA", (span, span), fill), (c, c))
    edge = Image.new("RGBA", (span, c))
    for x in range(0, span, strip.width):
        edge.paste(strip, (x, 0))
    out.paste(edge, (c, 0))
    out.paste(ImageOps.flip(edge), (c, c + span))
    out.paste(edge.transpose(Image.Transpose.TRANSPOSE), (0, c))
    out.paste(ImageOps.mirror(edge.transpose(Image.Transpose.TRANSPOSE)), (c + span, c))
    out.paste(corner, (0, 0))
    out.paste(ImageOps.mirror(corner), (c + span, 0))
    out.paste(ImageOps.flip(corner), (0, c + span))
    out.paste(ImageOps.flip(ImageOps.mirror(corner)), (c + span, c + span))
    return out


def chroma_key(img: Image.Image, key: tuple[int, int, int] = (0, 255, 0), tol: int = 90) -> Image.Image:
    """Drop a flat key color and pull its spill out of the soft edge."""
    img = img.convert("RGBA")
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            dist = abs(r - key[0]) + abs(g - key[1]) + abs(b - key[2])
            if dist < tol:
                px[x, y] = (0, 0, 0, 0)
            elif g > max(r, b):
                px[x, y] = (r, max(r, b), b, a)
    return img


def zoom_check(frame: Image.Image, path: Path) -> None:
    back = Image.new("RGBA", frame.size, (15, 21, 20, 255))
    back.alpha_composite(frame)
    back.resize((frame.width * 3, frame.height * 3), Image.NEAREST).save(path)


if __name__ == "__main__":
    corner_path, strip_path, out_path = sys.argv[1:4]
    corner_img = chroma_key(Image.open(corner_path))
    strip_img = chroma_key(Image.open(strip_path))
    build(corner_img, strip_img, (26, 36, 35, 255)).save(out_path)
