# RTAI n35 claw

## K1. Shipped reach

Measured base `ddb2e38d5` after a Godot import. The 64 px/m, 70-degree blade-volume run used the bare hands weapon and all eight facings in one process. The target is 1.40 m swing reach plus 0.45 m body radius.

| Facing | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | Within 10% of 1.85 m |
|---|---|---|---|---|---|---|---|---|---|
| Before, m | 1.88 | 1.88 | 1.88 | 2.01 | 1.98 | 2.12 | 1.95 | 1.97 | 7/8 |

`tools/melee/layer_split.mjs` identified a cell-only maximum on wind-up tick 2 at 135 and 180 degrees and on strike tick 3 at 225 and 270 degrees. At 225 the wind-up also reaches 1.98 m. The swipe band reaches 1.87 to 1.88 m there.

## K2. Five fitted redraws

Two Codex image edits supplied the raised pincers and the crouched 225-degree strike. In the p70 grid the three wind-ups are row 5/6/7 column 0, and the two strikes are row 4/7 column 1 (zero-based). The 225-degree strike opens its jaws to the left of the collar, plants the same left sole, draws the other boot in and folds the spike beside the hip. The four raised poses keep the shipped body outside the forearm edit.

The fitter keys the generated gray matte, seats the active pose, extends the wrist and snaps every replacement pixel to an exact RGBA tuple from its original cell. The 732 by 1848 atlas has 19 pixel-identical cells and zero new RGBA values in the other five. At alpha 64 the detached mark above the 270-degree arm contained 64 source pixels. The shipped 270 cell has one connected component at that threshold.

The first generated 225 pose held the pincer upright. Tucking its legs and spike still left 2.13 m at tick 3. A mask inspection found far samples on the leading claw and helmet edge. The second edit lowered both. Its initial wrist fit reached only 1.57 m on the active cell. Extending the forearm along the up-left punch brings that cell to 1.81 m.

## K3. Shipped reach and playback

| Facing | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | Within 10% of 1.85 m |
|---|---|---|---|---|---|---|---|---|---|
| After, m | 1.88 | 1.88 | 1.88 | 1.94 | 1.88 | 1.97 | 1.94 | 1.97 | 8/8 |

The maximum at 225 moves from 2.12 m (+14.6%) to 1.97 m (+6.5%), now on wind-up tick 2. On strike tick 3 the cell alone measures 1.81 m, 2.2% below the target. Each facing is at least as close to 1.85 m as on the base. Both arms used the same all-eight-facing blade-volume run after import, the same hit reference and the same reach-table metric (95th-percentile drawn reach from Rivet on each tick, maximum over cut ticks).

The paired stills use a clear patch of arena ground. Both scales show seed 20261109, simulation tick 415, three ticks after press, and the asserted p70 frame 22. At 32 px/m the gap between the jaws is visible against the street. At 64 px/m the opposite spike hangs alongside his hip and the front boot stays planted through the crouch.

The decision is under **n35 claw** in [the decision log](../../../decisions.md). The [provenance ledger](../../../../steam/ai-provenance/2026-12.jsonl) records both generated masters with their individual hashes, exact prompt references and shipped sheet hash. Both prompts, reference plates and raw outputs are archived in the lane masters under **source**. The [fitter](../../../../tools/melee/art/fit_claw_strike.py) rebuilds the sheet from the original p70 grid and those two masters.

To repeat the gate from this slot, import the selected sheet, then run the following for each arm. The gate uses the default 64 px/m arena. The photographic harness moves the same swing onto open ground so the railing cannot hide the hand.

```powershell
node tools/melee/blade_volume.mjs --weapons=hands --facings=0,45,90,135,180,225,270,315 --label=n35-claw-ship --out=build/n35/claw/ship
node tools/melee/reach_table.mjs --labels=../../../build/n35/claw/ship
node tools/melee/layer_split.mjs n35-claw-ship hands
```

The before label was `n35-claw-base` with output under build/n35/claw/base. The masters folder contains both drawn-tick JSON files, the layer splits and the paired table under **measurements**.

The 18-second 1080p60 gauntlet comparison uses native 32 px/m crops, seed 7, wheel controls and pick view. The ordinary bot's first take only showed strike cells outside the edit. For the delivered take, scripted input makes two opening swings, follows the bot down the street and steps southeast of nearby enemies to strike back toward 225. Both arms produced the same 1,080-frame camera/tick track, 43 observed strike-cell transitions and ten kill events, seven with the claw. Frame 819 (13.65 s, tick 786), frame 871 (14.52 s, tick 832) and frame 1044 (17.40 s, tick 993) show the 225 strike on a claw kill. The timing feels the same. In the revised attack Rivet dips and the jaws emerge to the left of the cop at collar height; the old spike and rear boot swing conspicuously wide. The opening swipe gives the clearest look at the open hand. In a crowd the pose lasts only a few frames.

Media in **C:/Users/kazda/kiro/gtai-masters/n35/claw/**, before on the left in each comparison:

| File | Contents |
|---|---|
| claw-225-32ppm.png | Native gameplay-scale strike |
| claw-225-64ppm.png | Same tick and camera pitch at double zoom |
| claw-gauntlet-32ppm.mp4 | H.264, 1920 x 1080, 60 fps, 1080 frames |
| frames.json | Viewing order, timestamps and SHA-256 for all three files |

All four delivered still captures and both film captures exited successfully. Godot reported resource leaks on shutdown in both arms. Each requested picture and the encoded movie was opened for review; the raw AVIs were deleted. A rejected base-photo run initially tried to import a Git LFS pointer. It was repeated with the hydrated, hash-verified base sheet.

## Engineering checks

The changed GUT suite passed 150 tests with zero failures and zero skips. The full commit hook passed all 19 lint checks over 2,600 GDScript files. The imported texture matches the final source file. Each generated source has its own ledger line and hash; the shared shipping SHA-256 is 8491ff23166b9eb1d73ca77f201a408c5ba06befd018c4eeacc6c513db88bb23.

No gameplay, balance, quest, native, digest or import-setting changes. No feature flag. Scenario and mutation runs do not apply to this art-only game change. There are no director dependencies or owner calls.

Baseline commit 27a063743. Art, fitter, provenance and decision commit 7bf5a8e7b. Elapsed time approximately 30 minutes.
