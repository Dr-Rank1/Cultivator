#!/usr/bin/env python3
"""Draw the ink-night UI kit: 9-slice frames, bars, slot frames, seals, glows, and masks.

Colors come from docs/DESIGN.md. Margins are written to assets/ui/kit/README.md.
"""

from __future__ import annotations

import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from build_frame import build, zoom_check

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "ui" / "kit"
S = 4  # supersampling
MARGINS: dict[str, tuple[int, int, int, int]] = {}

NIGHT, MIST, SLATE, PAPER = "0F1514", "1A2423", "2A3836", "E9E0C9"
LIGHT, DARK = "F2EBD9", "2B2620"
GOLD, GOLD2, JADE, JADE2 = "E6BD5A", "B88A2E", "4FB69A", "2D7A68"
RED, RED2 = "C8402F", "8E2418"
RARITY = {"mortal": "A89F8D", "spirit": "4FB69A", "earth": "4A8BC4", "heaven": "A66BD6", "immortal": "E6BD5A"}


def c(h: str, a: int = 255) -> tuple[int, int, int, int]:
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def mix(a: str, b: str, t: float) -> tuple[int, int, int, int]:
    x, y = c(a), c(b)
    return tuple(round(x[i] + (y[i] - x[i]) * t) for i in range(3)) + (255,)


class Canvas:
    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def rr(self, box, r, fill=None, line=None, width=0):
        self.d.rounded_rectangle([v * S for v in box], r * S, fill=fill, outline=line, width=int(width * S))

    def poly(self, pts, fill=None, line=None, width=0):
        p = [(x * S, y * S) for x, y in pts]
        if fill:
            self.d.polygon(p, fill=fill)
        if line:
            self.d.line(p + [p[0], p[1]], fill=line, width=int(width * S), joint="curve")

    def line(self, pts, col, width):
        self.d.line([(x * S, y * S) for x, y in pts], fill=col, width=int(width * S), joint="curve")

    def circ(self, x, y, r, fill=None, line=None, width=0):
        self.d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=fill, outline=line,
                       width=int(width * S))

    def diamond(self, x, y, r, fill, line=None, width=0):
        self.poly([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], fill, line, width)

    def shade(self, top, bottom):
        """Vertical gradient over the opaque area, keeping alpha."""
        a = np.asarray(self.img, float)
        t = np.linspace(0, 1, a.shape[0])[:, None, None]
        g = np.array(top[:3], float) * (1 - t) + np.array(bottom[:3], float) * t
        a[..., :3] = g
        self.img = Image.fromarray(a.astype("uint8"))
        self.d = ImageDraw.Draw(self.img)

    def done(self) -> Image.Image:
        return self.img.convert("RGBa").resize((self.w, self.h), Image.LANCZOS).convert("RGBA")


def save(name: str, img: Image.Image, m=None) -> None:
    img.save(OUT / f"{name}.png", optimize=True)
    if m is not None:
        MARGINS[name] = (m, m, m, m) if isinstance(m, int) else m


def chamfer(w, h, k, i=0):
    return [(i + k, i), (w - i - k, i), (w - i, i + k), (w - i, h - i - k), (w - i - k, h - i), (i + k, h - i),
            (i, h - i - k), (i, i + k)]


def plaque(name, top, bottom, edge, inner, gem=None):
    w, h = 192, 128
    cv = Canvas(w, h)
    cv.poly(chamfer(w, h, 26, 2), fill=c(top))
    cv.shade(c(top), c(bottom))
    cv.poly(chamfer(w, h, 26, 2), line=c(edge), width=4)
    cv.poly(chamfer(w, h, 21, 11), line=mix(top, inner, .6), width=2)
    if gem:
        for x in (28, w - 28):
            cv.diamond(x, h / 2, 10, c(gem), c(edge), 2)
    save(name, cv.done(), (44, 44, 44, 44))


def framed(name, fill, edge, accent, kind="lacquer"):
    """Built from one corner and one strip through build_frame."""
    n = 40
    corner, strip = Canvas(n, n), Canvas(8, n)
    for cv, is_corner in ((corner, True), (strip, False)):
        if is_corner:
            cv.rr((2, 2, n * 3, n * 3), 20, fill=c(fill), line=c(edge), width=3)
        else:
            cv.d.rectangle([0, 2 * S, 8 * S, n * S], fill=c(fill))
            cv.d.rectangle([0, 2 * S, 8 * S, 5 * S], fill=c(edge))
        if kind == "lacquer":
            if is_corner:
                cv.rr((9, 9, n * 3, n * 3), 13, line=mix(fill, accent, .43), width=1.5)
            else:
                cv.d.rectangle([0, 9 * S, 8 * S, int(10.5 * S)], fill=mix(fill, accent, .43))
    if kind == "lacquer":
        corner.line([(16, 36), (16, 16), (36, 16)], c(accent), 3)
        corner.line([(23, 29), (23, 23), (29, 23)], c(accent), 2)
    save(name, build(corner.done(), strip.done(), c(fill)), n)


def buttons():
    plaque("btn_primary", "F0D07E", GOLD2, "F7E7B8", "7A5A1C", RED2)
    plaque("btn_primary_down", GOLD2, "8F6A22", GOLD, "6A4C16", RED2)
    plaque("btn_primary_off", SLATE, MIST, "4A5A57", "4A5A57")
    plaque("btn_primary_ready", "F7E0A0", "C99A38", "FFF4D6", "7A5A1C", RED)
    for name, fill, edge, w in (("btn_secondary", MIST, "5C5A40", 2), ("btn_secondary_down", SLATE, GOLD, 3),
                                ("btn_secondary_off", "141C1B", SLATE, 2), ("btn_selected", "2E2C1E", GOLD, 4),
                                ("btn_danger", RED2, RED, 2), ("btn_danger_down", "6E1B12", RED, 3),
                                ("btn_claim", GOLD, "F7E7B8", 3)):
        cv = Canvas(96, 96)
        cv.rr((2, 2, 94, 94), 20, fill=c(fill), line=c(edge), width=w)
        save(name, cv.done(), 28)
    for name, fill, edge, w in (("round", MIST, GOLD2, 4), ("round_down", SLATE, GOLD, 4),
                                ("round_off", "141C1B", SLATE, 3), ("round_on", "2E2C1E", GOLD, 5)):
        cv = Canvas(128, 128)
        cv.circ(64, 64, 61, fill=c(fill), line=c(edge), width=w)
        cv.circ(64, 64, 52, line=mix(fill, edge, .45), width=1.5)
        save(name, cv.done())
    for name, fill, edge in (("chip", MIST, "5C5A40"), ("chip_on", JADE, JADE), ("chip_gold", "3A321C", GOLD),
                             ("chip_red", "3A1A16", RED), ("chip_jade", "17302A", JADE2),
                             ("chip_azure", "17262F", "4A8BC4")):
        cv = Canvas(96, 56)
        cv.rr((1, 1, 95, 55), 27, fill=c(fill), line=c(edge), width=2)
        save(name, cv.done(), (28, 27, 28, 27))
    cv = Canvas(48, 40)
    cv.rr((1, 1, 47, 39), 19, fill=c(RED2), line=c(LIGHT), width=2.5)
    save("badge", cv.done(), (20, 19, 20, 19))
    cv = Canvas(28, 28)
    cv.circ(14, 14, 13, fill=c(RED), line=c(LIGHT), width=3)
    save("dot", cv.done())
    cv = Canvas(32, 32)
    cv.diamond(16, 16, 14, c(JADE), c(LIGHT), 2.5)
    save("new", cv.done())
    cv = Canvas(112, 112)
    cv.rr((3, 3, 109, 109), 16, fill=c(RED), line=c(GOLD), width=4)
    cv.rr((11, 11, 101, 101), 9, line=mix(RED, LIGHT, .6), width=2)
    save("tab_on", cv.done(), 24)
    cv = Canvas(64, 64)
    cv.circ(32, 32, 30, fill=c(GOLD))
    cv.circ(32, 32, 22, fill=c(MIST))
    cv.circ(32, 32, 10, fill=c(GOLD))
    save("knob", cv.done())


def panels():
    framed("panel_lacquer", MIST, GOLD2, GOLD)
    framed("panel_plain", MIST, SLATE, SLATE, "plain")
    framed("panel_toast", "141C1B", GOLD2, GOLD)
    # scroll with rolled ends left and right
    cv = Canvas(192, 192)
    cv.d.rectangle([16 * S, 12 * S, 176 * S, 180 * S], fill=c(PAPER))
    cv.d.rectangle([16 * S, 22 * S, 176 * S, 24 * S], fill=mix(PAPER, RED2, .5))
    cv.d.rectangle([16 * S, 168 * S, 176 * S, 170 * S], fill=mix(PAPER, RED2, .5))
    for x in (4, 168):
        cv.rr((x, 2, x + 20, 190), 9, fill=c(RED2), line=c(GOLD2), width=2)
        cv.d.rectangle([(x + 6) * S, 8 * S, (x + 9) * S, 182 * S], fill=c(RED))
    save("panel_scroll", cv.done(), (40, 36, 40, 36))
    cv = Canvas(128, 128)
    cv.rr((0, 0, 128, 200), 32, fill=c(MIST), line=c(GOLD2), width=3)
    save("sheet", cv.done(), (40, 40, 40, 8))
    cv = Canvas(64, 64)
    cv.d.rectangle([0, 0, 64 * S, 64 * S], fill=c("141C1B"))
    cv.d.rectangle([0, 0, 64 * S, 3 * S], fill=c(GOLD2))
    save("tabbar", cv.done(), (8, 8, 8, 8))


def bars():
    cv = Canvas(64, 32)
    cv.rr((0, 0, 64, 32), 16, fill=c(SLATE), line=c("4A5A57"), width=2)
    save("bar_track", cv.done(), (16, 15, 16, 15))
    for name, top, bot in (("bar_qi", "7FD0B8", JADE2), ("bar_hp", "E8786A", RED2), ("bar_gold", "F0D07E", GOLD2),
                           ("bar_white", "FFFFFF", "B0B0B0")):
        cv = Canvas(64, 32)
        cv.rr((2, 2, 62, 30), 14, fill=c(top))
        cv.shade(c(top), c(bot))
        cv.rr((12, 7, 52, 11), 2, fill=mix(top, "FFFFFF", .35))
        save(name, cv.done(), (16, 15, 16, 15))


def slots():
    n = 160
    for tier, col in RARITY.items():
        cv = Canvas(n, n)
        cv.rr((4, 4, n - 4, n - 4), 16, fill=c(MIST))
        cv.shade(mix(MIST, col, .22), c(NIGHT))
        if tier == "mortal":
            cv.rr((4, 4, n - 4, n - 4), 16, line=c(col), width=2)
        elif tier == "spirit":
            cv.rr((4, 4, n - 4, n - 4), 16, line=mix(MIST, col, .5), width=2)
            cv.circ(80, 80, 64, line=c(col), width=5)
        elif tier == "earth":
            cv.rr((4, 4, n - 4, n - 4), 16, line=c(col), width=4)
            cv.rr((13, 13, n - 13, n - 13), 10, line=c(col), width=2)
            for x, y in ((16, 16), (144, 16), (16, 144), (144, 144)):
                cv.circ(x, y, 8, fill=c(col), line=c(NIGHT), width=2)
        elif tier == "heaven":
            cv.rr((4, 4, n - 4, n - 4), 16, line=c(col), width=4)
            for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
                f = lambda x, y: (x if sx > 0 else n - x, y if sy > 0 else n - y)  # noqa: E731
                cv.line([f(8, 52), f(18, 40), f(18, 18), f(40, 18), f(52, 8)], c(col), 5)
                cv.diamond(*f(28, 28), 7, c(col))
        else:
            cv.rr((3, 3, n - 3, n - 3), 16, line=c(col), width=8)
            cv.rr((16, 16, n - 16, n - 16), 8, line=c("F7E7B8"), width=2)
            for x, y in ((80, 9), (80, 151), (9, 80), (151, 80)):
                cv.diamond(x, y, 11, c("F7E7B8"), c(GOLD2), 2)
            for x, y in ((14, 14), (146, 14), (14, 146), (146, 146)):
                cv.diamond(x, y, 13, c(col), c("F7E7B8"), 2)
        save(f"slot_{tier}", cv.done())
    cv = Canvas(n, n)
    cv.rr((4, 4, n - 4, n - 4), 16, fill=c(NIGHT, 160), line=c(SLATE), width=3)
    save("slot_empty", cv.done())
    cv = Canvas(n, n)
    cv.rr((2, 2, n - 2, n - 2), 18, line=c(LIGHT), width=6)
    save("slot_select", cv.done())


def seals():
    rng = random.Random(5)
    for name, col in (("seal_red", RED), ("seal_gold", GOLD2), ("seal_jade", JADE2), ("seal_azure", "2F5F8A")):
        cv = Canvas(128, 128)
        cv.rr((6, 6, 122, 122), 12, fill=c(col))
        cv.rr((15, 15, 113, 113), 6, line=mix(col, LIGHT, .85), width=3)
        img = cv.done()
        a = np.asarray(img).copy()
        noise = np.random.default_rng(rng.randint(0, 99)).random(a.shape[:2])
        a[..., 3] = np.where((noise > .99) & (a[..., 3] > 200), 170, a[..., 3])
        save(name, Image.fromarray(a))


def soft():
    y, x = np.mgrid[-1:1:128j, -1:1:128j]
    r = np.sqrt(x * x + y * y)
    a = np.clip(1 - r, 0, 1) ** 2
    img = np.full((128, 128, 4), 255, "uint8")
    img[..., 3] = (a * 255).astype("uint8")
    save("glow", Image.fromarray(img))
    img[..., 3] = (np.clip((1 - r) * 3, 0, 1) * 255).astype("uint8")
    save("mote", Image.fromarray(img).resize((32, 32), Image.LANCZOS))
    g = np.full((256, 8, 4), 255, "uint8")
    g[..., 3] = (np.linspace(0, 1, 256) ** 1.4 * 255)[:, None].astype("uint8")
    save("fade", Image.fromarray(g))
    # square glow for 9-slice halos
    m = Image.new("L", (128, 128), 0)
    ImageDraw.Draw(m).rounded_rectangle((40, 40, 88, 88), 16, fill=255)
    halo = Image.new("RGBA", (128, 128), (255, 255, 255, 0))
    halo.putalpha(m.filter(ImageFilter.GaussianBlur(13)).point(lambda v: min(255, v * 2)))
    save("halo", halo, 60)


def noise(w, h, seed, scales=(4, 8, 16, 32)):
    rng = np.random.default_rng(seed)
    acc = np.zeros((h, w))
    for i, s in enumerate(scales):
        small = Image.fromarray((rng.random((max(2, s * h // w), s)) * 255).astype("uint8"))
        acc += np.asarray(small.resize((w, h), Image.BICUBIC), float) / 255 / (i + 1)
    return (acc - acc.min()) / (acc.max() - acc.min())


def masks():
    w, h = 270, 480
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    n = noise(w, h, 3)
    bristle = noise(w, 16, 9, (64, 128))
    bristle = np.asarray(Image.fromarray((bristle * 255).astype("uint8")).resize((w, h)), float) / 255
    wipe = np.clip(y * .7 + x * .15 + n * .2 + bristle * .1 - .05, 0, 1)
    Image.fromarray((wipe * 255).astype("uint8")).save(OUT / "mask_wipe.png")
    r = np.sqrt((x - .5) ** 2 + ((y - .5) * 1.7) ** 2)
    bloom = np.clip(r * .9 + n * .3 - .1, 0, 1)
    Image.fromarray((bloom * 255).astype("uint8")).save(OUT / "mask_bloom.png")
    # mist band
    w, h = 512, 160
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    env = np.sin(y * math.pi) ** 2 * np.sin(x * math.pi) ** .8
    a = np.clip((noise(w, h, 11, (6, 12, 24)) - .25) * 1.6, 0, 1) * env
    img = np.full((h, w, 4), 255, "uint8")
    img[..., 3] = (a * 255).astype("uint8")
    save("mist", Image.fromarray(img))


def rings():
    n = 512
    cv = Canvas(n, n)
    m = n / 2
    cv.circ(m, m, 250, line=c("FFFFFF"), width=5)
    cv.circ(m, m, 236, line=c("FFFFFF", 160), width=2)
    cv.circ(m, m, 180, line=c("FFFFFF"), width=3)
    cv.circ(m, m, 120, line=c("FFFFFF", 160), width=2)
    rng = random.Random(2)
    for i in range(24):
        a = i / 24 * math.tau
        ca, sa = math.cos(a), math.sin(a)
        pt = lambda u, v: (m + ca * (208 + v) - sa * u, m + sa * (208 + v) + ca * u)  # noqa: E731
        for _ in range(3):
            p = [(rng.choice((-10, 0, 10)), rng.choice((-14, 0, 14))) for _ in range(3)]
            cv.line([pt(*q) for q in p], c("FFFFFF"), 4)
    for k in (0, 1):
        cv.poly([(m + 178 * math.cos(k * math.pi / 4 + j * math.pi / 2),
                  m + 178 * math.sin(k * math.pi / 4 + j * math.pi / 2)) for j in range(4)],
                line=c("FFFFFF", 150), width=3)
    save("runes", cv.done())
    n, m = 360, 180
    cv = Canvas(n, n)
    cv.circ(m, m, 150, fill=c(MIST), line=c(GOLD), width=8)
    cv.circ(m, m, 124, fill=c(NIGHT), line=c(GOLD2), width=2)
    for i in range(36):
        a = i / 36 * math.tau
        r2 = 176 if i % 3 == 0 else 166
        cv.line([(m + 158 * math.cos(a), m + 158 * math.sin(a)), (m + r2 * math.cos(a), m + r2 * math.sin(a))],
                c(GOLD), 4 if i % 3 == 0 else 2.5)
    save("gauge", cv.done())


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for step in (buttons, panels, bars, slots, seals, soft, masks, rings):
        step()
    check = ROOT / "build" / "kit"
    check.mkdir(parents=True, exist_ok=True)
    zoom_check(Image.open(OUT / "panel_lacquer.png"), check / "panel_lacquer_3x.png")
    rows = ["# UI kit", "", "Drawn by `tools/make_kit.py` for direction A in `docs/DESIGN.md`.",
            "`panel_*` frames (except the scroll) are mirrored from one corner and one strip by `tools/build_frame.py`.",
            "", "| File | Left | Top | Right | Bottom |", "| --- | --- | --- | --- | --- |"]
    rows += [f"| `{k}.png` | {a} | {b} | {r} | {d} |" for k, (a, b, r, d) in MARGINS.items()]
    rows += ["", "Every other file here is drawn whole and has no 9-slice margins."]
    (OUT / "README.md").write_text("\n".join(rows) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
