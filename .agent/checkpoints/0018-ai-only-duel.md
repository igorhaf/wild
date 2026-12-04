# Checkpoint 0018 — duelo local AI-only

Date: 2026-12-04

## Delivered

- Added a selectable local AI-only duel between roster creatures, using deterministic 60 Hz movement/combat and autonomous attack, special, guard/counter and recovery decisions.
- Human combat inputs are ignored and the exhibition does not affect profile XP, wins or match counts.
- Added deterministic full-match replay smoke, mode-transition checks and an inspected 1280×720 OpenGL capture.

Implementation commit: `ba4e330` (`feat(arena): add deterministic AI-only duel`).

## Verification

- `ai_only_smoke`: PASS for two full identical matches, input isolation and profile isolation.
- `team_arena_smoke`: PASS for transition into and out of AI-only.
- `make test`: PASS (Godot import, ten gameplay smokes, asset/content validation).
- Evidence: `.agent/evidence/ai-only-duel.md`.

## Limits

The mode is a local 1v1 exhibition only. Tournament matches still are not launched from the bracket or resolved through this mode. Team AI-only, online multiplayer and full mode matrix remain open.
