# Local arena rulesets smoke v1

- Status: local implementation smoke passed; this is not a product gate.
- Casual uses persisted level growth and deterministically selects the nearest experience band, followed by power difference and creature ID.
- Free displays a cancelable unnormalized progression warning, uses the same persisted growth, and records ordinary local XP and match history.
- Exhibition restores the canonical roster; mode transitions leave stored levels intact. Mode hashes differ.
- Competitive normalization remains separately controlled by the COMPETE flow.
- Limitation: persistent equipment and a local shop now exist, but Casual/Free matchmaking does not yet use equipment strata, charms do not affect PvE combat, and online matchmaking is not provided by this local AI prototype.
- Rules hash: `b8cfbfc1b2b58c6949789c146c25a5b2ba3c15a778f211fe26985c484993e572`.
- Machine evidence: `arena-rulesets-local-v1.json`.
