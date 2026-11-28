# n33 fight 05c-b: the plasma crescent leaves the blade tip; pins; take (item 5)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`. **Unattended: never ask, decide and
go on.** Hard stop **45 minutes** from your start: report and END. Commit each part as its checks pass (pathspec only,
log `build/n33/05c-b/commit.log`; the hook takes up to 12 min, wait; never END with a commit in the hook). Never
amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Where: worktree `C:/Users/kazda/kiro/gtai-wt/n33f-03i`, branch `n33-fight-05c` (05c-a glow `39c550a74`, cause
`22b5be25e`). ONE Godot at a time.

## Cause (read all): `evidence/n33-fight/05-plasma/05c-b-cause.md`
`_plasma_band` (`melee_smear_view.gd:213-220`) builds the crescent about Rivet's ground pivot at radius `_len * 1.35`
and ignores `_grip` (`_band` :228-237 adds it; 05b lost it): the arc lies on the floor beyond the tip
(`05c/glow_64_on_f2_t10.png`).

## Do (view only, under `--plasma-wide` only; the flag stays OFF)
1. (by +15) `_plasma_band`: add `_grip`, outer radius `_len` (inner relative to it); `fan()` untouched (angles
   -102..+102, 150 deg cap, taper, fade). Move `test_melee_smear_plasma.gd:61` and the bearing asserts :96-105 to the
   grip; update `project/dev/fight_n33/moves/move_shape.gd:64` (`hi = 1.35`, pivot centre) to match. `tests/load_all.gd`
   0 failed. A 64 px/m still at the same frame as `05c/glow_64_on_f2_t10.png` (facing 2, t10) and facings 0/5; Read
   them: the amber head touches the blade tip and the arc follows the tip's path. Commit.
2. (by +25) Pins: mutate `melee_smear_view.gd` scored 5/15 in 05b (survivors: ink rim, taper, fade). Add tests that
   pin them; `node tools/mutate/mutate.mjs --file=project/features/player/melee_smear_view.gd --max=15 --tests=test_melee_smear_plasma`;
   bar >= 60 %. Commit.
3. (by +40) Take: the 05b take re-made (as 05b did: seed 1, granted plasma sword, off | on same ticks; see
   `05b.md` / `project/dev/fight_n33/plasma/plasma_take.gd`) to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32_05c.mp4`, 15-25 s, ffprobe, delete raw
   .avi. Extract 4 frames around one swing per arm and Read them: does the on arm now read as a clean cut that leaves
   the glowing blade, as strong as the off arm's swoosh? One honest sentence + the DECISION line in `05c.md`.
Checks before each commit: `--select=test_melee_smear_plasma,test_rivet_swipe_frame,test_rivet_swipe_reach,test_rivet_swipe_side`.

## Owned files (allowlist)
`project/features/player/melee_smear_view.gd` (plasma path), `project/features/characters/rivet_swipe.gd` (GLOW_*),
`project/tests/unit/test_melee_smear_plasma.gd`, `project/dev/fight_n33/**`, `evidence/n33-fight/05-plasma/05c*`,
`build/n33/05c-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/05-plasma/**`. Forbidden: `docs/decisions.md`,
`launch_args.gd`, locomotion, `features/combat/ai/**`, `souls/**`, `boot/prologue/**`. Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Repo tools only;
windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in your own edit and go on.

## Report: commits, still paths + look, mutate score, film path + duration, look sentence, what is left. END.
