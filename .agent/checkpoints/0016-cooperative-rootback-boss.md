# Checkpoint 0016 — primeiro chefe cooperativo local

Date: 2026-12-04

## Delivered

- Added a cooperative Rootback variant with one human-controlled creature and one AI companion.
- Boss target selection and telegraphed attacks now resolve against the nearest active team member.
- Covered companion attacks, boss hits against the companion, nonterminal ally knockout, +350 XP reward, rematch and mode exit.
- Added co-op mode state to deterministic hashing and a 350 XP cooperative victory bonus.
- Captured and visually reviewed the 1280×720 OpenGL encounter.

Implementation commit: `5742d76` (`feat(arena): add local cooperative boss mode`).

## Verification

- `team_arena_smoke`: PASS.
- `combat_determinism_smoke`: PASS for two matching 90-tick co-op boss replays.
- `make test`: PASS (Godot import, all eight gameplay smokes, asset/content validators).
- Evidence: `.agent/evidence/cooperative-rootback-boss.md`.

## Limits

This covers one local human plus AI companion against one boss. Human co-op networking, other bosses, exploration bosses, tournaments and full arena rules remain open. The parent `arena.multifighter_modes` and all Goal gates remain in progress.
