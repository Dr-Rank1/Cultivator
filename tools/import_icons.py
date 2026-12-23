#!/usr/bin/env python3
"""Copy game-icons.net SVGs for techniques, items, elements, and status marks."""

from __future__ import annotations

import csv
import json
import shutil
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = Path.home() / "AppData/Local/Temp/game-icons"
DEST = ROOT / "assets" / "icons"
CREDITS = ROOT / "CREDITS.md"
TODAY = date.today().isoformat()

AUTHORS = {
    "lorc": "Lorc",
    "delapouite": "Delapouite",
    "skoll": "Skoll",
    "faithtoken": "Faithtoken",
    "caro-asercion": "Caro Asercion",
    "sbed": "sbed",
}

KIND_ICON = {
    "herb": "herbs-bundle",
    "ore": "ore",
    "core": "crystal-growth",
    "mat": "animal-hide",
    "pill": "potion-ball",
    "talisman": "scroll-unfurled",
}

TECH_ICON = {
    "wood": "leaf-skeleton",
    "fire": "flame",
    "earth": "stone-block",
    "metal": "broadsword",
    "water": "drop",
}

ELEMENT_ICON = {
    "wood": "leaf-skeleton",
    "fire": "flame",
    "earth": "stone-block",
    "metal": "diamond-hard",
    "water": "drop",
}

STATUS_ICON = {
    "guard": "shield",
    "parry": "sword-clash",
    "dodge": "sprint",
    "burn": "flame",
    "chill": "snowflake-1",
    "sunder": "cracked-shield",
    "entangle": "vine-whip",
    "stagger": "knocked-out-stars",
}

REALM_ICON = {
    "body_tempering": "muscle-up",
    "qi_condensation": "energy-breath",
    "foundation": "stone-tower",
    "core_formation": "crystal-ball",
    "nascent_soul": "ghost",
}


def find_svg(name: str) -> Path | None:
    hits = list(SRC.rglob(f"{name}.svg"))
    return hits[0] if hits else None


def fallback_svg() -> Path:
    found = find_svg("circle")
    if found is None:
        found = find_svg("plain-circle")
    if found is None:
        raise SystemExit("no fallback icon")
    return found


def copy_icon(asset_id: str, svg_name: str, credits: list[dict[str, str]]) -> None:
    src = find_svg(svg_name) or fallback_svg()
    DEST.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, DEST / f"{asset_id}.svg")
    author = AUTHORS.get(src.parent.name, src.parent.name)
    credits.append(
        {
            "asset": f"assets/icons/{asset_id}.svg",
            "source": f"https://game-icons.net/1x1/{src.parent.name}/{src.stem}.html",
            "license": "CC BY 3.0",
            "author": author,
            "date": TODAY,
        }
    )


def main() -> None:
    if not SRC.exists():
        raise SystemExit(f"missing game-icons clone: {SRC}")
    credits: list[dict[str, str]] = []
    techniques = json.loads((ROOT / "data/techniques.json").read_text(encoding="utf-8"))
    items = json.loads((ROOT / "data/items.json").read_text(encoding="utf-8"))
    for tech in techniques["techniques"]:
        element = str(tech.get("element", "wood"))
        copy_icon(str(tech["id"]), TECH_ICON.get(element, "leaf-skeleton"), credits)
    for item in items["items"]:
        kind = str(item.get("kind", item.get("type", "mat")))
        copy_icon(str(item["id"]), KIND_ICON.get(kind, "animal-hide"), credits)
    for element, svg_name in ELEMENT_ICON.items():
        copy_icon(f"element_{element}", svg_name, credits)
    for status, svg_name in STATUS_ICON.items():
        copy_icon(f"status_{status}", svg_name, credits)
    for realm, svg_name in REALM_ICON.items():
        copy_icon(f"realm_{realm}", svg_name, credits)
    credits_path = ROOT / "data" / "icon_credits.csv"
    with credits_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(
            handle,
            fieldnames=["asset", "source", "license", "author", "date"],
        )
        writer.writeheader()
        writer.writerows(credits)
    print(f"icons={len(credits)}")


if __name__ == "__main__":
    main()
