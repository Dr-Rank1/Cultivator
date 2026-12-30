#!/usr/bin/env python3
"""Draw placeholder scene art for the ink-night UI and render it with headless Chrome.

Usage: python tools/make_scene_art.py [path-to-chrome]
Writes transparent PNGs to assets/ui/scene/.
"""

from __future__ import annotations

import math
import random
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "ui" / "scene"
CHROME = sys.argv[1] if len(sys.argv) > 1 else "C:/Program Files/Google/Chrome/Application/chrome.exe"

DEFS = """
<filter id="brush" x="-10%" y="-10%" width="120%" height="120%"><feTurbulence type="fractalNoise" baseFrequency=".05" numOctaves="3" seed="3"/><feDisplacementMap in="SourceGraphic" scale="6"/></filter>
<filter id="rough" x="-10%" y="-10%" width="120%" height="120%"><feTurbulence type="fractalNoise" baseFrequency=".018" numOctaves="5" seed="8"/><feDisplacementMap in="SourceGraphic" scale="46"/></filter>
<filter id="wash" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".03 .08" numOctaves="4" seed="5"/><feColorMatrix values="0 0 0 0 .05  0 0 0 0 .1  0 0 0 0 .1  0 0 0 -1.3 .75"/><feComposite in2="SourceGraphic" operator="in"/><feMerge><feMergeNode in="SourceGraphic"/><feMergeNode/></feMerge></filter>
<filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="5"/></filter>
<filter id="b2"><feGaussianBlur stdDeviation="1.6"/></filter>
<linearGradient id="robe" x1="0" y1="0" x2=".8" y2="1"><stop offset="0" stop-color="#E4E6D6"/><stop offset=".55" stop-color="#A9B8AA"/><stop offset="1" stop-color="#5E7268"/></linearGradient>
<linearGradient id="robe2" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#8FA398"/><stop offset="1" stop-color="#3F544C"/></linearGradient>
<linearGradient id="outer" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3F7F6E"/><stop offset="1" stop-color="#173A33"/></linearGradient>
<linearGradient id="rock" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2B3F3B"/><stop offset=".35" stop-color="#152120"/><stop offset="1" stop-color="#0F1514"/></linearGradient>
<linearGradient id="lac" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#A8352A"/><stop offset="1" stop-color="#4E1610"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F7E0A0"/><stop offset=".5" stop-color="#D9AA48"/><stop offset="1" stop-color="#8F6A22"/></linearGradient>
<linearGradient id="bronze" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#1E2E2A"/><stop offset=".35" stop-color="#5C7F6C"/><stop offset=".6" stop-color="#3A5248"/><stop offset="1" stop-color="#141F1D"/></linearGradient>
<linearGradient id="roof" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3C5A54"/><stop offset="1" stop-color="#16231F"/></linearGradient>
<radialGradient id="fire"><stop offset="0" stop-color="#FFE7A0"/><stop offset=".5" stop-color="#F09A3E"/><stop offset="1" stop-color="#C8402F" stop-opacity="0"/></radialGradient>
<radialGradient id="moon"><stop offset=".8" stop-color="#F2EBD9"/><stop offset="1" stop-color="#C9D6CC"/></radialGradient>
"""


def cultivator() -> str:
    ink = "#101817"
    return f"""<g transform="translate(256,470)" filter="url(#brush)">
<ellipse cx="0" cy="6" rx="210" ry="24" fill="#000" opacity=".45" filter="url(#soft)"/>
<path d="M-34-330C-74-290-66-200-104-120C-80-130-60-170-40-230H40C60-170 84-120 112-112C70-200 76-290 34-330z" fill="{ink}"/>
<g filter="url(#wash)">
<path d="M-44-250C-96-238-116-206-126-164-138-120-160-88-196-60-214-40-206-8-164 0-100 14 100 14 164 0 206-8 214-40 196-60 160-88 138-120 126-164 116-206 96-238 44-250z" fill="url(#robe)"/>
<path d="M-170-6C-130-50-70-56 0-36 70-56 130-50 170-6 100 14-100 14-170-6z" fill="url(#robe2)"/>
<path d="M-44-250C-96-238-116-206-126-164-138-120-150-100-170-78-130-60-90-70-60-96-56-150-50-200-30-244z" fill="url(#outer)"/>
<path d="M44-250C96-238 116-206 126-164 138-120 150-100 170-78 130-60 90-70 60-96 56-150 50-200 30-244z" fill="url(#outer)"/>
</g>
<path d="M-30-246L12-176M30-246L-34-146" stroke="#E9E0C9" stroke-width="9" fill="none"/>
<path d="M-50-150C-18-140 18-140 50-150L52-128C18-118-18-118-52-128z" fill="#8E2418"/>
<path d="M-4-124C-12-84-26-50-34-8M8-124C14-84 22-54 28-6" stroke="#8E2418" stroke-width="8" fill="none"/>
<circle cx="2" cy="-134" r="9" fill="url(#gold)"/>
<path d="M-100-214C-126-170-150-120-168-74-140-56-96-62-44-86L-36-118C-70-130-84-160-84-200z" fill="url(#robe2)"/>
<path d="M100-214C126-170 150-120 168-74 140-56 96-62 44-86L36-118C70-130 84-160 84-200z" fill="#4C6259"/>
<path d="M-50-122C-66-108-72-88-66-70M50-122C66-108 72-88 66-70" stroke="url(#gold)" stroke-width="7" fill="none"/>
<path d="M-40-94C-20-80 20-80 40-94 24-106-24-106-40-94z" fill="#D9B79A"/>
<g stroke="#2A3836" stroke-width="3.5" fill="none" stroke-linecap="round" opacity=".7">
<path d="M-140-28C-116-46-92-54-70-58M140-28C116-46 92-54 70-58M-96-180C-104-156-114-132-128-108M98-180C106-156 116-132 130-108M-60-20C-40-30-20-30 0-24"/>
</g>
<path d="M-44-250C-96-238-116-206-126-164-138-120-160-88-196-60-214-40-206-8-164 0-100 14 100 14 164 0 206-8 214-40 196-60 160-88 138-120 126-164 116-206 96-238 44-250" fill="none" stroke="{ink}" stroke-width="5" opacity=".8"/>
<path d="M-120-170C-112-210-92-236-50-248M-190-62C-164-84-146-108-134-140" fill="none" stroke="#BFF0DE" stroke-width="5" stroke-linecap="round" opacity=".8"/>
<path d="M-13-272h26v26l-13 22-13-22z" fill="#C49E82"/>
<path d="M-32-318C-34-284-19-262 0-260 19-262 34-284 32-318 28-352-28-352-32-318z" fill="#E2C3A6"/>
<path d="M8-340C30-330 34-300 26-282 20-270 10-262 0-260 14-276 18-310 8-340z" fill="#C49E82" opacity=".7"/>
<path d="M-19-303q6 4 11 0M8-303q6 4 11 0" stroke="#3A2A22" stroke-width="2.6" fill="none" stroke-linecap="round"/>
<path d="M-21-313q7-4 13-1M8-314q7-3 13 1" stroke="#2A201C" stroke-width="2.6" fill="none" stroke-linecap="round"/>
<path d="M-4-279h8" stroke="#A0604E" stroke-width="2.6" fill="none" stroke-linecap="round"/>
<path d="M-39-290C-50-344-24-364 0-362 24-364 50-344 39-290 34-312 30-326 20-336 8-322-8-322-20-336-30-326-34-312-39-290z" fill="{ink}"/>
<path d="M-35-310C-44-260-40-214-52-170M35-310C44-260 42-214 54-160" stroke="{ink}" stroke-width="7" fill="none" stroke-linecap="round"/>
<ellipse cx="0" cy="-374" rx="19" ry="21" fill="{ink}"/>
<path d="M-15-370q15-12 30 0v12h-30z" fill="url(#gold)"/>
<path d="M-34-376h68" stroke="#E6BD5A" stroke-width="4" stroke-linecap="round"/>
<path d="M-36-330C-30-350-16-358-4-360" stroke="#BFF0DE" stroke-width="3" fill="none" opacity=".6"/>
</g>"""


def ledge() -> str:
    rng = random.Random(3)
    o = '<g filter="url(#rough)"><path d="M-60 560V90C80 70 200 80 360 78 520 76 660 70 730 110 780 140 760 200 840 230 940 262 1040 250 1160 270V560z" fill="url(#rock)"/></g>'
    o += '<g filter="url(#brush)" fill="none" stroke-linecap="round">'
    o += '<path d="M-10 92C120 80 240 86 380 84 520 82 650 78 722 112" stroke="#6FA898" stroke-opacity=".55" stroke-width="5"/>'
    for _ in range(26):
        x, y = rng.uniform(0, 1000), rng.uniform(120, 380)
        if x > 700 and y < 270:
            continue
        o += f'<path d="M{x:.0f} {y:.0f}q{rng.uniform(-30,30):.0f} 30 {rng.uniform(-20,40):.0f} {rng.uniform(40,90):.0f}" stroke="#3A524C" stroke-opacity=".35" stroke-width="{rng.uniform(3,8):.0f}"/>'
    for _ in range(40):
        x = rng.choice((rng.uniform(0, 180), rng.uniform(600, 720)))
        y = 90 if x < 600 else 92 + (x - 640) * .3
        o += f'<path d="M{x:.0f} {y+10:.0f}q{rng.uniform(-8,8):.0f} -20 {rng.uniform(-18,18):.0f} {-rng.uniform(18,44):.0f}" stroke="#2F4A42" stroke-width="4"/>'
    return o + "</g>"


def chest(opened: bool) -> str:
    o = '<g transform="translate(160,170)" filter="url(#brush)"><ellipse cx="0" cy="104" rx="130" ry="18" fill="#000" opacity=".4" filter="url(#soft)"/>'
    if opened:
        o += '<path d="M-110-10-96-120C-60-140 60-140 96-120L110-10z" fill="#4E1610" stroke="url(#gold)" stroke-width="6"/>'
        o += '<ellipse cx="0" cy="-14" rx="110" ry="50" fill="url(#fire)"/>'
        for x, y, r in ((-50, -22, 18), (-10, -30, 22), (36, -24, 18), (70, -16, 13), (-80, -14, 12)):
            o += f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#gold)"/>'
    o += '<rect x="-112" y="-10" width="224" height="110" rx="10" fill="url(#lac)" stroke="url(#gold)" stroke-width="6"/>'
    if not opened:
        o += '<path d="M-118-12V-44C-118-96-74-110 0-110S118-96 118-44V-12z" fill="url(#lac)" stroke="url(#gold)" stroke-width="6"/>'
        o += '<path d="M-86-70C-60-90-24-96 10-96" stroke="#fff" stroke-opacity=".2" stroke-width="9" fill="none" stroke-linecap="round"/>'
        o += '<path d="M-68-104V-12M68-104V-12" stroke="url(#gold)" stroke-width="16"/>'
    o += '<path d="M-68-10V100M68-10V100" stroke="url(#gold)" stroke-width="16"/>'
    o += '<circle cx="0" cy="10" r="26" fill="url(#gold)" stroke="#4E1610" stroke-width="4"/><circle cx="0" cy="4" r="7" fill="#4E1610"/><path d="M0 6v16" stroke="#4E1610" stroke-width="7"/>'
    for sx in (-1, 1):
        o += f'<path d="M{sx*110} 70v28h-{-sx*0}" stroke="none"/><path d="M{sx*108} 72V96H{sx*84}" stroke="url(#gold)" stroke-width="10" fill="none"/>'
    return o + "</g>"


def furnace() -> str:
    o = '<g transform="translate(256,300)" filter="url(#brush)">'
    o += '<ellipse cx="0" cy="150" rx="200" ry="70" fill="url(#fire)" opacity=".6"/>'
    for x in (-110, 0, 110):
        o += f'<path d="M{x-18} 60L{x-26 + x*.2} 180h40L{x+18} 60z" fill="url(#bronze)" stroke="#0F1514" stroke-width="4"/>'
    for s in (-1, 1):
        o += f'<path d="M{s*120}-90C{s*210}-110 {s*210}-20 {s*150}-10" fill="none" stroke="url(#gold)" stroke-width="16"/>'
    o += '<path d="M-150-80C-190 20-130 110 0 116 130 110 190 20 150-80z" fill="url(#bronze)" stroke="#0F1514" stroke-width="5"/>'
    o += '<path d="M-160-40C-80-20 80-20 160-40M-150 30C-80 56 80 56 150 30" stroke="url(#gold)" stroke-width="7" fill="none"/>'
    for i in range(-4, 5):
        x = i * 32
        o += f'<path d="M{x-10} {-8+abs(i)*-2}h20v16h-12v-8" stroke="#C9A24B" stroke-width="4" fill="none"/>'
    o += '<path d="M-50 96C-50 50 50 50 50 96z" fill="#F0A040"/><ellipse cx="0" cy="84" rx="80" ry="50" fill="url(#fire)"/>'
    o += '<rect x="-170" y="-104" width="340" height="30" rx="12" fill="url(#bronze)" stroke="url(#gold)" stroke-width="5"/>'
    o += '<path d="M-140-104C-120-190 120-190 140-104z" fill="url(#bronze)" stroke="#0F1514" stroke-width="5"/>'
    for i in range(-2, 3):
        o += f'<ellipse cx="{i*44}" cy="{-130+abs(i)*6}" rx="10" ry="14" fill="#7FD0B8"/>'
    o += '<circle cx="0" cy="-190" r="24" fill="url(#gold)"/><path d="M0-250C14-226 14-214 0-208-14-214-14-226 0-250z" fill="#4FB69A"/>'
    return o + "</g>"


def roof(x, y, w, h):
    return (f'<path d="M{x-w-34} {y-18}Q{x-w*.7} {y+4} {x-w*.42} {y-h}H{x+w*.42}Q{x+w*.7} {y+4} {x+w+34} {y-18}'
            f'Q{x+w*.8} {y+14} {x+w*.6} {y+10}H{x-w*.6}Q{x-w*.8} {y+14} {x-w-34} {y-18}z" fill="url(#roof)" stroke="#C9A24B" stroke-width="4"/>')


def hall(tiers=1, accent="#C8402F"):
    o = '<g transform="translate(160,280)" filter="url(#brush)"><rect x="-120" y="-16" width="240" height="20" fill="#3A4A46"/>'
    y = -16
    for i in range(tiers):
        w = 110 - i * 34
        o += f'<rect x="{-w*.75}" y="{y-90}" width="{w*1.5}" height="90" fill="#5A2A22"/>'
        o += f'<rect x="{-w*.25}" y="{y-70}" width="{w*.5}" height="70" fill="#F0C060"/>'
        for s in (-1, 1):
            o += f'<rect x="{s*w*.7-7}" y="{y-90}" width="14" height="90" fill="{accent}"/>'
        o += roof(0, y - 90, w, 60)
        y -= 146
    return o + f'<circle cx="0" cy="{y-8}" r="10" fill="url(#gold)"/></g>'


def garden():
    rng = random.Random(1)
    o = '<g filter="url(#brush)"><path d="M30 250 80 150H240L290 250z" fill="#3A2E22" stroke="#5C5A40" stroke-width="6"/>'
    for r in range(3):
        for k in range(5):
            x, y = 96 + k * 32 + (k - 2) * r * 10, 172 + r * 32
            o += f'<path d="M{x} {y}q-16-10-14-28 14 6 14 28 0-22 16-30 0 20-16 30z" fill="{rng.choice(["#4FB69A","#69B957","#7FD0B8"])}"/>'
    return o + "</g>"


def array():
    o = '<g transform="translate(160,220)"><ellipse rx="140" ry="60" fill="#17302A" stroke="#4FB69A" stroke-width="5"/>'
    o += '<ellipse rx="100" ry="42" fill="none" stroke="#7FD0B8" stroke-width="3"/>'
    o += '<ellipse rx="56" ry="24" fill="none" stroke="#7FD0B8" stroke-width="3"/>'
    for i in range(8):
        a = i / 8 * math.tau
        o += f'<path d="M{60*math.cos(a):.0f} {26*math.sin(a):.0f}L{96*math.cos(a):.0f} {40*math.sin(a):.0f}" stroke="#7FD0B8" stroke-width="3"/>'
    for i in range(6):
        a = i / 6 * math.tau
        x, y = 130 * math.cos(a), 54 * math.sin(a)
        o += f'<path d="M{x-9} {y}v-50l9-14 9 14v50z" fill="#3A524C" stroke="#7FD0B8" stroke-width="2"/>'
    return o + '<path d="M0-170 26-120 0-60-26-120z" fill="#7FD0B8" stroke="#E4FFF5" stroke-width="3"/></g>'


def moon():
    return ('<circle cx="160" cy="160" r="150" fill="url(#moon)"/>'
            '<g fill="#9FB3AA" opacity=".25" filter="url(#soft)"><circle cx="110" cy="120" r="40"/><circle cx="200" cy="190" r="50"/><circle cx="130" cy="220" r="24"/></g>')


ART = {
    "cultivator": (512, 512, cultivator), "ledge": (1100, 520, ledge),
    "chest": (320, 300, lambda: chest(False)), "chest_open": (320, 300, lambda: chest(True)),
    "furnace": (512, 540, furnace), "hall": (320, 300, hall), "tower": (320, 440, lambda: hall(2).replace("160,280", "160,420")),
    "forge": (320, 300, lambda: hall(1, "#B88A2E")), "garden": (320, 300, garden), "array": (320, 300, array),
    "moon": (320, 320, moon),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp())
    # One atlas keeps Chrome start-up to a single run.
    x = y = row = 0
    spots, body = {}, ""
    for name, (w, h, fn) in ART.items():
        if x + w > 1600:
            x, y, row = 0, y + row + 20, 0
        spots[name] = (x, y, x + w, y + h)
        body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="0 0 {w} {h}" overflow="hidden">{fn()}</svg>'
        x, row = x + w + 20, max(row, h)
    total = y + row
    page = tmp / "a.html"
    page.write_text(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" '
                    f'width="1600" height="{total}"><defs>{DEFS}</defs>{body}</svg></body>', encoding="utf-8")
    shot = tmp / "a.png"
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={tmp/'p'}",
                    "--default-background-color=00000000", f"--window-size=1600,{total}",
                    "--force-device-scale-factor=1", f"--screenshot={shot}", page.as_uri()],
                   capture_output=True, timeout=120, check=True)
    atlas = Image.open(shot).convert("RGBA")
    for name, box in spots.items():
        atlas.crop(box).save(OUT / f"{name}.png", optimize=True)


if __name__ == "__main__":
    main()
