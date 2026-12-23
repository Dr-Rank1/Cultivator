#!/usr/bin/env python3
"""Trim, resize, convert, split parallax layers, and enforce size budgets."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
MAX_EDGE = 2048
INSTALL_BUDGET = 120 * 1024 * 1024


def _fit(image: Image.Image, max_w: int, max_h: int) -> Image.Image:
    image = image.convert("RGBA")
    image.thumbnail((min(max_w, MAX_EDGE), min(max_h, MAX_EDGE)), Image.Resampling.LANCZOS)
    return image


def _save_webp(image: Image.Image, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    image.save(dest, "WEBP", quality=82, method=6)


def process_folder(src: Path, dest: Path, max_w: int, max_h: int) -> int:
    count = 0
    if not src.exists():
        return 0
    for path in sorted(src.glob("*")):
        if path.suffix.lower() not in {".png", ".jpg", ".jpeg", ".webp"}:
            continue
        image = _fit(Image.open(path), max_w, max_h)
        _save_webp(image, dest / (path.stem + ".webp"))
        count += 1
    return count


def split_parallax(src: Path, dest: Path) -> int:
    count = 0
    if not src.exists():
        return 0
    for path in sorted(src.glob("*.jpg")):
        image = _fit(Image.open(path), 1080, 1920)
        width, height = image.size
        bands = {
            "far": (0, 0, width, int(height * 0.55)),
            "mid": (0, int(height * 0.28), width, int(height * 0.78)),
            "near": (0, int(height * 0.55), width, height),
        }
        for name, box in bands.items():
            layer = image.crop(box)
            _save_webp(layer, dest / f"{path.stem}_{name}.webp")
            count += 1
    return count


def folder_bytes(path: Path) -> int:
    total = 0
    if not path.exists():
        return 0
    for file in path.rglob("*"):
        if file.is_file():
            total += file.stat().st_size
    return total


def main() -> None:
    bg = process_folder(ASSETS / "bg", ASSETS / "bg", 1080, 1920)
    portraits = process_folder(ASSETS / "portraits", ASSETS / "portraits", 768, 1024)
    layers = split_parallax(ASSETS / "bg", ASSETS / "bg" / "layers")
    ui = process_folder(ASSETS / "ui", ASSETS / "ui", 1024, 1024)
    board = process_folder(ASSETS / "style_board", ASSETS / "style_board", 1080, 1920)
    total = folder_bytes(ASSETS)
    print(f"processed bg={bg} portraits={portraits} layers={layers} ui={ui} board={board}")
    print(f"assets_bytes={total}")
    if total > INSTALL_BUDGET:
        raise SystemExit("assets exceed 120 MB budget")


if __name__ == "__main__":
    main()
