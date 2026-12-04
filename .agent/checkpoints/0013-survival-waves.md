# Checkpoint 0013 — survival waves

Date: 2026-12-04

## Delivered

- Added survival to the local arena mode cycle after eight-player FFA.
- Added deterministic wave progression, persistent player health, increasing enemy health/damage, defeat summary and wave-one rematch.
- Deferred replacement wave creation to a safe fixed-tick boundary.
- Added focused progression/rematch assertions and replay equality coverage.
- Captured and visually inspected the OpenGL survival HUD at 1280×720.

## Verification

- Focused `team_arena_smoke`: PASS.
- `combat_determinism_smoke`: PASS for two 90-tick survival runs.
- `make test`: PASS (Godot import, all smoke tests, asset/content validation).
- Visual evidence and SHA-256: `.agent/evidence/survival-waves-smoke.md`.

## Limits

- Boss challenge, free training, tournament, cooperative and network modes remain open.
- The parent multifighter task and all specification gates remain open.
