# Prologue probe retries on seeds 2 and 7

The cast probe silently selected the dialogue-skipping pilot. Both seeds first diverged from the cadence pilot at tick **60**, during the opening dialogue. The corrected probe reaches the end card on all eight seeds. Every finish tick and full result hash matches the independent pilot.

## L1. First different input

Measured on `int-n35` at `820fa296e`. At that revision, line 41 of `project/dev/cast/cast_prologue_tracks.gd` supplied `skipper` whenever the caller omitted `--bot`. The cadence scenario supplies just the seed on the default yard and installs the pilot itself. Both constructors select the historical pistol cadence. See `project/tests/scenarios/scenario_prologue_pilot.gd:38`, `project/tests/scenarios/scenario_prologue_pilot.gd:59` and `project/dev/bots/prologue_bot.gd:19`.

On each seed, packed input, post-step state hash and current subtitle matched for every tick from 0 through 59. At tick 60, the first even tick at least a second after the line opened, the skipper pressed Interact (button mask 16, packed input 1081472). The standard pilot sent neutral input (mask 0, packed 32896). The skipper advanced to `draft_mulroney_radio` while the standard pilot still displayed `b1_l01_warden_three_down`. The recorded traces reproduced the uninstrumented tracks byte for byte and the uninstrumented pilot result hashes. See `project/dev/bots/prologue_bot.gd:11`, `project/dev/bots/prologue_bot.gd:27`, `project/boot/prologue/prologue_encounter.gd:75` and `evidence/n35/loop/first-divergence.json`.

| Seed | Original default probe | Standard pilot | Corrected default probe |
|---|---|---|---|
| 2 | 18,000 ticks, 30 Mulroneys, no end card | 8,365 ticks, zero deaths | 8,365 ticks, one Mulroney |
| 7 | 18,000 ticks, 30 Mulroneys, no end card | 9,916 ticks, zero deaths | 9,916 ticks, one Mulroney |

The original log printed the last zero-based arena tick, 17,999. The table counts completed simulation steps.

## L2. Probe fix and parity

The probe now lets the prologue scene attach its usual bot once. Skipping dialogue takes an explicit `--bot=skipper`. Each track records whether the run ended and the SHA-256 of the same sorted result JSON used by the cadence scenario. An unfinished run preserves its diagnostic tracks, the batch attempts the remaining seeds, and the command exits nonzero. The regression exercises both modes through the capture entry point. See `project/dev/cast/cast_prologue_tracks.gd:40` and `project/tests/integration/test_cast_prologue_tracks.gd`.

The eight finish ticks in seed order were **8,915 / 8,365 / 8,619 / 11,613 / 10,411 / 10,618 / 9,916 / 13,037**. Every corrected track contained the warden and one Mulroney who died. The cadence scenario covers five seeds across five yard dressings. All 25 reached the end card and passed their existing pins. Seed 2 is outside that matrix, so the selectable yard pilot supplied its reference. Seed 7 retained SHA-256 `19b276925cd0708be9d741a3497adced1fd4e06447067467c279a4c5c9f117b6`. The paired hashes and the 25 scenario rows are in `evidence/n35/loop/pilot-parity.json`.

## L3. What a player can encounter

Both skippers first died at tick 3,312 with the pistol still on the ground. Across all their deaths they fired zero shots. At tick 3,371 the death checkpoint restored Rivet and rebuilt the squad. The new formation clears the previous members before spawning replacements. Seed 2 had 30 deaths, the last still awaiting its restart at the cap. Seed 7 had 29 deaths and 29 restarts. Each therefore showed 30 distinct Mulroneys including the original. See `project/boot/prologue/prologue_encounter.gd:50`, `project/boot/prologue/prologue_encounter.gd:157`, `project/boot/prologue/prologue_battle.gd:49` and `project/boot/prologue/prologue_formation.gd:41`.

A player can see the same repeated entrance by dying on the way to the pistol on each attempt. On a retry the pistol is already on the ground during the squad dialogue, but the pilot waits for the ranged phase before moving toward it. A headless control preserved each skipper's inputs through the first death, then used only the normal movement axes to walk toward the pistol during that dialogue. Both picked it up at tick 3,873. Seed 2 finished at 6,233 and seed 7 at 5,383, each with a single death. This demonstrates a way out of the same checkpoint using player controls. See `project/boot/prologue/prologue_battle.gd:51`, `project/dev/bots/prologue_bot.gd:113` and `evidence/n35/loop/first-divergence.json`.

## Reproduction

Use an absolute, writable output directory. The first command reproduces the original pilot choice on the corrected branch and returns exit 1 for the two capped runs.

```powershell
$out = (New-Item -Force -ItemType Directory build/loop).FullName
node tools/dev/run.mjs res://dev/cast/cast_prologue_tracks.tscn --bot=skipper --seeds=2,7 "--out=$out/before"
node tools/dev/run.mjs res://dev/prologue_yard/yard_pilot_rows.tscn --dressings=arched_line --seeds=1,2,3,4,5,6,7,8 "--out=$out/pilot.json"
node tools/dev/run.mjs res://dev/cast/cast_prologue_tracks.tscn --seeds=1,2,3,4,5,6,7,8 "--out=$out/after"
node tools/tests/run_scenarios.mjs --only=prologue_pilot
```

## Checks and integration notes

- The dot-clip selector found an eligible four-second window for each of the two subjects on every corrected seed, including both runs J3 had excluded.
- The focused GUT run passed both regressions, including a batch in which explicit skipper seed 7 expired and seed 1 still wrote a completed track. The full-worktree lint passed all 20 checks. The change uses the existing bot option and required no gameplay or pin edits.
- The final `node tools/tests/run_unit.mjs --changed` selected the full suite. It reported 5,113 passed, zero failed and two skipped. The driving-radio action test passed on its isolated rerun and was marked flaky.
- Mutation testing on committed pilot-selection and exit-status lines 40–43 and 81 killed **7/(7+0)** planted faults, with zero timeouts or invalid mutations. See `evidence/n35/loop/mutation.json`.
- NEED director — `tools/gate/staged_tree.mjs:21` drops PNGs from the pre-commit snapshot, while `tools/enemy/sources.mjs:18` now reads the sprite filenames. Preserve the staged sprite filenames for that register check. An unrelated untracked root frames manifest triggered the snapshot and a false missing-sheets failure. A command-local Git exclude for that manifest let the normal hook use the complete worktree and pass. The manifest stayed in place.

Work took approximately 24 minutes. All play measurements were headless, including the movement control on the failed checkpoint.
