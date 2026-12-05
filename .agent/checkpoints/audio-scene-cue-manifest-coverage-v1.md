# Audio scene cue manifest coverage v1

## Unit

Added manifest category/event/context metadata for existing static cues used by all 12 minigame contexts and the Rootback boss. Validation checks the exact path, SHA-256, and PCM format for each required cue. A focused Python smoke exercises that validation.

## Acceptance evidence

- Manifest-only refresh; verified all 80 existing audio WAV hashes were unchanged.
- `python3 tools/validate_audio_catalog.py` — PASS.
- `python3 tests/audio_scene_cue_manifest_smoke.py` — PASS.
- Detailed command output and final file hashes: `.agent/evidence/audio-scene-cue-manifest-coverage-v1.txt`.

## Limits / follow-up

This confirms manifest structure and binary format, not listening quality or in-game playback. `arena_ambience.wav` and `creature_impact.wav` still lack category/event/context metadata. Full audio catalog task and its gate remain open.
