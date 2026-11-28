# n33 fight 02d: the swoosh rides the drawn blade (item 2)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **60 minutes** from
your start: report and END. **Cause by minute 12, the code committed by minute 40** (after the look), table by 55.
Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0: your own worktree, continuing 02c's branch
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add C:/Users/kazda/kiro/gtai-wt/n33f-02d n33-fight-02c`
is NOT allowed (02c's worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c` still holds that branch): work IN
`C:/Users/kazda/kiro/gtai-wt/n33f-02c` on branch `n33-fight-02c` (its `.godot`, DLLs and build are ready; nobody else
uses it). Commit there.

## Where it stands (02c, commits `6be0cb940` code, `5ec955831` look + table)
`project/features/player/rivet_swipe_view.gd` draws an arc band ("swoosh") at hit reach + body over the swing's last
sim angles (`_angles` from `rig.face_to + _sweep(rig)`), the old radial stroke removed. Reach table (rig p95, 8
facings, `evidence/n33-fight/02-reach/after-02c.md`): katana 8/8 (1 % spread), chainsaw 8/8, electro_baton 7/8 (225:
+15 %), plasma_sword 7/8 (225: +12 %), hands 4/8 (135/180/225/270 run long, up to +39 %).
**The director's look at `evidence/n33-fight/02-reach/look_02c_katana.png` (fails):** the cream swoosh is a detached
wedge far from the sword: at facing 0 the blade points right and the wedge sits below-left; at 45 the same; at 90 it
is beside the blade, not on its path. A player sees a pale cone flying off somewhere the sword is not. Cause (02c's
guess, verify): the sim swing angle (`_sweep(rig)`, from `strike_t`) is not the angle of the BAKED blade in the strike
cell drawn on that frame, and the band starts at reach (gap to the blade tip).

## Goal and bars
1. Cause by minute 12 (`evidence/n33-fight/02-reach/02d-cause.md`): per facing 0/45/90, for 6 ticks of one katana
   swing, the drawn blade's angle (from the strike cell actually shown: its frame and the blade tip anchor if the
   cells carry one, else measured on the frame) vs the angle the swoosh uses. Numbers in a small table.
2. Fix (your call, smallest lever, `DECISION` line in the cause file): the swoosh's angles come from the DRAWN blade
   (the cell's blade angle per frame, e.g. a per-strike-frame angle table derived from the cells, or sample the tip
   anchor), the band's inner edge starts at the blade's tip (or overlaps the blade's outer third) so it is ONE shape
   with the sword, the leading end rounded (no straight cut edge). It trails behind the blade along its path.
3. **LOOK before commit**: re-make the katana strip (facings 0/45/90/135/315, 64 px/m, two ticks of the swing each:
   mid and late), the same way 02c did (`tools/melee/blade_volume.mjs` frames + `tools/melee/look_frames.py`) to
   `evidence/n33-fight/02-reach/look_02d_katana.png`. **Bar: in every tile the swoosh touches the blade and lies on
   the side the blade came from**; no gap between tip and band. Say in one sentence what a player sees. Fails: fix and look again.
4. Re-run the five-weapon table (`node tools/melee/blade_volume.mjs --facings=0,45,90,135,180,225,270,315
   --weapons=katana,electro_baton,plasma_sword,chainsaw,hands --label=n33-02d` then
   `node tools/melee/reach_table.mjs --labels=n33-02d`): katana and chainsaw stay 8/8 within +-10 %; for the long
   facings of hands/baton/plasma name the cause (which drawn part runs long: the baked weapon or claw cell, or the
   swoosh) in `after-02d.md`; fix the swoosh's share, list the cell share as the next step.
5. `node tools/tests/run_unit.mjs --select=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide` green, a test
   that pins the band touching the blade angle; `node tools/lint/lint.mjs` clean (fix lint and format findings in your
   own edit and go on). Commit code (`git add <paths>`; `git commit -m "n33 fight 02d: ..." -- <paths>`, background
   with a log `build/n33/02d/commit.log`, polled), then evidence. Then
   `node tools/mutate/mutate.mjs --file=project/features/player/rivet_swipe_view.gd --max=20 --tests=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide`
   (02c: 6/19; survivors at lines 109 and 175: pin them). Quote killed/(killed+survived).

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Godot only
  through the repo tools, ONE Godot process at a time, close what you start (by PID, never by name). Windowed:
  `--position 0,1440`. `mem-budget: waiting` = machine full, wait. No mutate while blade_volume runs.
- Typed GDScript, `Log` not `print`, files about 200 lines (hard 300), functions <= 40 lines, <= 5 params.

## Owned files (allowlist)
`project/features/player/rivet_swipe_view.gd` (+ a helper beside it with `.uid`), `project/features/player/melee_smear_view.gd`,
`project/features/player/rivet_strike.gd` (read; a per-octant blade angle table may live beside it as a new file),
`project/tests/unit/test_rivet_swipe_reach.gd`, `test_melee_sweep.gd`, `test_plasma_wide.gd`,
`evidence/n33-fight/02-reach/**`, `build/n33/02d/**`. Forbidden: `project/features/combat/**`, `project/dev/**`,
`tools/**` (use, do not edit), Rivet's walk/run cells, `rivet_motion.json`, `project/features/souls/**`,
`project/features/characters/**` (another builder), anything in `n23-street`. Other path: stop, `NEED`.

## Report
Commits, the cause table, look sentence + still path, five-weapon table, tests + mutate score, what is left. END.
