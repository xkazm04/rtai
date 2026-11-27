# n32-g01 AFTER: gauntlet strip-card audit, kiosk and market stall rows (view art p70)

Run: `node tools/ground/props/strip_cards.mjs --out=<tmp>` after the deck keys point at the new art ids `street_kiosk` (kiosk_plaza high) and `market_stall` (market_stalls low), strip cards `project/features/city/art/props/<id>_card.png`. Columns as in `g01_strip_before.md`. Bar: W, E and S mismatch <= 0.15 m, stretch 1: met on all five props (0.04 = the 4 cm pad of GauntletPropArt.cover). Collision boxes unchanged.

| id | art | footprint | base w | body w | card h | stretch | W | E | S | strip verdict | flat verdict (worst) | flagged row |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| kiosk_plaza#2:cover_high | street_kiosk | 4x4 | 3.92 | 4.212 (fills box) | 4.188 | 1 | 0.04 | 0.04 | 0.04 | ok 0 | ok 0 |  |
| market_stalls#3:cover_low | market_stall | 2.3x1.8 | 2.22 | 2.387 (fills box) | 1.423 | 1 | 0.04 | 0.04 | 0.04 | ok 0 | ok 0 |  |
| market_stalls#4:cover_low | market_stall | 2.3x1.8 | 2.22 | 2.387 (fills box) | 1.423 | 1 | 0.04 | 0.04 | 0.04 | ok 0 | ok 0 |  |
| market_stalls#5:cover_low | market_stall | 2.3x1.8 | 2.22 | 2.387 (fills box) | 1.423 | 1 | 0.04 | 0.04 | 0.04 | ok 0 | ok 0 |  |
| market_stalls#6:cover_low | market_stall | 2.3x1.8 | 2.22 | 2.387 (fills box) | 1.423 | 1 | 0.04 | 0.04 | 0.04 | ok 0 | ok 0 |  |

## Before -> after (base w, worst of W/E)

| prop | box w | base w before | base w after | worst W/E before | after |
|---|---|---|---|---|---|
| kiosk_plaza#2 (coffee_kiosk -> street_kiosk) | 4 | 1.671 | 3.92 | 1.454 | 0.04 |
| market_stalls#3-6 (food_cart -> market_stall) | 2.3 | 0.252 | 2.22 | 1.036 | 0.04 |

Whole run summary after: `{"solid_cards":17,"flagged_by_flat":3,"confirmed":0,"not_confirmed":3,"strip_invisible_wall":0,"unmeasured":0}` (before: flagged 8, confirmed 5, strip_invisible_wall 5).

## Look check (64 px/m, tilt 70, gauntlet street, live tree after 5c3f16139)

`node tools/ground/props/rule_stills.mjs --rev=live --out=<build dir> --only=gauntlet` (wrapper `gauntlet_stills_64.tscn`, camera_ppm 64; the files are named `_32` by the dev scene): `evidence/n32-ground/g01_still_kiosk_plaza.png`, `evidence/n32-ground/g01_still_market_stalls.png`. The kiosk reads as a closed booth whose walls and plinth stand on the paving across the whole box; the four stalls read as wooden counters with crates and a striped awning, standing to the ground across the box, no wheels or post. The stall card is 1.42 m tall on the 1.8 m deep box, so the box's back 0.4 m shows as the hatched base pad above the awning (N side, not measured on a front card). Unit check: `run_unit.mjs --select=<19 gauntlet/PropCards test files>` 91 passed, 0 failed.
