# Arena Casual/Free equipment and progression balance diagnostic

- Runner SHA-256 at collection: `c5674065de802a8d1110faad9d1cea459ee5a10d77d3537d82bc5c2dc27d57e7`
- Input SHA-256: `935900a732725c700ec2f808cd5b83228f91874c0cdbe57c0790bb09fb001d81`
- Reproducibility SHA-256: `a3d32f1596fbd3255347f0fdc5759b1a68d564eca8696f438bf14f6e0f47f5d0`
- Matches: 1512 (1512 completed, 0 timeouts)
- Runtime: 182.31654 seconds (single Godot process; pre-existing background RPG process also active)
- Raw side outcomes: blue 800, red 712
- Design: paired AI exhibitions across mirrored sides; both rulesets use unnormalized growth and equipment.
- Intervals below are approximate 95% normal intervals over paired orientation scores; repeated species/style conditions mean these are diagnostic, not a population estimate.
- AI-style results are not evidence of human-versus-human balance and do not close the arena gate.

## Equipped creature versus no-equipment rival

| Ruleset | Level | Charm | Complete orientation pairs | Equipped-side win score | Approx. 95% interval |
|---|---:|---|---:|---:|---:|
| casual | 1 | deepwater_pearl | 18 | 0.528 | 0.311–0.744 |
| casual | 31 | deepwater_pearl | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | deepwater_pearl | 18 | 0.556 | 0.363–0.748 |
| casual | 1 | ember_seed | 18 | 0.528 | 0.311–0.744 |
| casual | 31 | ember_seed | 18 | 0.583 | 0.370–0.797 |
| casual | 61 | ember_seed | 18 | 0.556 | 0.363–0.748 |
| casual | 1 | gale_thread | 18 | 0.528 | 0.326–0.729 |
| casual | 31 | gale_thread | 18 | 0.528 | 0.297–0.758 |
| casual | 61 | gale_thread | 18 | 0.528 | 0.342–0.713 |
| casual | 1 | moon_shell | 18 | 0.444 | 0.236–0.652 |
| casual | 31 | moon_shell | 18 | 0.583 | 0.356–0.811 |
| casual | 61 | moon_shell | 18 | 0.556 | 0.363–0.748 |
| casual | 1 | moss_sigil | 18 | 0.528 | 0.311–0.744 |
| casual | 31 | moss_sigil | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | moss_sigil | 18 | 0.556 | 0.363–0.748 |
| casual | 1 | quartz_heart | 18 | 0.556 | 0.348–0.764 |
| casual | 31 | quartz_heart | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | quartz_heart | 18 | 0.556 | 0.363–0.748 |
| free | 1 | deepwater_pearl | 18 | 0.528 | 0.311–0.744 |
| free | 31 | deepwater_pearl | 18 | 0.583 | 0.385–0.781 |
| free | 61 | deepwater_pearl | 18 | 0.556 | 0.363–0.748 |
| free | 1 | ember_seed | 18 | 0.528 | 0.311–0.744 |
| free | 31 | ember_seed | 18 | 0.583 | 0.370–0.797 |
| free | 61 | ember_seed | 18 | 0.556 | 0.363–0.748 |
| free | 1 | gale_thread | 18 | 0.528 | 0.326–0.729 |
| free | 31 | gale_thread | 18 | 0.528 | 0.297–0.758 |
| free | 61 | gale_thread | 18 | 0.528 | 0.342–0.713 |
| free | 1 | moon_shell | 18 | 0.444 | 0.236–0.652 |
| free | 31 | moon_shell | 18 | 0.583 | 0.356–0.811 |
| free | 61 | moon_shell | 18 | 0.556 | 0.363–0.748 |
| free | 1 | moss_sigil | 18 | 0.528 | 0.311–0.744 |
| free | 31 | moss_sigil | 18 | 0.583 | 0.385–0.781 |
| free | 61 | moss_sigil | 18 | 0.556 | 0.363–0.748 |
| free | 1 | quartz_heart | 18 | 0.556 | 0.348–0.764 |
| free | 31 | quartz_heart | 18 | 0.583 | 0.385–0.781 |
| free | 61 | quartz_heart | 18 | 0.556 | 0.363–0.748 |

## Mirrored-orientation audit

A side-preserving winner in a mirrored pair means the winning side stayed blue or red after swapping the creatures, styles and loadouts; it is a useful asymmetry signal, not proof of its cause.

| Style pair | Complete mirrored pairs | Same side won both | Rate |
|---|---:|---:|---:|
| aggressive|defensive | 252 | 110 | 43.7% |
| aggressive|long_range | 252 | 60 | 23.8% |
| defensive|long_range | 252 | 18 | 7.1% |

## Interpretation

Raw red-side share is 47.1% (95% Wilson interval 44.6%–49.6%); the interval is below 50%, indicating a blue-side advantage in this sample. The mirrored-orientation table remains a separate asymmetry signal and neither measure establishes human/global balance.

No equipped-versus-empty paired AI sample fell wholly outside the 45–55% screening band. This is limited diagnostic evidence only; it does not establish global or human balance.
