# n45 still-feet: nobody walks on the spot

**Before / now** (before = the state I found, with `--small-faults-n45=on`; now = the same switch with my work)
1. In 30 street fights foes walked on the spot for 1702 ticks, most of it the war machine. Now 0.
2. In 20 slam fights it was 388 ticks: riot cops, a snapper, a contractor, the war machine. Now 0.
3. The patrol cop's 382 ticks are explained and gone. He was running away, not fighting.

It is all behind `--small-faults-n45`, still off by default in this tree.

**Expected, and did it hold?** I expected one cause per kind. There were five causes across the kinds, and one of them (a goal
inside a prop) held both the war machine and the patrol cop. I had suspected `RouteOrders._walk` for the cop, as the earlier
report did; it was the runner's way out, `RouteOrders._run`.

## See it
- `node tools/fuzz/fuzz.mjs play C:/Users/kazda/kiro/gtai-masters/n45/still-feet/tape211_on.json --windowed --from=560`, and
  `tape211_off.json` for before. (The "on" tape ends with DIVERGED: it holds the hands of the "off" fight. I checked these two
  lines with `--dry-run` only; the films were made from the same tape with `take.mjs`.)
- Numbers: `node tools/dev/run.mjs project/dev/small_faults/faults_gauge.tscn -- --gauge-seeds=200-211 --small-faults-n45=on`
- Films and the still pair: `C:/Users/kazda/kiro/gtai-masters/n45/still-feet/` (`frames.json`).

## What held them
1. **A corner clipped by a hair** (war machine). The line between two bends of its route touches a prop's corner, and it takes a
   whole step or none. Now it goes along the prop's face until the way is free. If it is held all the same, its legs stand.
2. **A bend past the street's end** (snapper, riot cop). The route map is wider than the street. Such a bend is now held inside.
3. **A goal inside a prop** (war machine, patrol cop). No route leads there, so they pushed straight on. Now they go to the
   nearest spot beside it. The cop shows up only with `--gauge-wave=2 --cop-low-n45=off`, slam seed 4, tick 2617.
4. **The kerb rule never found a way sideways**, because its test for "inside the street" leaves out the very edge he stands on.
   And with no way at all he stood for one tick and walked on. Now the edge counts, and he stands half a second.
5. **Men with clubs had no kerb rule.** A riot cop on Rivet at the kerb now stands with his club ready; else he goes round.

New: `foe_way.gd`. Changed: `foe_kerb.gd`, `foe_walker.gd`, `foe_shield.gd`, `squad_mind.gd`, `arena_squad.gd`,
`new_foe_brain.gd`. Nothing was taken back. Health, damage, cooldowns and tells are untouched.

## Measured
All with `faults_gauge.tscn`, wave 5; slam fights with men eight times as tough and Tonnage from the start.

| Ticks on the spot | Before | Now |
|---|---|---|
| Ten street fights, seeds 200 to 209 | 363 (war machine 193, riot cop 170) | 0 |
| Six slam fights, seeds 1 to 6 | 91 (snapper) | 0 |
| 30 street fights, seeds 200 to 229 | 1702 (war machine 1524, riot cop 178) | 0 |
| 20 slam fights, seeds 1 to 20 | 388 (riot cop 227, snapper 91, contractor 39, war machine 31) | 0 |

| A minute | Rounds before | Rounds now | Blows before | Blows now |
|---|---|---|---|---|
| Ten street fights | 57.9 | 64.2 | 14.1 | 15.1 |
| Six slam fights | 71.6 | 61.8 | 12.6 | 15.0 |
| 30 street fights | 64.1 | 60.3 | 11.7 | 11.8 |
| 20 slam fights | 84.5 | 76.9 | 10.2 | 11.0 |

**Rounds are a little down over the many fights, blows are level or up.** Per 1000 ticks in which a gunman is up and sees Rivet it
is 10.6 before and 9.8 now in the street, 10.1 and 9.9 in the slam fights. The fights part as soon as one man walks elsewhere, so
part of this is chance; I did not separate how much.

**With the switch off** all twelve fights of seeds 200 to 211 end on the same state hash as before my work.
**Standing idle:** street 3 times before, 0 now; slam 1 and 1 (a caller at his post, see below).

## Checks
- **Lint:** all 23 checks pass (the commit hook ran them on both commits).
- **Unit:** the full suite: 9081 passed, 0 failed, 3 skipped.
- **Scenarios:** the full suite: 73 passed, 0 failed.

## Written outside my own folders
`project/dev/small_faults/` (the gauge now tells kind, cause, blows and who paces up and down, and keeps a tape),
`project/tests/unit/test_small_faults_n45.gd` (six tests), `docs/decisions.md`, `tools/debt/accepted.jsonl` (my own rises).

## Found, not mended
- **A pack of riot cops mills about 11 to 34 m from Rivet** when many of them live (slam seed 17: 17 cases before my work, 24
  now). Their feet do move, but they get no nearer: the wall seems to form again and again. By reading: `foe_sig_wall.gd` and
  `SquadKinds.reach_of`. In ordinary street fights it hardly shows: 5 cases of all kinds in 30 fights.
- **A caller stands still at his post** 10 to 13 m off for 600 ticks and more (`route_orders.gd`, on purpose). The earlier report
  named it too.
- **In the film the SWAT man and the war machine are drawn one on the other** (switch on, in the stills of ticks 580 and
  780). I did not look for the cause.
- With `--cop-low-n45` on, as in a normal launch, a few rounds still leave men the gauge counts as lying (14 and 33 in ten slam
  fights each). By that switch's rule the patrol cop is drawn on his feet, so this may be only the gauge's count.

## What the owner decides
**The war machine is now really in the fight.** On the same tape Rivet has 38 health at tick 1000 instead of 82, most likely because
it comes and fires (the two fights part from tick 387 on). No number was changed. I recommend keeping it: before, the biggest foe of the wave was switched off by a kiosk.

## Still weak
- The film pair shows one fight. The riot cops and the runner are proven by counts and tests, not filmed.
- The shield robot got the same rule because its step is built the same way; no fight showed it stuck.
- "Now 0" is for 50 fights of the test player, not for every prop in the game.
- "Rejected" in the decision line was weighed by reading, not built.
