#!/usr/bin/env python3
"""Write original ambient, thunder, furnace, and short music loops."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIO = ROOT / "assets" / "audio"
RATE = 22050


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(RATE)
        frames = b"".join(
            struct.pack("<h", max(-32767, min(32767, int(sample * 32767))))
            for sample in samples
        )
        handle.writeframes(frames)


def tone(freq: float, seconds: float, amp: float = 0.18) -> list[float]:
    count = int(RATE * seconds)
    return [
        amp * math.sin(2.0 * math.pi * freq * i / RATE) * (1.0 - i / count)
        for i in range(count)
    ]


def noise(seconds: float, amp: float, seed: int) -> list[float]:
    count = int(RATE * seconds)
    state = seed
    out: list[float] = []
    for _ in range(count):
        state = (1103515245 * state + 12345) & 0x7FFFFFFF
        out.append(((state / 0x7FFFFFFF) * 2.0 - 1.0) * amp)
    return out


def mix(a: list[float], b: list[float]) -> list[float]:
    n = max(len(a), len(b))
    out: list[float] = []
    for i in range(n):
        left = a[i] if i < len(a) else 0.0
        right = b[i] if i < len(b) else 0.0
        out.append(left + right)
    return out


def ambient(base: float, seed: int) -> list[float]:
    bed = noise(8.0, 0.04, seed)
    drone = tone(base, 8.0, 0.08)
    fifth = tone(base * 1.5, 8.0, 0.04)
    return mix(mix(bed, drone), fifth)


def main() -> None:
    regions = {
        "misty_woods": 196.0,
        "azure_peaks": 220.0,
        "blackwind_canyon": 174.6,
        "sunken_jade": 246.9,
        "frostpeak_ruins": 164.8,
    }
    for region_id, freq in regions.items():
        write_wav(AUDIO / f"ambient_{region_id}.wav", ambient(freq, hash(region_id) & 0xFFFF))
    write_wav(AUDIO / "thunder.wav", mix(noise(1.2, 0.35, 9), tone(55.0, 1.2, 0.25)))
    write_wav(AUDIO / "furnace.wav", mix(noise(0.8, 0.12, 21), tone(110.0, 0.8, 0.1)))
    write_wav(AUDIO / "music_explore.wav", ambient(207.0, 3))
    write_wav(AUDIO / "music_combat.wav", mix(ambient(155.0, 7), tone(311.0, 8.0, 0.05)))
    write_wav(AUDIO / "music_tribulation.wav", mix(ambient(130.8, 11), tone(98.0, 8.0, 0.08)))
    print("ambient written")


if __name__ == "__main__":
    main()
