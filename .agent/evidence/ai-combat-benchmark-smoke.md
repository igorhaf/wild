# Seeded cross-style combat benchmark smoke

- Status: diagnostic implementation verified; **not** the required 100,000-combat run and not a balance gate.
- Command: `make benchmark-combat-smoke`; the first invocation persisted one batch, the second resumed the same manifest and added another.
- Completed: 864/864 fights across seeds 2026 and 2027, zero timeouts; 576 duels and 288 team bouts.
- Coverage: 12 styles; 132/132 directed style pairings across two batches; 12 base classes and elements; all 66 class fusions and 66 elemental fusions; all 28 borrowed-equipment × progression-stratum combinations.
- Resumption: the second process loaded the persisted aggregate and added seed 2027 without rerunning or recounting seed 2026.
- Per-seed report hashes: `7b92169055f56ab67ca86ac3cb4e39703aa085eb290f5ef225824251e6b17de9`, `c5ac9ca1a2008e181c35f7830a4c3b219f83370a214871e176c859a9a3d50239`.
- Overall side wins: blue 372, red 492. The aggregate Wilson 95% interval for red wins was 0.536–0.602. This flags unresolved side advantage.
- The confidence intervals below are descriptive of this stratified AI self-play sample. They are not player-balance estimates.

## Agent style win rates

| Style | Wins / exposures | Wilson 95% interval |
|---|---:|---:|
| adaptive | 50/144 | 0.274–0.428 |
| aggressive | 125/144 | 0.803–0.914 |
| beginner | 84/144 | 0.502–0.661 |
| combo_specialist | 79/144 | 0.467–0.628 |
| control | 20/144 | 0.092–0.205 |
| defensive | 106/144 | 0.659–0.801 |
| long_range | 43/144 | 0.230–0.378 |
| melee | 98/144 | 0.601–0.751 |
| opportunistic | 79/144 | 0.467–0.628 |
| random_controlled | 97/144 | 0.593–0.745 |
| support | 17/144 | 0.075–0.181 |
| technical | 66/144 | 0.379–0.540 |

Fusions remain sparse in this smoke run (8–12 exposures per fusion), so their outlier flags are prompts for more sampling only. Persistent values should not be tuned from this smoke. Full aggregate, confidence intervals, metrics, histograms, seed hashes and anomalies are in `ai-combat-benchmark-smoke.json`.
