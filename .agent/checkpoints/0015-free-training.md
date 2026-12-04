# Checkpoint 0015 — free training

Date: 2026-12-04

## Delivered

- Added free training after the boss challenge in the local arena cycle.
- Made the animal dummy passive, disabled player damage and match termination, and added automatic dummy recovery after knockout.
- Added total damage/best combo HUD metrics plus an Enter reset for session state.
- Covered mode transitions, recovery and reset in focused smoke, and deterministic 90-tick replay comparisons.
- Captured and visually inspected OpenGL training HUD at 1280×720.

## Verification

- `team_arena_smoke`: PASS.
- `combat_determinism_smoke`: PASS for two identical free-training runs.
- `make test`: PASS (Godot import, all gameplay smokes, asset/content validation).
- Evidence: `.agent/evidence/free-training-smoke.md`.

## Limits

- Advanced practice tools are not implemented. Tournament, team-rule variants, online multiplayer and other specified features remain open.
