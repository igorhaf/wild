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
    effects = [asset for asset in manifest["assets"] if asset.get("category") == "sound_effects"]
    required_events = {"ui_confirm", "ui_cancel", "attack", "defense", "dodge", "power", "element", "fusion", "evolution", "victory", "defeat", "creature_vocalization"}
    assert required_events <= {asset.get("event") for asset in effects}, "Required synthesized SFX event missing"
    assert len(effects) >= 15, f"Expected at least 15 synthesized cues, found {len(effects)}"
    element_ids = {entry["id"] for entry in json.loads((ROOT / "content/elements.json").read_text())["elements"]}
    element_assets = [asset for asset in effects if asset.get("event") == "element" and asset.get("variant")]
    element_variants = {asset.get("variant") for asset in element_assets}
    assert element_ids <= element_variants, f"Missing element sound variants: {sorted(element_ids - element_variants)}"
    assert len({asset["sha256"] for asset in element_assets}) == len(element_assets), "Elemental cue variants must have distinct audio data"
    fusion_assets = [asset for asset in effects if asset.get("event") == "fusion" and asset.get("variant")]
    fusion_variants = {asset.get("variant") for asset in fusion_assets}
    assert {"class", "element"} <= fusion_variants, f"Missing distinct class/element fusion cues: {sorted({"class", "element"} - fusion_variants)}"
    assert len({asset["sha256"] for asset in fusion_assets}) == len(fusion_assets), "Fusion cue variants must have distinct audio data"
    defense_variants = {asset.get("variant") for asset in effects if asset.get("event") == "defense" and asset.get("variant")}
    assert "counter" in defense_variants, "Missing timed-counter defense cue"
    dodge_variants = {asset.get("variant") for asset in effects if asset.get("event") == "dodge" and asset.get("variant")}
    assert {"up", "down"} <= dodge_variants, "Missing vertical dodge cues"
    for asset in effects:
        for field in ("title", "event", "duration_seconds", "synthesis_kind", "source", "sha256"):
            assert asset.get(field), f"{asset['path']} missing {field}"
        path = ROOT / asset["path"]
        assert hashlib.sha256(path.read_bytes()).hexdigest() == asset["sha256"], f"Hash mismatch: {path}"
        with wave.open(str(path), "rb") as wav:
            assert (wav.getframerate(), wav.getnchannels(), wav.getsampwidth()) == (22050, 1, 2), path
            assert abs(wav.getnframes() / wav.getframerate() - float(asset["duration_seconds"])) <= 1.0 / 22050, path
            samples = wav.readframes(wav.getnframes())
        peak = max(abs(int.from_bytes(samples[i:i + 2], "little", signed=True)) for i in range(0, len(samples), 2)) / 32768.0
        assert peak <= 0.80, f"Peak {peak:.3f} exceeds normalized ceiling: {path}"
    ambience = [asset for asset in manifest["assets"] if asset.get("category") == "ambience"]
    assert {"grove", "water", "wind", "rain", "cave", "festival"} <= {asset.get("event") for asset in ambience}, "Required ambience loop missing"
    assert len(ambience) >= 6, f"Expected six original ambience loops, found {len(ambience)}"
    for asset in ambience:
        for field in ("title", "event", "loop_seconds", "synthesis_kind", "source", "sha256"):
            assert asset.get(field), f"{asset['path']} missing {field}"
        path = ROOT / asset["path"]
        assert hashlib.sha256(path.read_bytes()).hexdigest() == asset["sha256"], f"Hash mismatch: {path}"
        with wave.open(str(path), "rb") as wav:
            assert (wav.getframerate(), wav.getnchannels(), wav.getsampwidth()) == (22050, 1, 2), path
            assert abs(wav.getnframes() / wav.getframerate() - float(asset["loop_seconds"])) <= 1.0 / 22050, path
            samples = wav.readframes(wav.getnframes())
        values = [int.from_bytes(samples[i:i + 2], "little", signed=True) for i in range(0, len(samples), 2)]
        peak = max(abs(value) for value in values) / 32768.0
        assert peak <= 0.65, f"Ambience peak {peak:.3f} exceeds ceiling: {path}"
        edge_count = int(0.002 * 22050)
        head_rms = math.sqrt(sum((value / 32768.0) ** 2 for value in values[:edge_count]) / edge_count)
        tail_rms = math.sqrt(sum((value / 32768.0) ** 2 for value in values[-edge_count:]) / edge_count)
        assert head_rms < 0.02 and tail_rms < 0.02, f"Ambience loop edge too loud: {path}"
        assert abs(values[0] - values[-1]) <= 500, f"Ambience boundary jump too large: {path}"
    print(f"audio catalog: PASS ({len(music)} music tracks/{len(categories)} categories, {len(effects)} SFX, {len(ambience)} ambience loops)")


if __name__ == "__main__":
    main()
