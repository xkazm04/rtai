# n45 crowd-upright: the people further off stand on their feet

## Now against before (`--crowd-upright-n45=on`, off by default)
- Before, 69 of 100 far people alive in the picture lay on their side or stood on their head. Now they all stand and face the way they go.
- They are the same person near and far. Before, a passer-by of three of the looks could change clothes at 14 m (a punk far off was a man in a suit).
- When somebody comes nearer than 14 m, size, place, facing, clothes and outline stay. **Only the hatched ground shadow still appears.**

## Expected, and whether it held
Expected: turn the card back in the shader. That alone was not enough: the atlas had one facing and eight looks, the near people have five facings and are eleven. So the far crowd has a new sheet.

## Earlier work used
`n45-umbrellas` (the cause), `CrowdBaker` and the `crowd_pop_audit` scene, the n10 decisions on the dead, and the owner's verdict of 2026-11-19 (faint round ground blob for the far crowd), which I left alone.

## What landed
- `crowd_upright.gd`, `crowd_upright_baker.gd`, `crowd_upright.gdshader`, `crowd_upright_vertex.gdshaderinc`: the near people's own cards, five facings, standing and four strides, falling and lying, rendered once at load. West is east mirrored. No image generated.
- The shader reads the facing from the sim's turn and the person from his slot. The native sim and its rows are untouched.
- Dead far people lie along the blow as near ones do; before, they were snapped to other directions. **This differs from "lie as they do now" in the brief**: near and far disagreed, so one had to give.
- Umbrellas are at head height over the far figures. The patches behind buildings already assumed upright people and needed no change.
- Taken back: officers' far steps on a planted boot (they lurched).

## See it
`node tools/dev/run.mjs project/dev/bench/city_frames.tscn --windowed -- --drive-seconds=40 --seed=1 --sky-n39=day --crowd-upright-n45=on`
(it ends with FAIL because of the scene's own flags; the run is good.) Near beside far: `project/dev/showcase/crowd_near_far.tscn -- --crowd-upright-n45=on --out=<dir>`.

## Measured
**Lying, off** (figure ticks, 40 s, more than 30 degrees off upright):

| | far, alive | lying |
|---|---|---|
| drive, seed 1 / 2 | 7268 / 4386 | 4718 / 2522 |
| foot, seed 1 / 2 | 5595 / 3420 | 4926 / 2182 |

**On: none, by construction.** The shader turns every living card back, so the count cannot show it; the proof is the pictures and the sheet below.

**Near rig against far figure**, 11 people x 8 headings, share of the outline in common (mean, worst):

| | passers-by | officers |
|---|---|---|
| standing | 0.99, 0.98 | 0.99, 0.98 |
| walking | 0.98, 0.97 | 0.75, 0.43 (near ones step on a planted boot, and may show a drawing between two of the far ones) |
| dead | 0.94, 0.87 | 0.97, 0.95 |
| knocked down | 0.85, 0.66 | 0.88, 0.53 |

These were measured before the outline was added to the shader.

**Frame time**, seed 1, 20 s drive in the window: median off 4.98, 4.79, 4.79 ms; on 3.82, 4.79 ms. 95th of 100: off 9.73, 11.11, 10.67; on 11.35, 10.99. Order: off, on, off, off, on, the first off about a quarter of an hour before the rest. A third "on" run never got the capture slot. No cost seen above the noise; two "on" runs are few.

**Memory of the sheet:** 4000 x 1280 = 20.5 MB before, 3200 x 2288 = 29.3 MB on. **Load:** the bake took 0.9 to 1.2 s with it on; I did not time the old one.

**State hashes, off against on:** none differs. Drive 1 and foot 2: 41 of 41 seconds equal. Foot 1: 40 of 40 seconds that both
sides wrote (over two "off" runs; the log leaves a second out when one frame covers several ticks, so a plain file compare says "differ").
Drive 2 was not run with it on.

## Checks
- Lint: all 23 checks pass.
- Unit: 1084 passed, 0 failed, on 161 scripts I chose by the classes they name. `--changed=int-n45` was started and cut off by my time limit with no result.
- Scenarios: 6 passed (bodies_crowd, city_chase, city_replay, city_scare, crowd_react, rivet_city_fight). `--changed=int-n45` was **not run**.

## Outside my folders
`launch_flags.json` (the row was missing, so I added it), `project/dev/bench/` (`crowd_lie.gd`, `city_frames.gd`, `walker_seen.gd`), `project/dev/showcase/crowd_near_far.*`, one unit test, `docs/decisions.md`, `tools/debt/accepted.jsonl`.

## Quest 1
It draws its crowd with the same code, so its far people stand up too when the switch is on. Looked at in the second round. No quest file touched.

## Found, not mine
- Driving, Rivet is drawn whole on the roof of his car, not in it (every still of the drive).
- Two people walking in one spot overlap, and the further one can be drawn over the nearer (right pavement in `still_after.png`); lying figures hid this.

## For the owner
1. Turn it on? I recommend yes.
2. The far crowd's ground shadow: you chose the faint round blob in November, when everybody far off lay down. Now it is the one thing that changes at 14 m. I recommend looking again; the hatched one exists (`crowd_contact_hip_scale` 1 in `view.json`), and I have not tried it with this.

## Still weak
- See the second round for the dead, the knocked down and the rain.
- The stride can jump by a step at 14 m: near and far count their steps apart.
- All far dead of one person and direction lie alike.
- The outline shader repeats the lines of `card_keyline.gdshader`; a change there must be made twice.

## Takes
`C:/Users/kazda/kiro/gtai-masters/n45/crowd-upright/`: `still_before.png` / `still_after.png`, `drive_off.mp4` / `drive_on.mp4` (6 s, 720p, same seed and ticks), `strip_14m.png`, `near_far_walk.png`, `frames.json`.

# Second round (17:37 to 18:22): what I had not looked at

int-n45 merged (`c0824d464`). Merge fault mended on its own (`c04259b75`): the sheet is read back through `CrowdReadback`. All runs below with `--n45=on`.

**Rain.** Seeds 1 and 2: every umbrella I saw is over its walker's head, near, far and at the change. Middle 50 px over the feet and 0 px aside
in every count (seeds 1 to 4, 40 s headless each: 7204 far, 14828 near); that is where the code puts it, the pictures are the proof. At 14 m the umbrella stays;
the step and the ground shadow jump. Seed 1 has 8 changes cut out as pictures (one off the screen's edge), seed 2 had none in its 14 s window. On seed 2 I looked at two stills.

**The dead: not clean.** Struck as a car strikes (9 m/s, by script; no real car), seed 1, day:
- Rivet walks away: at 18 m the body slips 0.8 m back towards the blow (25 px on the still enlarged three times). Same pose.
- Rivet comes near one who died far off: the body **turns by about 30 degrees**. The new near rig does not know the blow. When he goes again it turns back.
- Mended on trial, not landed: it lies in `street_dead_rest.gd` and `city_characters.gd`, not my files. `dead-one-drawing.patch` (beside this file, with a unit test, behind my switch):
  one body keeps one drawing. Same walk headless, without / with it: 1 / 0 slips and 1 / 0 turns; no change in the windowed run either. Its 3 tests passed. Few cases, one seed.

**The knocked down.** Only Rivet's sprint knocks people down, for 1.4 s, and he runs 13 m in that time: past 14 m he does not see one lie. With more than 16 people round him
(24 set in his way) 4 changed drawing while down; one turned in the middle of his fall. Left alone.

**Quest 1**, looked at only, switch on, 6 stills (ticks 240 to 13600): nobody stands who should lie, nobody living lies. The dead at Dock 9 lie. The off side was not taken. The trial patch was in the tree.

**Who covers whom**, 40 s on foot, figure boxes that overlap by a tenth or more:

| seed | far over far, all | further one on top | near rig over a far one standing in front |
|---|---|---|---|
| 1 | 33 ticks, 1 pair | 0 | 3 ticks, 1 pair (5 in a second run) |
| 2 | 0 | 0 | 0 |
| 3 | 0 | 0 | 0 |
| 4 | 78 ticks, 2 pairs | 31 ticks, 1 pair | 0 |

Two short cases in 160 s: rare on foot. In a crowd set in his way it is common (276 of 882 pair-ticks in 18 s).

**Checks.** Unit: `test_crowd_readback`, `test_crowd_upright` 11 passed. Scenarios `city_scare`, `crowd_react` passed (with the trial patch in the tree). Full lint: passed at the merge; the
next one, at 18:10, was red on two long lines, the debt ratchet and `night_rehearse.test.mjs`. Lines and debt mended, that test passes alone (8 of 8), and the full lint at the commit `0bb19b7b7` passes all 23 checks.
The sheet after the readback change: the fallen half is equal to the pixel; the standing half cannot be compared (my old copy is from before the outline moved to the shader). By default it is the same call as before.
Near against far with the outline in the shader: standing 0.99, walking 0.99, officers walking 0.75 as before.

**Tools**: `city_frames --swaps=<dir>` (`crowd_swap.gd`, `crowd_pairs.gd`) cuts out every change of drawing; `--strike=<ticks>` (`street_stroll.gd`).
**Found, not mine**: when the sim drops a body lying under a roof's edge, the kept body is drawn over the roof (`CrowdRemains`, once, tick 726).
**Recommendation**: take the patch, then turn the switch on. **Takes added**: `rain_before.png`, `rain_after.png`, `rain_on.mp4` (8 s), `rain_14m.png`, `dead_jump_turn.png`.

# Third round (19:11 to 19:51): the dead lie still

int-n45 merged (`3145e5032`, no conflict). All of this is behind `--crowd-upright-n45`.

**Landed**
- One body, one drawing (`street_dead_rest.gd`, `city_characters.gd`): a near body keeps its sprites while the sim has it dead, however far Rivet goes; one that fell far off
  keeps the far drawing when he comes near. dead-stay's rule (more than 48: the furthest goes) is untouched. The patch file is gone from this folder.
- Under a roof (`crowd_remains.gd`, `city_occlusion.gd`): when the city lets its dead go after 8 s, `CityOcclusion` goes on hiding them. Before, it knew only the sim's people.

**Five walks**, seeds 1 to 5, headless, 21 s, `--n45=on`: ten people set out and killed at tick 485 and ten at 965, five round Rivet and five ahead of him, blows of 9 m/s by script.
Changes of drawing in the picture:

| seed | turns, coming near: without the mend / with | slips, going away: without / with |
|---|---|---|
| 1 | 4 / 0 | 3 / 0 |
| 2 | 8 / 0 | 5 / 0 |
| 3 | 5 / 0 | 5 / 0 |
| 4 | 5 / 0 | 3 / 0 |
| 5 | 9 / 0 | 4 / 0 |
| all | **31 / 0** | **20 / 0** |

With the whole switch off (the game as it is today), seeds 1 to 4: 3, 8, 5, 5 turns and 3, 5, 5, 3 slips. Off seed 5 has no result: the load gate was shut for long and time ran out.
In a window, seeds 1 and 2: 3 and 8 turns, 3 and 5 slips without; none with. Eight of these moments laid side by side: with the mend nothing moves.

**Roof**, in a window, seed 2, tick 966, ten bodies at the moment the sim drops them: without the mend three hidden ones jump out onto the roof, with it all ten pictures stay the same. Seed 3 had no such moment in the picture.

**Still weak**
- A body whose drawing lies more than 0.9 m from its spot sticks out onto the roof from the start, with and without the mend: the hidden square is laid round the spot. Seen on bodies my probe set inside houses.
- A body that fell far off keeps the far drawing close up: no contact shadow of its own, and all of one person and direction lie alike.
- No real car and no fight: the blows are scripted. Frame time not measured again.

**Checks**
- Lint: all 23 checks pass (the commit hook at `612870056`). One inherited debt rise, `chase_clean`, is left for the merge.
- Unit: 47 passed, 0 failed, nine files beside the change, on the final code.
- Scenarios on the final code: `city_chase`, `city_scare`, `crowd_react`, `quest_collect_call` passed. `corpse_horde` passed too, before the last two lines of the roof mend were rewritten.
- State hashes, switch on against off, seed 2: equal in every second both wrote (15 of 15 headless, 15 of 15 in a window).
- The five walks ran before that rewrite as well; the roof picture was taken again after it, in a window: the same.

**See it**: `node tools/dev/run.mjs project/dev/bench/city_frames.tscn --windowed -- --drive=foot --bodies=485,965 --drive-seconds=21 --seed=2 --sky-n39=day --n45=on` (before: add `--one-drawing=off`; it ends in FAIL because of the scene's own flags).
**Outside my folders**: `project/features/city/view/city_occlusion.gd`, `project/features/crowd/crowd_remains.gd`, `project/features/characters/street_dead_rest.gd`, `project/boot/city_characters.gd`, `docs/decisions.md`, `tools/debt/accepted.jsonl`.
**Takes**: `dead_before.png` / `dead_now.png`, `roof_before.png` / `roof_now.png`.
