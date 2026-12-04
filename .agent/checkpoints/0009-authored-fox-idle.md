# Checkpoint 0009 — authored fox idle animation

Date: 2026-12-03

## Delivered

- Generated and preserved a transparent four-frame fox breathing strip, with source reference, full prompt, tool provenance, layout, and SHA-256.
- Integrated the strip into the base fox's idle state at 6.25 frames per second; non-idle states use frame zero, while other species and evolved art retain single-frame textures.
- Added runtime loop/fallback assertions, asset provenance checks, roster path validation, and a real Godot/OpenGL capture.
- Inspected `.agent/evidence/arena-fox-idle-1280x720.png`: scale, ground alignment, and interface legibility are acceptable for this initial sample; frame motion is subtle.

## Verification

- `make test`: PASS (Godot import, four smoke tests, asset/provenance validation, content catalog validation).
- Capture resolution: 1280×720; SHA-256: `5ec78232245a51904f96e675262fcbeec8b350c784c6fd8d856b0fd73e985f13`.
- Sprite strip SHA-256: `00fbf59732e8e4e451aa506e70fa97347bb37a31eb8f4b6245887f9610aa6ff5`.

## Limits

- This is one idle animation for one species, not the required full animation-state set or family-specific animation system.
- The arena vertical slice, art-quality gate, later phases, and all final acceptance gates remain open.
