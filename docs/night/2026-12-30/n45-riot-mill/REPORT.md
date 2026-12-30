# n45 riot-mill: the riot officers who are left come for Rivet

**Before:** when many riot cops lived, their whole line stood 10 to 26 m off, or walked back, and Rivet had to fetch them.
**Now:** the line comes on in rows of five and closes round him. Behind `--riot-mill-n45`, off by default.
**How often it matters:** the pack hung back in 3 of 40 ordinary fights (wave 5 on), so I mended only that plain fault, and foes standing in one another.

**Expected, and did it hold?** The brief guessed at a missing order, a shut way or a wait for a turn. It was the order itself: the rank stood as far off as its *farthest* man. With
nine or more abreast the outer place is no nearer than he already is, so the rank halts; each man of the next wave called it back to him.

**Earlier work used:** still-feet's report (it named `foe_sig_wall.gd` and slam seed 17) and its gauge; the sizes of n44 solid.

## What landed
- **The rank** (`foe_sig_wall_march.gd`): five in front, the rest in rows behind. A row goes by its middle man, waits for no straggler, and no
  place lies farther from Rivet than its man. Inside 6 m only the front keeps its line; the others come round it.
- **Two on one spot** (`foe_apart.gd`): every foe that steers keeps the ground his size needs. The smaller one makes way, and anybody does for a man who stands.
- **A gauge** (`project/dev/riot_mill/`): foes who can walk, are out of reach and in 3 s come no nearer and do nothing, with the reason.

**Compared:** rows against "five in front, the rest free": 963 against 1224 ticks out of reach in the three worst fights. Rows stayed; they also keep a line to look at.
**Taken back:** nothing. Health, damage, cooldowns and how many may strike at once are untouched.

## See it
`node tools/fuzz/fuzz.mjs play C:/Users/kazda/kiro/gtai-masters/n45/riot-mill/tape305_on.json --windowed --from=1800` (`tape305_off.json` is before)

## Measured (off -> on)

| | Cases | Ticks out of reach | Riot cops among the cases | Blows begun a minute | Hits on Rivet a minute | Health lost a minute |
|---|---|---|---|---|---|---|
| Seeds 300 to 309, two bots, 20 fights | 35 -> 15 | 12176 -> 655 | 34 -> 10 | 9.6 -> 10.9 | 13.5 -> 12.5 | 109 -> 109 |
| New seeds 310 to 319, two bots, 20 fights | 6 -> 12 | 409 -> 331 | 0 -> 2 | 9.4 -> 9.4 | 10.7 -> 11.1 | 114 -> 109 |
| Slam course, seeds 16 to 21, 6 fights | 19 -> 12 | 5401 -> 703 | 18 -> 9 | 7.6 -> 11.8 | 19.0 -> 20.0 | 161 -> 193 |

- **The new seeds do not prove the mend.** The pack never hung back there with the switch off. The cases on both sides are mostly men of the next wave running in, about 30 ticks each when on.
- **Harder?** Not in the average of 40 ordinary fights: Rivet fell 13 times off, 10 on. In fights with a big riot pack, yes: a fifth more health lost and half as many blows again.
- **Length of a wave:** 30.5 s -> 30.2 s over the 22 fights that can be compared.
- **Two in one another for over half a second:** 8 pairs, 199 ticks -> 3 pairs, 46 ticks in 40 fights. The SWAT man and the war machine did not meet in any of them; that pair is proven by a unit test only.
- **Walking on the spot:** 0 ticks in 10 street and 6 slam fights with the switch on.
- **Switch off:** the 20 fights of seeds 300 to 309 end on the hashes they had before my game code (two of them checked again on the final form). The tape with the switch on replays identically.

## Checks
- **Lint:** all 23 checks pass on the final commit (one debt rise is inherited, mine are declared).
- **Unit, on the final form:** 21 files beside the change, `test_crowd_readback` among them: 169 passed, 0 failed. Not the full suite.
- **Scenarios:** `arena_squad`, `enemy_waves`, `street_wave` and all ten that name a quest: 13 passed, before the map fix. The first three again after it: 3 passed (headless).

## Written outside my folders
`project/dev/riot_mill/`, `project/tests/unit/test_riot_mill_n45.gd`, `docs/decisions.md`, `tools/debt/accepted.jsonl` (my rises).

## Found, not mine
- A caller stands still at his post 7 to 13 m off (`route_orders.gd`, on purpose; still-feet named it too).

## What the owner decides
**Turn it on?** I recommend yes: a big riot pack is a fight again. It is also where the game gets harder, so look at slam seed 17 first.

## Still weak
- **They crowd.** Eight riot cops round Rivet stand shoulder to shoulder and their shields overlap in the picture. A wider ring near him is the next step.
- Within 5 m a man may still wait 3 s for his turn; that is the conductor's rule and I left it.
- One wrong form was caught late: a tidy-up had the spacing rule look at the last block's walls. All "on" numbers above are from after the mend of it.
- Once, for a few seconds, I had three runs in the queue instead of two.
