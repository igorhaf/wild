#!/usr/bin/env python3
"""Reproducible structural checks for the original music catalog."""
import hashlib
import json
import math
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets/audio/manifest.json"

MINIGAME_CUE_CONTEXTS = {
    "ground_race_start.wav": "ground_race",
    "aquatic_race_start.wav": "aquatic_race",
    "aquatic_pearl.wav": "aquatic_race",
    "aerial_circuit_start.wav": "aerial_circuit",
    "aerial_ring.wav": "aerial_circuit",
    "obstacle_course_start.wav": "obstacle_course",
    "obstacle_clear.wav": "obstacle_course",
    "flag_capture_start.wav": "flag_capture",
    "flag_score.wav": "flag_capture",
    "survival_start.wav": "survival_waves",
    "survival_wave_clear.wav": "survival_waves",
    "football_start.wav": "creature_football",
    "football_kick.wav": "creature_football",
    "football_goal.wav": "creature_football",
    "knockout_start.wav": "knockout_arena",
    "knockout_hit.wav": "knockout_arena",
    "ring_out.wav": "knockout_arena",
    "expedition_start.wav": "cooperative_expedition",
    "expedition_pulse.wav": "cooperative_expedition",
    "expedition_clear.wav": "cooperative_expedition",
    "treasure_found.wav": "treasure_hunt",
    "precision_hit.wav": ("precision_trial", "elemental_memory"),
}
REQUIRED_MINIGAME_CONTEXTS = {
    "ground_race", "aquatic_race", "aerial_circuit", "obstacle_course",
    "flag_capture", "survival_waves", "creature_football", "knockout_arena",
    "cooperative_expedition", "treasure_hunt", "precision_trial", "elemental_memory",
}


def validate_scene_cues(manifest):
    """Check manifest coverage and the on-disk format for fixed scene cues."""
    by_name = {Path(asset["path"]).name: asset for asset in manifest["assets"]}
    covered_contexts = set()
    for filename, expected_contexts in MINIGAME_CUE_CONTEXTS.items():
        asset = by_name.get(filename)
        assert asset is not None, f"Missing minigame cue manifest entry: {filename}"
        assert asset.get("category") == "minigame", f"{filename} must be categorized as minigame"
        assert asset.get("event"), f"{filename} missing event metadata"
        contexts = asset.get("context")
        contexts = [contexts] if isinstance(contexts, str) else contexts
        assert isinstance(contexts, list), f"{filename} missing context metadata"
        expected_contexts = (expected_contexts,) if isinstance(expected_contexts, str) else expected_contexts
        assert set(expected_contexts) <= set(contexts), f"{filename} missing expected context {expected_contexts}"
        covered_contexts.update(contexts)
        _validate_scene_cue_file(asset, filename)
    assert REQUIRED_MINIGAME_CONTEXTS <= covered_contexts, (
        f"Missing minigame audio contexts: {sorted(REQUIRED_MINIGAME_CONTEXTS - covered_contexts)}"
    )

    for filename, event in (("rootback_warning.wav", "warning"), ("rootback_impact.wav", "impact")):
        asset = by_name.get(filename)
        assert asset is not None, f"Missing Rootback cue manifest entry: {filename}"
        assert asset.get("category") == "boss", f"{filename} must be categorized as boss"
        assert asset.get("event") == event, f"{filename} has incorrect boss event metadata"
        context = asset.get("context")
        contexts = [context] if isinstance(context, str) else context
        assert isinstance(contexts, list) and "rootback" in contexts, f"{filename} missing rootback context"
        _validate_scene_cue_file(asset, filename)
    return len(REQUIRED_MINIGAME_CONTEXTS), 2


def _validate_scene_cue_file(asset, filename):
    rel_path = asset.get("path")
    assert rel_path == f"assets/audio/{filename}", f"Unexpected path for scene cue {filename}: {rel_path}"
    path = ROOT / rel_path
    assert path.is_file(), f"Missing scene cue file: {path}"
    assert asset.get("sha256"), f"{filename} missing SHA-256 metadata"
    assert hashlib.sha256(path.read_bytes()).hexdigest() == asset["sha256"], f"Hash mismatch: {path}"
    with wave.open(str(path), "rb") as wav:
        assert (wav.getframerate(), wav.getnchannels(), wav.getsampwidth()) == (22050, 1, 2), path


def main():
    manifest = json.loads(MANIFEST.read_text())
    minigame_contexts, boss_cues = validate_scene_cues(manifest)
    music = [asset for asset in manifest["assets"] if asset.get("category") in {
        "exploration", "menu", "biome_aquatic", "biome_aerial", "biome_cavern",
        "biome_meadow", "biome_marsh", "arena", "boss", "boss_phase", "event",
        "minigame", "community", "cooperative_exploration", "tournament",
    } and "bpm" in asset]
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
    print(f"audio catalog: PASS ({len(music)} music tracks/{len(categories)} categories, {len(effects)} SFX, {len(ambience)} ambience loops; {minigame_contexts} minigame contexts/{boss_cues} Rootback cues)")


if __name__ == "__main__":
    main()
