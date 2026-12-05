# Local arena rulesets smoke v1

- Status: local implementation smoke passed; this is not a product gate.
- Casual uses persisted level growth and deterministically selects the nearest experience band, then the persisted equipment rarity band, equipment-adjusted power and creature ID.
- Free displays a cancelable unnormalized progression/equipment warning, uses persisted level growth and equipped charm effects, and records ordinary local XP and match history.
- Exhibition restores the canonical roster; mode transitions leave stored levels intact. Mode hashes differ.
- Competitive normalization remains separately controlled by the COMPETE flow.
- Limitation: the smoke verifies one owned charm and local AI matching only; complete roster balance, PvE reward policy review, and online matchmaking remain separate work.
- Rules hash: `1e7209ea9dd255cb1a64827e019ddee9b10e975e28d3798a2fb03fb8d6daac34`.
- Machine evidence: `arena-rulesets-equipment-v1.json`.
