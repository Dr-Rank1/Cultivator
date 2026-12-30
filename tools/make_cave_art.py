#!/usr/bin/env python3
"""Draw the cave buildings, each on its own rock ledge, and render them with headless Chrome.

Usage: python tools/make_cave_art.py [path-to-chrome]
Writes transparent PNGs to assets/ui/scene/cave_*.png.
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
W, H = 480, 440
INK = "#0E1514"
GOLD = "#D2A94E"

DEFS = """
<filter id="brush" x="-10%" y="-10%" width="120%" height="120%"><feTurbulence type="fractalNoise" baseFrequency=".06" numOctaves="3" seed="4"/><feDisplacementMap in="SourceGraphic" scale="4"/></filter>
<filter id="rough" x="-10%" y="-10%" width="120%" height="120%"><feTurbulence type="fractalNoise" baseFrequency=".035" numOctaves="4" seed="9"/><feDisplacementMap in="SourceGraphic" scale="18"/></filter>
<filter id="grain" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".045 .11" numOctaves="4" seed="2"/><feColorMatrix values="0 0 0 0 .04  0 0 0 0 .07  0 0 0 0 .07  0 0 0 -1.6 .95"/><feComposite in2="SourceGraphic" operator="in"/><feMerge><feMergeNode in="SourceGraphic"/><feMergeNode/></feMerge></filter>
<filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>
<filter id="b2" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="1.5"/></filter>
<linearGradient id="rock" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4A5E58"/><stop offset=".4" stop-color="#26332F"/><stop offset="1" stop-color="#111918" stop-opacity="0"/></linearGradient>
<linearGradient id="top" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6F857A"/><stop offset="1" stop-color="#3A4A45"/></linearGradient>
<linearGradient id="stone" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8A978C"/><stop offset="1" stop-color="#46524D"/></linearGradient>
<linearGradient id="roof" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5E8C80"/><stop offset=".5" stop-color="#2F514A"/><stop offset="1" stop-color="#172824"/></linearGradient>
<linearGradient id="roof2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7A6A5C"/><stop offset=".5" stop-color="#4A3E36"/><stop offset="1" stop-color="#221C19"/></linearGradient>
<linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#6E6656"/><stop offset=".35" stop-color="#CFC4A8"/><stop offset="1" stop-color="#9C917A"/></linearGradient>
<linearGradient id="red" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#C24A36"/><stop offset="1" stop-color="#6E1E16"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F7E0A0"/><stop offset=".5" stop-color="#D9AA48"/><stop offset="1" stop-color="#8F6A22"/></linearGradient>
<linearGradient id="bronze" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#26382F"/><stop offset=".3" stop-color="#86A58C"/><stop offset=".55" stop-color="#4C6A5A"/><stop offset="1" stop-color="#18241F"/></linearGradient>
<linearGradient id="wood" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7A5636"/><stop offset="1" stop-color="#3E2A1C"/></linearGradient>
<linearGradient id="lamp" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFE9A8"/><stop offset="1" stop-color="#E89A3C"/></linearGradient>
<linearGradient id="jade" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#E6FFF6"/><stop offset=".45" stop-color="#6FD0B4"/><stop offset="1" stop-color="#1F6A58"/></linearGradient>
<linearGradient id="beam" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#7FE0C4" stop-opacity=".7"/><stop offset="1" stop-color="#7FE0C4" stop-opacity="0"/></linearGradient>
<linearGradient id="iron" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#9AA6A8"/><stop offset=".3" stop-color="#4C5658"/><stop offset="1" stop-color="#1E2426"/></linearGradient>
<radialGradient id="fire"><stop offset="0" stop-color="#FFE7A0"/><stop offset=".45" stop-color="#F09A3E" stop-opacity=".8"/><stop offset="1" stop-color="#C8402F" stop-opacity="0"/></radialGradient>
<radialGradient id="warm"><stop offset="0" stop-color="#FFC860" stop-opacity=".6"/><stop offset="1" stop-color="#FFC860" stop-opacity="0"/></radialGradient>
<radialGradient id="cool"><stop offset="0" stop-color="#9FF0D8" stop-opacity=".7"/><stop offset="1" stop-color="#4FB69A" stop-opacity="0"/></radialGradient>
"""


def ledge(seed: int, rx: int = 205) -> str:
    rng = random.Random(seed)
    pts = [(-rx, 0)]
    for i in range(1, 12):
        t = i / 12
        x = -rx + 2 * rx * t
        depth = 30 + 70 * math.sin(t * math.pi) ** 1.5 + rng.uniform(-14, 18)
        pts.append((x * 0.94, depth))
    pts.append((rx, 0))
    d = "M" + "L".join(f"{x:.0f} {y:.0f}" for x, y in pts) + "z"
    o = f'<g filter="url(#rough)"><path d="{d}" fill="url(#rock)"/>'
    for _ in range(16):
        x = rng.uniform(-rx * 0.85, rx * 0.85)
        o += f'<path d="M{x:.0f} 14l{rng.uniform(-8, 8):.0f} {rng.uniform(20, 55):.0f}" stroke="{INK}" stroke-opacity=".45" stroke-width="{rng.uniform(2, 6):.1f}"/>'
    o += f'<ellipse rx="{rx}" ry="44" fill="url(#top)"/>'
    for _ in range(14):
        a = rng.uniform(0, math.tau)
        x, y = rx * 0.9 * math.cos(a), 38 * math.sin(a)
        o += f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{rng.uniform(10, 26):.0f}" ry="7" fill="#4E7A55" opacity=".8"/>'
    return o + "</g>"


def pine(x: float, y: float, s: float, flip: int = 1) -> str:
    o = f'<g transform="translate({x},{y}) scale({s * flip},{s})" filter="url(#brush)">'
    o += '<path d="M0 0C6-30-10-50 8-90" stroke="#2A211A" stroke-width="8" fill="none"/>'
    for cx, cy, r in ((10, -92, 30), (-14, -70, 24), (24, -62, 22), (-6, -48, 18)):
        o += f'<ellipse cx="{cx}" cy="{cy}" rx="{r}" ry="{r * .36}" fill="#1C3A2E"/><ellipse cx="{cx - 4}" cy="{cy - 4}" rx="{r * .7}" ry="{r * .18}" fill="#3F6E50"/>'
    return o + "</g>"


def roof(y: float, w: float, h: float, fill: str = "roof") -> str:
    top = w * 0.4
    d = (f"M{-w - 30} {y - 22}Q{-w * .72} {y + 2} {-top} {y - h}H{top}Q{w * .72} {y + 2} {w + 30} {y - 22}"
         f"Q{w * .85} {y + 12} {w * .6} {y + 8}H{-w * .6}Q{-w * .85} {y + 12} {-w - 30} {y - 22}z")
    o = f'<path d="{d}" fill="url(#{fill})" stroke="{INK}" stroke-width="4"/>'
    n = int(w / 11)
    for i in range(-n, n + 1):
        t = i / n
        o += f'<path d="M{t * top:.0f} {y - h + 4}Q{t * w * .7:.0f} {y - h * .3:.0f} {t * (w + 10):.0f} {y + 6 - 22 * abs(t) ** 4:.0f}" stroke="#0E1514" stroke-opacity=".35" stroke-width="2.5" fill="none"/>'
    o += f'<path d="M{-w - 30} {y - 22}Q{-w * .72} {y + 2} {-top} {y - h}H{top}Q{w * .72} {y + 2} {w + 30} {y - 22}" stroke="{GOLD}" stroke-width="4" fill="none"/>'
    o += f'<rect x="{-top - 6}" y="{y - h - 8}" width="{2 * top + 12}" height="10" rx="4" fill="#22332F" stroke="{GOLD}" stroke-width="2"/>'
    for s in (-1, 1):
        o += f'<path d="M{s * (top + 4)} {y - h - 2}q{s * 12} -4 {s * 10} -18" stroke="{GOLD}" stroke-width="6" fill="none" stroke-linecap="round"/>'
        o += f'<path d="M{s * (w + 26)} {y - 18}v18" stroke="{INK}" stroke-width="2"/><ellipse cx="{s * (w + 26)}" cy="{y + 10}" rx="8" ry="11" fill="#D8452F" stroke="#7A1E14" stroke-width="2"/>'
        o += f'<circle cx="{s * (w + 26)}" cy="{y + 10}" r="26" fill="url(#warm)"/>'
    return o


def plinth(w: float) -> str:
    o = f'<path d="M{-w} -18H{w}l10 26H{-w - 10}z" fill="url(#stone)" stroke="{INK}" stroke-width="3"/>'
    o += f'<path d="M{-w + 14} -30H{w - 14}l6 14H{-w + 8}z" fill="#9AA597" stroke="{INK}" stroke-width="3"/>'
    for i in range(3):
        o += f'<rect x="-30" y="{-26 + i * 12}" width="60" height="11" fill="#A9B2A4" stroke="#3A4540" stroke-width="2"/>'
    return o


def storey(y: float, w: float, h: float, door: bool = True) -> str:
    o = f'<rect x="{-w}" y="{y - h}" width="{2 * w}" height="{h}" fill="url(#wall)" stroke="{INK}" stroke-width="3"/>'
    for s in (-1, 1):
        x = s * w * 0.6
        o += f'<circle cx="{x}" cy="{y - h * .5}" r="{h * .7}" fill="url(#warm)"/>'
        o += f'<rect x="{x - w * .17}" y="{y - h * .78}" width="{w * .34}" height="{h * .5}" fill="url(#lamp)" stroke="#5A2A1C" stroke-width="4"/>'
        o += f'<path d="M{x} {y - h * .78}v{h * .5}M{x - w * .17} {y - h * .53}h{w * .34}" stroke="#5A2A1C" stroke-width="3"/>'
    if door:
        o += f'<rect x="{-w * .22}" y="{y - h * .8}" width="{w * .44}" height="{h * .8}" fill="url(#lamp)" stroke="#5A2A1C" stroke-width="5"/>'
        o += f'<path d="M{-w * .22} {y - h * .8}l{w * .14} 8v{h * .8 - 12}l{-w * .14} 4z" fill="#8A2E22"/>'
    for t in (-1, -0.32, 0.32, 1):
        o += f'<rect x="{t * w - 7}" y="{y - h}" width="14" height="{h}" fill="url(#red)" stroke="{INK}" stroke-width="2"/>'
    o += f'<rect x="{-w - 8}" y="{y - h}" width="{2 * w + 16}" height="12" fill="#2F5A50" stroke="{INK}" stroke-width="2"/>'
    return o


def frame(body: str, seed: int, back: str = "") -> str:
    return f'<g transform="translate(240,330)">{ledge(seed)}{back}<g filter="url(#brush)"><g filter="url(#grain)">{body}</g></g></g>'


def library() -> str:
    o = plinth(120) + storey(-30, 92, 84) + roof(-112, 112, 46)
    o += storey(-160, 66, 62, False) + roof(-220, 86, 40)
    o += storey(-262, 44, 40, False) + roof(-300, 62, 40).replace('rx="8" ry="11"', 'rx="6" ry="8"')
    o += f'<path d="M0-346v-30" stroke="{GOLD}" stroke-width="5"/><circle cy="-356" r="8" fill="url(#gold)"/><circle cy="-370" r="5" fill="url(#gold)"/>'
    o = f'<g transform="scale(.82)">{o}</g>'
    return frame(o, 3, pine(-160, 0, 1.3) + pine(165, 6, 1.0, -1))


def forge() -> str:
    o = f'<path d="M60-60V-250h54V-60z" fill="url(#stone)" stroke="{INK}" stroke-width="4"/>'
    for i in range(9):
        y = -240 + i * 20
        o += f'<path d="M62 {y}h50M{76 + (i % 2) * 20} {y}v20" stroke="#2E3834" stroke-width="2.5"/>'
    o += f'<rect x="52" y="-262" width="70" height="16" fill="#3A4540" stroke="{INK}" stroke-width="3"/><ellipse cx="87" cy="-264" rx="50" ry="30" fill="url(#fire)"/>'
    o += plinth(140)
    o += f'<rect x="-120" y="-150" width="240" height="120" fill="#2A1E18" stroke="{INK}" stroke-width="3"/>'
    o += '<ellipse cx="-30" cy="-80" rx="110" ry="70" fill="url(#fire)"/>'
    o += f'<path d="M-90-30V-90q50-60 100 0V-30z" fill="#6A5A4C" stroke="{INK}" stroke-width="4"/><path d="M-66-30V-70q26-34 52 0V-30z" fill="url(#lamp)"/>'
    for i in range(3):
        x = 50 + i * 22
        o += f'<path d="M{x}-130v60" stroke="#B8C2C4" stroke-width="6"/><path d="M{x - 8}-76h16" stroke="{GOLD}" stroke-width="5"/>'
    for x in (-124, 124):
        o += f'<rect x="{x - 9}" y="-160" width="18" height="132" fill="url(#wood)" stroke="{INK}" stroke-width="2"/>'
    o += roof(-156, 140, 62, "roof2")
    o += f'<g transform="translate(70,14)"><rect x="-22" y="-20" width="44" height="26" fill="url(#wood)" stroke="{INK}" stroke-width="3"/>'
    o += f'<path d="M-50-52H44q-4 18-24 20l6 14h-44l6-14q-26-2-38-20z" fill="url(#iron)" stroke="{INK}" stroke-width="3"/><path d="M-30-56h50" stroke="#FFB050" stroke-width="6" stroke-linecap="round"/>'
    for a in range(7):
        r = math.radians(200 + a * 23)
        o += f'<path d="M{-5 + 18 * math.cos(r):.0f} {-58 + 18 * math.sin(r):.0f}l{14 * math.cos(r):.0f} {14 * math.sin(r):.0f}" stroke="#FFD27A" stroke-width="3" stroke-linecap="round"/>'
    o += "</g>"
    return frame(f'<g transform="scale(.95)">{o}</g>', 5, pine(-170, 4, 1.1))


def furnace() -> str:
    o = f'<ellipse cy="-6" rx="150" ry="36" fill="#3A4540" stroke="{INK}" stroke-width="3"/><ellipse cy="-18" rx="150" ry="36" fill="url(#stone)" stroke="{INK}" stroke-width="3"/>'
    o += '<ellipse cy="-40" rx="130" ry="50" fill="url(#fire)"/>'
    for x in (-66, 0, 66):
        o += f'<path d="M{x - 14}-110L{x * 1.2 - 12}-16h26L{x + 14}-110z" fill="url(#bronze)" stroke="{INK}" stroke-width="3"/>'
    for s in (-1, 1):
        o += f'<path d="M{s * 84}-190C{s * 150}-210 {s * 150}-140 {s * 100}-140" fill="none" stroke="{INK}" stroke-width="16"/><path d="M{s * 84}-190C{s * 150}-210 {s * 150}-140 {s * 100}-140" fill="none" stroke="url(#gold)" stroke-width="10"/>'
    o += f'<path d="M-104-196C-130-120-90-66 0-62 90-66 130-120 104-196z" fill="url(#bronze)" stroke="{INK}" stroke-width="4"/>'
    o += '<path d="M-112-170C-60-156 60-156 112-170M-104-122C-60-104 60-104 104-122" stroke="url(#gold)" stroke-width="5" fill="none"/>'
    for i in range(-4, 5):
        x = i * 23
        o += f'<path d="M{x - 8} {-148 - abs(i) * 1.5}h16v12h-10v-6" stroke="{GOLD}" stroke-width="3" fill="none"/>'
    o += f'<path d="M-34-78C-34-112 34-112 34-78z" fill="url(#lamp)" stroke="{INK}" stroke-width="3"/><ellipse cy="-90" rx="60" ry="40" fill="url(#fire)"/>'
    o += f'<rect x="-118" y="-212" width="236" height="22" rx="9" fill="url(#bronze)" stroke="{GOLD}" stroke-width="4"/>'
    o += f'<path d="M-98-212C-84-270 84-270 98-212z" fill="url(#bronze)" stroke="{INK}" stroke-width="4"/>'
    for i in range(-2, 3):
        o += f'<ellipse cx="{i * 32}" cy="{-230 + abs(i) * 4}" rx="7" ry="10" fill="#9FF0D8"/>'
    o += f'<circle cy="-266" r="16" fill="url(#gold)" stroke="{INK}" stroke-width="2"/><path d="M0-312C12-294 12-286 0-280-12-286-12-294 0-312z" fill="url(#jade)"/>'
    for s in (-1, 1):
        o += f'<g transform="translate({s * 160},6)"><rect x="-6" y="-70" width="12" height="70" fill="url(#stone)" stroke="{INK}" stroke-width="2"/><rect x="-14" y="-96" width="28" height="26" fill="url(#lamp)" stroke="{INK}" stroke-width="3"/><path d="M-24-96 0-114 24-96z" fill="#3A4540" stroke="{INK}" stroke-width="2"/><circle cy="-83" r="40" fill="url(#warm)"/></g>'
    return frame(o, 7)


def plant(x: float, y: float, s: float, rng: random.Random) -> str:
    o = f'<g transform="translate({x:.0f},{y:.0f}) scale({s:.2f})">'
    for a in (-60, -30, 0, 30, 60):
        c = rng.choice(["#3F8F5A", "#4FB69A", "#69B957", "#2F7A55"])
        o += f'<path transform="rotate({a + rng.uniform(-8, 8):.0f})" d="M0 0C-10-14-8-30 0-40 8-30 10-14 0 0z" fill="{c}" stroke="#16301F" stroke-width="1.5"/>'
    if rng.random() < 0.6:
        c = rng.choice(["#F2D27A", "#E8786A", "#F2EBD9", "#B89AE8"])
        o += '<path d="M0-10V-50" stroke="#2F6A45" stroke-width="3"/>'
        for k in range(5):
            a = k / 5 * math.tau
            o += f'<circle cx="{6 * math.cos(a):.1f}" cy="{-52 + 6 * math.sin(a):.1f}" r="5" fill="{c}"/>'
        o += '<circle cy="-52" r="3.5" fill="#C8802F"/>'
    return o + "</g>"


def garden() -> str:
    rng = random.Random(11)
    o = ""
    for i in range(7):
        x = -150 + i * 16 + rng.uniform(-4, 4)
        h = rng.uniform(150, 250)
        o += f'<path d="M{x:.0f}-60V{-60 - h:.0f}" stroke="#4F8A55" stroke-width="9"/>'
        for k in range(1, int(h / 40)):
            o += f'<path d="M{x - 5:.0f} {-60 - k * 40}h10" stroke="#23402A" stroke-width="3"/>'
        for k in range(3):
            o += f'<path transform="translate({x:.0f},{-60 - h + k * 30:.0f}) rotate({rng.uniform(-80, 80):.0f})" d="M0 0q20-10 44 6-24 4-44-6z" fill="#6FAF6A"/>'
    o += f'<g transform="translate(120,-70)"><rect x="-40" y="-90" width="80" height="90" fill="url(#wall)" stroke="{INK}" stroke-width="3"/><circle cy="-50" r="22" fill="url(#lamp)" stroke="#5A2A1C" stroke-width="4"/><g transform="scale(.5) translate(0,-180)">{roof(0, 90, 60)}</g></g>'
    for r, (y, w) in enumerate(((-78, 120), (-40, 155), (0, 185))):
        o += f'<path d="M{-w} {y}Q0 {y - 26} {w} {y}L{w - 8} {y + 26}Q0 {y + 6} {-w + 8} {y + 26}z" fill="url(#stone)" stroke="{INK}" stroke-width="3"/>'
        o += f'<path d="M{-w} {y}Q0 {y - 30} {w} {y}Q0 {y + 14} {-w} {y}z" fill="#4A3626" stroke="{INK}" stroke-width="2"/>'
        n = 5 + r
        for k in range(n):
            t = (k + 0.5) / n * 2 - 1
            o += plant(t * (w - 14), y - 4 * (1 - t * t) + 2, 0.8 + r * 0.15, rng)
    return frame(o, 9)


def array() -> str:
    o = f'<ellipse cy="0" rx="180" ry="46" fill="#2E3A37" stroke="{INK}" stroke-width="3"/><ellipse cy="-14" rx="180" ry="46" fill="url(#stone)" stroke="{INK}" stroke-width="3"/>'
    o += '<ellipse cy="-14" rx="150" ry="36" fill="#173A33" stroke="#7FE0C4" stroke-width="4"/>'
    o += '<ellipse cy="-14" rx="104" ry="25" fill="none" stroke="#7FE0C4" stroke-width="3"/><ellipse cy="-14" rx="56" ry="13" fill="none" stroke="#7FE0C4" stroke-width="3"/>'
    pts = [(150 * math.cos(i / 8 * math.tau * 3), -14 + 36 * math.sin(i / 8 * math.tau * 3)) for i in range(8)]
    o += '<path d="M' + "L".join(f"{x:.0f} {y:.0f}" for x, y in pts) + 'z" fill="none" stroke="#7FE0C4" stroke-width="2.5" opacity=".8"/>'

    def pillar(i: int) -> str:
        a = i / 6 * math.tau + 0.5
        x, y = 168 * math.cos(a), -14 + 42 * math.sin(a)
        return (f'<g transform="translate({x:.0f},{y:.0f})"><path d="M-12 0V-70L0-88 12-70V0z" fill="url(#stone)" stroke="{INK}" stroke-width="3"/>'
                f'<path d="M0-64V-20M-5-50H5M-5-36H5" stroke="#9FF0D8" stroke-width="3.5"/><circle cy="-96" r="22" fill="url(#cool)"/></g>')

    order = sorted(range(6), key=lambda i: math.sin(i / 6 * math.tau + 0.5))
    o += "".join(pillar(i) for i in order[:3])
    o += '<path d="M-90-14-50-320H50L90-14z" fill="url(#beam)"/><circle cy="-180" r="130" fill="url(#cool)"/>'
    for s in (-1, 1):
        o += f'<path transform="translate({s * 78},-150) rotate({s * 18})" d="M0-30 12 0 0 30-12 0z" fill="url(#jade)" stroke="#0F3A30" stroke-width="2"/>'
    o += '<path d="M0-290 44-200 0-90-44-200z" fill="url(#jade)" stroke="#0F3A30" stroke-width="3"/>'
    o += '<path d="M0-290 14-200 0-90-14-200z" fill="#E6FFF6" opacity=".45"/><path d="M-44-200H44" stroke="#0F3A30" stroke-width="2" opacity=".6"/>'
    o += '<ellipse cy="-190" rx="110" ry="26" fill="none" stroke="#9FF0D8" stroke-width="3" opacity=".8" transform="rotate(-10 0 -190)"/>'
    o += "".join(pillar(i) for i in order[3:])
    return f'<g transform="translate(240,330)">{ledge(13)}{o}</g>'


def plot() -> str:
    o = f'<path d="M-130-20H130L160 14H-160z" fill="#59665F" stroke="{INK}" stroke-width="3"/><path d="M-160 14H160v12H-160z" fill="#2E3834"/>'
    for i in range(-3, 4):
        o += f'<path d="M{i * 36}-20L{i * 44} 14" stroke="#2E3834" stroke-width="2.5"/>'
    for x, y in ((-124, -18), (124, -18), (-150, 10), (150, 10)):
        o += f'<rect x="{x - 5}" y="{y - 50}" width="10" height="52" fill="url(#wood)" stroke="{INK}" stroke-width="2"/>'
    o += f'<path d="M-124-60H124L150-32H-150z" fill="none" stroke="{GOLD}" stroke-width="3" stroke-dasharray="10 8"/>'
    for i in range(3):
        o += f'<rect x="{-60 + i * 8}" y="{-14 - i * 12}" width="110" height="12" fill="url(#wood)" stroke="{INK}" stroke-width="2"/>'
    o += f'<path d="M90-30V-200" stroke="#3E2A1C" stroke-width="7"/><path d="M93-198h60l-14 22 14 22H93z" fill="url(#red)" stroke="{INK}" stroke-width="2"/>'
    return frame(o, 15)


ART = {"library": library, "forge": forge, "furnace": furnace, "garden": garden, "array": array, "plot": plot}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp())
    body, spots = "", {}
    for i, (name, fn) in enumerate(ART.items()):
        x, y = (i % 3) * W, (i // 3) * H
        spots[name] = (x, y, x + W, y + H)
        body += f'<svg x="{x}" y="{y}" width="{W}" height="{H}" viewBox="0 0 {W} {H}" overflow="hidden">{fn()}</svg>'
    page = tmp / "a.html"
    page.write_text(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" '
                    f'width="{W * 3}" height="{H * 2}"><defs>{DEFS}</defs>{body}</svg></body>', encoding="utf-8")
    shot = tmp / "a.png"
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={tmp / 'p'}",
                    "--default-background-color=00000000", f"--window-size={W * 3},{H * 2}",
                    "--force-device-scale-factor=1", f"--screenshot={shot}", page.as_uri()],
                   capture_output=True, timeout=120, check=True)
    atlas = Image.open(shot).convert("RGBA")
    for name, box in spots.items():
        atlas.crop(box).save(OUT / f"cave_{name}.png", optimize=True)


if __name__ == "__main__":
    main()
