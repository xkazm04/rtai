# n32 foes b3: where the cover walks come from (part A, measure only)

Probe: `project/dev/foes_n31/cover_walks.gd` (read-only, beside `waiting_cause.gd`), at 0a9eb00fd plus this probe.
Runs: `node tools/gauntlet/waiting.mjs --profiles=average --seeds=1 --seed0=<3|7> --waves=4 --tag=b3 --game-flag=--foe-cover=<sticky|legacy> --out=build/n32/b3-<mode>-a-s<seed>` (script `build/n32/b3-runs.sh`), tables by `node build/n32/b3-walks.mjs`. 19-42 s a run, all exit 0.

A **walk** is a stretch of ticks in motion COVER, not strafing, more than FoeGait.ARRIVED_M from its destination (a new spot > 0.5 m away starts a new walk). **Bucket ticks** are its ticks that `waiting_cause` counted `cover`/`cover_short` (clear line, inside attack_m, TRAVEL): the bucket totals equal waiting_cause's cover counts exactly (sticky s3 1579 = 1579), so the table explains the whole "cover-walk share of TRAVEL" number.

Start reasons: `peek_return` = token holder walking back to its hide after its peek (`_return_until`, BLIND_LIMIT 6 s); `first` = first cover of this cop; `end_<reason>` = a SquadCoverHold event since the last walk start (sticky: far/token/panic/near/lost; legacy only panic); `repick` = was in COVER, new spot (legacy 12-tick re-pick); `resume` = same spot again; `redraw` = back to COVER from strafe/flank/engage. Lengths: walked = path walked in the stretch; straight = cop-to-spot at the start; spot-Rivet = spot's distance to Rivet at the start. Toward = spot nearer Rivet than the cop.

## Headline (waves 1-4, seeds 3 + 7, average)

| mode | bucket ticks | of TRAVEL | peek_return bucket | first | repick | end_far | end_token | redraw |
|---|---|---|---|---|---|---|---|---|
| sticky | 2850 | 31.7 % | **2607 (91.5 %)** | 177 (6.2 %) | 0 | 26 (0.9 %) | 40 (1.4 %) | 0 |
| legacy | 3205 | 33.8 % | **2757 (86.0 %)** | 256 (8.0 %) | 146 (4.6 %) | - | - | 41 (1.3 %) |

**The cover walks the complaint counts are the token holder's return to its hide**, not re-picks and not `far`: 86-92 % of the bucket ticks, both modes, both seeds (80-92 %). The returns are long (median 5-5.7 m straight, 27 of 34 sticky / 36 of 46 legacy > 3 m), mostly AWAY from Rivet (4 of 34 / 7 of 46 toward), and slow to finish (~135 ticks each). `end_far` walks are many (43 sticky) but start out of range (median spot 21 m from Rivet) so they are almost never in the bucket (26 ticks). That is why sticky did not move the number: it removes the re-pick walks (legacy 146 + 41 bucket ticks), which were never the big part.

## Per mode and seed

### sticky

waves 1-4: 146 walks, 7042 walk-ticks, 2850 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 2850 of 8982 TRAVEL = 31.7 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 34 | 4582 | 2607 | 91.5 | 3.5 | 5.0 | 27 | 4 | 12.3 |
| first | 50 | 1290 | 177 | 6.2 | 0.6 | 7.9 | 47 | 20 | 18.8 |
| end_token | 16 | 355 | 40 | 1.4 | 0.4 | 4.9 | 12 | 8 | 14.8 |
| end_far | 43 | 755 | 26 | 0.9 | 0.6 | 7.8 | 38 | 11 | 21.1 |
| redraw | 1 | 12 | 0 | 0.0 | 0.2 | 9.2 | 1 | 0 | 12.8 |
| repick | 2 | 48 | 0 | 0.0 | 0.7 | 3.6 | 1 | 1 | 7.0 |

### legacy

waves 1-4: 192 walks, 8928 walk-ticks, 3205 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 3205 of 9473 TRAVEL = 33.8 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 46 | 6043 | 2757 | 86.0 | 3.5 | 5.7 | 36 | 7 | 10.6 |
| first | 54 | 1397 | 256 | 8.0 | 0.5 | 7.6 | 51 | 18 | 18.4 |
| repick | 63 | 1034 | 146 | 4.6 | 0.6 | 8.3 | 58 | 27 | 16.8 |
| redraw | 27 | 418 | 41 | 1.3 | 0.3 | 5.7 | 21 | 12 | 13.4 |
| end_panic | 2 | 36 | 5 | 0.2 | 0.6 | 5.1 | 1 | 0 | 9.3 |

### sticky-s3

waves 1-4: 78 walks, 3869 walk-ticks, 1579 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 1579 of 4150 TRAVEL = 38.0 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 18 | 2596 | 1455 | 92.1 | 3.6 | 4.4 | 14 | 2 | 12.3 |
| first | 23 | 654 | 88 | 5.6 | 0.7 | 7.7 | 22 | 10 | 18.3 |
| end_token | 13 | 259 | 36 | 2.3 | 0.4 | 4.9 | 10 | 5 | 17.1 |
| end_far | 23 | 348 | 0 | 0.0 | 0.6 | 7.5 | 22 | 4 | 21.5 |
| redraw | 1 | 12 | 0 | 0.0 | 0.2 | 9.2 | 1 | 0 | 12.8 |

### sticky-s7

waves 1-4: 68 walks, 3173 walk-ticks, 1271 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 1271 of 4832 TRAVEL = 26.3 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 16 | 1986 | 1152 | 90.6 | 3.3 | 6.0 | 13 | 2 | 11.7 |
| first | 27 | 636 | 89 | 7.0 | 0.5 | 8.0 | 25 | 10 | 19.2 |
| end_far | 20 | 407 | 26 | 2.0 | 0.6 | 9.2 | 16 | 7 | 19.0 |
| end_token | 3 | 96 | 4 | 0.3 | 1.4 | 11.1 | 2 | 3 | 12.4 |
| repick | 2 | 48 | 0 | 0.0 | 0.7 | 3.6 | 1 | 1 | 7.0 |

### legacy-s3

waves 1-4: 96 walks, 5167 walk-ticks, 1622 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 1622 of 4213 TRAVEL = 38.5 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 24 | 3700 | 1486 | 91.6 | 3.7 | 5.1 | 19 | 2 | 11.7 |
| first | 24 | 653 | 48 | 3.0 | 0.6 | 6.8 | 23 | 9 | 19.8 |
| repick | 27 | 480 | 47 | 2.9 | 0.6 | 7.7 | 27 | 7 | 20.8 |
| redraw | 19 | 298 | 36 | 2.2 | 0.4 | 5.2 | 15 | 7 | 16.4 |
| end_panic | 2 | 36 | 5 | 0.3 | 0.6 | 5.1 | 1 | 0 | 9.3 |

### legacy-s7

waves 1-4: 96 walks, 3761 walk-ticks, 1583 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 1583 of 5260 TRAVEL = 30.1 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 22 | 2343 | 1271 | 80.3 | 3.0 | 7.6 | 17 | 5 | 9.1 |
| first | 30 | 744 | 208 | 13.1 | 0.4 | 8.2 | 28 | 9 | 16.8 |
| repick | 36 | 554 | 99 | 6.3 | 0.6 | 9.0 | 31 | 20 | 13.4 |
| redraw | 8 | 120 | 5 | 0.3 | 0.3 | 10.6 | 6 | 5 | 9.4 |

## Probe commit status

The probe (`cover_walks.gd` + 3 hook lines in `waiting_probe.gd` / `waiting_tally.gd` / `waiting_cause.gd`) grows `dev_loc` (debt-ratchet: project/dev/foes_n31 1082 -> 1230 lines), and the acceptance writes `tools/debt/baseline.json`, which is outside b3's allowlist: NEED director `node tools/debt/debt.mjs --update --accept-regression="n32 foes b3: cover-walk probe"`. The probe is kept as `evidence/n32/foes/walks/probe.patch` (`git apply` it, then accept the ratchet: dev_loc +148, and `waiting_tally.gd` becomes 203 lines, files_past_soft_cap +1); the run script and table tool are `evidence/n32/foes/walks/tools/b3-runs.sh` and `b3-walks.mjs` (copies of `build/n32/`). The working tree is back at the committed probe.

## Part B: the lever (sticky only) and its bucket before / after

Lever (one const, `SquadCoverHold.RETURN_M = 3.0`): under `cover_hold` sticky, a token holder whose peek ended walks back to its hide only when the hide is within 3 m; farther, with a line (`e.sees`), it strafes out its blind (`SquadCoverHold.walks_back`, called from `SquadMind._plan`; seek-cover and flank wait for the blind to end as before). Legacy, or no line: walks back as before. The blind itself (BLIND_LIMIT, token eligibility) is unchanged.

Same 4 runs (`build/n32/b3-runs.sh b`, dirs `build/n32/b3-<mode>-b-s<seed>`), waves 1-4, seeds 3 + 7, average:

| | sticky before (a) | sticky with lever (b) | legacy before | legacy after |
|---|---|---|---|---|
| peek_return bucket ticks | 2607 | **312** | 2757 | 2757 |
| all cover-walk bucket ticks | 2850 | 672 | 3205 | 3205 |
| cover-walk share of TRAVEL (pool) | 31.7 % | **9.2 %** | 33.8 % | 33.8 % |
| TRAVEL share of clear-line in-range | 42.3 % | 30.8 % | 37.5 % | 37.5 % |
| idle share | 41.7 % | 45.4 % | 39.9 % | 39.9 % |
| react in range p50 / p90 s | 0.70 / 2.08 | 0.62 / 2.25 | 0.68 / 2.83 | same |
| firing / s | 1.14 | 0.95 | 1.18 | same |
| damage w1-4 (mean of 2 seeds) | 42.3 | 63.0 | 64.6 | same |

Legacy run results are byte-identical before and after (`cmp` of both seeds' `.result.json`). Pools: `node tools/gauntlet/waiting_cause_pool.mjs build/n32/b3-pool-<sticky-a|sticky-b|legacy-a>`.

Read: the lever removes the walk (cover-walk share 31.7 -> 9.2 %, under the 18.9 % bar on these 2 seeds) but NOT the wait: the cop now strafes with a line through the same 6 s blind it used to walk through, so idle rises (41.7 -> 45.4 %) and firing drops (1.14 -> 0.95 /s). The blind (no token until BLIND_LIMIT unless the hide is reached) is the next lever: ending it early when the cop chooses not to walk back (as reaching the hide already does, `_return_until` -> tick + PLAN_TICKS) would let the strafer shoot again. Two seeds only: re-measure on 20 before any default flip.

Sticky with lever, per start reason (both seeds):

### sticky-lever

waves 1-4: 167 walks, 4580 walk-ticks, 672 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 672 of 7346 TRAVEL = 9.1 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| peek_return | 27 | 1498 | 312 | 46.4 | 1.2 | 5.5 | 17 | 6 | 11.4 |
| first | 54 | 1437 | 258 | 38.4 | 0.6 | 7.4 | 49 | 19 | 18.4 |
| end_token | 36 | 649 | 64 | 9.5 | 0.4 | 4.6 | 25 | 13 | 14.6 |
| end_far | 47 | 912 | 29 | 4.3 | 0.6 | 7.9 | 44 | 15 | 21.1 |
| end_near | 2 | 72 | 9 | 1.3 | 1.3 | 4.9 | 2 | 0 | 4.6 |
| end_panic | 1 | 12 | 0 | 0.0 | 0.3 | 2.3 | 0 | 1 | 12.3 |


Mutate (`node tools/mutate/mutate.mjs --file=project/features/combat/squad/squad_cover_hold.gd --max=20 --lines=16,61-62 --tests=test_squad_cover_hold`, at f95f3339f): score 100.0 % = killed 7 / (killed 7 + survived 0), 486 s. Tests: `run_unit.mjs --select=test_squad_cover_hold,test_arena_squad,test_foe_squad_map,test_squad_budget,test_squad_burst` 36 passed, 0 failed; `node tools/lint/lint.mjs` all 19 checks pass.

## Part C (b5): the strafer ends its blind (REST_TICKS)

Lever (`10fc18acd`, one const `SquadCoverHold.REST_TICKS = 12`): under sticky, at a plan where the holder does not walk back (`walks_back` false), `SquadCoverHold.rest` ends the blind the way arriving at the hide does: `_return_until = min(_return_until, tick + REST_TICKS)`. Legacy: seed 3 `.result.json` byte-identical to b3's (`build/n32/b5-legacy-s3` vs `b3-legacy-a-s3` and `b3-legacy-b-s3`).

Runs: the b3 commands with `--tag=b5 --game-flag=--foe-cover=sticky --out=build/n32/b5-sticky-s<3|7>`, probe applied (`probe.patch`); pool `node tools/gauntlet/waiting_cause_pool.mjs build/n32/b5-pool-sticky`, walks `node evidence/n32/foes/walks/tools/b3-walks.mjs sticky-b5=build/n32/b5-sticky-s3,build/n32/b5-sticky-s7`. Waves 1-4, seeds 3 + 7, average, all exit 0.

| sticky | b3 before (a) | b3 lever (b) | b5 |
|---|---|---|---|
| cover-walk share of TRAVEL (pool) | 31.7 % | 9.2 % | **15.4 %** |
| TRAVEL share of clear-line in-range | 42.3 % | 30.8 % | 39.1 % |
| idle share | 41.7 % | 45.4 % | **44.4 %** |
| firing / s | 1.14 | 0.95 | **1.03** |
| react in range p50 / p90 s | 0.70 / 2.08 | 0.62 / 2.25 | 0.65 / 2.05 |
| damage w1-4 (mean of 2 seeds) | 42.3 | 63.0 | 59.2 |

Read: ending the blind gives back part of the fire (0.95 -> 1.03 /s, idle 45.4 -> 44.4 %) but not all of b3-before's 1.14, and the cover walks come back by another door: `end_token` walks rise from 36 walks / 64 bucket ticks (b3 lever) to **91 / 760** (54 % of the bucket), median straight 7.1 m, while `peek_return` falls to 6 / 222. Reading of the code (not probed): once the blind ends early, the next plan without a token passes `seek_cover and tick >= _return_until` and picks a fresh cover spot (median 7 m away) instead of staying on its line; the probe files that walk under `end_token` because the last hold event before it was the token grant that started the peek (the blind is over, so it is not `peek_return`). Still under the 18.9 % bar on these 2 seeds, but the next lever is what a strafer does when its blind ends without a token (keep strafing on the line, or prefer a spot within RETURN_M), not the blind length. Two seeds only.

### sticky-b5

waves 1-4: 214 walks, 4837 walk-ticks, 1398 bucket ticks (clear line, in range, cause cover*; waiting_cause counts 1398 of 9072 TRAVEL = 15.4 %)

| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |
|---|---|---|---|---|---|---|---|---|---|
| end_token | 91 | 1694 | 760 | 54.4 | 0.4 | 7.1 | 82 | 19 | 12.2 |
| first | 60 | 1632 | 286 | 20.5 | 0.6 | 7.4 | 55 | 26 | 17.8 |
| peek_return | 6 | 490 | 222 | 15.9 | 2.7 | 2.7 | 1 | 2 | 6.8 |
| end_far | 48 | 906 | 122 | 8.7 | 0.6 | 8.1 | 45 | 12 | 19.2 |
| end_near | 6 | 84 | 8 | 0.6 | 0.5 | 3.5 | 3 | 0 | 6.0 |
| end_panic | 3 | 31 | 0 | 0.0 | 0.4 | 8.2 | 3 | 1 | 17.2 |

