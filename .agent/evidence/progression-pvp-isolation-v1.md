# Progression PvP isolation probe v1

- Status: diagnostic only; no balance or normalization gate.
- Match: same Ember Fox × Moss Badger AI-only base loadout, same seed, level 1 versus level 100 profiles.
- Determinism: two independent level-1 runs and the level-100 run have identical combat telemetry and final simulation hash `04cdf1a1561d63316ef795387e5d504106959369f69c8d9f64004288f1994a1f`.
- Interpretation: the current AI-only simulation does not read profile level as a combat multiplier for this unevolved base loadout.
- Limit: competitive capacity normalization is not implemented. This probe does not cover evolution, equipment, fusion, teams, human matches, or the specification's full capacity dimensions.
- Machine evidence: `progression-pvp-isolation-v1.json`.
