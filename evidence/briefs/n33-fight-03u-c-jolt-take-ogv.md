# n33 fight 03u-c: the robot jolt take (through an .ogv movie) and the blow class from the weapon (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: YOUR cwd `C:/Users/kazda/kiro/gtai-wt/n23-street`
(the lane tree; do not touch any other worktree). It is on branch `n33-fight-03x` (03x-a's work, which the director folds
into `n33-fight`): STAY on it. **Step 0 (by +10): `git merge --no-ff n33-fight-03u`** (03u-a/b: `MachineJolt`, the
class fix, the take tool; everything behind `--machine-jolt`, off). Conflicts: `tools/debt/baseline.json` -> `node
tools/debt/merge_baseline.mjs`, commit, then `node tools/debt/debt.mjs --update`; any other conflict: keep both sides'
intent, say how. Then `"$GODOT_BIN" --headless --path project --import` once, `node tools/tests/run_unit.mjs --changed`
green, commit the merge. Read `evidence/n33-fight/03-matrix/03u-b.md` from the merged tree. Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop 50 minutes from your start; commit each part as its checks pass
(pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes up to 12 min, wait; never END
with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook; when the hook fails
on `tools/film/kill_reel_*.break.test.mjs` run `"$GODOT_BIN" --headless --path project --import` and commit again). Fix
lint and format findings in your own edit and go on. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours
at a time. `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

Read first: `evidence/n33-fight/03-matrix/03u-b.md` (what the last call found: the class thresholds were in nail units;
five weapons still mis-classed by hp alone; seed 38 wave 8 AVIs are 3.45 GB and ffmpeg reads only 5823 frames;
`--mjpeg-quality` has no effect in 4.7.2).

## 1. The movie through .ogv (first, 10 min)
Godot 4.5+ ships an Ogg Theora movie writer (`--write-movie <file>.ogv`; quality setting
`editor/movie_writer/video_quality` or similar: read the 4.7 docs/class reference in the binary with `--doctool` into a
temp dir if needed). Probe: 120 frames of the gauntlet at 1920x1080 to `.ogv`; check ffprobe reads it, its size per
frame and a frame's look (no smear on Rivet at 32 px/m). If it works: `gauntlet_take.mjs` writes `.ogv` by default for
`--frames` > 4000 (or a `--movie=ogv|avi` option; test in `gauntlet_take.test.mjs`), and REMOVE the ineffective
`--mjpeg-quality` option and the big-AVI cut path (or keep the cut path only if it is fixed with the byte skip and a
tick map: your call, say which). If `.ogv` does not work: the take uses `GTAI_TAKE_TRACK`'s tick log and the byte-skip
cut, fixed and tested. COMMIT the tool.

## 2. The take (the point of this call)
Seed 38, wave 8 (03u-a's: machine pistol vs robot thugs, `--from=6745 --frames=7700 --target-wave=8`), off | on
(`--game-flags=--machine-jolt`), real gauntlet play, `--pick-view`, wheel controls, the bot, 32 px/m, tilt 70, 1080p60,
`--scratch=<dir under build/n33/03u-c/>`. Use the tick log to cut 15-25 s where Rivet hits robots. Halves 2x side by
side (off left, on right) -> `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/machine_jolt_off_on.mp4` (replace
the placeholder); ffprobe; delete raw movie files. Extract a frame sheet around 2 robot hits (contact -2, 0, +2, +6,
+12, each half) to `evidence/n33-fight/03-matrix/03u-c_frames.png` and READ it: one drawing kept? lean visible? top of
card travel in px at 32 px/m (bar >= 6)? back by +15? One honest player sentence. Also a 64 px/m still if the tool takes
`--ppm=64` (else say so).

## 3. The blow class from the weapon (if time is left; code only, no Godot beyond tests)
Five weapons are mis-classed by hp (plasma rifle 1.5 = katana cut; rocket / plasma sword / katana finisher all 3.0).
Find a path that ALREADY carries the weapon id or its `hit_class` (`weapons.json` has it per weapon) to the robot card
or to something the card can read (the `struck`/`wounded` signals, `ReactLink`, `FightAreas.land`'s spec, the Fighter's
last hit); use it, hp stays the fallback. If the only path is a new field set in `project/features/combat/combat_arena.gd`
`damage()` (not in your allowlist), do NOT edit it: write the exact patch in `evidence/n33-fight/03-matrix/03u-c.patch`
and a `NEED director` line in `03u-c.md`. Tests pin each weapon's class. COMMIT.

Write `evidence/n33-fight/03-matrix/03u-c.md` (the movie format result, the take, frames read, px, the player sentence,
the class path). COMMIT the evidence.

## Owned files (allowlist)
The merge itself, `tools/debt/baseline.json` (tool only), `tools/fight_n33/gauntlet_take.mjs` + `.test.mjs`, `project/features/combat/react/machine_jolt.gd`,
`project/features/characters/cast_far_card.gd` (the class read only), `project/tests/unit/test_machine_jolt.gd`,
`evidence/n33-fight/03-matrix/03u-c*`, `build/n33/03u-c/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: `combat_arena.gd` (patch file only), `features/combat/ai/**`, `squad/**`, every `foe_*_card_view.gd`,
`project/dev/gauntlet/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md`, the `--machine-jolt` default, JOURNAL/
REPORT/briefs. Any other path: stop and report a NEED.
Report: commits, the movie format result, the film path + ffprobe, frames read and px, the player sentence, the class
path, what you could not do. END.
