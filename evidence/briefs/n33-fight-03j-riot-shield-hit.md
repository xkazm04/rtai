# n33 fight 03j: a shot on the riot cop's shield reads (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **55 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, background, log `build/n33/03j/commit.log`, poll; hook up to
12 min; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Runs AFTER 03m (the card-cop `blocked` path, `react_link.gd`); build on it.

## Cause (done, read it): `evidence/n33-fight/03-matrix/03j-cause.md`
(1) `ShieldSparks._round` registers every gun contact as a body hit, so the `blocked` listener exits early: no white
sparks off the slab since 03d (our regression; `after-03h/comparison.md` riot metal spray True -> False). (2) the
`shield` reaction is a 0.15 m nudge carried at `WOUND_CARRY` 0.4, and `street_walker_hit.gd` `HOLD_S` draws no cell
for it: the card keeps its alive drawing. A player shooting a riot cop's shield sees nothing happen.

## Do, in order (levers L1, L6+L2, L3 of the cause file)
1. L1: a front (shield) round no longer counts as a body hit in `ShieldSparks._round`: white sparks off the slab come
   back; flank/rear hits keep blood. Unit test both. Verify first with a counter that `blocked` fires in the matrix
   cell (the cause file's open point).
2. L6 + L2: the shield reaction's drawn carry 1.0 (not 0.4) and `human_reactions.json` `shield.travel_m` ~0.3,
   `len_s` ~0.4 (tune: bar below). Re-pin the reaction digest it moves, one dated `docs/decisions.md` line.
3. L3 only if time: a short jolt of the alive card under `shield` (no new art; a squash/back-tilt about the feet).
Bars at 32 px/m on `node tools/fight_n33/react_matrix.mjs --weapons=pistol,machine_pistol,gloria --kinds=riot_cop`
(read `tools/fight_n33/README.md` for the real flags; `--rev=<your commit>`): the riot cop's drawn step back along the
shot >= 6 px at 32 px/m (0.19 m) and back at rest by +24; white sparks visible on the slab in frame +0 or +2 in all 3
cells; no blood from a frontal round. LOOK at the 3 cells yourself; copy them to `evidence/n33-fight/03-matrix/03j/`.
Take: `node tools/fight_n33/gauntlet_take.mjs` a wave with riot cops under a light gun, base (temp worktree at your
start commit) beside yours, same seed/ticks, 15-25 s, 1920x1080 to
`C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/riot_shield_hit_before_after.mp4`; ffprobe; delete raw .avi.
`run_unit --changed` green, lint clean (fix lint and format findings in your own edit and go on), mutate
`shield_sparks.gd --max=15 --lines=<changed> --tests=<yours>`. `evidence/n33-fight/03-matrix/03j.md`: numbers,
paths, one sentence on what a player sees.

## Owned files (allowlist)
`project/features/combat/react/**`, `project/data/tables/human_reactions.json` (shield row only),
`project/features/characters/street_walker_hit.gd` (`HOLD_S` / shield jolt only), tests
`project/tests/unit/test_shield_*.gd`, `test_react_*.gd`, `test_street_walker_hit*.gd` (+ `.uid`), digest pins your
change moves, `docs/decisions.md` (append one line), `evidence/n33-fight/03-matrix/03j*`, `build/n33/03j/**`,
`tools/debt/baseline.json` (tool only), `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: `foe_armor.gd`, `enemies.json`, `features/combat/ai/**`, `squad/**`, alive cells, `souls/**`,
`boot/prologue/**`. Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at
a time, repo tools only; windowed at `--position 0,1440`; close what you start by PID.

## Report: commits, the blocked counter, bars, look sentence, film, tests, mutate, digest moved. END.
