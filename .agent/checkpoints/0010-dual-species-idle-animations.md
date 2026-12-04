# Checkpoint 0010 — fox and badger idle animations

Date: 2026-12-03

## Delivered

- Added a provenance-tracked four-frame moss badger breathing strip and extended the animation manifest to two species.
- The badger now animates as arena rival with its own content scale; the fox remains animated as player. Other species use their original single-frame source and evolved sprites do not inherit base-sheet slicing.
- Added smoke coverage for the badger idle frame, fox loop/wrap, selection among animated/static roster entries, and evolution texture handling.
- Captured and inspected the actual Godot/OpenGL arena at 1280×720.

## Verification

- `make test`: PASS (Godot import; arena, class-mechanics, exploration and scene-flow smoke tests; asset and content validators).
- Capture SHA-256: `72cb1b6ff4f6eadd5b234363bf9c725305fdde8f49d1851235b5508eb7dcb0da`.
- Badger sprite SHA-256: `cbd9e7fbd1145b0d0c8fe574983157ea6fd4b22e3e1a6d149ba462e0623c4774`.

## Limits

- Only two species have authored idle sheets; the other two and the required locomotion/combat/state animations remain open.
- The overall arena vertical slice, visual-quality gate, later phases, and final acceptance gates remain open.
