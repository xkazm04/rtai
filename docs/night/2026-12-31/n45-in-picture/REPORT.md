# n45 in-picture: nobody attacks from outside the picture

Switch `--in-picture-n45`, off by default.

## Now against before
1. **Before,** a policeman north or south of Rivet fired from past the edge of the screen: 5 in 100 attacks in survival, 10 on foot in the
   city, 21 in a car. King began his first ram 32 m away, in every fight.
2. **With the switch** he comes into the picture first and begins there. What was begun in the picture may end outside it.
3. **In the gauntlet's street** it never happened (0 of 1256), so nothing is built there; its runs are the same bit for bit.

## Expected, and did it hold
- *Expected: bosses are the worst.* No. Only King's car, and now and then a throw of Kronk's. Krump and Torque never, Servo once in 448.
- *Expected: "no turn for who stands outside" is enough.* No. Who has no turn looks for cover, and out there that took him farther away: time
  outside 27 -> 53 in 100. So nobody takes cover outside the picture any more, and who circles Rivet keeps to the part that is seen.

## The rule
- **The picture** is reckoned in the sim from the camera's settings for a 16:9 window: on foot 21.8 m to each side, 11.6 m up, 13.6 m down the
  screen; with a boss 11 to 13.5 m up, by how tall he is. In a car it grows with the speed and leads, by the camera's own maths and numbers.
- **How well it fits:** the probe draws the camera's real rectangle beside it. With the switch on, 2 of 3773 attacks began with less than half
  of the man in it.
- **Squad (survival, pockets in the city):** no turn outside; walk in; no cover outside. **Officers on the street:** they walk as before and
  only begin to aim inside. **Bosses:** the next blow is picked once he is in the picture.

## Earlier work used
SquadWalkIn's picture as an input of the sim, UnseenSight's sizes, FootHuntProbe, the chase probe, CarCamera's maths.

## Landed, taken back
- **Landed:** `core/math/in_picture.gd`, `squad_in_picture.gd`, `city_picture.gd`, `set_shown` in both twins of the city sim, `project/dev/in_picture/`.
- **Taken back before the commit:** the rule in the street gauntlet.

## See it
`"$GODOT_BIN" --path C:/Users/kazda/kiro/gtai-wt/n45-int/project --position 0,1440 res://dev/survival/survival.tscn -- --in-picture-n45=on` (or `=off`): stand in the middle and watch the upper edge.
Counted: `node tools/dev/run.mjs in_picture_probe --pic-out=C:/tmp/p.json --pic-mode=survival --pic-arms=off,on --pic-seeds=1-8`

## Measured, off -> on, the same seeds
| | survival, 20 seeds, 60 s | on foot, wanted 1-3, 15 streets, 45 s | in a car, wanted 3, 10 seeds, 62 s | King, 12 fights, 60 s |
|---|---|---|---|---|
| attacks started | 2629 -> 2449 | 807 -> 788 | 262 -> 233 | 355 -> 303 |
| under half of him in the picture | 129 -> 1 | 78 -> 1 | 56 -> 0 | 13 -> 0 |
| nothing of him in it | 74 -> 1 | 66 -> 0 | 40 -> 0 | 12 -> 0 |
| time foes are outside, in 100 | 25.1 -> 24.8 | 49.6 -> 49.2 | 67.2 -> 66.0 | 2.8 -> 3.7 |
| of it after having been inside | 3.5 -> 2.6 | 10.1 -> 13.8 | 39.4 -> 41.9 | 1.3 -> 1.7 |
| back inside after (mean, s) | 1.27 -> 1.03 | 2.75 -> 3.52 | 2.20 -> 2.70 | 0.7 -> 0.8 |
| Rivet's health lost a minute | 56.0 -> 64.4 | 33.8 -> 35.0 | the car, below | 151 -> 153 |
| foes down | 555 -> 581 | 213 -> 214 | - | - |

- **Other bosses, off only:** Krump, Kronk, Torque and Servo, 15 to 20 fights each: 0, 3, 0 and 1 attacks under half. Kronk with it on: 1 -> 0 in 12.
- **In the car** the officers' rounds hit it in no run, with or without. Wrecked 9 of 10 -> 7 of 10, by the cruisers. **Their rams are not
  counted as attacks here**, and the rule does not touch them.
- **Harder or easier:** survival is a little harder, 15 in 100 more health lost (mean +8.4 a fight, standard error 4.3), because they
  now stand nearer when they fire. Elsewhere no difference I can tell from chance.
- **On foot, back inside later:** officers who run after a Rivet who runs away as fast as they do. Up in nine streets, down in five. The rule does not touch who is 39 m behind.
- **Switch off:** the same hash as the code before in every run compared (boss, survival, foot, car, gauntlet).
- **Quest 1:** `scenario_quest1_input` keeps its hash with the switch on, checked as an arm that is on by default.
- Load: one engine at a time through the governor, which waited for memory now and then.

## State of the checks
- **Unit:** 136 passed, 0 failed: the new file (9 tests), `test_city_cop_fire` (one new: both twins with the rule, tick for tick), `test_crowd_readback`,
  `test_night_umbrella_n45` and 15 files round the squad, the boss brain and the police.
- **With the switch on for all** (as an arm, for the test only): the 33 prologue files, 176 passed, and 15 scenarios with all that name quest 1, all green.
- **Scenarios, switch off:** 17 passed, 0 failed, all that name a quest among them. **Parity:** bit for bit over 1200 steps.
- **Lint:** 24 of 25 in the last full run. `tool-tests` was red once: "classifies a hanging parse error as invalid", a test that waits for a
  process, while the engine ran beside it. The commit hook ran it again, see the commit. 11 debt rises signed.
- **Libraries** are not in git; debug and release are built here from the committed `native/`. Not run: the full suites.

## Written outside my own folders
`features/combat/squad/` (squad, mind, posts), `features/combat/ai/enemy_pit.gd`, `features/bosses/brain/boss_brain.gd`, `features/police/city_heat.gd`, `features/city/sim/`,
`native/`, the launch flags' table, one test in `test_city_cop_fire.gd`, `docs/decisions.md`, `tools/debt/accepted.jsonl`. No quest file, no images.

## What a player will not notice
That a foe at the edge waits a second. What they will notice: whoever shoots is on the screen.

## For the owner
Turn it on? **I recommend yes.** It does what you asked for, and survival gets a little harder by it.

## Still weak
- **The street's officers still fire without a wind-up** in a normal launch (all of them), now inside the picture. By your rule on how danger is
  told that is the next thing: the tell exists (`--cop-fire=stop`). I left it alone.
- **A 16:10 window** shows 20 m to each side, not 22: of the attacks with the switch on, 2 in survival, 46 on foot and 7 in a car began in that last strip.
- **`--survival-look-n45`** stops the camera at the yard's edge; the rule goes by where Rivet stands, not by that camera.
- Not looked at in a window by me: the numbers are from the sim and the camera's own code.
