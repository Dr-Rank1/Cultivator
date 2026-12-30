#!/usr/bin/env python3
"""Rewrite CREDITS.md as markdown tables from current asset files."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    portraits = sorted((ROOT / "assets" / "portraits").glob("*.jpg"))
    backgrounds = sorted((ROOT / "assets" / "bg").glob("*.jpg"))
    icon_rows: list[str] = []
    credits = ROOT / "CREDITS.md"
    if credits.exists():
        for line in credits.read_text(encoding="utf-8").splitlines():
            if line.startswith("| assets/icons/"):
                icon_rows.append(line)
            elif line.startswith("assets/icons/"):
                asset, source, license_name, author, date = line.split(",")
                icon_rows.append(
                    f"| {asset} | {source} | {license_name} | {author} | {date} |"
                )
    lines: list[str] = [
        "# Credits",
        "",
        "## Fonts",
        "",
        "| Font | Role | License | Source |",
        "| --- | --- | --- | --- |",
        "| Source Sans 3 | UI | SIL Open Font License 1.1 | Adobe, via Google Fonts |",
        "| Cormorant Garamond | Display | SIL Open Font License 1.1 | Catharsis Fonts, via Google Fonts |",
        "",
        "License texts live beside the font files in `assets/fonts/`.",
        "The Reserved Font Name for Source Sans 3 is `Source`. The files are used unmodified.",
        "",
        "## Addons",
        "",
        "| Name | Version | License | Source |",
        "| --- | --- | --- | --- |",
        "| Dialogue Manager | 4.2.0 | MIT | nathanhoad/godot_dialogue_manager |",
        "| GUT | 9.7.1 | MIT | bitwes/Gut |",
        "",
        "## Generated art",
        "",
        "Original ink-wash paintings generated for this project on 2026-12-23.",
        "Style lock from `docs/ART_BIBLE.md`.",
        "",
        "| Asset | Source | License | Author | Date |",
        "| --- | --- | --- | --- | --- |",
    ]
    for path in portraits:
        lines.append(
            f"| assets/portraits/{path.stem}.webp | generated for Ninefold Ascension | original | Ninefold Ascension | 2026-12-23 |"
        )
    for path in backgrounds:
        lines.append(
            f"| assets/bg/{path.stem}.webp | generated for Ninefold Ascension | original | Ninefold Ascension | 2026-12-23 |"
        )
    for name in ["landscape", "sect_hall", "enemy", "icons", "ui_frame", "seal"]:
        lines.append(
            f"| assets/style_board/{name}.webp | generated for Ninefold Ascension | original | Ninefold Ascension | 2026-12-23 |"
        )
    lines.append(
        "| assets/ui/splash.png | generated for Ninefold Ascension | original | Ninefold Ascension | 2026-12-23 |"
    )
    lines.append(
        "| assets/ui/app_icon.png | adapted from style-board seal | original | Ninefold Ascension | 2026-12-23 |"
    )
    for name in ["icon_192", "icon_bg", "icon_fg", "icon_mono"]:
        lines.append(
            f"| assets/ui/{name}.png | adapted from style-board seal | original | Ninefold Ascension | 2026-12-23 |"
        )
    lines.append(
        "| assets/ui/panel_frame.png | cropped from style-board ui frame | original | Ninefold Ascension | 2026-12-23 |"
    )
    for name in ["button_frame", "tab_frame", "bar_frame", "bar_track"]:
        lines.append(
            f"| assets/ui/{name}.png | tools/make_brush_frames.py | original | Ninefold Ascension | 2026-12-30 |"
        )
    lines += [
        "",
        "## Audio",
        "",
        "| Asset | Source | License | Author | Date |",
        "| --- | --- | --- | --- | --- |",
        "| assets/audio/ui_click.ogg | Kenney Interface Sounds | CC0 | Kenney | 2026-12-23 |",
        "| assets/audio/ui_confirm.ogg | Kenney Interface Sounds | CC0 | Kenney | 2026-12-23 |",
        "| assets/audio/ui_back.ogg | Kenney Interface Sounds | CC0 | Kenney | 2026-12-23 |",
        "| assets/audio/hit.wav | OpenGameArt RPG Sound Pack | CC0 | artisticdude / rubberduck | 2026-12-23 |",
        "| assets/audio/guard.wav | OpenGameArt RPG Sound Pack | CC0 | artisticdude / rubberduck | 2026-12-23 |",
        "| assets/audio/parry.wav | OpenGameArt RPG Sound Pack | CC0 | artisticdude / rubberduck | 2026-12-23 |",
        "| assets/audio/pill.wav | OpenGameArt RPG Sound Pack | CC0 | artisticdude / rubberduck | 2026-12-23 |",
        "| assets/audio/thunder.wav | tools/make_ambient.py | original | Ninefold Ascension | 2026-12-23 |",
        "| assets/audio/furnace.wav | tools/make_ambient.py | original | Ninefold Ascension | 2026-12-23 |",
    ]
    for region in [
        "misty_woods",
        "azure_peaks",
        "blackwind_canyon",
        "sunken_jade",
        "frostpeak_ruins",
    ]:
        lines.append(
            f"| assets/audio/ambient_{region}.wav | tools/make_ambient.py | original | Ninefold Ascension | 2026-12-23 |"
        )
    for track in ["music_explore", "music_combat", "music_tribulation"]:
        lines.append(
            f"| assets/audio/{track}.wav | tools/make_ambient.py | original | Ninefold Ascension | 2026-12-23 |"
        )
    lines += [
        "",
        "Kenney Interface Sounds: https://kenney.nl/assets/interface-sounds (CC0).",
        "RPG Sound Pack: https://opengameart.org/content/rpg-sound-pack (CC0).",
        "",
        "## Icons",
        "",
        "game-icons.net icons, CC BY 3.0. Recolored in-game. Attribution required.",
        "https://game-icons.net",
        "",
        "| Asset | Source | License | Author | Date |",
        "| --- | --- | --- | --- | --- |",
    ]
    lines.extend(icon_rows)
    lines.append("")
    credits.write_text("\n".join(lines), encoding="utf-8")
    print(f"credits icons={len(icon_rows)} portraits={len(portraits)} bg={len(backgrounds)}")


if __name__ == "__main__":
    main()
