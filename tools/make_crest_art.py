#!/usr/bin/env python3
"""Draw the boss silhouettes and the crest art for victories, the puppet, and pills.

Usage: python tools/make_crest_art.py [path-to-chrome]
Writes assets/ui/icons/b_sovereign.svg and b_regent.svg, and PNGs to assets/ui/scene/.
Boss eyes sit at (210, 225) and (302, 225), where ui/combat/arena.gd draws them.
"""

from __future__ import annotations

import math
import re
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

from make_cave_art import CHROME, DEFS, GOLD, INK

ROOT = Path(__file__).resolve().parents[1]
ICONS = ROOT / "assets" / "ui" / "icons"
OUT = ROOT / "assets" / "ui" / "scene"
S = 512


def mirror(d: str) -> str:
    return re.sub(r"(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)", lambda m: f"{512 - float(m.group(1)):g},{m.group(2)}", d)


def silhouette(core: list[str], half: list[str], cut: list[str], cut_half: list[str]) -> str:
    paths = core + half + [mirror(h) for h in half]
    cuts = cut + cut_half + [mirror(c) for c in cut_half]
    return ('<svg width="512" height="512" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
            '<defs><mask id="m" maskUnits="userSpaceOnUse" x="0" y="0" width="512" height="512">'
            '<rect width="512" height="512" fill="#fff"/>'
            + "".join(f'<path d="{c}" fill="#000"/>' for c in cuts) + '</mask></defs>'
            '<g mask="url(#m)" fill="#fff">' + "".join(f'<path d="{p}"/>' for p in paths) + "</g></svg>\n")


EYE = "M184,204 C204,208 226,216 242,228 C238,242 222,244 208,238 C196,232 188,220 184,204 Z"
FACE = ("M256,120 C306,120 336,152 336,206 C336,250 322,282 300,304 C284,320 270,330 256,336 "
        "C242,330 228,320 212,304 C190,282 176,250 176,206 C176,152 206,120 256,120 Z")
ROBE = ("M256,340 C300,330 350,330 390,350 C430,372 450,420 456,470 L420,456 L404,500 L366,470 L340,508 "
        "L300,478 L256,512 L212,478 L172,508 L146,470 L108,500 L92,456 L56,470 C62,420 82,372 122,350 C162,330 212,330 256,340 Z")
NECK = "M226,300 L286,300 L292,350 L220,350 Z"
COLLAR = "M196,344 L210,340 L256,400 L302,340 L316,344 L256,424 Z"


def sovereign() -> str:
    core = [FACE, NECK, ROBE,
            "M256,6 C270,50 280,90 284,130 L228,130 C232,90 242,50 256,6 Z",
            "M170,150 C200,120 312,120 342,150 L338,176 C300,160 212,160 174,176 Z"]
    half = [
        # antler
        "M196,160 C150,150 104,120 78,50 C104,84 128,100 150,106 C140,80 140,56 150,30 C156,70 176,104 214,126 Z",
        "M120,128 C96,130 70,124 44,106 C60,134 100,156 150,150 Z",
        "M222,130 C212,100 206,80 208,52 C222,76 234,100 240,128 Z",
        # flowing hair
        "M182,190 C150,220 140,270 96,300 C130,304 160,290 176,270 C176,296 170,312 156,330 C190,326 206,310 210,290 Z",
        # cloud shoulders
        "M150,356 C110,340 70,320 40,270 C36,320 50,360 84,390 C60,396 36,394 14,384 C30,420 60,440 90,440 Z",
    ]
    cut = ["M256,176 L266,194 L256,212 L246,194 Z", COLLAR,
           "M180,166 C220,152 292,152 332,166 L332,174 C292,162 220,162 180,174 Z",
           "M232,290 C246,282 266,282 280,290 L276,298 C264,292 248,292 236,298 Z",
           "M256,436 L272,458 L256,480 L240,458 Z"]
    cut_half = [EYE, "M204,318 C218,330 230,336 242,340 L240,348 C226,344 212,336 200,326 Z",
                "M150,380 C140,410 136,440 138,470 L128,474 C124,440 130,406 142,376 Z"]
    return silhouette(core, half, cut, cut_half)


def regent() -> str:
    core = [FACE, NECK, ROBE,
            "M256,4 L282,70 L276,130 L236,130 L230,70 Z",
            "M168,150 L256,118 L344,150 L338,178 L256,160 L174,178 Z"]
    half = [
        "M232,128 L196,40 L200,136 Z",
        "M204,140 L130,70 L178,156 Z",
        "M180,170 L70,120 L176,210 Z",
        "M180,220 L96,214 L186,262 Z",
        "M196,270 L140,300 L214,300 Z",
        "M170,352 L120,290 L124,360 Z",
        "M140,360 L40,310 L110,400 Z",
        "M110,400 L10,380 L80,450 Z",
        "M200,280 L160,350 L230,340 Z",
    ]
    cut = ["M256,56 L266,84 L256,112 L246,84 Z", COLLAR,
           "M178,170 L256,152 L334,170 L334,180 L256,163 L178,180 Z",
           "M228,282 L256,276 L284,282 L272,300 L264,288 L256,306 L248,288 L240,300 Z",
           "M256,432 L270,460 L256,488 L242,460 Z"]
    cut_half = [EYE, "M204,318 C218,330 230,336 242,340 L240,348 C226,344 212,336 200,326 Z",
                "M160,384 L196,430 L180,436 L150,392 Z"]
    return silhouette(core, half, cut, cut_half)


EXTRA = """
<linearGradient id="steel" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#F4F8F6"/><stop offset=".5" stop-color="#B9C8CC"/><stop offset=".5" stop-color="#7F9298"/><stop offset="1" stop-color="#5C6E74"/></linearGradient>
<linearGradient id="gourd" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8A5A22"/><stop offset=".3" stop-color="#F0C870"/><stop offset=".6" stop-color="#C88A34"/><stop offset="1" stop-color="#6E4218"/></linearGradient>
<linearGradient id="doll" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8C6238"/><stop offset=".35" stop-color="#E2BC84"/><stop offset="1" stop-color="#8A5E34"/></linearGradient>
<linearGradient id="cloth" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5FB89E"/><stop offset="1" stop-color="#1F5A4C"/></linearGradient>
<radialGradient id="pill" cx=".35" cy=".3"><stop offset="0" stop-color="#FFF4C8"/><stop offset=".5" stop-color="#E8B040"/><stop offset="1" stop-color="#9A6418"/></radialGradient>
<radialGradient id="pill2" cx=".35" cy=".3"><stop offset="0" stop-color="#FFD0C0"/><stop offset=".5" stop-color="#D8503A"/><stop offset="1" stop-color="#7A1E14"/></radialGradient>
<radialGradient id="pill3" cx=".35" cy=".3"><stop offset="0" stop-color="#E0FFF4"/><stop offset=".5" stop-color="#4FB69A"/><stop offset="1" stop-color="#1C5E4E"/></radialGradient>
"""


def sword(angle: float) -> str:
    o = f'<g transform="translate(256,246) rotate({angle}) scale(.92)">'
    o += f'<path d="M0-250 L22-206 L18 90 H-18 L-22-206Z" fill="url(#steel)" stroke="{INK}" stroke-width="4"/>'
    o += f'<path d="M-62 84 Q0 104 62 84 Q70 104 40 112 Q0 124 -40 112 Q-70 104 -62 84Z" fill="url(#gold)" stroke="{INK}" stroke-width="4"/>'
    o += f'<circle cy="104" r="9" fill="url(#jade)" stroke="{INK}" stroke-width="2"/>'
    o += f'<rect x="-11" y="118" width="22" height="78" fill="url(#red)" stroke="{INK}" stroke-width="3"/>'
    for i in range(6):
        o += f'<path d="M-11 {126 + i * 12}l22 8" stroke="{GOLD}" stroke-width="3"/>'
    o += f'<circle cy="204" r="15" fill="url(#gold)" stroke="{INK}" stroke-width="3"/>'
    o += '<path d="M0 218q-6 14 0 22" stroke="#C8402F" stroke-width="5" fill="none"/><path d="M-8 238h16l6 34h-28z" fill="#C8402F" stroke="#6E1E16" stroke-width="2"/>'
    return o + "</g>"


def victory() -> str:
    o = '<circle cx="256" cy="256" r="250" fill="url(#warm)"/>'
    for side in (-1, 1):
        g = f'<g transform="translate(256,256) scale({side},1)">'
        g += f'<path d="M30 210 C170 180 230 60 200 -90" stroke="#8F6A22" stroke-width="7" fill="none"/>'
        for i in range(10):
            t = i / 9
            a = math.radians(80 - 105 * t)
            x, y = 205 * math.cos(a), 205 * math.sin(a)
            for k in (-1, 1):
                rot = math.degrees(a) + k * 38
                g += (f'<path transform="translate({x:.0f},{y:.0f}) rotate({rot:.0f})" d="M0 0C-14-16-12-36 0-50 12-36 14-16 0 0z" '
                      f'fill="url(#gold)" stroke="#6E4E14" stroke-width="2"/>')
        o += g + "</g>"
    o += sword(-38) + sword(38)
    o += f'<circle cx="256" cy="246" r="58" fill="url(#gold)" stroke="{INK}" stroke-width="5"/>'
    o += '<circle cx="256" cy="246" r="44" fill="#8E2418" stroke="#F7E0A0" stroke-width="3"/>'
    for i in range(8):
        o += f'<path transform="translate(256,246) rotate({i * 45})" d="M0-6C-10-16-8-28 0-38 8-28 10-16 0-6z" fill="url(#gold)"/>'
    o += '<circle cx="256" cy="246" r="10" fill="url(#jade)"/>'
    return o


def puppet() -> str:
    o = '<circle cx="256" cy="250" r="240" fill="url(#cool)" opacity=".6"/>'
    # strings
    for x, y in ((150, 250), (362, 250), (256, 60)):
        o += f'<path d="M{256 + (x - 256) * .6:.0f} 20L{x} {y}" stroke="#9FF0D8" stroke-width="3" opacity=".8"/>'
    o += f'<path d="M170 22H342" stroke="{INK}" stroke-width="16" stroke-linecap="round"/><path d="M170 22H342" stroke="#B88A2E" stroke-width="10" stroke-linecap="round"/>'
    g = '<g filter="url(#brush)">'
    for x in (222, 290):
        g += f'<rect x="{x - 16}" y="370" width="32" height="90" rx="12" fill="url(#doll)" stroke="{INK}" stroke-width="4"/>'
        g += f'<path d="M{x - 22} 450h44q10 30-4 30h-44q-6-10 4-30z" fill="#3E2A1C" stroke="{INK}" stroke-width="3"/>'
    for s in (-1, 1):
        g += f'<g transform="translate(256,0) scale({s},1)">'
        g += f'<path d="M50 250 L110 290" stroke="{INK}" stroke-width="34" stroke-linecap="round"/><path d="M50 250 L110 290" stroke="#C89A60" stroke-width="26" stroke-linecap="round"/>'
        g += f'<path d="M110 290 L140 250" stroke="{INK}" stroke-width="30" stroke-linecap="round"/><path d="M110 290 L140 250" stroke="#D8AE74" stroke-width="22" stroke-linecap="round"/>'
        g += f'<circle cx="110" cy="290" r="13" fill="url(#gold)" stroke="{INK}" stroke-width="3"/><circle cx="144" cy="244" r="20" fill="url(#doll)" stroke="{INK}" stroke-width="4"/>'
        g += f'<path d="M40 232 Q80 236 92 270 L74 300 Q56 280 40 276Z" fill="url(#cloth)" stroke="{INK}" stroke-width="4"/></g>'
    g += f'<path d="M204 228 Q256 214 308 228 L330 400 Q256 420 182 400Z" fill="url(#cloth)" stroke="{INK}" stroke-width="5"/>'
    g += f'<path d="M226 226 L256 280 L286 226" fill="none" stroke="{GOLD}" stroke-width="8"/><path d="M186 392 Q256 410 326 392" fill="none" stroke="{GOLD}" stroke-width="7"/>'
    g += f'<path d="M196 320 Q256 334 316 320 L318 344 Q256 358 194 344Z" fill="#A8321F" stroke="{INK}" stroke-width="3"/>'
    g += f'<rect x="236" y="270" width="40" height="76" fill="#EAD9A0" stroke="{INK}" stroke-width="3" transform="rotate(4 256 308)"/>'
    g += '<path d="M246 284h20M256 284v46M246 300l20 10M266 300l-20 10M248 322h16" stroke="#C8402F" stroke-width="4" fill="none" transform="rotate(4 256 308)"/>'
    g += f'<rect x="240" y="206" width="32" height="26" fill="#A87A48" stroke="{INK}" stroke-width="3"/>'
    g += f'<circle cx="256" cy="66" r="26" fill="#2A211A" stroke="{INK}" stroke-width="4"/><path d="M222 70h68" stroke="{GOLD}" stroke-width="7" stroke-linecap="round"/>'
    g += f'<ellipse cx="256" cy="152" rx="72" ry="68" fill="url(#doll)" stroke="{INK}" stroke-width="5"/>'
    g += f'<path d="M184 150 C180 70 332 70 328 150 C310 120 290 110 256 118 C222 110 202 120 184 150Z" fill="#2A211A" stroke="{INK}" stroke-width="4"/>'
    g += '<path d="M256 122l9 12-9 12-9-12z" fill="#C8402F"/>'
    for x in (228, 284):
        g += f'<ellipse cx="{x}" cy="164" rx="10" ry="14" fill="#1C2A26"/><circle cx="{x + 3}" cy="159" r="4" fill="#9FF0D8"/>'
        g += f'<ellipse cx="{x + (x - 256) * .5}" cy="186" rx="12" ry="7" fill="#E8786A" opacity=".6"/>'
    g += '<path d="M244 190q12 10 24 0" stroke="#5A2A1C" stroke-width="5" fill="none" stroke-linecap="round"/>'
    return o + g + "</g>"


def gourd() -> str:
    o = '<circle cx="256" cy="270" r="240" fill="url(#warm)"/>'
    g = '<g filter="url(#brush)"><g transform="rotate(-12 256 270)">'
    g += f'<path d="M256 110C210 110 186 146 192 186 196 210 214 222 214 236 150 262 128 320 140 370 154 430 206 456 256 456 306 456 358 430 372 370 384 320 362 262 298 236 298 222 316 210 320 186 326 146 302 110 256 110Z" fill="url(#gourd)" stroke="{INK}" stroke-width="6"/>'
    g += '<path d="M214 150q-12 16-8 36M176 320q-12 30-4 62" stroke="#FFF0C0" stroke-width="12" fill="none" stroke-linecap="round" opacity=".7"/>'
    g += f'<rect x="236" y="78" width="40" height="40" rx="8" fill="url(#wood)" stroke="{INK}" stroke-width="4"/><ellipse cx="256" cy="80" rx="26" ry="12" fill="url(#gold)" stroke="{INK}" stroke-width="3"/>'
    g += f'<path d="M208 226Q256 246 304 226L302 248Q256 268 210 248Z" fill="#C8402F" stroke="{INK}" stroke-width="3"/>'
    g += f'<circle cx="290" cy="246" r="14" fill="#E0583E" stroke="{INK}" stroke-width="3"/>'
    g += '<path d="M296 256C330 280 320 320 350 350M290 258C300 300 290 320 310 360" stroke="#C8402F" stroke-width="9" fill="none" stroke-linecap="round"/>'
    g += '<path d="M342 346l22 4 4 40-34-8zM300 356h22l6 40h-34z" fill="#C8402F" stroke="#6E1E16" stroke-width="2"/>'
    g += '<circle cx="246" cy="356" r="46" fill="none" stroke="#7A4A18" stroke-width="5"/><path d="M246 326c-16 20-20 40 0 58 20-18 16-38 0-58zM246 340v50" fill="#3F8F5A" stroke="#1F4A30" stroke-width="3"/>'
    g += "</g>"
    for x, y, r, f in ((392, 420, 34, "pill"), (446, 380, 24, "pill2"), (120, 440, 26, "pill3"), (340, 466, 22, "pill3")):
        g += f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#{f})" stroke="{INK}" stroke-width="4"/>'
    return o + g + "</g>"


ART = {"victory": victory, "puppet": puppet, "gourd": gourd}


def main() -> None:
    (ICONS / "b_sovereign.svg").write_text(sovereign(), encoding="utf-8", newline="\n")
    (ICONS / "b_regent.svg").write_text(regent(), encoding="utf-8", newline="\n")
    tmp = Path(tempfile.mkdtemp())
    body = "".join(f'<svg x="{i * S}" width="{S}" height="{S}" viewBox="0 0 {S} {S}" overflow="hidden">{fn()}</svg>'
                   for i, fn in enumerate(ART.values()))
    w = S * len(ART)
    page = tmp / "a.html"
    page.write_text(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" '
                    f'width="{w}" height="{S}"><defs>{DEFS}{EXTRA}</defs>{body}</svg></body>', encoding="utf-8")
    shot = tmp / "a.png"
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={tmp / 'p'}",
                    "--default-background-color=00000000", f"--window-size={w},{S}",
                    "--force-device-scale-factor=1", f"--screenshot={shot}", page.as_uri()],
                   capture_output=True, timeout=120, check=True)
    atlas = Image.open(shot).convert("RGBA")
    for i, name in enumerate(ART):
        atlas.crop((i * S, 0, (i + 1) * S, S)).save(OUT / f"{name}.png", optimize=True)


if __name__ == "__main__":
    main()
