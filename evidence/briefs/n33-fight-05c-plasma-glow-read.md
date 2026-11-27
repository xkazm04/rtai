# n33 fight 05c: the wide plasma swing reads at 32 px/m and keeps the blade's glow (item 5)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only; hook up to 12 min, wait; `index.lock`: wait 30 s; never END with
a commit in the hook). Never amend/rebase/stash/reset/`add -A`. Never stage `JOURNAL.md`, `REPORT.md`, `evidence/briefs/**`.
Where: the director names the worktree at launch (05b is on `n33-fight`).

## Where 05b left it (read `evidence/n33-fight/05-plasma/05b.md` and its mutation.json)
Under `--plasma-wide` the fan is now a thin amber crescent with an ink rim over +-102 deg in 8/8 facings, 10 visible
ticks. Director's look at the film `gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32.mp4` (frames 5.70, 5.80 s):
(1) with the flag ON the held blade draws PALE CREAM where the off arm's blade glows amber: the halo change in
`rivet_swipe.gd` lost the plasma glow; (2) on the same tick the on arm's crescent is a short arc while the off arm's
cream swoosh is a big half-circle: at 32 px/m the new swing reads smaller than the old. Mutate 5/15 (the rim, taper and
fade are not pinned).

## Do (view only, only under the flag)
1. Cause first (5 min, write it in `05c.md`): why the blade goes pale under the flag (`rivet_swipe.gd` halo lines);
   restore the amber glow on the blade at least as strong as the off arm's (measure: amber px on the blade at the
   contact tick, off vs on, 32 px/m).
2. The crescent's read at 32 px/m: per swing, frames visible and on-screen arc length in px; bars >= 6 frames and >= 80
   px (the katana's bars), still a crescent (band <= 25 % of the blade, ink rim). Lever: trail cap / fade / band.
3. Pin the 05b survivors: tests for the rim, the taper and the fade (`test_melee_smear*.gd`/`test_plasma*.gd`); mutate
   `melee_smear_view.gd --max=15 --lines=<05b's changed lines> --tests=<yours>`: bar >= 60 %.
4. Re-take the same window (`05b.md` "Paired gauntlet take": seed 1, `GTAI_TAKE_PLASMA=1`, off | on) to
   `gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32.mp4` (replace), 15 s, ffprobe, delete raw .avi; Read the
   contact frames yourself; one honest sentence: does the on arm read as a bigger, cleaner swing than the off arm?
   Write the on/off evidence for the owner in `05c.md`. Do NOT flip the default.

## Owned: `project/features/player/melee_smear_view.gd`, `project/features/characters/rivet_swipe.gd` (plasma halo lines),
`project/dev/fight_n33/**`, `project/tests/unit/test_melee_smear*.gd`, `test_plasma*.gd` (+ `.uid`),
`evidence/n33-fight/05-plasma/05c*`, `build/n33/05c/**`, `gtai-masters/n33/fight/05-plasma/**`. Forbidden: sim files
(`melee_weapons.json`, `melee_sweep.gd`, `melee_hit.gd`), `docs/decisions.md`. Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, repo tools only; windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in
your own edit and go on.

## Report: cause, glow numbers off|on, the crescent frames/length table, mutate, film path + duration, look sentence. END.
