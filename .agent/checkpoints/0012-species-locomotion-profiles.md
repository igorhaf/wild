# Checkpoint 0012 — species-specific locomotion profiles

Date: 2026-12-03

## Delivered

- Added unique Move parameters to each roster profile: step rate, body bob, horizontal/vertical squash, and lean.
- Applied those parameters to transform-based movement while preserving 2D sprite and hitbox behavior.
- Added content bounds/uniqueness validation and an arena smoke assertion that compares all four resulting movement signatures.
- Captured and visually reviewed MOVE poses for all four species at 1280×720.

## Verification

- `make test`: PASS (Godot import, arena/class/exploration/scene-flow tests, asset/provenance and content validators).
- Four OpenGL MOVE captures are recorded and hashed in `.agent/evidence/arena-smoke-test.md`.

## Limits

- This is procedural state animation, not frame-by-frame run animation; attack anticipation/recovery and the other required animation states remain incomplete.
- The overall arena vertical slice, later phases, and final acceptance gates remain open.
