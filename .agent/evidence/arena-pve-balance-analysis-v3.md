# Arena Casual/Free equipment and progression balance diagnostic

- Runner SHA-256 at collection: `c5674065de802a8d1110faad9d1cea459ee5a10d77d3537d82bc5c2dc27d57e7`
- Input SHA-256: `a24eef407d83bfce43f396bd3b23cbae78d2d95f046f7e785e4e5195e605be99`
- Reproducibility SHA-256: `e29938728806e5e0446e63be49a6c8af58c77296d00d159aad741141715e85d2`
- Matches: 1512 (1512 completed, 0 timeouts)
- Runtime: 178.903528 seconds (single Godot process; pre-existing background RPG process also active)
- Raw side outcomes: blue 804, red 708
- Design: paired AI exhibitions across mirrored sides; both rulesets use unnormalized growth and equipment.
- Intervals below are approximate 95% normal intervals over paired orientation scores; repeated species/style conditions mean these are diagnostic, not a population estimate.
- AI-style results are not evidence of human-versus-human balance and do not close the arena gate.

## Equipped creature versus no-equipment rival

| Ruleset | Level | Charm | Complete orientation pairs | Equipped-side win score | Approx. 95% interval |
|---|---:|---|---:|---:|---:|
| casual | 1 | deepwater_pearl | 18 | 0.500 | 0.276–0.724 |
| casual | 31 | deepwater_pearl | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | deepwater_pearl | 18 | 0.611 | 0.408–0.814 |
| casual | 1 | ember_seed | 18 | 0.500 | 0.276–0.724 |
| casual | 31 | ember_seed | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | ember_seed | 18 | 0.611 | 0.408–0.814 |
| casual | 1 | gale_thread | 18 | 0.444 | 0.252–0.637 |
| casual | 31 | gale_thread | 18 | 0.556 | 0.333–0.778 |
| casual | 61 | gale_thread | 18 | 0.583 | 0.385–0.781 |
| casual | 1 | moon_shell | 18 | 0.444 | 0.222–0.667 |
| casual | 31 | moon_shell | 18 | 0.556 | 0.348–0.764 |
| casual | 61 | moon_shell | 18 | 0.639 | 0.448–0.830 |
| casual | 1 | moss_sigil | 18 | 0.472 | 0.242–0.703 |
| casual | 31 | moss_sigil | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | moss_sigil | 18 | 0.611 | 0.408–0.814 |
| casual | 1 | quartz_heart | 18 | 0.500 | 0.276–0.724 |
| casual | 31 | quartz_heart | 18 | 0.583 | 0.385–0.781 |
| casual | 61 | quartz_heart | 18 | 0.611 | 0.408–0.814 |
| free | 1 | deepwater_pearl | 18 | 0.500 | 0.276–0.724 |
| free | 31 | deepwater_pearl | 18 | 0.583 | 0.385–0.781 |
| free | 61 | deepwater_pearl | 18 | 0.611 | 0.408–0.814 |
| free | 1 | ember_seed | 18 | 0.500 | 0.276–0.724 |
| free | 31 | ember_seed | 18 | 0.583 | 0.385–0.781 |
| free | 61 | ember_seed | 18 | 0.611 | 0.408–0.814 |
| free | 1 | gale_thread | 18 | 0.444 | 0.252–0.637 |
| free | 31 | gale_thread | 18 | 0.556 | 0.333–0.778 |
| free | 61 | gale_thread | 18 | 0.583 | 0.385–0.781 |
| free | 1 | moon_shell | 18 | 0.444 | 0.222–0.667 |
| free | 31 | moon_shell | 18 | 0.556 | 0.348–0.764 |
| free | 61 | moon_shell | 18 | 0.639 | 0.448–0.830 |
| free | 1 | moss_sigil | 18 | 0.472 | 0.242–0.703 |
| free | 31 | moss_sigil | 18 | 0.583 | 0.385–0.781 |
| free | 61 | moss_sigil | 18 | 0.611 | 0.408–0.814 |
| free | 1 | quartz_heart | 18 | 0.500 | 0.276–0.724 |
| free | 31 | quartz_heart | 18 | 0.583 | 0.385–0.781 |
| free | 61 | quartz_heart | 18 | 0.611 | 0.408–0.814 |

## Mirrored-orientation audit

A side-preserving winner in a mirrored pair means the winning side stayed blue or red after swapping the creatures, styles and loadouts; it is a useful asymmetry signal, not proof of its cause.

| Style pair | Complete mirrored pairs | Same side won both | Rate |
|---|---:|---:|---:|
| aggressive|defensive | 252 | 44 | 17.5% |
| aggressive|long_range | 252 | 82 | 32.5% |
| defensive|long_range | 252 | 30 | 11.9% |

## Interpretation

Raw red-side share is 46.8% (95% Wilson interval 44.3%–49.3%); the interval is below 50%, indicating a blue-side advantage in this sample. The mirrored-orientation table remains a separate asymmetry signal and neither measure establishes human/global balance.

No equipped-versus-empty paired AI sample fell wholly outside the 45–55% screening band. This is limited diagnostic evidence only; it does not establish global or human balance.
