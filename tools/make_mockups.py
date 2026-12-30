#!/usr/bin/env python3
"""Compose layout mockups in direction A from the UI kit and render them with headless Chrome.

Usage: python tools/make_mockups.py [path-to-chrome]
Text areas are blank bars. Output goes to docs/mockups/.
"""

from __future__ import annotations

import math
import random
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "mockups"
CHROME = sys.argv[1] if len(sys.argv) > 1 else "C:/Program Files/Google/Chrome/Application/chrome.exe"
TMP = Path(tempfile.mkdtemp())
A = (ROOT / "assets").as_uri()
GOLD, JADE, RED, LIGHT, MUTED, AZURE, VIOLET = "#E6BD5A", "#4FB69A", "#C8402F", "#F2EBD9", "#B5B0A0", "#4A8BC4", "#A66BD6"
TIERS = ["mortal", "spirit", "earth", "heaven", "immortal"]

CSS = f"""
@font-face{{font-family:B;src:url({A}/fonts/MaShanZheng-Subset.ttf)}}
body{{margin:0;width:1080px;height:1920px;overflow:hidden;background:#0F1514;position:relative}}
div{{position:absolute;box-sizing:border-box}}
.f{{border-style:solid;border-image-repeat:stretch}}
.g{{font-family:B;line-height:1;text-align:center}}
"""


def box(x, y, w, h, css="", inner=""):
    return f'<div style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{css}">{inner}</div>'


def img(src, x, y, w, h, css=""):
    return box(x, y, w, h, f"background:url({A}/ui/{src}.png) center/100% 100% no-repeat;{css}")


def frame(src, m, x, y, w, h, css=""):
    return f'<div class="f" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;border-width:{m}px;border-image:url({A}/ui/kit/{src}.png) {m} fill;{css}"></div>'


def ic(name, cx, cy, s, col=GOLD, css=""):
    u = f"url({A}/ui/icons/{name}.svg) center/contain no-repeat"
    return box(cx - s / 2, cy - s / 2, s, s, f"background:{col};-webkit-mask:{u};{css}")


def txt(x, y, w, h=22, col=LIGHT, op=.8):
    return box(x, y, w, h, f"background:{col};opacity:{op};border-radius:{h/2}px")


def glow(cx, cy, r, col, op=.6):
    return box(cx - r, cy - r, 2 * r, 2 * r, f"border-radius:50%;background:radial-gradient({col},transparent 68%);opacity:{op}")


def glyph(ch, cx, cy, s, col=LIGHT, op=1):
    return f'<div class="g" style="left:{cx-s/2}px;top:{cy-s/2}px;width:{s}px;font-size:{s}px;color:{col};opacity:{op}">{ch}</div>'


def night(name):
    p = TMP / f"{name}.jpg"
    if not p.exists():
        a = np.asarray(Image.open(ROOT / f"assets/bg/{name}.webp").convert("L"), float) / 255
        a = np.clip((a - .08) / .84, 0, 1)
        xs, cs = [0, .35, .7, 1], [(7, 12, 12), (20, 32, 31), (44, 68, 65), (78, 111, 104)]
        Image.fromarray(np.stack([np.interp(a, xs, [c[i] for c in cs]) for i in range(3)], -1).astype("uint8")).save(p)
    return p.as_uri()


def bg(name, op=1, y=0, h=1920):
    return box(0, y, 1080, h, f"background:url({night(name)}) center/cover;opacity:{op}")


def primary(x, y, w=700, h=128):
    return (box(x, y, w, h, f"box-shadow:0 0 70px 10px {GOLD}88;border-radius:40px") + frame("btn_primary", 44, x, y, w, h)
            + txt(x + w / 2 - 130, y + h / 2 - 14, 260, 28, "#2B2620"))


def second(x, y, w, h=96, kind="btn_secondary"):
    return frame(kind, 28, x, y, w, h) + txt(x + w / 2 - min(90, w / 4), y + h / 2 - 11, min(180, w / 2))


def rnd(name, cx, cy, s=120, col=GOLD, kind="round"):
    return img(f"kit/{kind}", cx - s / 2, cy - s / 2, s, s) + ic(name, cx, cy, s * .52, col)


def bar(x, y, w, f, kind="bar_qi", h=32):
    return frame("bar_track", 15, x, y, w, h) + frame(kind, 15, x, y, max(32, w * f), h)


def slot(x, y, tier, name, s=160, col=LIGHT):
    return img(f"kit/slot_{tier}", x, y, s, s) + ic(name, x + s / 2, y + s / 2, s * .55, col)


def chip(x, y, w, name, col=GOLD, kind="chip"):
    return frame(kind, 27, x, y, w, 56) + ic(name, x + 32, y + 28, 32, col) + txt(x + 60, y + 20, w - 84, 16)


def hud(active):
    o = box(0, 0, 1080, 300, "background:linear-gradient(#0F1514ee,#0F1514aa 60%,transparent)")
    o += img("kit/seal_red", 32, 40, 112, 112) + ic("seal_peak", 88, 96, 64, LIGHT)
    o += frame("panel_lacquer", 40, 160, 44, 340, 64) + txt(190, 66, 220, 20, GOLD) + bar(164, 124, 300, .7, "bar_gold", 30)
    o += chip(530, 48, 220, "stones", JADE) + chip(766, 48, 170, "insight", GOLD) + rnd("bag", 996, 76, 96)
    o += frame("chip_gold", 27, 32, 176, 640, 64) + ic("goal", 72, 208, 34) + txt(110, 199, 420, 18) + ic("next", 636, 208, 28)
    o += frame("tabbar", 8, 0, 1760, 1080, 160)
    for i, n in enumerate(["cultivate", "adventure", "cave", "sect", "dao"]):
        cx = 108 + i * 216
        if i == active:
            o += img("kit/tab_on", cx - 48, 1772, 96, 96) + ic(n, cx, 1820, 60, LIGHT) + txt(cx - 50, 1884, 100, 14, GOLD)
        else:
            o += ic(n, cx, 1820, 60, MUTED) + txt(cx - 50, 1884, 100, 14, MUTED, .5)
    return o + img("kit/dot", 108 + 216 * 4 + 30, 1780, 28, 28)


def sheet(y):
    return box(0, 0, 1080, 1920, "background:#0F151499") + frame("sheet", 40, 0, y, 1080, 1920 - y) + txt(480, y + 20, 120, 10, MUTED, .5)


def row(y, name, col=GOLD, kind="btn_secondary", x=32, w=1016):
    return (frame("panel_plain", 40, x, y, w, 144) + ic(name, x + 80, y + 72, 72, col) + txt(x + 144, y + 42, 340, 24)
            + txt(x + 144, y + 86, 240, 16, MUTED, .6) + ic("stones", x + w - 330, y + 72, 36, JADE) + txt(x + w - 300, y + 63, 60, 18)
            + second(x + w - 220, y + 24, 196, 96, kind))


def title():
    o = bg("azure_peaks") + glow(540, 560, 520, "#9FD8C6", .5) + img("scene/moon", 390, 410, 300, 300, "opacity:.9")
    for i in range(9):
        a = math.pi * (1.1 + .8 * i / 8)
        o += glow(540 + 420 * math.cos(a), 640 + 420 * math.sin(a), 40, GOLD, .9)
    o += glyph("仙", 540, 560, 300, "#0F1514", .85) + txt(240, 820, 600, 56, GOLD, .95) + txt(390, 910, 300, 22, MUTED)
    o += img("kit/seal_red", 860, 800, 80, 80)
    o += box(0, 1000, 1080, 920, "background:linear-gradient(transparent,#0F1514 55%)")
    o += primary(190, 1300) + second(290, 1470, 500) + second(290, 1590, 500) + txt(460, 1820, 160, 16, MUTED, .5)
    return o


def ceremony():
    o = bg("tribulation", .7) + glow(540, 760, 640, JADE, .6) + glow(540, 760, 360, GOLD, .6)
    o += ic_mask("kit/runes", 540, 760, 900, GOLD, .8) + ic_mask("kit/runes", 540, 760, 560, JADE, .7)
    o += '<svg style="position:absolute" width="1080" height="1920"><path d="M200 0 260 160 210 200 320 420 290 450 400 640M900 0 820 200 870 230 740 460 780 480 680 640" stroke="#E4FFF5" stroke-width="8" fill="none" style="filter:drop-shadow(0 0 16px #4FB69A)"/></svg>'
    o += img("scene/cultivator", 300, 520, 480, 480) + img("kit/seal_red", 800, 300, 180, 180, "transform:rotate(-8deg)") + glyph("基", 890, 390, 120)
    o += txt(290, 1240, 500, 60, GOLD, .95)
    o += frame("panel_lacquer", 40, 140, 1340, 800, 260)
    for i, n in enumerate(["heart", "attack", "hourglass"]):
        o += ic(n, 220, 1400 + i * 70, 44, JADE) + txt(270, 1390 + i * 70, 240, 20) + ic("up", 700, 1400 + i * 70, 32, JADE) + txt(740, 1390 + i * 70, 120, 20, JADE)
    return o + primary(190, 1660)


def ic_mask(src, cx, cy, s, col, op=1):
    return box(cx - s / 2, cy - s / 2, s, s, f"background:{col};opacity:{op};-webkit-mask:url({A}/ui/{src}.png) center/contain no-repeat")


def combat():
    o = bg("misty_woods") + box(0, 0, 1080, 360, "background:linear-gradient(#0F1514,#0F151400)")
    o += txt(340, 70, 400, 36) + ic("el_wood", 290, 88, 52, "#69B957") + frame("panel_lacquer", 40, 60, 140, 960, 80)
    o += box(110, 164, 700, 32, f"background:{LIGHT};opacity:.5;border-radius:16px") + bar(100, 164, 880, .6, "bar_hp")
    o += glow(540, 620, 380, "#69B957", .45) + ic("b_wolf", 540, 640, 420, "#070C0C", "filter:none")
    o += box(300, 380, 480, 480, f"border:6px solid {RED};border-radius:50%;box-shadow:0 0 30px {RED}")
    o += box(390, 470, 300, 300, f"border:4px dashed {GOLD};border-radius:50%")
    o += glow(480, 600, 30, "#69B957", 1) + glow(600, 600, 30, "#69B957", 1)
    o += rnd("attack", 540, 330, 110, "#E8786A") + txt(760, 470, 140, 50, "#E4572E", .95)
    o += box(0, 900, 1080, 1020, "background:linear-gradient(transparent,#0F1514 20%)")
    o += bar(80, 1040, 920, .8, "bar_hp") + bar(80, 1090, 920, .5, "bar_qi", 30)
    els = [("el_wood", "#69B957"), ("el_fire", "#E4572E"), ("el_earth", "#C9A24B"), ("el_metal", "#C9D3DB")]
    o += box(390, 1168, 300, 6, f"background:linear-gradient(90deg,{GOLD} 60%,#2A3836 60%)")
    for i, (n, c) in enumerate(els):
        o += box(366 + i * 100, 1147, 48, 48, f"border-radius:50%;background:{c if i<3 else '#2A3836'};border:3px solid #0F1514")
    for i in range(8):
        n, c = els[i % 4]
        cx, cy = 180 + (i % 4) * 240, 1320 + (i // 4) * 190
        o += rnd(n, cx, cy, 160, c, "round_on" if i == 0 else "round")
        if i in (2, 5):
            o += box(cx - 80, cy - 80, 160, 160, "border-radius:50%;background:conic-gradient(#0F1514dd 65%,transparent 0)")
    o += rnd("pills", 110, 1760, 110) + rnd("dodge", 250, 1760, 110) + primary(330, 1696, 420) + rnd("auto", 830, 1760, 110) + rnd("pause", 970, 1760, 110)
    return o


def adventure():
    o = bg("realm_map") + hud(1)
    o += frame("panel_lacquer", 40, 32, 270, 1016, 130) + txt(80, 305, 360, 32, GOLD) + bar(80, 355, 600, .4, "bar_gold", 30)
    o += rnd("prev", 850, 335, 90) + rnd("next", 970, 335, 90)
    pts = [(300, 1380), (620, 1290), (800, 1120), (480, 1040), (260, 880), (560, 760), (820, 640), (540, 520)]
    kinds = ["hunt", "gather", "hunt", "event", "treasure", "hunt", "gather", "boss"]
    path = " ".join(f"{x},{y}" for x, y in pts)
    o += f'<svg style="position:absolute" width="1080" height="1920"><polyline points="{path}" fill="none" stroke="{GOLD}" stroke-width="6" stroke-dasharray="18 14" opacity=".7"/></svg>'
    for i, ((x, y), k) in enumerate(zip(pts, kinds)):
        if i == 3:
            o += glow(x, y, 160, GOLD, .9)
        o += rnd(k, x, y, 170 if k == "boss" else 120, "#E8786A" if k == "boss" else GOLD, "round_on" if i == 3 else "round")
        o += txt(x - 60, y + (96 if k == "boss" else 72), 120, 14)
    o += box(0, 1440, 1080, 320, "background:linear-gradient(transparent,#0F1514 30%)")
    o += primary(240, 1470, 600, 116)
    for i, n in enumerate(["wander", "techniques", "realm", "puppet"]):
        o += rnd(n, 180 + i * 240, 1670, 100, GOLD if i < 2 else MUTED, "round" if i < 2 else "round_off")
    return o


def bag():
    o = bg("misty_woods", .4) + hud(0)
    for i, n in enumerate(["weapon", "robe", "ring", "talisman"]):
        o += slot(140 + i * 210, 290, TIERS[i % 3 + 1], n)
    for i in range(5):
        o += frame("chip_on" if i == 0 else "chip", 27, 40 + i * 204, 490, 188, 60)
    names = ["herb", "pill", "ore", "core", "mat", "incense", "talisman", "weapon", "ring", "robe"]
    for i in range(10):
        o += slot(76 + (i % 5) * 192, 590 + (i // 5) * 190, TIERS[[0, 1, 0, 2, 0, 1, 1, 3, 2, 4][i]], names[i])
    o += img("kit/slot_select", 76 + 2 * 192, 780, 160, 160)
    o += sheet(1000) + glow(220, 1210, 200, VIOLET, .7) + slot(100, 1090, "heaven", "weapon", 240)
    o += txt(390, 1120, 420, 40) + chip(390, 1190, 220, "sparkle", VIOLET) + txt(390, 1280, 300, 18, MUTED, .6)
    for i in range(3):
        y = 1380 + i * 70
        o += txt(100, y + 16, 260, 22) + txt(520, y + 16, 100, 22) + chip(720, y, 200, "up" if i < 2 else "down", JADE if i < 2 else "#E8786A", "chip_jade" if i < 2 else "chip_red")
    return o + primary(190, 1620) + second(190, 1780, 340) + second(550, 1780, 340)


def cave():
    o = bg("cave") + hud(2)
    spots = [("array", 540, 480), ("tower", 270, 720), ("furnace", 800, 760), ("forge", 300, 1110), ("garden", 780, 1110)]
    for i, (n, x, y) in enumerate(spots):
        h = 400 if n == "tower" else 300
        o += glow(x, y, 220, "#0F1514", .9) + img(f"scene/{n}", x - 150, y - h / 2, 300, h)
        o += frame("chip", 27, x - 110, y + h / 2 - 10, 220, 56) + txt(x - 70, y + h / 2 + 10, 140, 16)
        if i == 3:
            o += box(x + 80, y - 150, 90, 90, f"border-radius:50%;background:conic-gradient({GOLD} 70%,#2A3836 0)") + box(x + 92, y - 138, 66, 66, "border-radius:50%;background:#1A2423")
        if i == 4:
            o += img("kit/dot", x + 110, y - 40, 28, 28)
    o += box(0, 1340, 1080, 420, "background:linear-gradient(transparent,#0F1514 30%)")
    o += frame("panel_lacquer", 40, 32, 1400, 1016, 130) + ic("forge", 110, 1465, 60) + txt(170, 1435, 300, 22) + bar(170, 1475, 820, .7, "bar_gold", 30)
    return o + primary(190, 1580)


def dao():
    rng = random.Random(4)
    o = box(0, 0, 1080, 1920, "background:radial-gradient(circle at 50% 40%,#1F3A3A,#0F1514 70%)")
    o += "".join(box(rng.uniform(0, 1080), rng.uniform(200, 1500), 4, 4, f"background:{LIGHT};opacity:{rng.uniform(.2,.7):.2f};border-radius:50%") for _ in range(90))
    o += hud(4)
    pts = [(540, 1300), (400, 1140), (680, 1140), (300, 960), (540, 960), (780, 960), (200, 760), (420, 760), (660, 760), (880, 760), (540, 560)]
    links = [(0, 1), (0, 2), (1, 3), (1, 4), (2, 4), (2, 5), (3, 6), (4, 7), (4, 8), (5, 9), (7, 10), (8, 10)]
    svg = ""
    for a, b in links:
        on = b < 5
        svg += f'<line x1="{pts[a][0]}" y1="{pts[a][1]}" x2="{pts[b][0]}" y2="{pts[b][1]}" stroke="{GOLD if on else "#2A3836"}" stroke-width="{6 if on else 4}"/>'
    o += f'<svg style="position:absolute" width="1080" height="1920">{svg}</svg>'
    for i, (x, y) in enumerate(pts):
        if i < 5:
            o += glow(x, y, 90, GOLD, .8) + rnd("sparkle", x, y, 90, GOLD, "round_on")
        else:
            o += rnd("insight" if i < 10 else "heavens", x, y, 90 if i < 10 else 140, JADE if i < 7 else "#4A5A57", "round" if i < 7 else "round_off")
    o += chip(380, 280, 320, "insight")
    for i, n in enumerate(["mandate", "achievement", "codex", "ranking", "rebirth"]):
        o += rnd(n, 140 + i * 200, 1450, 100)
    o += frame("panel_lacquer", 40, 32, 1530, 1016, 200) + txt(80, 1580, 360, 30, GOLD) + txt(80, 1640, 460, 18, MUTED, .6) + primary(620, 1570, 390, 120)
    return o


def codex():
    o = bg("sunken_jade", .4) + hud(4) + txt(80, 290, 300, 44, GOLD) + bar(80, 370, 920, .5, "bar_gold")
    for i in range(4):
        o += rnd("gift", 310 + i * 230 - (20 if i == 3 else 0), 386, 72, GOLD, "round_on" if i < 2 else "round")
    for i in range(5):
        o += frame("chip_on" if i == 1 else "chip", 27, 40 + i * 204, 460, 188, 60)
    beasts = ["b_hare", "b_fox", "b_toad", "b_hawk", "b_wolf", "b_goat", "b_crane", "b_moth", "b_scorpion", "b_lizard", "b_serpent", "b_crab"]
    for i in range(20):
        x, y = 76 + (i % 5) * 192, 570 + (i // 5) * 200
        o += slot(x, y, TIERS[i % 3], beasts[i % 12]) if i < 11 else img("kit/slot_empty", x, y, 160, 160) + ic(beasts[i % 12], x + 80, y + 80, 88, "#2A3836")
    return o + primary(190, 1560)


def ranking():
    o = bg("frostpeak_ruins", .4) + hud(4) + txt(80, 290, 420, 44, GOLD)
    for i, (x, h) in enumerate([(540, 300), (240, 220), (840, 180)]):
        o += frame("panel_lacquer", 40, x - 130, 860 - h, 260, h) + img("kit/seal_red" if i == 0 else "kit/seal_gold", x - 60, 860 - h - 140, 120, 120)
        o += ic(["seal_dragon", "seal_tiger", "seal_crane"][i], x, 860 - h - 80, 70, LIGHT) + txt(x - 80, 860 - h + 50, 160, 20)
    for i in range(4):
        y = 900 + i * 156
        o += frame("btn_selected" if i == 2 else "panel_plain", 28, 32, y, 1016, 140) + txt(70, y + 58, 60, 24, GOLD)
        o += img("kit/seal_jade", 160, y + 26, 88, 88) + txt(280, y + 44, 300, 24) + txt(280, y + 86, 180, 14, MUTED, .6) + txt(860, y + 58, 140, 24, GOLD)
    return o + primary(190, 1580)


SCREENS = {"title": title, "breakthrough": ceremony, "combat": combat, "adventure": adventure, "bag": bag,
           "cave": cave, "dao": dao, "codex": codex, "rankings": ranking}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in SCREENS.items():
        page, shot = TMP / f"{name}.html", TMP / f"{name}.png"
        page.write_text(f'<meta charset="utf-8"><style>{CSS}</style><body>{fn()}</body>', encoding="utf-8")
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
                        f"--user-data-dir={TMP/'p'}", "--window-size=1080,1920", "--force-device-scale-factor=1",
                        f"--screenshot={shot}", page.as_uri()], capture_output=True, timeout=90, check=True)
        Image.open(shot).convert("RGB").save(OUT / f"{name}.jpg", quality=88)


if __name__ == "__main__":
    main()
