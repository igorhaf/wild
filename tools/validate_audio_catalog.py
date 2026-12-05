#!/usr/bin/env python3
"""Reproducible structural checks for the original music catalog."""
import hashlib
import json
import math
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets/audio/manifest.json"


def main():
    manifest = json.loads(MANIFEST.read_text())
    music = [asset for asset in manifest["assets"] if asset.get("category") in {
        "exploration", "menu", "biome_aquatic", "biome_aerial", "biome_cavern",
        "biome_meadow", "biome_marsh", "arena", "boss", "boss_phase", "event",
        "minigame", "community", "cooperative_exploration", "tournament",
    }]
    assert len(music) >= 16, f"Expected 16 music tracks, found {len(music)}"
    categories = {asset["category"] for asset in music}
    assert {"menu", "exploration", "arena", "boss", "event", "minigame", "community"} <= categories
    seen = set()
    for asset in music:
        for field in ("title", "category", "bpm", "key_midi", "mode", "bars", "loop_seconds", "instrumentation", "structure", "source", "sha256"):
            assert asset.get(field), f"{asset['path']} missing {field}"
        assert asset["path"] not in seen, f"Duplicate music path: {asset['path']}"
        seen.add(asset["path"])
        path = ROOT / asset["path"]
        assert hashlib.sha256(path.read_bytes()).hexdigest() == asset["sha256"], f"Hash mismatch: {path}"
        with wave.open(str(path), "rb") as wav:
            assert (wav.getframerate(), wav.getnchannels(), wav.getsampwidth()) == (22050, 1, 2), path
            samples = wav.readframes(wav.getnframes())
            actual_duration = wav.getnframes() / wav.getframerate()
            assert abs(actual_duration - float(asset["loop_seconds"])) <= 1.0 / 22050, (path, actual_duration)
            assert wav.getnframes() > 22050 * 8, f"Track too short: {path}"
        values = [int.from_bytes(samples[i:i + 2], "little", signed=True) for i in range(0, len(samples), 2)]
        peak = max(abs(value) for value in values) / 32768.0
        assert peak <= 0.80, f"Peak {peak:.3f} exceeds normalized ceiling: {path}"
        edge_count = int(0.002 * 22050)
        head_rms = math.sqrt(sum((value / 32768.0) ** 2 for value in values[:edge_count]) / edge_count)
        tail_rms = math.sqrt(sum((value / 32768.0) ** 2 for value in values[-edge_count:]) / edge_count)
        assert head_rms < 0.02 and tail_rms < 0.02, f"Loop seam edge too loud: {path}: {head_rms:.4f}/{tail_rms:.4f}"
    print(f"audio catalog: PASS ({len(music)} music tracks, {len(categories)} categories)")


if __name__ == "__main__":
    main()
