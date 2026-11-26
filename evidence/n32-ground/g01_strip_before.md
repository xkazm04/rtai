# n32-g01 BEFORE: gauntlet strip-card audit, kiosk and market stall rows (view art p70, HEAD 71ef7a745)

Run: `node tools/ground/props/strip_cards.mjs --out=<tmp>` on the n32-ground tree before any change. Columns as in `evidence/n31-ground/prop_audit_strip_after.md`: base w = drawn lowest 15 cm, body w = drawn card width, W/E/S = box minus drawn base per side (m).

| id | art | footprint | base w | body w | card h | stretch | W | E | S | strip verdict | flat verdict (worst) | flagged row |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| kiosk_plaza#2:cover_high | coffee_kiosk | 4x4 | 1.671 | 3.92 (fills box) | 5.517 | 1 | 0.875 | 1.454 | 0.04 | invisible wall 1.454 | invisible wall 0.775 | confirmed |
| market_stalls#3:cover_low | food_cart | 2.3x1.8 | 0.252 | 2.22 (fills box) | 3.105 | 1 | 1.013 | 1.036 | 0.04 | invisible wall 1.036 | invisible wall 1.377 | confirmed |
| market_stalls#4:cover_low | food_cart | 2.3x1.8 | 0.252 | 2.22 (fills box) | 3.105 | 1 | 1.013 | 1.036 | 0.04 | invisible wall 1.036 | invisible wall 1.377 | confirmed |
| market_stalls#5:cover_low | food_cart | 2.3x1.8 | 0.252 | 2.22 (fills box) | 3.105 | 1 | 1.013 | 1.036 | 0.04 | invisible wall 1.036 | invisible wall 1.377 | confirmed |
| market_stalls#6:cover_low | food_cart | 2.3x1.8 | 0.252 | 2.22 (fills box) | 3.105 | 1 | 1.013 | 1.036 | 0.04 | invisible wall 1.036 | invisible wall 1.377 | confirmed |
