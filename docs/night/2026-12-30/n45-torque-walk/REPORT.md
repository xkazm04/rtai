# n45 torque-walk: report

Torque's arms, switch `--torque-walk-n45`, off by default, view only. **The goal is half met:** phase 2 reads clearly better,
phase 1 reaches 15 of 20 on one seed of three.

## Now against before

- **Off a blow** both guns hang low when he walks, circles, hops and waits. Before, a fist was up at his shoulder.
- **Before a blow** jab, rivet punch and lunge each have a drawn wind-up of their own. The lunge crouches with the arm behind him; before, it wound up in the picture of the blow itself.
- **After a blow** he is doubled over, not cocked. A hit between blows shakes him and no longer lifts a fist.

## What was measured

Same fights off and on (the ticks, places and wind-up starts I compared are identical). Right answers of 20 (blows named / quiet called quiet, of 10 each):

| | off | on |
|---|---|---|
| phase 1, seed 1 | 8 (3 / 5) | **15** (9 / 6) |
| phase 1, seed 2 | 14 (7 / 7) | **12** (4 / 8) |
| phase 1, seed 7 | 9 (5 / 4) | **11** (5 / 6) |
| phase 1 together | 31 of 60 | 38 of 60 |
| phase 2, seed 1, two readers | 11, 17 | **18, 18** |
| phase 2, seed 2, two readers | 16, 7 | **16, 16** |
| phase 2 together | 51 of 80 | 68 of 80 |

- In phase 2 none of the 40 quiet answers was wrong with the switch on (9 of 40 with it off).
- The gain in phase 1 is small enough to be chance. One sheet got 16 from one reader and 7 from another.
- Seeds 1 and 2 share their first 13 wind-ups in phase 1, so I added seed 7.

**My mistake:** the first 18 readings are void and not in the table. I had used general agents, which are shown the last commit
titles; `common.md` asks for `Explore`. Two of them said the titles had swayed them. Those numbers looked better in phase 1
(15 to 18 with the switch on). The 14 readings above are new, from `Explore` readers, and all of them are counted. The first
version of the poses was not read again.

## What I expected, and whether it held

- That low fists alone would carry phase 1: **no**. The quiet moments got a little better, the blows did not.
- That a closed guard says "I block": **no**. He really is blocking in those stills, and readers took it for a coil 4 times of 4.
- That the misread "walk" was the guard seen from behind: **no**. It was the flinch drawing, which holds a fist up.

## Earlier work found and used

- `tools/tells/` (n45 tell-reader): the measure.
- The silhouette rule and the high guard of x-tells (n38), the n39 act sheet (doubled over, stumble), the n43 weight.

## What landed, what was taken back

- Landed: `TorqueLowFists` (which drawing he wears off a blow), `TorqueTells` with `torque_tells.png` (three wind-ups and the closed guard, five sides each), a pose sheet as a dev scene, 8 tests.
- **2 images used of 2.**
- Taken back: one shared draw-back drawing for every wind-up. The jab can be parried and the cross cannot, and they would have looked alike.
- Replaced while the switch is on: the high guard of the delayed beat (decision of 2026-12-12), because it is a raised arm with no blow behind it.
- Times, health, damage and cooldowns are untouched. The vent, the vaults and `--torque-walls-n45` were not changed.

## See it

`node tools/dev/run.mjs arena --windowed --boss=torque --phase=1 --seed=1 --torque-walk-n45=on --rigs --bot=boss --boss-brain=on --duel-kit=on --stance=on`

I checked this line with `--dry-run` only. Without `--bot=boss` you play Rivet yourself.
Takes in `C:/Users/kazda/kiro/gtai-masters/n45/torque-walk/`: `duel_s1_off.mp4`, `duel_s1_on.mp4` (seed 1, same camera, 10 s), `poses.jpg`.

## Checks

- **Lint:** all checks passed, in full and in the commit hooks.
- **Unit** (`--changed=int-n45`, which chose the full suite, in three parts, final code): 2872, 2945 and 3044 passed, 0 failed, 3 skipped.
- **Tool tests** of `tools/tells`: 7 passed.
- **Scenarios** (`--changed=int-n45`): 30 + 30 passed in two halves, 0 failed, on the final code. No digest moved (switch off).
- `int-n45` has moved on since I branched. I did not merge it or test against its newest state.

## Written outside my folder

- `project/data/tables/launch_flags.json`: the switch's row. `common.md` says it exists; it was on no n45 branch.
- `project/data/tables/pose_marks.json`, `tools/art/torque_tells.py`, `steam/ai-provenance/2026-12.jsonl`, `docs/decisions.md`, `tools/debt/accepted.jsonl` (5 lines).
- `tools/tells/`: option `--with=--<switch>=on` for the on arm, and the rule about `Explore` readers in its README.

## Found, not mine

- The README of `tools/tells` did not say which kind of agent reads. I did not check which kind the tell-reader's own published numbers came from.

## For the owner

**Turn it on?** Look at the film pair first. I recommend yes: phase 2 is clearly better and phase 1 is not shown to be worse. But do not count phase 1 as solved.

## Still weak

- **Closed guard:** reads as a coil. Next try: guns low and crossed, chest open to Rivet, standing tall and not crouched. Needs one image.
- **Spin:** starts with a raised knee and no arm, and was missed 6 times in phase 1 (taken for a step, or for a blow already out). I did not change that drawing. Needs one image.
- Spent, he was taken for coiled 6 times in phase 1, three of them while Rivet's rounds flash him white.
- The recoil after a perfect parry still throws both arms up. The rivet burst still aims in the picture of the blow, and the point-blank shove still winds up in the old tuck.
- Seen from the side, his walk carries the front gun level at the knee.
- The view from straight above (`torque_rig_pose.gd`) is unchanged.
- From reading the code only: with the switch off, a run that starts right after a walk may stand on an old foot position. Not verified.
- A still has no motion. Whether a player feels the difference was not tested.
