# n33 fight 03e: the hit-frame size pop and the floating pistol (item 3)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **65 minutes** from
your start: report and END. **Cause written by minute 15, the fix committed by minute 40.**
Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0: your own worktree (never work in `C:\Users\kazda\kiro\gtai-wt\n23-street`)
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03e C:/Users/kazda/kiro/gtai-wt/n33f-03e n33-fight`,
then `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03e --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copy `project/.godot` from the donor if wt_init does not), one Godot `--import`. (`n33-fight` already holds the gun-hit shove, merge `7f5b59a1a`.)

## What the director saw (64 px/m reaction-matrix cells, `C:\Users\kazda\kiro\gtai-wt\n23-street\evidence\n33-fight\03-matrix\after-03c\cells\gloria_patrol_cop.png`, `pistol_patrol_cop.png`, and `before/cells/pistol_robot_thug.png`)
1. **Size pop.** In the flinch / shoulder-hit frames (+0..+6 ticks after the hit) the patrol cop is drawn about
   **1.4x SMALLER** than in his stand/aim frames at +12/+24. The robot thug shows the same. A player sees the body
   shrink on every hit and grow back: it reads as a glitch, not a flinch.
   Leads (verify, do not trust): `project/features/characters/street_walker_hit.gd` (`GRIDS`, `SITE_GRIDS`: the
   cop's flinch draws `p70/cop_patrol_shoulder_hit.png`, "drawn at the walk's scale and keep 1"; `fill_of()`, `FILL`),
   `street_hit_class.gd` `FILL`; the alive cop draws through `street_cop_walk.gd` / `street_patrol_pose.gd` (foes' files:
   READ ONLY), which the n32 ground/foes lanes changed (e.g. `4349a6b6a` p70 patrol walk redrawn). Possibly the alive
   card's scale moved and the hit cells did not follow; possibly the matrix crop. First check a REAL frame: the same
   pop in the gauntlet (`res://dev/gauntlet/gauntlet.tscn -- --pick-view`, 32 px/m) or the matrix only?
2. **Floating pistol.** In the cop's hit frames a large black pistol (about head size) floats beside him. 03c says it
   fixed "the floating-pistol stun check" (`fight_shove.gd`/`fight_areas.gd`) but never re-captured. Find what draws it.

## Goal and bars
- Write the cause (file:line, the two scales in numbers) to `evidence/n33-fight/03-matrix/03e-cause.md` by minute 15.
- Fix in a file you own (below): the hit cells draw the body at the alive card's height. **Bar: body alpha height
  in the hit frames within +-6 % of the stand frame**, measured on 64 px/m captures of patrol_cop, riot_cop, swat and
  robot_thug (the alpha bounding-box height of the figure, excluding blood/sparks), table before | after in
  `evidence/n33-fight/03-matrix/03e-size.md`. Prefer deriving the hit scale from the same constant the alive card uses
  (read it, do not copy a number) so the two cannot drift again; if that constant lives in a foes file, read it from there.
- No pistol floating apart from a hand in any hit frame of those four cells (look and say so).
- Unit test pinning the rule (hit-cell height ratio to the alive card within the bar for the cop row).
- `node tools/tests/run_unit.mjs --changed` green, `node tools/lint/lint.mjs` clean (fix lint and format findings in
  your own edit and go on). ONE project/-only commit on your branch, run in the background with a log, polled:
  `git add <paths>` then `git commit -m "n33 fight 03e: hit frames draw the body at its alive size (...)" -- <paths>`.
  Then the evidence (cause, size table, before/after cells) in one `evidence/`-only commit.
- `node tools/mutate/mutate.mjs --file=<the main file you changed> --max=15 --tests=<the tests you ran>`; quote the score.
- If a digest moves (scenario pins, replays), say which, re-pin nothing, report it (the director writes the decision line).

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Godot only through
  the repo tools, ONE Godot process at a time, close what you start (by PID, never by name). Windowed `--position 0,1440`.
  `mem-budget: waiting` = machine full, wait. The matrix scene: `project/dev/fight_n33/matrix/react_matrix.tscn`
  (read `tools/fight_n33/README.md` and `evidence/briefs/n33-fight-03c-hit-shove.out.txt` in n23-street for how 03c ran it).
- Typed GDScript, `Log` not `print`, files about 200 lines (hard 300), functions <= 40 lines, <= 5 params.

## Owned files (allowlist)
`project/features/characters/street_walker_hit.gd`, `street_hit_class.gd` and their unit tests,
`project/features/combat/react/**`, `project/features/combat/kills/**`, `project/features/combat/weapons/fight_*.gd`,
the hit/fall/death art cells (`*_hit.png` + `.import`) only through a scale/registration change, never repainted,
`project/dev/fight_n33/**`, `evidence/n33-fight/03-matrix/03e*`, `evidence/n33-fight/03-matrix/after-03e/**`.
Forbidden: the alive cards and pose code (`street_cop_walk.gd`, `street_patrol_pose.gd`, `*_card_view.gd`, walk/idle
sheets: foes' files; a needed change there = `NEED foes` with the exact line), `project/features/combat/ai/**`,
`squad/**`, `project/boot/prologue/**`, anything in `n23-street`'s tree. Other path: stop, report a `NEED`.

## Report
Worktree + branch, the cause, commits, size table, the pistol look, test + mutate results, what is left. END.
