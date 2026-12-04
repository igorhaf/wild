# AI-only combat matrix v1 — repeated baseline

Date: 2026-12-04
Command: `make benchmark-styles` (run twice)
JSON SHA-256: `fad1b408318c216155f487e1d6788102213225bcfe0ee7dbdaef55ed69b50859`

## Coverage per run

- 432/432 completed; 0 unresolved.
- 288 duels and 144 team bouts.
- Twelve agent styles, all 12 base classes and elements, 66 class fusions and 66 elemental fusions; 7 equipment states across 4 progression strata sampled in normalized loadouts.
- Duel winners: blue 123, red 165. Team winners: blue 53, red 91.
- Duel mirror pairs: 113 invariant, 31 divergent.
- Anomaly counters: {'loadout_win_rate_ci_excludes_50pct': 28, 'side_mirror_divergences': 31, 'unresolved_matches': 0}.

Both command runs produced byte-identical JSON (`fad1b408318c216155f487e1d6788102213225bcfe0ee7dbdaef55ed69b50859`). This confirms fixed-seed reproducibility after the simulation-state hash gained the arena ruleset inputs. It does not create independent samples: the same seed and 432-match matrix repeat. The red-side advantage and mirror asymmetry remain unresolved. This diagnostic is not the required 100,000-combat benchmark and approves no balance gate.

Current alias: `ai-style-matrix-v1.json`. Versioned snapshot and run manifest: `ai-style-matrix-v22.json` and `ai-style-matrix-v22-runs.json`.
