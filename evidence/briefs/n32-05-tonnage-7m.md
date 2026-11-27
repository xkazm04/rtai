# n32 ghost call 05: Tonnage at 7 m, checked (measure only, no balance change)

Worktree: `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch time and hard stop
in the director's prompt (hard stop = launch + 45 min). Never end uncommitted.

Owner (n31 verdicts): "Tonnage circle: Larger: 7 m" (applied on main: `ghost_attacks.json`
deploy.tonnage `radius_m` 7; the drawn ring follows `row.radius_m`), "Tonnage mastery: Keep 70".
Nothing changes tonight; the owner wants to see what 7 m does.

## Measure (each into `evidence/n32/ghost/05-tonnage-7m.md` + json beside it)
1. **Drawn ring = 7 m in delivered frames**: a 64 px/m still of the dump tick from the Tonnage
   beats probe (`project/dev/ghost_n31/ghost_n31_beats.tscn`, d3d12, windowed at `0,1440`, through
   `node tools/dev/run.mjs`); measure in the PNG the shock ring's and the crack front's outer
   radius in px about the drop centre (find the centre from the probe's log/trace, not by eye),
   / 64 = metres. Bar: 7.00 +- 0.25 m for both. Read the png yourself.
2. **Lab hits on 8-cop clusters**: `res://dev/ghost_n31/ghost_measure.tscn -- --mode=lab
   --radius=6.5,7 --out=<abs>` (n31 shapes.json): % of an 8-cop (and 12-cop) cluster hit at 6.5
   (n31 shipped) vs 7.
3. **Play median per deploy**: `--mode=play --seeds=10 --waves=4 --form=tonnage` on HEAD (7 m) and
   with `--radius=6.5`: median / mean hits and kills per deploy, deploys per run.
4. **Bond and mastery**: from the play runs (extend the measure only under
   `project/dev/ghost_n32/` if it does not log it; read `GhostBond` and
   `ghost_form_table.gd _read_bars` to see how a deploy kill feeds the bond): bond gain per deploy
   and the wave (and tick) at which Tonnage's mastery bar 70 is reached, per seed, at 6.5 vs 7.

Write a summary table and two honest sentences: what 7 m did to hits, kills and the mastery wave.

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
- Lane Godot lock `build/n32/godot.lock` (exclusive create with tag 05 + pid; poll 20 s while held
  by another tag; delete after each run). One Godot process at a time.
- Allowlist: `project/dev/ghost_n32/**` (new measure helpers, lint-clean, typed, `.uid` committed),
  `evidence/n32/ghost/05-*`, `build/n32/**`. Nothing in `project/features/**` or data tables.
- Commit staged per path (`git commit -- <paths>`), message ends
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, `add -A/./-u`, amend,
  rebase, reset --hard.

## Report
`evidence/n32/ghost/05-report.md`: commits, commands with last lines, the table, what you could
not do. Then END.
