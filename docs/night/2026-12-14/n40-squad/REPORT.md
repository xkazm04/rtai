# n40 squad: REPORT

Lane `squad`: group tactics for the existing street kinds and the police. Branch `n40-squad`, worktree
`gtai-wt/n40-squad`. Flag `--squad-n40` (row `squad_n40`, lane n40-squad, off, sim true); also on under
`--n40=on`; `--n40=on --squad-n40=off` is the n39 squad. Nobody has played this by hand. Every number
comes from the gauntlet bot, and every picture is a filmed bot run.

## Design note in three lines

- Main under `--n40=on`:
  - The parked street cars were scenery. No cop went near one, and a cop behind one could not shoot,
    because a low car stops rounds both ways.
  - The turtle's east front knotted at the barricades.
  - The fallback call was given by the man at the screen's edge.
- What I built:
  - The car became a squad order: the far side of the car from Rivet, fire over it.
  - The turtle became an order: two men at a time run round to his back.
  - The rocket waits for a mate to clear its flight.
  - The call moved on screen.
- The roam lane's free-roam fight pocket already runs n39's squad layer (its cops are `ArenaSquad`
  members). I checked this on a throwaway merge and did not edit roam's code.

## How it plays now against n39 (`--squad-n40=off` | `--n40=on`)

- **Turtle** (Rivet stands behind his guard): two cops at a time leave the front and run round him on
  their own side to his back.
  - Seed 39 take at 14 s, n39: three men west of him, and a knot of eight east at the barricade.
  - Same moment, n40: three or four west behind the barrels and the sedan, one close north-west, and
    five east.
  - The wave visibly splits round him; it does not circle him. He loses health faster while he stands
    (45 against 55 hp at 14 s).
- **Cars**: a cop near a parked car runs to its far side. In a 12 m street that is the far END,
  because the kerb cars stand flush with the wall.
  - He fights from there. His rounds pass over that one car; Rivet's rounds still stop at it.
  - When Rivet comes round, he moves to the new far side.
  - It is rare in normal play: twice in six waves on seed 39. The fight moves, and there are only two
    cars per 30 m segment. It shows more when Rivet stands still.
- **Rocket**: the trooper keeps aiming while a mate is in the rocket's path, then fires or lowers the
  launcher.
- **Call**: the fallback is called by the cop 7-8 m off Rivet with three shout arcs. Before, the
  farthest cop called it, at the screen's edge, with two small arcs.
- **Not better**: on the 8-seed gauge the "foes on both sides" ring came out lower with n40 on (see
  Numbers). That is mostly scatter between runs, but no n40 arm came out above n39.

## What landed

| commit | what the player gets |
|---|---|
| `57df30a43` | cops take cover at the parked cars and fire over them; a turtle gets men running round to his back; the flag row |
| `b8276a2e6` | the rocket trooper keeps aiming while a mate is in the rocket's flight; the gauge counts who stands behind a turtle's guard |
| `20890db32` | a cop takes a car only while the fight has settled (Rivet under 2.5 m/s); at most two car men; a car man holds his car 0.75 s while Rivet comes round |
| `1e27938ab` | **fix (director's report)**: no SCRIPT ERROR in the boss arenas under `--n40=on`. The car-box reading skips solids that carry no kind. `SquadCarBoxes` can also read a stage's still car bodies, but stays inert unless a stage sets the meta (see roam) |
| `c566a814a` | the fallback call is given by the cop on screen beside the fight, with a bigger shout mark |
| `aa3924ee8`, `2d50d6372`, `266d77d93` | journal, decisions |

Tried and reverted:
- **A car pick inside the generic cover search** (`SquadMind._plan`). Token holders never seek cover,
  so it ran 44 times in 4 waves and picked a car once.
- **A car site in the patrol cop's peek signature.** That signature is off by default, so it changed
  nothing.
- **The first car order** (12 m reach at any pace). Cops ran to cars 53 times and stood 8 ticks each.
- **A "step" car take at any pace** (a car within 4 m). It never fired.
- **`SquadTurretCover`**: a gunman runs to a sentry turret's side when Rivet closes on it.
  - It is unit-tested and fired twice in 8 waves.
  - In the wave-6 take I could not see it at play speed.
  - A second take, at wave 7, would not reach tick 9300.
  - Unseen, so I reverted it. The draft is kept in `build/n40/bin/` (not committed).
- **Three turtle runners instead of two.** The result was inside the scatter, so I kept the filmed
  version.
- **Cruisers as cover in the roam pocket**, tried with one local line in roam's `RoamStage`. The crew
  hid at once. But in a pin the nearest still car is Rivet's own, and the fight stalled at 100 hp.

## Flag and one command

`--squad-n40` (`squad_n40`, off, sim). It is on under `--n40=on`, and it brings the n39 layer
(`SquadTactics`) with it. An explicit `--squad-n40=off` wins.

    node tools/dev/run.mjs gauntlet --windowed -- --pick-view --seed=39 --n40=on

To see the turtle:

    node tools/dev/run.mjs project/dev/n39_squad/squad_gauge.tscn --windowed -- --seed=39 --bot=average --turtle=stand --rivet-floor=30 --n40=on

The gauge JSON has a new `turtle_behind` block. Its `squad` block now also counts `car_takes`,
`car_stand_ticks`, `car_over_rounds`, `turtle_runs`, `rocket_holds` and `rocket_dropped`.

## Numbers (baseline n39 = `--n40=on --squad-n40=off` -> final n40)

Ordinary gauge, 8 seeds (39, 7, 2026, 5, 11, 13, 17, 23) x 5 waves, bot average:

| what | n39 | n40 |
|---|---|---|
| rockets whose flight crossed a living mate | 12 of 42 (0.29) | 2 of 30 (0.07) |
| rifle rounds whose flight crossed a mate | 0.166 | 0.118 |
| rounds fired with a mate on the line | 0.051 | 0.037 |
| foes on both sides of him, 9 / 14 / 19 m | 0.179 / 0.192 / 0.254 | 0.134 / 0.148 / 0.216 |
| foe-ticks idle in sight | 0.077 | 0.083 |
| Rivet hp lost (40 waves) | 1143 | 1013 |
| car takes / ticks at a car / rounds over a car | - | 38 / 1526 / 34 |

How to read the ring:
- On the 9 m ring, n40 is lower on 5 seeds, higher on 2, and equal on 1.
- The n39 arm alone ranges from 0.055 to 0.334 per seed, because runs part at their first different
  decision.
- With the cars switched off (rocket hold only), the 4-seed 9 m ring still fell from 0.228 to 0.168.
- So I cannot pin the drop on one change, and I do not claim a better ring.

Turtle gauge, 3 seeds x 4 waves, `--turtle=stand`:

| what | n39 | n40 |
|---|---|---|
| foes on both sides, 9 / 14 / 19 m | 0.444 / 0.713 / 0.894 | 0.510 / 0.682 / 0.890 |
| armed foes that see him and stand outside his 120 degree guard arc | 0.562 | 0.602 |

Turtle runs: 117 sent, 5 arrived. The pilot turns to the nearest man every 0.4 s, and that is often the
runner, so the knot ends up behind him instead.

Free-roam pocket, on a throwaway merge with `n40-roam` (`roam_probe`, 40 s, `--squad-tactics=off` -> on):

| take | Rivet hp left | rounds into his guard | kills |
|---|---|---|---|
| pin | 91.6 -> 71.2 | 9 -> 2 | 11 -> 12 |
| chase | 49.6 -> 58.0 | 27 -> 19 | 14 -> 22 |

In both takes the cops stop feeding his guard.

## Shared edits

- `project/features/arena/arena_dodges.gd` (one line changed, one added): the round cull asks
  `SquadBonnet.passes(arena, s, walls, a, b)`. It is false unless n40 is on and the shooter hugs a parked
  car, so with the flag off every round stops exactly as before.
- `project/features/combat/squad/arena_squad.gd` (2 lines changed, still 200 lines): sight is
  `SquadBonnet.sees(_map, pit, pos)`. With n40 off that is exactly the route map's line.
- `project/features/combat/squad/foe_rocket.gd` (one line widened): the end of the windup asks
  `SquadN40.holds_rocket`, which is false with n40 off.
- `project/dev/n39_squad/squad_gauge.gd` (+4 lines): the `turtle_behind` column, from the new
  `project/dev/n40_squad/gauge_behind.gd`.
- Data and ledgers:
  - `project/data/tables/launch_flags.json`: row `squad_n40`.
  - `docs/decisions.md`: 6 lines.
  - `tools/debt/accepted.jsonl`: the new dev dir, one accepted rise. `baseline.json` is untouched.
- Edited in my row: `squad_tactics.gd` (the n40 object, busy, order), `squad_call.gd`,
  `squad_marks_view.gd`.
- New files: `squad_n40.gd`, `squad_cars.gd`, `squad_car_boxes.gd`, `squad_bonnet.gd`,
  `squad_turtle.gd`, `squad_rocket_hold.gd`.
- New tests: `test_squad_cars` (8), `test_squad_car_boxes` (3), `test_squad_turtle` (2),
  `test_squad_rocket_hold` (2), `test_squad_n40_call` (1).

## Digests, lint, unit, scenarios (at `c566a814a`, the last code commit; later commits are docs only)

- **Lint**: `node tools/lint/lint.mjs`: all 23 checks pass over 3650 GDScript files.
- **Unit**: `node tools/tests/run_unit.mjs --changed=int-n40`: **2176 passed, 0 failed, 0 skipped**
  (41 leak-allowlisted scripts).
- **Scenarios**: `node tools/tests/run_scenarios.mjs --changed=int-n40`: **43 of 43 passed**, flags off.
  No digest moved: everything sits behind `--squad-n40` / `--n40`, both off.
- **Smoke under `--n40=on`**, SCRIPT ERROR 0 in every run:
  - gauntlet to wave 9 (seed 7);
  - survival, 3600 frames;
  - quest 1 to tick 13000 + 600 frames;
  - the prologue, 4000 frames;
  - Kronk and King with the director's flags, 5400 frames each, headless.
- **State at the close**: the tree is on `n40-squad` and clean. The throwaway roam branch is deleted,
  and nothing of mine is running. Raw frames are deleted. `gtai-masters/n40/squad/` holds 20 MB.

## Takes (`C:\Users\kazda\kiro\gtai-masters\n40\squad\`, `frames.json` in this order)

1. `02_turtle_before_after_s39.mp4` (+ `02_turtle_before_after_13s.png`): the turtle, n39 | n40,
   the same 18 s.
2. `04_call_before_after_s39.mp4` (+ `04_call_before_above_after_below.png`): the fallback call,
   n39 | n40, at the same tick.
3. `01_cars_before_after_w2_s39.mp4` (+ `01_cop_at_the_sedan_tail.png`): a cop at the sedan's tail.
   It is small at the edge of the frame.
4. `03_roam_pocket_tactics_off_on.mp4`: the free-roam pin pocket with the squad layer off | on.

## Calls for the owner

- **Cars are rare in a moving fight.** In normal play a cop takes a car about once in three waves:
  there are two cars per 30 m segment, at kerbs flush with the wall.
  - Recommendation: more street cars per segment (the vehicles lane's `street_cars` rows) before any
    more car logic.
  - Play one wave next to a car and judge whether the cop at the car's tail reads at all.
- **The ring measured lower under n40** (9 m: 0.18 -> 0.13 on 8 seeds), mostly scatter.
  - Recommendation: play the umbrella and judge whether the street still feels surrounding.
  - If it does not, play `--n40=on --squad-n40=off` (n39 squad, the rest of n40 on) to compare.
- **Turtle**: a split, not a circle. Keep it if standing behind the guard feels punished at play
  speed by men coming round you.

## Still weak

- **Cars**: rare, and there is no crouch pose. A cop at a car reads as a cop standing beside a car.
- **The turtle runners rarely reach his back**, because he turns to them as they come. The front stops
  being a knot, but nobody stays behind him long.
- **The 9 m ring is lower with n40 on**, and Rivet loses about 11 % less hp in the street.
- **The fallback never fires in the roam pocket**: there are four men, and the call needs three free.
- **Turret and riot wall: nothing landed.** The turret cover was reverted as unseen. The riot wall's
  rank reads as a wall in the wave-6 take, and its "wait for the guns" is still silent by design.

## Next

- Ask the vehicles lane for one more street car per segment, then re-measure car takes.
- Roam: if the roam lane wants cruisers as cover, `RoamStage.setup` sets
  `arena.set_meta(SquadCarBoxes.META, vehicles)`. First make the car pick skip the car Rivet just left.
- Turtle: give the runner a goal the guard cannot cover from the knot, and measure arrivals.
- Bring the turret cover back and film it on a wave where the turret stands in the open.
