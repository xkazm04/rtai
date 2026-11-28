# n33 fight 03v-b: the riot shield block takes the weapon's weight (item 3, riot cop reaction 0 -> 2)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the director names it. Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop 50 minutes from your start; commit the code by +25 (pathspec
only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes up to 12 min, wait; never END with a commit
in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook; when the hook fails on
`tools/film/kill_reel_*.break.test.mjs` run `"$GODOT_BIN" --headless --path project --import` and commit again). Fix lint
and format findings in your own edit and go on. Machine: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours at
a time. `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

## Cause (read all): `evidence/n33-fight/03-matrix/03v-cause.md`
Every frontal hit on the riot cop plays the `shield` family (`project/features/combat/react/react_table.gd:104`), which has
no drawn cell; the only motion is a slide of `travel_m` 0.3 (`project/data/tables/human_reactions.json` row `shield`,
the same for every weapon) and a tilt of at most `StreetWalkerHit.LEAN` 0.15 rad (`street_walker_hit.gd:105,193-200`,
applied in `human_react.gd:125-136`). ReactLink does not pass the blow's class into the shield family. Matrix reaction: 0
under pistol, gatling, katana, claw. The matrix crop that hid melee travel is fixed by 03v-a (on `n33-fight` from
~05:00: use `react_matrix.mjs` from that head).

## Do (view only: no sim change, no digest move)
1. Pass the blow's hit class (light / heavy / blast, the class the other families already get from
   `StreetHitClass`/`MeleeWound.hit_class_of`) into the `shield` family and scale its travel and lean by it, from data:
   add `shield_by_class` (or the table's existing pattern for per-class values) to `human_reactions.json` + its schema,
   start values travel 0.30 / 0.55 / 0.80 m and lean 0.15 / 0.26 / 0.34 rad for light / heavy / blast; a melee BLOCK is
   heavy. Add a short braced dip at the peak (the drawing sinks 2 px at 32 px/m for 4 ticks, heavy and blast only) if the
   pose code allows it in a few lines; skip it otherwise and say so. The slide eases back as today. Data + `react_link.gd`,
   `react_pose.gd`, `human_react.gd`, `street_walker_hit.gd` (shield pose only).
2. Tests (GUT, a new `project/tests/unit/test_shield_weight.gd` + `.uid`): light < heavy < blast travel and lean; a
   pistol round, a katana block and a claw block pick the class you expect; the patrol cop's flinch untouched.
   `node tools/tests/run_unit.mjs --changed` (over 15 min: `--select` of the react tests, say so);
   `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed; `node tools/lint/lint.mjs`. COMMIT.
3. Bars: `node tools/fight_n33/react_matrix.mjs` (read its README: `--weapons`/`--kinds`, `--rev=<your commit>`) on pistol,
   gatling, katana, claw, hand_cannon x riot_cop at 64 px/m, before (`--rev=<base>`) and after. Measured on the cells
   (ground-anchored crop): pistol top-of-figure travel >= 8 px by +6 ticks, katana and claw >= 22 px and a visible lean by
   +6; back within 2 px by +24. Read the cells yourself and score reaction 0-3 with the rubric of
   `evidence/briefs/n33-fight-03s-score-before.md`. Write `evidence/n33-fight/03-matrix/03v-b.md` (numbers, cells read,
   scores) and a 64 px/m before | after still `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/riot_block_64.png`.
4. The take: `node tools/fight_n33/gauntlet_take.mjs` (header; ALWAYS `--scratch=<dir under build/n33/03v-b/>`) on a seed
   where Rivet meets a riot cop before about tick 4300 (riot cops unlock at wave 3; find the seed with a headless probe
   run first), before | after at the same seed and ticks (the before from a worktree at the base commit or with the new
   data value set back to the old: say which), 15-25 s, halves 2x, 32 px/m, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/riot_block_before_after.mp4`; ffprobe; delete raw .avi. Read 6
   frames around 2 riot hits yourself; one honest player sentence in `03v-b.md`. COMMIT the evidence.
   Mutate `project/features/combat/react/react_pose.gd --max=14 --lines=<your changed lines> --tests=test_shield_weight`
   (time budget 15 min) and quote the score.

## Owned files (allowlist)
`project/features/combat/react/**`, `project/features/characters/street_walker_hit.gd` (shield pose only),
`project/data/tables/human_reactions.json` + `project/data/schemas/human_reactions.schema.json`,
`project/tests/unit/test_shield_weight.gd` (+ `.uid`), tests that pin the shield family (keep them green),
`tools/fight_n33/**` (only a filter option + its test, if missing), `evidence/n33-fight/03-matrix/03v-b*`, `build/n33/03v-b/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: `features/combat/ai/**`, `squad/**`, every `*_card_view.gd`, `project/dev/gauntlet/**`, `souls/**`,
`boot/prologue/**`, `docs/decisions.md` (write the DECISION line in `03v-b.md`), JOURNAL/REPORT. Any other path: stop, NEED.

Report: base, commits, the numbers against the bars, the cells read and scores, the still, the take, tests, load_all,
lint, mutate. END.
