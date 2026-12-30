# n45 draw-order: the ambulance is already mended; one narrow gap is left, and it lies in the vehicles folder

## Now against before
1. **The game is unchanged by me.** No game code, no switch: `--draw-order-n45` does not exist.
2. **The fault of the brief is gone in a normal launch.** free-spot mended it and it is on by default. In twenty runs nobody who
   stood in front of a car was covered by it (0 of 652).
3. **A narrow gap is left**, seen once, under `--n45=on`: an ambulance painted over an officer at its bumper. The cause is in
   `project/features/vehicles/`, which belongs to somebody else today. The exact rule stands below.

## What I expected, and whether it held
- That the ambulance might be gone already: **yes**. dead-stay's line seems to be from before free-spot was turned on.
- That the front box is too short for long cars: **yes**, rare in play.
- That bystanders and the dead are covered, because the list does not know them: **not seen** in any run.
- That one man in front puts a man behind on top of the car: **yes**, twice, mild.

## Counted
Four looks a second, 30 s a run. Wrong = a third or more of him under the car's own drawn pixels though his feet are nearer the
camera; or, the other way round, he is painted over a car he stands behind.

| | runs | looks | in front, wrong | behind, wrong |
|---|---|---|---|---|
| Normal launch, on foot: walk seeds 1-6, police chase 1, 2, 11, 12 | 10 | 1190 | 0 of 464 | 5 of 17 |
| Normal launch, by car, wanted 3: seeds 1-10 | 10 | 1190 | 0 of 188 | 23 of 54 |
| `--n45=on`: chase 1, 12, walk 4, drive 7, 9 | 5 | 595 | **1 of 341** | 5 of 5 |
| Control, `--free-spot-n45=off`: chase 1, one look a second | 1 | 29 | **8 of 9** | 0 |

- The five runs with `--n45=on` are the busiest ones, not all twenty.
- **All the wrong ones, there are only four:**
  - in front: traffic ambulance over an officer (near rig), 69 % of him, one look (drive 9, tick 555, `--n45=on`);
  - behind: Rivet on the pavement behind the kerb ambulance at 995.6,1031.1, his feet on its roof for about a second, because
    officers stand in front of it (chase 12, tick 1695, both launches);
  - behind: one dead passer-by on the roof of Rivet's own wrecked sedan (drive 7, ticks 1035 to 1425), the same reason;
  - in the first, coarser count: a dead officer in the gap between two cars (walk 4). Nobody would notice.
- **What a player will not notice:** the gap itself. It was one look in 25 runs.

## What is needed in the vehicles folder
`VehicleFront.blocks(at)` (`project/features/vehicles/vehicle_front.gd`) knows only the car's middle: 3.2 m to the front, 2.6 m to
each side, for every car and heading. An ambulance pointing at the camera covers a man up to 4.0 m from its middle.
**The rule:** hand in heading and size, and ask: is he south of the middle, at most 0.3 m beside the car's outline, and at most
1.25 m in front of its near edge, taking the furthest edge over his own width (0.3 m to each side)? It is written out as `follows()`
in `project/dev/draw_order/order_holes.gd`. The sizes are `DoctorThing.HALVES`. `VehicleCards._one` has art and position; the
heading must be passed down from `put()`. `VehicleStageCards` (the arenas) uses the same class: check it there too.

Every car, 16 headings, a man on every 10 cm in front of it:

| | today | the rule |
|---|---|---|
| Spots where he is covered and the car stays on top | 2758 of 49270 | 301 |
| of these at the ambulance | 1543 of 7441 | 92 |
| Spots where the car drops under people for nothing | 84121 | 49985 |

The last line matters for the feet on the roof: a car that drops less often is painted under a man behind it less often.
**Not played:** the rule ran only in this sweep. **The sweep is not quite repeatable:** one car's total moved by up to 5 % between
runs of the same count, and I did not find out why.

## Earlier work found and used
free-spot (`VehicleWorld.fighters`: the mend itself), n8's `VehicleFront`, the scene doctor's list of a tick, the roam probe's chase,
chase-clean's escape by car, n7's rule that draw order is measured and not eyeballed.

## Landed / taken back
- Landed: the probe `project/dev/draw_order/` (several runs in one engine; the same state hash as a run alone, 29 of 29 seconds).
- Taken back: nothing. Two rules lost in the sweep: the car's bounding box (misses nobody, but drops cars for nothing more often
  than today) and its edge under the man's middle (misses more at the corners).

## See it
`node tools/dev/run.mjs project/dev/draw_order/order_count.tscn --windowed --fixed-fps=60 --any-flag -- --order-out=<abs dir> --order-runs=drive:9:toner_room --n45=on`
The game warns that it does not know the probe's three flags, so the runner's verdict line says FAIL with exit 0 and no script error.

## State of the checks
- Lint, full: all 23 checks passed in the commit hook. In the run before it and the run after it `tool-tests` failed, each time on another
  file (`tools/night/night_rehearse.test.mjs`, then `tools/night/night_merge.test.mjs`); this piece touches neither. Run alone, the failed
  test of the first passed twice; for the second see the last message of this lane.
- Unit: `test_crowd_readback`, `test_vehicle_cards`, `test_vehicle_stage_cards`, `test_scene_doctor`: 35 passed, 0 failed.
- Scenarios: `city_chase` and `crowd_react` ok. No quest scenario was run: no game code changed.
- The full suites were not run, as the rules ask.

## Outside my own folders
One line in `docs/decisions.md`, two in `tools/debt/accepted.jsonl` (the probe's size and its folder).

## Not done
- No film off and on, no frame times and no pair from the same tick: there is no change to compare. Three stills are in
  `C:/Users/kazda/kiro/gtai-masters/n45/draw-order/`.

## Found, not mine
Nothing a player sees beyond the gap above. For the tools: the two night tests named under the checks fail now and then on a busy computer.

## For the owner
Nothing to decide. I recommend giving the rule to whoever has the vehicles folder next, as a small piece: it is rare in play.

## Still weak
- 25 runs of 30 s, four starting places. A rarer case can be missing.
- A man inside a car's own outline is not counted here; the scene doctor has a rule for that.
