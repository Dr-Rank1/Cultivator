#!/usr/bin/env python3
"""Fetch game-icons.net SVGs for the UI kit, strip their black backing, and credit them."""

from __future__ import annotations

import re
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets" / "ui" / "icons"
DATE = "2026-12-30"
AUTHORS = {"lorc": "Lorc", "delapouite": "Delapouite", "skoll": "Skoll", "guard13007": "Guard13007"}

ICONS = """
cultivate=lorc/meditation adventure=lorc/peaks cave=delapouite/cave-entrance sect=delapouite/pagoda dao=lorc/star-swirl
seclusion=lorc/moon pills=lorc/concentration-orb techniques=lorc/tied-scroll wander=lorc/walking-boot
bag=lorc/swap-bag settings=lorc/cog lock=lorc/padlock goal=delapouite/flag-objective next=delapouite/next-button
prev=delapouite/previous-button close=lorc/cross-mark check=delapouite/check-mark info=delapouite/info
stones=lorc/crystal-growth insight=lorc/enlightenment coins=delapouite/two-coins hourglass=lorc/hourglass
chest=lorc/locked-chest chest_open=skoll/open-treasure-chest gift=delapouite/present
hunt=lorc/claw-slashes gather=delapouite/herbs-bundle treasure=delapouite/chest event=lorc/conversation
boss=lorc/crowned-skull realm=lorc/magic-portal puppet=lorc/puppet rest=lorc/campfire merchant=delapouite/shop
weapon=lorc/broadsword robe=delapouite/kimono ring=delapouite/diamond-ring talisman=lorc/charm
herb=lorc/vine-leaf ore=delapouite/stone-pile core=lorc/crystal-shine mat=delapouite/animal-hide
pill=lorc/double-ringed-orb incense=lorc/incense
furnace=lorc/cauldron forge=lorc/anvil-impact library=delapouite/bookshelf array=lorc/swirl-ring garden=lorc/ground-sprout
upgrade=delapouite/upgrade sell=delapouite/price-tag dismantle=lorc/shattered-sword refine=lorc/rune-stone sort=delapouite/funnel
guard=lorc/edged-shield parry=lorc/sword-clash dodge=delapouite/evasion auto=lorc/cycle pause=guard13007/pause-button
flee=lorc/run attack=lorc/broadsword area=lorc/crowned-explosion debuff=lorc/cracked-shield heart=lorc/glass-heart
injury=lorc/broken-heart training=lorc/crossed-swords
mandate=delapouite/checklist achievement=lorc/laurel-crown codex=lorc/open-book ranking=delapouite/podium-winner
rebirth=lorc/star-cycle heavens=delapouite/temple-gate mission=delapouite/scroll-quill rank=delapouite/imperial-crown
lightning=lorc/focused-lightning sparkle=delapouite/sparkles up=badges/arrow-up down=badges/arrow-down
el_wood=delapouite/solid-leaf el_fire=lorc/small-fire el_earth=lorc/mountaintop el_metal=lorc/plain-dagger el_water=lorc/drop
seal_lotus=lorc/lotus seal_peak=lorc/peaks seal_moon=lorc/moon seal_sun=lorc/sun seal_crane=delapouite/crane
seal_dragon=lorc/dragon-head seal_tiger=delapouite/tiger-head seal_bamboo=delapouite/bamboo seal_flame=lorc/small-fire
seal_wave=lorc/big-wave seal_sword=lorc/sword-in-stone seal_yinyang=delapouite/yin-yang
b_hare=delapouite/rabbit b_fox=lorc/fox-head b_toad=lorc/frog b_hawk=lorc/hawk-emblem b_wolf=lorc/wolf-head
b_goat=skoll/goat b_crane=delapouite/crane b_moth=lorc/butterfly b_scorpion=lorc/scorpion b_lizard=lorc/gecko
b_serpent=lorc/snake b_vole=delapouite/rat b_crab=lorc/crab b_wisp=lorc/candlebright b_beetle=lorc/scarab-beetle
b_yak=lorc/bull b_mantis=delapouite/praying-mantis b_ape=delapouite/gorilla b_monkey=lorc/monkey b_ram=lorc/ram
b_bat=lorc/evil-bat b_vulture=lorc/vulture b_fish=delapouite/circling-fish b_guard=lorc/visored-helm
b_lantern=delapouite/asian-lantern b_eel=delapouite/eel b_sprite=lorc/fairy b_turtle=lorc/turtle
b_jelly=lorc/jellyfish b_monk=delapouite/monk-face b_golem=delapouite/rock-golem b_owl=lorc/owl
b_rival=delapouite/sword-brandish b_dragon=lorc/sea-dragon b_roc=lorc/eagle-emblem b_demon=lorc/daemon-skull
b_ghost=delapouite/floating-ghost b_king=delapouite/imperial-crown b_spider=lorc/masked-spider
"""


def fetch(pair: tuple[str, str]) -> tuple[str, str, str]:
    name, src = pair
    url = f"https://raw.githubusercontent.com/game-icons/icons/master/{src}.svg"
    try:
        text = urllib.request.urlopen(url, timeout=30).read().decode("utf-8")
    except Exception as err:  # noqa: BLE001
        return name, src, f"!{err}"
    text = re.sub(r'<path d="M0 0h512v512H0z"\s*/>', "", text)
    text = text.replace("<svg ", '<svg width="128" height="128" ', 1)
    (DEST / f"{name}.svg").write_text(text, encoding="utf-8", newline="\n")
    return name, src, ""


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    pairs = [tuple(p.split("=")) for p in ICONS.split()]
    with ThreadPoolExecutor(12) as pool:
        done = list(pool.map(fetch, pairs))
    rows = []
    for name, src, err in done:
        if err:
            print("FAILED", name, src, err)
            continue
        author = src.split("/")[0]
        rows.append(f"| assets/ui/icons/{name}.svg | https://game-icons.net/1x1/{src}.html | CC BY 3.0 | "
                    f"{AUTHORS.get(author, author)} | {DATE} |")
    credits = ROOT / "CREDITS.md"
    raw = credits.read_bytes().decode("utf-8")
    nl = "\r\n" if "\r\n" in raw else "\n"
    head = raw.split("## Interface icons")[0].rstrip()
    block = ["", "", "## Interface icons", "", "| Asset | Source | License | Author | Date |",
             "| --- | --- | --- | --- | --- |"] + rows
    credits.write_bytes((head + nl.join(block) + nl).encode("utf-8"))
    print(len(rows), "icons")


if __name__ == "__main__":
    main()
