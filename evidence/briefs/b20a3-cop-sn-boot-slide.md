# Brief b20a3 (foes n33, item 3): the patrol cop's S/N boot slide, read on drawn boots

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 40 minutes after launch: report and END; commit by 35 minutes in
(pathspec commit `git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a hook can take 12 min, so start the commit early). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of yours at
a time (Astra holds the lane's other slot). An Astra builder edits code in this tree: never stage or revert its files.

## Where it stands

Read `evidence/n33/foes/item3/cop_sn_film.md` (b20a2). The films `gtai-masters/n33/foes/cop_sn_walk{32,64}.mp4` keep the
cop in frame (the camera follows it; per-frame canvas shift in `build/n33/sn/<arm>_<dir>_<ppm>.cam.json`). Three slide
numbers disagree: n32's probe reads the registered sole at 5.5 / 5.3 px (32 px/m, S / N), the film's sole dots read <= 2 px,
and the DRAWN boot was never read. The bar (owner-facing, brief item 3): drawn boot slide <= 4 px per stance at 32 px/m.

## Do

1. Re-make only the AFTER takes without dots: `node tools/art/cast_sn_film.mjs <repo root> after <32|64> <down|up> <ticks>
   none --out=build/n33/sn3` (read the header; same ticks as b20a2; 4 takes; one Godot at a time). Keep the avi only until
   you have extracted what you need, then delete it (disk).
2. Track the drawn boots: per frame, in ground space (screen px minus the cam log's canvas shift), find the cop's two boot
   blobs (the lowest dark pixels of the cop sprite, left and right of its centre column; check your crop on 3 frames by
   writing a 4x crop png and Reading it yourself). A stance = the run of frames in which one boot's ground position moves
   least (the support boot). Slide per stance = that boot's ground travel along the walk axis from stance start to stance
   end. Report 6 stances each for S and N at 32 px/m and at 64 px/m (the 64 reading / 2 should agree with the 32 within
   1 px; if it does not, say which you trust and why).
3. Reconcile: say in two sentences why the registered-sole numbers (5.5 probe, <= 2 film dots) differ from the drawn one.
4. Write the script as `tools/art/cast_sn_bootslide.py` (header: usage) and the table + reconciliation as a new section
   "b20a3 drawn boot slide" at the end of `evidence/n33/foes/item3/cop_sn_film.md`, with PASS/MISS against <= 4 px and one
   honest sentence: does a player see the cop's boots slide when it walks toward or away from the camera at 32 px/m.
   Put 2 crops (4x, a mid-stance boot at 64 px/m, S and N) under `evidence/n33/foes/item3/`. Commit those paths.

## Owned files

`tools/art/cast_sn_bootslide.py`, `evidence/n33/foes/item3/**`, `build/**`. Forbidden: everything else (project code and
data, `docs/decisions.md`, JOURNAL, REPORT, masters frames.json, other worktrees). Any other path: stop and report a NEED.
No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commit, the 4 takes' paths, the slide table (S/N x 32/64, per stance), PASS/MISS, the reconciliation, the
sentence, what you could not do. END.
