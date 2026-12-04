# Checkpoint 0017 — regras públicas e chave de torneio v1

Date: 2026-12-04

## Delivered

- Published `content/tournament_rules.json` version 1.0.0 as an explicitly unranked local exhibition ruleset.
- Added deterministic SHA-256 seeding, a four-entrant single-elimination bracket, locked final, score/winner checks including first-to caps, champion progression and local JSON result records pinned to the exact rules hash.
- Added content validation and a Godot smoke covering legal and tampered records.

Implementation commits: `34a7524` (`feat(tournament): add versioned local elimination bracket`), `cbfd3d8` (`fix(tournament): enforce first-to score cap`).

## Verification

- `tournament_bracket_smoke`: PASS.
- `make test`: PASS (Godot import, nine gameplay smokes, asset/content validation).
- Evidence: `.agent/evidence/tournament-bracket-v1.md`.

## Limits

The bracket engine is not connected to arena matches or UI. Online play, rating, normalization, anti-cheat, full tournament series and full arena mode matrix remain open. Parent `arena.multifighter_modes` remains in progress.
