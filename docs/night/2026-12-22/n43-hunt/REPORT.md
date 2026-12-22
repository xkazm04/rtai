# n43 hunt: report

**Against main, in three lines.**
1. With `--hunt-n43=on` bodies stop at walls: a cop you tackle, a foe thrown by a stomp and Rivet himself no longer pass through one or stand inside a prop, and nobody, dead or alive, jumps metres in one tick.
2. In the city a car brakes for Rivet or knocks him down. On main it carries him 79 m down the road, unhurt.
3. `tools/fuzz/fuzz.mjs hunt` plays the gauntlet and survival at random, checks each tick, and cuts each fault to a tape you can watch. A person's windowed runs leave such a tape too.

## Prediction
"Three to six real bugs on main, most of them bodies in or behind solids, few or no crashes; each fault a tape under 20 s." Held on the bugs: seven, all of them bodies, no crash. Missed on two points: I expected state left over between waves, and found none; and several tapes are longer than 20 s (a boss fault 51 s, uncut).

The bugs on main, all fixed behind the flag:
1. a tackled or thrown man goes through a wall
2. a man is held inside a prop on the kerb
3. bodies jump up to 2.6 m in a tick when hit, and the dead up to 4.5 m when they fall near a wall
4. every street melee blow moves Rivet up to 2 m in one tick, camera and all
5. a boss beside a wall presses Rivet out of the street, and the fight is dead (6 of 34 boss runs)
6. a boss stands inside a prop on the kerb
7. a car carries Rivet along the road (reported by `street`)

## What landed
| commit | what |
|---|---|
| dfadd2812 | a run replays from its tape, cards included (the interface `run` builds on) |
| 7b0c0f8ae | the hunt: `hunt`, `table`, `play`, `why` |
| 225978681 | a tackled man stops at the wall |
| 5ae72c2c9 | no body jumps, alive or dead |
| 37cb7f30e | a street blow slides Rivet; `fuzz.mjs check` says whether a fault is gone |
| f4fd1093a | a boss no longer presses Rivet out of the street |
| c91f40252, 6bb37ed8f, 008632093 | tapes run on after the fault, are cut at the right tick, and stop where the run stopped |
| ab27ae507, 03a1fbeda | nobody joins the fight behind a prop on the kerb; the second repairs a freeze the first caused |
| 67d84bb73 | the car brakes or knocks him down |
| a22f93878, 07e579ccb, c0ebfcb6e | a boss walks out of a prop; Rivet's dash into a corner never ends behind the wall |
| 65f58fdce | a rule that had nothing to look at says NOT COVERED instead of passing |
| b06295522 | the decision line for the car rule |

**Lost:** the monkey (random hands). On the same 40 seeds it reached 43 waves and 23 kinds of fault, the mutant (the bot, sabotaged) 75 and 27. It is kept only for cutting tapes. Also dropped: plain delta debugging alone (2392 ticks to 2244 in 32 replays; playing the street again under other hands: 906 to 664 in 27).
**Reverted:** the first car fix, which left only fast cars to the sim; a car at 4 m/s would still have carried him.

## See it
`node tools/fuzz/fuzz.mjs hunt --minutes=3 --seed=1`, then `node tools/fuzz/fuzz.mjs play <tape> --windowed`. Add `--hunt-n43=on` to the first for the fixed game.
Films, off and on, in `C:\Users\kazda\kiro\gtai-masters\n43\hunt\`: Rivet on a roof or at the wall (seed 208), the police cruiser (city seed 1), the tackle (survival seed 37).

## Measured, off -> on
Runs in which a rule broke, seeds 1 to 40, the same rules on both sides (off 109547 ticks, on 103256 ticks):

| | off | on |
|---|---|---|
| a dead body jumps | 24 | 0 |
| a living body jumps | 18 | 0 |
| a blow throws someone in one tick | 11 | 0 |
| through a wall | 3 | 0 |
| stuck in a prop | 2 | 0 |
| any rule | 34 | 0 |

Boss waves, seeds 200 to 233: Rivet or a foe through a wall 11 runs -> 1 (Torque, his own wall kick), stuck in a prop 11 -> 0, dead fight 6 -> 0. The off side is from 03:22, before the rules for tells, reach and blows were corrected; these three rules did not change.

The city car, seed 1: Rivet ends 78.7 m away -> 7.9 m, knocked down. In the test, a car at 12 m/s: 37 m -> 0.3 m and one knock-down.

All ten lanes merged, `--n43=on`, five rounds, 123 runs, 126 minutes: three kinds of fault, all in my own code or my own area, all fixed; from round 3 on every run replays bit for bit. No fault in another lane's work. Two limits: the last commits of the night are later than round 5 (heads of 06:25), and the last two fixes (07:15, 07:20) were never run merged with the other lanes.

## Checks
- Unit `--changed=int-n43`: 5424 passed, 0 failed, at c0ebfcb6e (07:29).
- Scenarios `--changed=int-n43`: 66 passed, at c0ebfcb6e (07:40).
- Lint, full run on the final code: 22 of 23 checks pass. `tool-tests` is red: my 280 s time limit stopped it while its last file, `tools/night/night_rehearse.test.mjs`, was running; every other tool test passed. Run alone afterwards, it passes. All 23 checks passed at 07e579ccb, one code line earlier.
- Digests moved with the flag off: none; no golden or digest file is changed on this branch.

**Shared edits** (each behind the flag unless noted): `features/bodies/arena_bodies.gd`, `features/arena/arena_stage.gd`, `features/combat/combat_arena.gd`, `features/combat/squad/foe_attacks.gd`, `features/survival/survival_waves.gd`, `features/bosses/boss_hook.gd` (one line), `features/roam_fight/roam_cars.gd`, `features/roam_fight/roam_stage.gd`, and in `features/gauntlet/` the street, rest, live wave, waves and waves state. Not behind the flag, because they only record: `core/clock/sim_loop.gd`, `core/replay/`, `features/gauntlet/gauntlet_offers.gd` (split out of the waves). `core/replay/run_memory.gd` and three hook lines are bossmind's, copied byte for byte so the branches merge. Also `data/tables/launch_flags.json` (the row), `docs/decisions.md`, `tools/README.md`, and `--tape` in `dev/gauntlet/gauntlet.gd` and `dev/survival/survival.gd`. Debt rises are signed in `tools/debt/accepted.jsonl`.

## Calls for the owner
1. **Turn `--hunt-n43` on by default?** Yes. It changes no damage, health or timing table, but a fight on the same seed runs differently.
2. **Should a car's knock-down cost health?** On main it costs nothing: `bodies.json` has a price per m/s and no code reads the event. I recommend yes, at that price, after you have been hit once in play. I changed no balance.

## Still weak
- After a car hits him Rivet slides on his feet. The lying pose belongs to another figure, which this mode does not use.
- Torque's wall kick can take him through a 4 m prop (seed 207, one boss run of 34). His own attack, not fixed.
- The hunt sees only the gauntlet and survival, not the city, quests or the arena. A stuck ghost form was never exercised in boss waves, the scrap purse never in the runs without the other lanes.
- Rare faults outlive clean rounds: two rounds on fresh seeds were clean, and the old boss seeds still found two faults at 06:50. Run the seeds that failed once again before a merge.
- An officer stepping out of a car's way is only unit-tested.
