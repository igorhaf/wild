# Checkpoint 0019 — torneio local jogável v1.1

Date: 2026-12-04
Implementation commit: `6b86b02`

## Delivered

- Added a `TOURNAMENT` button that creates a seeded four-entrant public local exhibition with the selected creature and three AI entrants.
- Connected the bracket to real human arena matches and an actual deterministic AI-only semifinal; results are never fabricated. Human finalists play the final.
- Locked mode changes and fusion/evolution loadouts during the event; tournament matches do not alter player progression.
- Saved each result to a local JSON record pinned to rules v1.1.0 and its SHA-256.
- Added a complete bracket-flow smoke and reviewed an OpenGL semifinal capture.

## Verification

- `tournament_flow_smoke`: PASS through human semifinal, AI-only semifinal and human final.
- `tournament_bracket_smoke`: PASS, including persisted record verification.
- `make test`: PASS (Godot import, eleven gameplay smokes, asset/content validation).
- Evidence: `.agent/evidence/tournament-flow-v1_1.md`.

## Limits

This is an unranked local exhibition with one human and three bots. CPU-vs-CPU strategies are asymmetric, and competitive normalization, network play, multiplayer participants and full mode matrix remain open.
