# n45 bystander-steps: passers-by lift their feet

Behind `--bystander-steps-n45`, off by default. Second round included (after Athena's look at the dodge stills).

## Now against before
- A bystander making way takes walk steps, turns to Rivet and walks back, and only ever steps further off on their own side. Before, they were carried 1 to 2.4 m in their standing drawing.
- A startled passer-by who is ducked while running keeps stepping. Before, their card held one walk cell.
- A dead passer-by or crowd officer stays where they lie until Rivet is 90 m off. Before, they vanished 8 s after dying and their blood stayed.

**Expected, and whether it held.** The brief's cause for the first was right: Rivet moves about 4.3 px a tick, under the 5 px snap.
Not expected: the other two sit in the city crowd, not in `street_life`, so they needed small hooks outside my folders.
My first round was wrong in one thing: it picked the side with more room, so a man could step across Rivet's line and end under Rivet.

## Athena's four points
**1. Making way leads away, never across** (`a4d1bd92d`). They choose the side they are already on; with no ground there they stand and look; no step
closes in on Rivet inside 0.75 m. Counted headless on the real world boot (shipped defaults, `dock_9`, the doctor's walk, 1800 ticks, Rivet 6.8 m/s):

| People under 0.6 m from Rivet's middle for more than 5 ticks | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| switch off | 6 | 8 | 6 |
| first round's code, on | 4 | 6 | 4 |
| now, on | **0** | **0** | **0** |

Closest anyone comes: off 0.10 m, now 0.65 m, and nobody is inside 0.6 m for even one tick. At 0.65 m the two drawings still overlap a little.

**2. Scene doctor, passer-by findings, off -> on**

| Run | glides | dead vanishing | code |
|---|---|---|---|
| city_dock seed 1 | 4 -> 0 | 0 -> 0 | first round |
| city_chase seed 1 | 2 -> 0 | 2 -> 0 | first round |
| city_dock seed 2 | 8 -> 0 | 0 -> 0 | first round |
| city_chase seed 2 | 0 -> 0 | 0 -> 0 | first round |
| city_dock seed 3 | 4 -> 0 | 0 -> 0 | **now** |
| city_chase seed 3 | 1 -> 0 | 0 -> 0 | **now** |

Seeds 1 and 2 were not run again after the fix. The doctor counts a glide from **1.0 m**, not the brief's 0.5 m; I did not lower it (the unit test
holds a bystander to 2.5 px a tick without a walk drawing). Vanishing is read from my list of kept bodies; on screen: `chase_bodies_on.png`.

**3. The gauntlet: the switch shows nothing there.** Seed 1, ticks 30 to 749, off and on: the two films are identical to the pixel. Headless, seeds
1 to 3, 3600 ticks each: nobody gave way, and the bot never came nearer than 3.6 m to anyone (the pavement is behind the parapets). One 4.6 px
shift in seed 3 is no longer snapped. By the code, not seen: a player standing at the parapet, within 2.4 m, would make them walk along it.

**4. int-n45 merged** (`c5de21bef`, clean), then the full suites below. int-n45 has moved 7 commits since; I did not merge again.

## Causes (first round)
1. `StreetPerson._walk` snapped onto a goal that `StreetEnv.aside` moved with Rivet every tick.
2. `ReactPose._cower` draws the knees up (`c_tuck`), and `RigGait` stops the walk phase above 0.3 while the sim runs them at
   4.5 m/s. Read in the code; `c_tuck` itself was not logged.
3. `CitySimTier` drops a dead body after 8 s: deaths at ticks 71 and 437, gone at 552 and 918 (logged).

## Cost (headless, one process, off and on in turn, shared machine; measured before the second round)
- Street step, 80 bystanders, Rivet running through: 0.57 to 0.59 -> 0.66 to 0.68 ms a tick. The fix adds a line-distance check per person, **not timed**.
- Scan for the dead: 0.13 ms a view step with 500 people in the snapshot (switch on only). `CrowdSteps` was not timed.
- **Not measured:** windowed frame time, and frame-cost's `street_ab`. Nothing was added to `StreetCast._draw`.

## See it
`node tools/dev/run.mjs project/dev/sim/city_drive.tscn --windowed -- --drive-start=dock_9 --bystander-steps-n45=on`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/bystander-steps/` (`frames.json`): `dock_before.mp4` / `dock_after.mp4` and
`dodge_sequence_off_over_on.png` (same seed, camera, ticks; the before clip is from the tree before the merge), `gauntlet_before.mp4` /
`gauntlet_after.mp4`, `chase_after.mp4`, `chase_bodies_on.png`. I looked at stills cut from them; I did not watch them move.

## Earlier work used
The n43-street report (draw only, no RNG, its tests), `docs/decisions.md` 2026-12-22 (the 2.4 m room), the frame-cost report
(nothing new per person in the draw), the scene doctor's report and stills.

## Landed
`34f298b74` the steps; `51df6490c` the remains and the ducked runner; `eda8f4c3e` a filter setting and the decisions; `a4d1bd92d` never across
the line. Taken back: the first round's choice of side.

## Checks (at `a4d1bd92d`; only docs after it)
- Lint: all 23 checks passed in full.
- Unit: full suite, `--parts=3`: **8943 passed, 0 failed, 3 skipped** (77 allowlisted leaking scripts).
- Scenarios: `--changed=int-n45 --parts=3`: **27 passed, 0 failed**.
- One capture-slot turn held about 5 minutes, with six short runs in it.

## Written outside my folders
`features/characters/rig_gait.gd` (one condition), `features/characters/street_dead_rest.gd` (`take`), `boot/city_characters.gd` (the hook),
`dev/scene_doctor/doctor_crowd.gd` (sees kept bodies), `data/tables/street_life.json` and its schema (`give_way_mps`),
`tools/debt/accepted.jsonl` (two lines, `dev_loc` of the scene doctor, before and after the merge), `docs/decisions.md`, tests.
In my worktree only, not in git: the native DLLs, copied from `n45-int` because mine were stale after the merge.

## Found, not mine
Cars standing in cars at the dock and in the chase (seeds 1 to 3); a van suddenly gone at the dock (seed 3, tick 1200, off and on); an officer and
a swat man appear in view (chase seed 1, ticks 778 and 886); an officer stands in the parked sedan (tick 242); kerb cars painted over people.

## For the owner
Rivet on the move now passes bystanders much closer than 2.4 m: a walker cannot keep that from a runner, so they only step further out of the line,
or stand (Rivet standing still keeps the 2.4 m of night 43). Recommendation: keep it; it reads as a street rather than a bubble.

## Still weak
- The city pavement strip is 1.25 m deep, so the step aside is small and some just stand while Rivet passes close.
- A rig-less body is kept as a copy of the crowd atlas instance. I did not log which of the two paths drew the chase's bodies, and no test mounts the copy.
- Kept bodies are capped at 48; the oldest goes first.
- The 0.6 m count was a temporary headless test, not a standing one; the unit test covers the rule on a single strip.
