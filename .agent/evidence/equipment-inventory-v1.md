# Equipment inventory and economy foundation v1

Date: 2026-12-04. This checkpoint covers the persistent data layer and deterministic local economy rules only.

## Implementation

- `content/equipment_economy_rules.json` defines prices, sale values, duplicate rewards, Grove Tokens, and animal compatibility for the six equipment IDs already used by competitive loadouts.
- `scripts/equipment_inventory.gd` stores versioned inventory separately from the creature XP profile. It tracks currency, unique owned items, idempotent reward claims, stable instance IDs, and one selected charm per creature.
- Purchases deduct currency; selling returns the catalog value and clears any creature slot; additional grants of an already owned charm convert to currency; a repeated reward source key does nothing.
- The Competitive trial remains on its borrowed and normalized loadout path. This module has not been connected to PvE arena runtime or UI.

## Verification

- Godot 4.6.1 editor import passed.
- `equipment_inventory_smoke` passed in `.agent/logs/equipment-inventory-smoke.log`: save/reload, reward idempotency, deterministic identity, purchase, duplicate conversion, creature-specific equip, sale/unequip, and unknown item rejection.
- `python3 tools/validate_content.py` passed and checks economy IDs against the competitive equipment catalog, unique IDs, animal compatibility, price bounds, sale values, and duplicate reward amounts.
- `git diff --check` passed.

## Remaining work

Connect real PvE reward sources, a shop/inventory UI, and the selected owned item to non-competitive combat. Add progression/equipment strata to Casual matching and a clear Free mode warning. Run the full regression suite once the long AI combat benchmark can safely share the engine without affecting batch timeouts. No inventory or balance acceptance gate is approved.
