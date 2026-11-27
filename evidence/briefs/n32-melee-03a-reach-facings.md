# n32 melee 03a: the drawn reach in all eight facings, measured (before numbers + cause; no product change)

Hard stop: report and END **35 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 28 (never end with a commit in the hook). You are the only Godot user in this lane while you run.
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md` first; `STANDARDS.md` binds.

## The complaint
Item 3 of lane melee: "one reach in every facing". n31 found the drawn reach depends on facing (katana 3.14 m drawn at
facing 0, 1.91 m at 90, `docs/day/2026-11-26/n31-melee/REPORT.md:113`) while each weapon has ONE hit reach
(`project/data/tables/melee_weapons.json`: `reach_m` per combo step, `sweep_reach_m`). A player who sees the katana
reach 3 m to the right and 2 m downward cannot trust either.

## Deliver
1. `project/dev/melee_n31/blade_pixels.gd` renders facings `[0, 90, 315]` (`const FACINGS`, :8). Make the list
   selectable by a flag `--facings=0,45,90,135,180,225,270,315` (declared in its `KNOWN_FLAGS`/how run.mjs reads it;
   default unchanged) and pass it through `tools/melee/blade_volume.mjs` (e.g. `--facings=`). Keep the default
   output identical.
2. Run `node tools/melee/blade_volume.mjs --label=n32-03a --facings=0,45,90,135,180,225,270,315
   --weapons=katana,plasma_sword,chainsaw,electro_baton,hands` at HEAD (say the sha; one weapon first to check
   timing, then the rest; background it with an out file). Output goes to `evidence/n31-melee/01-volumes/n32-03a/`.
3. Table `evidence/n32-melee/03-reach/before.md`: per weapon x facing, drawn reach p95 in GROUND metres (what
   blade_volume calls reach_m) over the strike ticks, and the weapon's hit reach (`sweep_reach_m` / first step
   `reach_m` + how MeleeSweep adds the body radius; read `melee_sweep.gd`). Per weapon: min, max, spread
   (max/min - 1, %), and which weapons exceed 15 %. Bar for the later fix: within +-10 % of the hit reach in all eight.
4. **The cause**, by reading code (no guesses): where does the drawn length come from per facing? (the baked strike
   cell per octant `rivet_windup.gd` / `rivet_strips.gd`, the held sprite `rivet_held_view.gd`, the swipe crescent
   `rivet_swipe_view.gd`). Is the difference painted into the cells (art), or a projection effect of tilt 70 (a blade
   of fixed screen length is a different ground length up/down vs left/right; check the pixel -> ground conversion in
   `blade_volume_run.mjs`)? Name the lever that would make it one reach: a per-octant scale on the strike cell, a
   per-direction length in the held/crescent view, or a hit reach per octant. Say which is smallest.
5. Commit the probe/tool change and the evidence (stage per path, `git commit -- <paths>`).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. blade_volume takes the lane lock
  `build/n31/godot.lock` itself: do NOT hold it around it. Your own direct Godot runs: create it exclusively
  `03a <pid> <HH:MM>`, remove it in a trap. A lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than
  10 min may be removed; never a live one. Windowed `--position 0,1440`, `--rendering-driver d3d12`. Never kill a
  process you did not start. `mem-budget: waiting` = machine full, wait.
- **Allowlist**: `project/dev/melee_n31/blade_pixels.*`, `tools/melee/blade_volume*.mjs` (+ their `.test.mjs`),
  `evidence/n31-melee/01-volumes/n32-03a/**`, `evidence/n32-melee/03-reach/**`, `build/n32/03-reach/**`,
  `tools/debt/baseline.json` (only `node tools/debt/debt.mjs --update --accept-regression="blade_pixels facings for n32 melee 03a"`).
  Anything else: stop and report a NEED. No product file. Forbidden: other lanes' files, `docs/decisions.md`,
  `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Fix lint and format findings in your own edit and go on (`node tools/lint/lint.mjs`, `node --test "tools/melee/*.test.mjs"`).

## End with a report
HEAD sha, commits, the table (weapon x 8 facings, hit reach, spread %), the cause with file:line, the smallest lever,
what you could not do. Then END.
