# n45 bystander-steps: passers-by lift their feet

Behind `--bystander-steps-n45`, off by default.

## Now against before
- A bystander making way takes walk steps to a spot, turns to Rivet and walks back. Before, they were carried 1 to 2.4 m in their standing drawing.
- A startled passer-by who is ducked while running keeps stepping. Before, their card held one walk cell.
- A dead passer-by or crowd officer stays where they lie until Rivet is 90 m off. Before, they vanished 8 s after dying and their blood stayed.

**Expected, and whether it held.** The brief's cause for the first was right: Rivet moves about 4.3 px a tick, under the 5 px snap.
Not expected: the other two sit in the city crowd, not in `street_life`, so they needed small hooks outside my folders.

## Causes
1. `StreetPerson._walk` snapped onto a goal that `StreetEnv.aside` moved with Rivet every tick.
2. `ReactPose._cower` draws the knees up (`c_tuck`), and `RigGait` stops the walk phase above 0.3 while the sim runs them at
   4.5 m/s. Read in the code; `c_tuck` itself was not logged. With the fix, both of the doctor's walkers stop gliding.
3. `CitySimTier` drops a dead body after 8 s: deaths at ticks 71 and 437, gone at 552 and 918 (logged).

## Measured: scene doctor, passer-by findings, off -> on
| Run | glides | dead vanishing |
|---|---|---|
| city_dock seed 1 | 4 -> 0 | 0 -> 0 |
| city_chase seed 1 | 2 -> 0 | 2 -> 0 |
| city_dock seed 2 | 8 -> 0 | 0 -> 0 |
| city_chase seed 2 | 0 -> 0 | 0 -> 0 |

- **Seed 3 was not run**, off or on: the capture queue. So four of the six runs, not six.
- The doctor counts a glide from **1.0 m**, not the brief's 0.5 m. I did not lower it. The unit test holds a bystander to 2.5 px a tick without a walk drawing.
- For vanishing, the doctor now reads the kept bodies from my list, not from pixels. The pixels: `chase_bodies_on.png`, the same drawing before and after both ticks.
- The off runs had the switch off, on a tree with item 1's code in it and items 2 and 3 not yet.

## Cost (headless, one process, off and on in turn, shared machine)
- Street step, 80 bystanders, Rivet running through: 0.57 to 0.59 -> 0.66 to 0.68 ms a tick.
- Scan for the dead: 0.13 ms a view step with 500 people in the snapshot (switch on only). `CrowdSteps` was not timed.
- **Not measured:** windowed frame time, and frame-cost's `street_ab` (a gauntlet, where bystanders sit behind parapets). Nothing was added to `StreetCast._draw`.

## See it
`node tools/dev/run.mjs project/dev/sim/city_drive.tscn --windowed -- --drive-start=dock_9 --bystander-steps-n45=on`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/bystander-steps/` (`frames.json`): `dock_before.mp4` and `dock_after.mp4` (same seed, camera,
ticks), `dodge_sequence_off_over_on.png`, `chase_after.mp4`, `chase_bodies_on.png`. I looked at stills cut from them; I did not watch them move.

## Earlier work used
The n43-street report (draw only, no RNG, its tests), `docs/decisions.md` 2026-12-22 (the 2.4 m room), the frame-cost report
(nothing new per person in the draw), the scene doctor's report and stills.

## Landed
`34f298b74` the steps; `51df6490c` the remains and the ducked runner; `eda8f4c3e` a filter setting and the two decisions. Nothing taken back.

## Checks
- Lint: all 23 passed in full at `51df6490c`; the later commits ran the hook's scoped lint, which passed.
- Unit: 30 scripts for the street, crowd, rigs, dead bodies and the doctor, chosen by hand: **209 passed, 0 failed**.
  `--changed=int-n45` (the full suite) was started and stopped unfinished: the memory gate was closed. **Not run.**
- Scenarios: `city_replay`, `react_line`, `replay_60s`, chosen by hand: **3 passed**. `--changed=int-n45` was **not** run.

## Written outside my folders
`features/characters/rig_gait.gd` (one condition), `features/characters/street_dead_rest.gd` (`take`), `boot/city_characters.gd` (the hook),
`dev/scene_doctor/doctor_crowd.gd` (sees kept bodies), `data/tables/street_life.json` and its schema (`give_way_mps`),
`tools/debt/accepted.jsonl` (one line, `dev_loc` of the scene doctor), `docs/decisions.md`, tests.

## Found, not mine (seeds 1 and 2)
Cars standing in cars at the dock and in the chase; an officer and a swat man appear in view (chase seed 1, ticks 778 and 886);
an officer stands in the parked sedan (tick 242); kerb cars painted over people.

## For the owner
Rivet on the move now passes bystanders much closer. A walker cannot keep 2.4 m from a runner, so he steps out of the line instead
(Rivet standing still keeps the 2.4 m of night 43). Recommendation: keep it; it reads as a street rather than a bubble.

## Still weak
- The city pavement strip is 1.25 m deep, so the step aside is small. In the dodge sequence one man ends right beside Rivet, partly under him.
- A rig-less body is kept as a copy of the crowd atlas instance. I did not log which of the two paths drew the chase's bodies, and no test mounts the copy.
- Kept bodies are capped at 48; the oldest goes first.
- The gauntlet's bystanders use the same code; I did not film or look at them.
