# Item 5: novice at share 0.9 + rounds 1.2, and the bearing spread (b27b1: novice half only)

## (a) Novice, waves 1-4, at e4927ff3c (n32 final, shipped 0.9 + 1.2)

Command (APPDATA=gtai-n33/appdata/foes, 2026-11-28 00:55-01:03 local): `node tools/gauntlet/waiting.mjs --rev=e4927ff3c --profiles=novice --seeds=20 --seed0=1 --waves=7 --tag=b27b1 --out=build/n33/nov_wait_e49`, pooled with `node tools/gauntlet/waiting_cause_pool.mjs`. This is the same tool and metric as the n32 novice runs (`evidence/n32/foes/sticky-b5-nov/pool.md`, `base-main/baseline.md`), so the numbers compare. 20 seeds (1-20), 20 of 20 exit 0. `--foe-sig=none` was not passed: it is not a flag at that rev (the rev has no foe signature), so nothing to switch off. A second tool run (`kinds.mjs`, waves 1-4, 20 seeds) is in `novice_e49/kinds.md` for the per-kind view; its damage metric differs and is not used in the table.

| novice, waves 1-4 | main 71ef7a745 | n32 sticky 0.75 | e4927ff3c (0.9 + 1.2) |
| --- | --- | --- | --- |
| damage mean per seed | 70.0 | 78.4 | 89.1 |
| per-seed sd | 31 | 30 | 29.6 |
| 95 % interval of the mean | 55.5..84.5 | 64.4..92.5 | 75.2..102.9 |
| deaths (runs) | 18 of 20 | 20 of 20 | 19 of 20 |
| waves 6 / 7 reached | - | 2 / 1 | 2 / 1 |
| idle share | - | 42.3 % | 34.8 % |
| react in range p50 / p90 s | - | 0.67 / 2.28 | 0.67 / 1.92 |
| firing / s | - | 1.25 | 1.5 |

Verdict (a): **PASS**. 89.1 vs 78.4 is +13.7 %, under the +15 % line (limit 90.2), but only by 1.1 points; the three intervals overlap (the e4927ff3c mean sits inside the sticky one, and vs main it is +27 %, the intervals still overlap at 75.2..84.5). Inside noise, but the direction is up and near the line.

What a player feels: a novice takes about a fifth more hits across the first four waves than on main, because shooters wait less (idle 35 % vs 42 %) and fire 20 % more often; it reads as busier, not as a wall, and the novice still dies in the same waves (19 of 20 runs die).

## (b) Bearing spread at share 0.75 vs 0.9

Not done in this call (addendum b27b1: step 1 only).
