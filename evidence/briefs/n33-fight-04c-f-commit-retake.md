# n33 fight 04c-f: commit 04c-e, then the gun kick take a player can read (one take, read its frames)

You are a builder in the RTAI game repo (Godot 4.7). Read `AGENTS.md`. **Unattended: never ask, decide and go on.**
**Wall clock (`date`): part 1 committed by 07:58. No commit started after 08:20. END by 08:30** (report and END; never leave
a commit in the hook; the lane's final gate needs the Godot slot at 08:35). Never amend/rebase/stash/reset/`add -A`/`commit -a`;
never skip the hook. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time
(Godot only through the repo tools / runGodot). Fix lint and format findings in your own edit and go on.

Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04c`, branch `n33-fight-04c` (head `f1c552d15`). Never touch another worktree
(the lane tree `n23-street` is in use by another builder: do not read-modify it).

## Part 1 (10 min): commit the staged 04c-e
Staged, not committed: `project/features/characters/rivet_lean.gd`, `project/tests/unit/test_rivet_kick.gd`,
`evidence/n33-fight/04-moves/04c.md` (`RivetLean.REST_MAX = 9`, heavy guns full 5 -> 2 ticks; hand cannon largest one-tick
drop 9.1 -> 2.7 px). The first hook run failed gdformat/gdlint because a python rewrite left CRLF endings; they were converted
to LF but lint was not re-run. Do: check LF (`file` / `git diff --cached --stat`), run `gdformat --check` + `gdlint` on the two
.gd (or `node tools/lint/lint.mjs`), fix, `node tools/tests/run_unit.mjs --select=test_rivet_kick,test_rivet_lean`, then
`git commit -m "n33 fight 04c-e: the gun kick eases out by tick 9 (no pop back)" -- evidence/n33-fight/04-moves/04c.md project/features/characters/rivet_lean.gd project/tests/unit/test_rivet_kick.gd`.
If the hook names `kill_reel_*.break.test.mjs`, the class cache is stale: `"$GODOT_BIN" --headless --path project --import`, commit again.

## Part 2: the take (the previous film was NOT evidence: read why)
`gtai-masters/n33/fight/04-moves/gun_kick_32_before_after.mp4` failed: 1920x540 (two 960x540 halves), half of its hand-cannon
part was the pick-card screen and a ghost form, and the fixed crop lost Rivet. Re-make it:
- `tools/fight_n33/gauntlet_take.mjs --gun=<pistol|hand_cannon> --seed=1` (see `04c.md` lines 100-148 for the exact command form;
  absolute `--scratch`/`--out` paths), before = `GTAI_TAKE_NO_SNAP=1`, after = default, same seed and ticks.
- Window: wave 1 with shots and **no pick cards**: start after the gun grant and the first shots (~tick 300), end before the
  first wave end (find the wave-1 end tick in the take log; cards open there). 8-12 s per gun.
- Frame: the camera follows Rivet, so crop the **centre 960x1080** of each 1920x1080 frame (native 32 px/m, no scaling); before
  left | after right = **1920x1080**, 60 fps, pistol part then hand cannon part, 16-30 s total. A thin label strip
  ("before" / "after", gun name) is fine. Check with `ffprobe` (size, fps, duration). Delete the raw .avi after encoding.
- **Read the frames**: extract 6 stills at shot ticks (the take log prints shot counts; use the shot frames) for each gun, look
  at them, and confirm Rivet is in both halves and the after half shows the lean back on a shot. Write one honest sentence:
  what a player now feels differently (or that it does not read at 32, if so).
- Output: `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/gun_kick_32_before_after.mp4` (overwrite) + a contact sheet
  `gun_kick_32_sheet.jpg` beside it. A 04c-f section in `04c.md` (command, window ticks, ffprobe line, the sentence), commit by path.

Owned: `project/features/characters/rivet_lean.gd`, `project/tests/unit/test_rivet_kick.gd`, `evidence/n33-fight/04-moves/**`,
`tools/fight_n33/gauntlet_take*.mjs`, `project/dev/fight_n33/gauntlet_take.gd` (only if the crop needs a flag: add a test), `build/n33/04c-f/**`, the two masters files above.
Anything else: stop and write a NEED in your report. No mutate.

## Report: commits, ffprobe line, window ticks, the sentence, what you could not do. END.
