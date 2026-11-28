# n33 fight 03u-a: robots flinch on their own drawing instead of popping to a hit cell (item 3, worst row)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c`.
Read `AGENTS.md` there. **Unattended: never ask, decide and go on.** Hard stop at the time the director gives you;
commit each part as its checks pass (pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook
takes up to 12 min, wait; never END with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`;
never skip the hook; when the hook fails on `tools/film/kill_reel_*.break.test.mjs` run `"$GODOT_BIN" --headless --path
project --import` and commit again). Fix lint and format findings in your own edit and go on.
Machine: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours
at a time, and NONE before the time the director gives you (the lane's two Godot slots are taken until then: write
code and tests first). `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

## Setup
`git status --short` (tracked edits: stop and report). `git switch -c n33-fight-03u n33-fight` (note the hash).

## Cause (read all): `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/03u-cause.md`
Robots (thug, gunner, shield) are whole-sprite cards (`project/features/characters/cast_far_card.gd`, `draw_pose`)
over a hidden rig. For `pose.hit_hold` (0.20 s) after a hit the card draws `pose.sheets.hit`, a DIFFERENT drawing
(thug: 0.62 width, back view; gunner: rear view; shield: foot 17 px high at 64 px/m), turned to `(-blow).angle()`, so
every hit pops to another robot and back. The shove (`arena_robot_rigs.gd:101-105`, `rig.hit(away, HIT_SHOVE)`) moves
the hidden rig only: the card never flinches. Light guns barely move the sim body. Matrix reaction on robots: 1.1.
See `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/after-03n/cells/pistol_robot_thug.png`.

## Do (view only: no sim change, no digest move)
1. In `cast_far_card.gd`, behind a new launch flag `--machine-jolt` (default OFF; add it to `KNOWN_FLAGS` in
   `project/boot/launch_args.gd` as ONE appended line; accept the debt rise with
   `node tools/debt/debt.mjs --update --accept-regression="--machine-jolt for n33 fight"`): for a living `h.machine`
   card, skip the hit-cell branch (keep the walk/attack drawing and its facing) and instead JOLT the card: a tilt away
   from the blow (rotation, peak `JOLT_TILT_DEG`) and an offset along the blow (peak `JOLT_PUSH_M`, in metres through
   the card's own px/m), rising in 2 ticks and easing back to 0 by `JOLT_TICKS`, scaled by the blow's weight class
   (the same class the human hit reaction uses: find it from `foe_cast_view.gd:179` `StreetHitClass`; light / heavy /
   blast). Start values: tilt 9 deg light, 14 heavy, 18 blast; push 0.08 / 0.14 / 0.20 m; 14 ticks. Put the numbers in
   a small fight-owned helper `project/features/combat/react/machine_jolt.gd` (pure static, typed) so tests pin them.
   The hit TINT (`sync_tint`) stays. The dead branch stays as it is.
2. Shield foot (lever 2 of the cause): seat the shield robot's hit cell at the walk foot (`CastCardKinds.padded` or its
   equivalent), so the shield's dead/hit frames no longer jump 17 px, flag-independent (a fix, not a behaviour).
3. Tests (GUT, `project/tests/unit/test_machine_jolt.gd` + `.uid`): peak, ease-to-zero by JOLT_TICKS, direction away
   from the blow, class scaling, flag off = today's hit-cell branch, flag on = no hit sheet on a living machine,
   humans untouched. `node tools/tests/run_unit.mjs --changed` (over 15 min: `--select` of the card/jolt tests, say so);
   `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed; `node tools/lint/lint.mjs`.
   COMMIT the code ("n33 fight 03u-a: ...").
4. Bars (measure, write `C:/Users/kazda/kiro/gtai-wt/n33f-02c/evidence/n33-fight/03-matrix/03u-a.md`):
   - `node tools/fight_n33/react_matrix.mjs` on pistol, gatling, katana x robot_thug, robot_gunner, shield_robot at
     64 px/m with `--game-flags`/the tool's way to pass `--machine-jolt` (read its README; if it cannot pass flags or
     filter cells, add the smallest option to the tool with a test), flag off | on. Read the cells yourself: on, the
     robot keeps one drawing through the hit and visibly leans back; the top of the card moves >= 6 px at 32 px/m-
     equivalent (>= 12 px at 64) within 4 ticks and returns by 15. Off: today's pop.
   - A 64 px/m still pair (off | on, pistol on robot_thug, side by side) to
     `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/machine_jolt_64_off_on.png`.
5. If time is left: the take. `node tools/fight_n33/gauntlet_take.mjs` (read its header for flags) on a seed/wave where
   Rivet shoots robots with a gun (find one: the gauntlet's waves with robot_thug/gunner), off | on via
   `--game-flags=--machine-jolt`, same seed and ticks, 15-25 s, halves 2x around Rivet, 32 px/m, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/machine_jolt_off_on.mp4`; ffprobe; delete raw .avi. One honest
   sentence in `03u-a.md` for a player. Mutate `project/features/combat/react/machine_jolt.gd --max=12
   --tests=test_machine_jolt` and quote it. Commit the evidence.

## Owned files (allowlist)
`project/features/characters/cast_far_card.gd`, `cast_card_kinds.gd` (the padded list only),
`project/features/combat/react/machine_jolt.gd` (+ `.uid`), `project/boot/launch_args.gd` (one appended KNOWN_FLAGS line),
`tools/debt/baseline.json` (through the debt tool only), `project/tests/unit/test_machine_jolt.gd` (+ `.uid`), tests that
pin `cast_far_card` behaviour (only to keep them green with the flag off), `tools/fight_n33/**` (a filter/flag option +
its test), `evidence/n33-fight/03-matrix/03u-a*`, `build/n33/03u-a/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: `project/features/combat/squad/**` and every `foe_*_card_view.gd` (foes' files: the turret and war machine are
NOT in this call), `features/combat/ai/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md` (write the DECISION line in
`03u-a.md`; the director copies it). Any other path: stop and report a NEED.

Report: the branch base, commits, the bars (numbers), the cells you read and what they show, the still, the take (or why
not), tests, load_all, lint, mutate. END.
