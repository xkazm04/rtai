# n33 fight 02c: look, measure and commit the one-blade swoosh (item 2)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **60 minutes** from your start: report and END. **Commit the code by minute 35** (after the look),
the table by minute 50. Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0 (minutes 0-8): your own worktree (never work in `C:\Users\kazda\kiro\gtai-wt\n23-street`)
1. `git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-02c C:/Users/kazda/kiro/gtai-wt/n33f-02c n33-fight`
2. `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-02c --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
   (copy `project/.godot` from the donor if wt_init does not), then one Godot `--import` through the repo tools.
3. Copy from `n23-street`'s WORKING TREE into yours (same relative paths): `project/features/player/rivet_swipe_view.gd`,
   `project/tests/unit/test_rivet_swipe_reach.gd` (+`.uid`), `project/tests/unit/test_melee_sweep.gd`.
   (Do not copy anything else: other uncommitted files there belong to other builders.)
   An older scratch worktree with the same 4 files, `C:\Users\kazda\AppData\Local\Temp\gtai-02b-render`, was made by
   your predecessor: when you are done, `git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree remove --force
   C:/Users/kazda/AppData/Local/Temp/gtai-02b-render` (it is this lane's, nobody else uses it).

## What the code does (02b, opus, 62 min, never looked at or measured)
`rivet_swipe_view.gd` (179 lines): the radial cream stroke (02a; it drew a SECOND ~2.7 m blade beside the ~1 m katana
he holds, a scythe) is REMOVED. New `smear_band()`: an arc band over the swing's last angles, outer edge `radius_m()` =
hit reach + 0.45 body, inner 0.9 m (`IN_M`) at the lead tapering to 0.3 m (`MIN_BAND_M`), alpha 1.0 -> 0.12 (`TAIL_A`),
ink on the outer arc only; `smears()` draws in all 8 facings; `--plasma-wide` keeps its fan
(`test_plasma_wide.gd:43` untouched). 26/26 unit tests green in the scratch worktree.

## Acceptance (run, quote, LOOK)
1. **LOOK before commit**: a still strip of the katana at facings 0/45/90/135/315 at 64 px/m (as
   `evidence/n33-fight/02-reach/look_katana_0_45_90.png` was made: the blade_volume run's frames +
   `tools/melee/look_frames.py`). Bar: exactly ONE blade per Rivet (the one he holds), the swoosh an arc band beyond
   its tip that touches the tip, no straight radial line. Save `evidence/n33-fight/02-reach/look_02c_katana.png`; say in
   one sentence what a player sees. If it fails the bar, fix `rivet_swipe_view.gd` (within its 200-line budget) and look again.
2. Rig-metric table for **all five** melee weapons, 8 facings, label `n33-02c`:
   `node tools/melee/blade_volume.mjs --facings=0,45,90,135,180,225,270,315 --weapons=katana,electro_baton,plasma_sword,chainsaw,hands --label=n33-02c`
   then `node tools/melee/reach_table.mjs --labels=n33-02c`. Targets (hit reach + body): katana 2.70,
   electro_baton 2.65, plasma_sword 2.65, chainsaw 2.10, hands 1.85. Bar **every weapon 8/8 within +-10 %**. Write
   `evidence/n33-fight/02-reach/after-02c.md` with the before beside it (n32 katana 1.82-3.38, 86 % spread, 3/8;
   02a stroke 8/8, 17 %; `evidence/n33-fight/02-reach/{lever1,after}.md`). A weapon that misses: name the facing and why.
   blade_volume takes `build/n31/godot.lock` inside YOUR worktree: fine. Hit reach and damage do NOT change.
3. `node tools/tests/run_unit.mjs --changed` green; `node tools/lint/lint.mjs` clean (fix lint and format findings in your own edit and go on).
4. ONE code commit on `n33-fight-02c` (project/ paths only, so the hook skips the tool tests):
   `git add <paths>` then `git commit -m "n33 fight 02c: one blade, its swoosh at hit reach in every facing" -- <paths>`,
   in the background with a log `build/n33/02c/commit.log`, polled. Then one `evidence/`-only commit (look + table).
5. `node tools/mutate/mutate.mjs --file=project/features/player/rivet_swipe_view.gd --max=20 --tests=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide`;
   quote killed/(killed+survived).

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Godot only through
  the repo tools, ONE Godot process at a time, close what you start (by PID, never by name). Windowed: `--position 0,1440`.
  `mem-budget: waiting` = machine full, wait. Do not run mutate while blade_volume runs.
- Typed GDScript, `Log` not `print`, files about 200 lines (hard 300), functions <= 40 lines, <= 5 params.

## Owned files (allowlist)
`project/features/player/rivet_swipe_view.gd` (+ a helper beside it with `.uid` if size needs it),
`project/features/player/melee_smear_view.gd`, `project/tests/unit/test_rivet_swipe_reach.gd`, `test_melee_sweep.gd`,
`test_plasma_wide.gd`, `evidence/n33-fight/02-reach/**`, `build/n33/02c/**` (your worktree). Forbidden:
`project/features/combat/**`, `project/dev/**`, `tools/**` (use, do not edit; a blocking tool bug: report),
Rivet's walk/run cells, `rivet_motion.json`, `project/features/souls/**`, anything in `n23-street`. Other path: stop, `NEED`.

## Report
Worktree + branch, commits, the five-weapon table, look sentence + still path, test + mutate results, what is left. END.
