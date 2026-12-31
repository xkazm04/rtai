# n45 shield-true: report

`--shield-true-n45` works: off by default, on under `--n45=on`, drawing only, free roam only. Worked 03:38 to 04:15 on 31 December 2026.

## Now against before
1. **Nobody carries a shield he does not have.** In ten chases 35 of 164 officers in the picture did; now 0.
2. **No shield vanishes any more.** 23 were gone at the moment the fight on foot took the man over; now 0.
3. **Real riot officers keep theirs,** near and far. None was missing one before or after.

## What I expected, and whether it held
- **"About half of them":** about half of the ordinary officers, but one in five of all officers in the picture (at wanted 3 many are a real squad).
- **"They stand round him with shields":** less than it sounds. False shields were in the picture for 62 s of 1862 officer seconds, two at once at most. What strikes is the shield that is gone when he comes near.
- **Street fights are wrong too:** no. Two gauntlet fights, 47 foes, not one wrong, before and after.

## The cause
The city makes its ordinary officers with a passer-by's look (`SimConst.ART_COP`, 7). `RigVariant.look_for` then picked patrol or riot by his number. The C++ writer of the far crowd (`native/sim_core/src/render.cpp`) and the kept dead had the same rule.

## Earlier work used
chase-fair (the cause), foot-hunt and chase-clean (how to play chases without a window), crowd-upright (the far crowd's second sheet), n40 roam (`RoamCops.archetype` says what he is in a fight), bystander-steps (the kept dead).

## What landed
- `project/features/characters/shield_true.gd`: the rule. The street corrects its near officers before they are drawn; the far crowd's shader is told who really has a shield. `native/` is untouched.
- `project/features/crowd/crowd_remains.gd`: the dead lie in the drawing they stood in.
- `project/dev/shield_true/`: the counter and a line-up picture.
- **Taken back:** nothing. Two other ways were rejected on paper only, not built: they are in the journal. So the brief's "two ways compared" was not done.

## Quests
Quest 1 makes its street with the same class but never asks for the switch, and `RigVariant.look_for` itself is unchanged. `test_a_figure_of_a_quest_keeps_its_look` holds both. No quest file touched. So ordinary officers in quest 1's street can still show a false shield.

## See it
`node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed --roam-take=chase --seed=5 --shield-true-n45=on` (ticks 500 to 760, the two men who run in from the left; `=off` for before).

The count: `node tools/dev/run.mjs project/dev/shield_true/shield_probe.tscn --shield-out=<abs .json> --shield-cases=1,2,3,4,5` (51 to 55 at the wheel, 101 and 102 the fights).

## Measured
40 s each, average bot on foot, the good driver at the wheel, wanted 2 and 3 in turn. Off and on in the same engine. Only officers in the picture count.

| | officers | false shield, off | on | shield gone at the hand-over, off | on |
|---|---|---|---|---|---|
| on foot, seeds 1 to 5 | 110 | 23 | 0 | 23 | 0 |
| at the wheel, seeds 1 to 5 | 54 | 12 | 0 | 0 | 0 |
| two street fights, seeds 1 and 2 | 47 | 0 | 0 | 0 | 0 |
| four of the chases with `--n45=on` | 94 | 14 | 0 | 10 | 0 |

- **State hashes** of every second are the same off and on in all 14 chases.
- **Film:** same seed and camera; the two sides differ only where these officers are, and from the hand-over on the frames I compared are the same.
- **Far figures:** the counter works out what the far shader does, it does not see it. The proof there is the line-up picture, normal start and `--n45=on`.
- **Cost in frame time:** not measured.

## Checks
- **Lint:** all 24 checks pass at the commit. One debt rise is inherited (`project/features/arena/prop_occlusion.gd`), not mine.
- **Unit:** 93 passed, 0 failed, in 14 files near the change on the final tree, `test_crowd_readback` and the six new tests of `test_shield_true_n45` among them. Not the whole suite.
- **Scenarios:** 13 passed: `arena_city`, `city_chase`, `city_replay` and all ten that name a quest. Not the whole suite.

## Outside my folders
`project/boot/city_characters.gd`, `project/boot/roam_world.gd` (one line), `project/features/characters/crowd_atlas_vertex.gdshaderinc`, `project/data/tables/launch_flags.json` (my row was missing), `docs/decisions.md`, `tools/debt/accepted.jsonl` (four lines for the dev code).

## Found, not mine
- **SWAT officers change clothes in the picture.** The far crowd has no SWAT drawing and shows them as patrol. In the ten chases 34 changes, the same off and on: 26 last 4 ticks or less and will not be seen, 8 are men who had been patrol for 4 to 11 seconds, or turned back into one. Example: `shield_probe`, case 4 (on foot, seed 4, wanted 3), tick 1567. It needs one more row in the far crowd's sheet.
- **Far officers lie tilted** in a normal start. `--crowd-upright-n45` mends that.

## For the owner
Turn it on. I see no reason against it. A chase now looks a little less heavily armed, because it is.

## Still weak
- A dead riot officer who lies far off after his number went to somebody else: held by a unit test for the row, not seen in a picture.
- The arena's city street (`arena_game.gd`, a dev scene) does not ask for the switch.
