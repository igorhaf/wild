# Moss Badger equipment shop — exploration integration v1

Date: 2026-12-04. This checkpoint connects the persistent inventory foundation to the 2D grove and lets players buy and equip charms before the PvE arena is wired.

## Player flow

- Approach the wandering Moss Badger and press B to open the shop; opening from outside the interaction radius is rejected.
- Press G near the trader for a one-time 100 Grove Token friendship gift. This funds one 100-token charm from a fresh profile.
- Press 1–6 to buy a listed charm. Q changes the selected creature without closing the shop. `[`/`]` selects an owned charm and E equips it for the selected creature. B closes the shop and restores camera-follow.
- Movement pauses while shopping; the camera is held at the grove origin so the authored portal/backdrop remain in frame.

## Verification

- `exploration_shop_smoke` passed: distance gate, unique greeting reward, visible range/gift notices, shop access, 100-token purchase/debit, switching to the Moss Badger while the panel is open, creature-specific equipment, UI text and camera restoration.
- `exploration_smoke`, `scene_flow_smoke`, `equipment_inventory_smoke`, `validate_content.py` and `validate_assets.py` all passed after the integration.
- Real OpenGL 1280×720 capture `.agent/evidence/exploration-shop-1280x720.png` was inspected. The shop list and selected charm fit the panel; both animal creatures and the portal remain visible. SHA-256: `d09639ce812640d8a81c8f53014c9e8f9fb0d6362192dbf582eb417731f88a41`.
- `git diff --check` passed. The full `make test` suite was not run while the combat matrix was active to avoid affecting batch timing.

## Remaining work

Owned charms are not yet applied to non-competitive combat stats, and normal PvE match/activity rewards do not grant tokens. The trader gift is currently the only integrated currency source. Networked trade, additional shops and full economy balance remain pending. No system-wide gate is approved.
