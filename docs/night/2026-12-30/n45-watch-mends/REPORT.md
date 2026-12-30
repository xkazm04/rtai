# n45 watch-mends: report

**Now against before**
- Before, `walk-in`, `street-wrecks` and `torque-walls` could break with every check green. Now two scenarios go red and name the mend.
- `street_wave`: the gauntlet's first waves with the average bot, wrecks laid in the way, then Rivet in a ring of three wrecks.
- `torque_duel`: Torque told to leap across a car six times, then 100 s against the boss bot among parked cars and planters.

**Expected, and whether it held.** I expected ordinary fights to show too little, and they did: with only the look-ahead of Torque's
leaps broken, the bot duel alone went red on 5 of 10 seeds. That is why the leaps are also told on purpose; now it is 5 of 5.

**Earlier work used.** The hunt's `FuzzCarWatch` and `WaveCase`, the way-out search `PinRoom` (torque-pin), the ring of the pocket probe
(together), the picture size of the walk-in probe, the count of crossings of torque-walls.

## The rules, and what happens when each is broken
| Rule | Broken by | Red, broken | Red, sound |
|---|---|---|---|
| No man of a wave stands in the picture on arrival | `--walk-in-n45=off` | 5 of 5 seeds | 0 of 20 |
| Nobody walks through a car or stays in one (30 ticks to get out from under one that fell on him) | `--street-wrecks-n45=off` | 5 of 5, 18 to 33 walks each | 0 of 20 |
| Rivet is out of a ring of wrecks within 1 s | his vault over wrecks taken away | 5 of 5 | 0 of 20, 0.55 s each time |
| Wrecks never shut Rivet in for over half a second in the waves | four wrecks set round him, no vault | 5 of 5 | 0 of 20 |
| Torque goes through no parked car or prop | `--torque-walls-n45=off`; also only the look-ahead off | 5 of 5 both ways | 0 of 10 |
| No solid car stands there that nobody draws | `--torque-walls-n45=off` | 5 of 5 | 0 of 10 |
| Torque does not stand still between blows for over 2 s | held in a daze | 5 of 5 | 0 of 10, longest 1.2 s |

- Sound: `street_wave` seeds 1 to 20, `torque_duel` seeds 1 to 10. Broken: seeds 1 to 5. The suite plays seed 1 of each.
- The ring's limit is 1 s, not the half second of the brief: the vault itself takes 0.55 s.
- Each also goes red when it saw too little (under 10 men, 4 wrecks or 3 leaps), so it cannot stay green on an empty street.

**Time:** `street_wave` 13.1 s and `torque_duel` 8.4 s on a busy machine, 6.3 s and 4.6 s on a quieter one.

## Landed
- The two scenarios and four helpers in `project/tests/scenarios/`. They start as day 44 plus the named mends, so a later default does not change them.
- `scenario_map.mjs` reads `## Watches:` lines in a scenario. Without them no file of the squads, the gauntlet or Torque led to the new
  scenarios; now every one leads to its own. A test fails when such a line names a path that is gone.
- `part_times.json`: two lines.

**Taken back:** the first staging of the told leaps. Torque leapt before he had seen the street, and out of props, so it was red with nothing broken.

**See it:** `GTAI_WATCH_BREAK=--walk-in-n45 node tools/tests/run_scenarios.mjs --only=street_wave` goes red; without the variable it is green.
More seeds and the other breaks: `project/tests/scenarios/README.md`.

## Checks
- Lint: all 23 checks pass, the tool tests among them (run in full before the first commit).
- Scenarios `--changed=int-n45`, after merging `int-n45` at `bf6aec0f8`: 2 passed. Before the merge also the six that run after them: passed.
- Unit `--changed=int-n45`: the change reaches no unit test, so none ran. An earlier try picked up other lanes' newer changes; I stopped it.
- The table was counted before that merge; after it only seed 1 of each was played.

**Outside my folders:** `tools/tests/scenario_map.test.mjs`, `docs/decisions.md`. No game file, no quest file. Images: 0. No films: nothing here can be seen in the game.

## Found, not mine
- On a street this full Torque leaps less with his mend: 79 leaps against 119 with the look-ahead off (seeds 1 to 5, 100 s each), and on seed 3
  only 6. On the ordinary street torque-walls found no such loss. Five seeds are a hint, not a measure.

## For the owner
Nothing to decide.

## Still weak
- `whole-body`, `armed-body` and `blade-swing` are drawing only; no scenario watches them.
- Not watched either: officers who hang at a car, a wall left where a car is gone, rounds against wrecks, Torque among thrown wrecks.
- The wrecks are laid by the scenario the way Dent leaves them; Dent's own throw is not played.
- Rivet and Torque are healed every tick, so nothing here says how a fight ends.
- Changing a row of `launch_flags.json` does not by itself pick these scenarios.
