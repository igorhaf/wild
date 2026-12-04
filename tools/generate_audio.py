#!/usr/bin/env python3
"""Generate deterministic, original audio for the first arena slice."""

import math
import hashlib
import json
import random
import struct
import wave
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
RATE = 22050


def write_wav(path: Path, samples, loop: bool = False):
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples))


def update_manifest():
    paths = (
        (ROOT / "assets/audio/arena_ambience.wav", "looping ambient music bed"),
        (ROOT / "assets/audio/creature_impact.wav", "combat impact sound"),
        (ROOT / "assets/audio/rootback_warning.wav", "Crowned Rootback attack telegraph call"),
        (ROOT / "assets/audio/rootback_impact.wav", "Crowned Rootback root sweep and ground impact"),
    )
    assets = []
    for path, role in paths:
        assets.append({
            "path": str(path.relative_to(ROOT)),
            "role": role,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "size_bytes": path.stat().st_size,
            "source": "deterministic local synthesis; no external sample",
        })
    manifest = {
        "generator": "tools/generate_audio.py",
        "generator_sha256": hashlib.sha256(Path(__file__).resolve().read_bytes()).hexdigest(),
        "version": "1.0",
        "date": "2026-12-03",
        "sample_rate_hz": RATE,
        "channels": 1,
        "format": "PCM signed 16-bit WAV",
        "assets": assets,
    }
    output = ROOT / "assets/audio/manifest.json"
    output.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")


def ambience():
    duration = 8.0
    chord_sets = ((110.0, 164.81, 220.0), (98.0, 146.83, 196.0), (130.81, 164.81, 196.0), (87.31, 130.81, 174.61))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        chord = chord_sets[int(t // 2) % len(chord_sets)]
        fade = min(1.0, t / 0.8, (duration - t) / 0.8)
        value = 0.0
        for j, frequency in enumerate(chord):
            phase = 2.0 * math.pi * frequency * t
            value += (0.12 / (j + 1)) * math.sin(phase + 0.025 * math.sin(2.0 * math.pi * 0.13 * t))
            value += 0.035 * math.sin(phase * 2.0) / (j + 1)
        value += 0.045 * math.sin(2 * math.pi * 440.0 * t) ** 5 * max(0.0, math.sin(2 * math.pi * 0.25 * t))
        samples.append(value * max(0.0, fade))
    return samples


def impact():
    rng = random.Random(4107)
    duration = 0.28
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-13.0 * t) * min(1.0, t * 90.0)
        frequency = 170.0 - 90.0 * (t / duration)
        tone = math.sin(2.0 * math.pi * frequency * t) + 0.25 * math.sin(2.0 * math.pi * frequency * 2.4 * t)
        grit = (rng.random() * 2.0 - 1.0) * math.exp(-35.0 * t)
        samples.append((0.48 * tone + 0.12 * grit) * envelope)
    return samples


def rootback_warning():
    duration = 0.62
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = min(1.0, t * 12.0) * max(0.0, (duration - t) / 0.1)
        pulse = 0.55 + 0.45 * math.sin(2.0 * math.pi * 3.0 * t) ** 2
        frequency = 104.0 - 24.0 * t
        tone = math.sin(2.0 * math.pi * frequency * t) + 0.28 * math.sin(2.0 * math.pi * frequency * 1.49 * t)
        samples.append(0.32 * tone * pulse * envelope)
    return samples


def rootback_impact():
    rng = random.Random(6812)
    duration = 0.42
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-8.0 * t) * min(1.0, t * 100.0)
        frequency = 95.0 - 48.0 * t
        rumble = math.sin(2.0 * math.pi * frequency * t) + 0.35 * math.sin(2.0 * math.pi * frequency * 2.1 * t)
        crack = (rng.random() * 2.0 - 1.0) * math.exp(-24.0 * t)
        samples.append((0.42 * rumble + 0.16 * crack) * envelope)
    return samples


if __name__ == "__main__":
    write_wav(ROOT / "assets/audio/arena_ambience.wav", ambience())
    write_wav(ROOT / "assets/audio/creature_impact.wav", impact())
    write_wav(ROOT / "assets/audio/rootback_warning.wav", rootback_warning())
    write_wav(ROOT / "assets/audio/rootback_impact.wav", rootback_impact())
    update_manifest()
