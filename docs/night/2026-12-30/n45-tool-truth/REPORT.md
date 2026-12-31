# n45 tool-truth: report

Tools only: no switch, and nothing in a normal game changes.

## How it is now against before
- **`city_frames`** ended a good run with "FAIL ... unknown arg". It now ends with "ok", and a wrong flag is still named.
- **`krump_look`** played another fight for seed 2 when seed 1 ran before it. Now each seed is the same fight alone and in a row.
- **The kill lab** fired no gun at all, not only not the electro gun. Now it fires each of the three I tried, and names a gun it does not know.

## Expected, and whether it held
- That the verdict did not know the entry's own flags: **yes**. `boot.gd` warns about them, because the scene starts the game itself.
- That the seeds share dice: **no**. The boss remembers Rivet from the seed before (`RunMemory`, n43).
- That the electro gun's charge was the trouble: **no**. The weapon wheel starts with bare hands and puts the lab's gun away on the first tick.

## Earlier work found and used
- `servo_look`, `blow_lab` and others already clear `RunMemory` before each fight; `guns-all` already draws a bot's `--weapon` past the wheel.
- `same-fight` named the fault in `street_frames` and its mend.

## Landed
1. **Verdict:** `tools/lib/dev_verdict.mjs` excuses boot's line for flags the entry declares itself; `run.mjs` and the smoke use it. `chunk_cost` declares its flags now.
2. **Seeds:** 17 dev scripts clear the memory before each seed. `tools/dev/seed_memory.test.mjs` names a lab that does not.
3. **Kill lab:** `--sig-gun` is drawn again after the wheel (`brutality_hook.gd`, `GunplayHook.draw`). An unknown gun is one error line.
4. **Found by reading, and mended:**
   - A lab with its own flag of seeds took `--seed=6` and played its default. The front door now refuses it and names the right flag.
   - Six labs forgot the switches of the launch (`--n45=on`): `guard_film`, `guard_pose_film`, `yard_stills`, `halves_course`, `size_table`,
     `shotgun_tick_probe`. `tools/dev/launch_line.test.mjs` names a new one.
   - `street_frames` without a window always opened the pick cards; now only with `--pick-view`.
   - `car_table --case=<state>` was read by nobody; it takes one state now.

Taken back: the same edit in `yard_film` and `yard_frame_probe`, which refuse unknown flags themselves.

## See it
`node tools/dev/run.mjs arena --fixed-fps=60 --quit-after=420 --arena=city --sig-lab --sig-gun=electro_gun --sig-solo=start:-10,0 --rigs --seed=1 --telemetry=<abs .json>`
and look for `signature_kills`.

## Measured (no window, on the shared computer; no times are claimed)
| | before | after |
|---|---|---|
| `krump_look` seed 2, alone against after seed 1, 1300 ticks | other hashes from tick 0 | the whole row the same |
| the same for seed 3 (after 1 and 2), 1300 ticks | not run | the same |
| the same for seed 2, 5000 ticks | not run | the same |
| kill lab, electro gun, seed 1, 420 frames | 0 wounds, 0 deaths | 1 signature death (shock) |
| kill lab, pistol and gatling, the same | not run | 1 each (snap, shred) |
| `city_frames --drive=foot`, 4 s | FAIL (from wanted-sign's report) | ok, with boot's three warnings in the log |

## Checks
- **Red before:** the tests for the verdict, the seeds, `--seed` and the launch line were each run on the old code and failed. The kill lab's test holds the
  old case inside it (no draw: 0 shots). `street_frames` and `--case` have no test of their own; each was run once.
- **Lint:** all 24 checks pass in the commit hook, with small accepted debt lines for the labs. One inherited rise (`prop_occlusion.gd`) is not mine.
- **Unit:** the ten files beside the change with `test_crowd_readback`, 62 passed, 0 failed.
- **After taking `int-n45` in at 04:01** (clean; `survival/look_probe`, merged tonight, needed the line too and has it): the same ten unit files,
  `brutality_kills` and the Node tests of the front door ran again and pass.
- **Scenarios:** `brutality_kills` passes, before and after that merge, the only one run. The full suites were not run, as told.

## Written outside my own folders
`project/features/combat/kills/` (`brutality_hook.gd`, `kill_lab_turn.gd`) and `combat/weapons/gunplay_hook.gd`, read only with `--sig-gun`, `--sig-lab` or
`--weapon`; the labs in `project/dev/`; `tools/dev`, `tools/lib`, `tools/night/smoke*`; `docs/decisions.md`; `tools/debt/accepted.jsonl`.

## Read and not mended
- `--position` is accepted and not used, the window's place is fixed in the code: `ghost_n31_beats.gd:7`, `ghost_n31_dent_beats.gd`, `ghost_n31_kerf_beats.gd`,
  `ghost_n31_ohm_beats.gd`, `kerf_relock.gd:9`, `ghost_deploy_film.gd:4`, `ghost_deploy_take.gd`. Harmless; removing it could break an old command.
- `project/dev/fight_n33/matrix/react_matrix.gd:2` tells one to pass `--game-flags`, which only the Node tool of that name takes.
- `project/dev/car_manners/swing_lab.gd:3` speaks of `--lab-from`, which does not exist.

## Found, not mine
- **Counts to read with care:** any count of several seeds in one engine that reached a boss, made with one of the 17 scripts before tonight, holds a boss who had
  learned from the seed before. Off and on in the same order stay a fair pair only as long as both fights run alike.
- `street_ab --play --headless` now measures without the cards, so its numbers do not compare with older ones made that way.

## For the owner
Nothing to decide.

## Still weak
- The front door accepts every registry row for every entry. Whether an entry uses it, it cannot tell; only `--seed` is caught.
- The seeds were played in a row only for `krump_look`. The other 16 have the same line, and were not run twice.
- Five of the six labs that forgot the launch line only parse; `shotgun_tick_probe` was run once.
- **No takes:** the brief asked for runs without a window, so there is no pair of pictures and no `frames.json`. Nobody has seen the lab's kill on film.
