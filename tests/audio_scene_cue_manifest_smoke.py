#!/usr/bin/env python3
"""Focused smoke for static minigame and Rootback audio manifest coverage."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_audio_catalog import validate_scene_cues  # noqa: E402


def main():
    manifest_path = ROOT / "assets/audio/manifest.json"
    manifest = json.loads(manifest_path.read_text())
    contexts, boss_cues = validate_scene_cues(manifest)
    assert contexts == 12, f"Expected 12 minigame contexts, got {contexts}"
    assert boss_cues == 2, f"Expected 2 Rootback cues, got {boss_cues}"
    print("audio_scene_cue_manifest_smoke: PASS (12 minigame contexts, Rootback warning/impact, hashes and PCM format)")


if __name__ == "__main__":
    main()
