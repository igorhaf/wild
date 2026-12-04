# Checkpoint 0011 — idle animations for the four arena species

Date: 2026-12-03

## Delivered

- Added transparent four-frame idle breathing loops for Rill the river otter and Gilt the amber beetle, completing Idle coverage for all four base arena creatures.
- Extended `arena_roster.json` with each animated sheet and a species-specific scale. The existing animation clock drives each selected base creature; evolved forms keep their separate textures.
- Extended the provenance manifest and asset validator to all four sheets; smoke coverage now selects all four assets and validates the fox loop/wrap plus badger idle frame.
- Captured and visually reviewed an OpenGL game screenshot for each species at 1280×720.

## Verification

- `make test`: PASS (Godot import, arena/class/exploration/scene-flow smoke tests, all asset and content validators).
- Reviewed captures and SHA-256:
  - Fox: `e09e4d32f2e4f990397719741726886fd609ce50f786b3a3c5b4a0da3621bfce`
  - Badger: `fc0ab057cac8c1457a4cc552fa5378d8d2912d961fe65db175a8d0864128e6d4`
  - Otter: `7cf179184e03c992dd8975adc95dd2f2fb90cfc0aaf4f40020027112718e9bc7`
  - Beetle: `a19e7d54853bdbd8d769c75ae7caa71be9d7c5cc2744e0bf990210c05f4bcc57`
- New sprite SHA-256: otter `3e76a41a47f371c2afbfd9c1ee57ad198c3707abbc2caa5bbf1d5426993eab54`; beetle `3ab077411742dd439345a0d3afd4cb2fac27fff080eb4616123385ff46a1349d`.

## Limits

- This closes only the Idle state for the four base forms. Locomotion, attacks, defense, dodge, hit, knockout, victory, interaction and evolved animations remain incomplete.
- `arena.vertical_slice` and every later phase/gate remain open.
