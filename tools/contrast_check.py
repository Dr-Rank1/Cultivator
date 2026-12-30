#!/usr/bin/env python3
"""Check art-bible text colors against WCAG 4.5:1 on paper."""

from __future__ import annotations


def _channel(value: int) -> float:
    scaled = value / 255.0
    if scaled <= 0.04045:
        return scaled / 12.92
    return ((scaled + 0.055) / 1.055) ** 2.4


def _luminance(rgb: tuple[int, int, int]) -> float:
    red, green, blue = (_channel(part) for part in rgb)
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue


def contrast(a: tuple[int, int, int], b: tuple[int, int, int]) -> float:
    lighter = max(_luminance(a), _luminance(b))
    darker = min(_luminance(a), _luminance(b))
    return (lighter + 0.05) / (darker + 0.05)


def main() -> None:
    paper = (0xF3, 0xED, 0xE2)
    # Phone combat wash sampled behind the phase label on CPH2375.
    combat_wash = (143, 140, 128)
    pairs = {
        "ink": (0x1C, 0x1A, 0x17),
        "ink_soft": (0x4A, 0x45, 0x3C),
        "cinnabar": (0xB2, 0x3A, 0x2F),
        "jade": (0x38, 0x6E, 0x58),
    }
    failed = False
    for name, color in pairs.items():
        ratio = contrast(color, paper)
        print(f"{name} {ratio:.2f}:1")
        if ratio < 4.5:
            failed = True
    wash_ratio = contrast((0x1C, 0x1A, 0x17), combat_wash)
    print(f"ink_on_combat_wash {wash_ratio:.2f}:1")
    if wash_ratio < 4.5:
        failed = True
    # 88% paper backing over pure black, the worst case behind combat and tribulation labels.
    backing = tuple(int(part * 0.88) for part in paper)
    backing_ratio = contrast((0x1C, 0x1A, 0x17), backing)
    print(f"ink_on_paper_backing_worst {backing_ratio:.2f}:1")
    if backing_ratio < 4.5:
        failed = True
    if failed:
        raise SystemExit("contrast below 4.5:1")


if __name__ == "__main__":
    main()
