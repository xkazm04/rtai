# n32 ghost call 03: Dent opens a path (measure first, then the shove)

Worktree: `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch time and hard stop
are written by the director in the prompt (hard stop = launch + 55 min; first commit by launch +
25 min). Never end with an uncommitted change or a commit still in the pre-commit hook.

## Goal (owner, verbatim): "What Dent is for: A shove that opens a path (as now); leave damage to the others"

Dent is judged by the path it opens, not by kills. **Do not raise damage** (`jab_damage` stays).

Today (verify): Dent's drop deploy (`ghost_attacks.json` `deploy.dent`: press_mode drop, charge_s
0.25, ram_half_m 1.3, range_m 8) lays a lane from Rivet's side along the aim on the press
(`project/features/souls/dent_lane.gd`); on the ram tick `GhostDeployStrike._dent`
(`ghost_deploy_strike.gd` ~153) hits every exposed hostile whose body reaches within ram_half_m
of the lane, damage `jab_damage`, and shoves it `jab_knock_m` (0.4 m) **along the lane** (`dir` =
origin -> spot), i.e. it stays in the lane. Nothing stops it stepping straight back.

## Part A (commit by launch + 25): the before number, on the current tree

A headless lab under `project/dev/ghost_n32/dent_path_*.gd` (+ `.tscn` if needed; run through
`node tools/dev/run.mjs`, declare `KNOWN_FLAGS`, one Godot process for all cases) that, for **10
cases** (seeds 1-10 vary the group's jitter): opens the gauntlet street the way
`project/dev/ghost_n31/ghost_n31_lab.gd` does (reuse its helpers), puts Rivet at P, a stall or a
far spot S 7 m away along +x, and a **group of 4 patrol cops** between them (jittered within 1.2 m
of the lane centre at 3-5 m), grants Dent, presses Dent's deploy aimed at S, and from the ram tick
records each tick for 1.5 s (90 ticks):
- `clear_k`: the fraction of the 90 ticks in which **no live foe body** (centre distance minus
  radius) is within 1.3 m of the lane centre line from P to S (the 2.6 m lane);
- `left`: how many of the 4 are outside that lane at ram + 90;
- `walk_hits`: then Rivet walks scripted from P to S at his walk speed (no fire, no swing) starting
  at the ram tick; count body contacts (foe body within Rivet radius + foe radius) and damage taken
  on the way.
Output `evidence/n32/ghost/03-dent-path-main.json` + `.md` table (per case and the summary:
cases with clear_k >= 0.95, mean left, walks untouched). This is the bar's before.

## Part B (commit by launch + 50): the shove that opens the lane

Change the shove only, each a data value in `ghost_attacks.json` `deploy.dent` (+ schema + the
row's doc sentence; read through `GhostAttacks.DeployRow` like the other deploy fields), the old
behaviour one value away:
- `shove_dir`: `lane` (today, along the aim) | `side` (shipped if it wins: perpendicular out of the
  lane, to the side the body already is on; a body on the line goes to the side away from the
  nearer wall, else left of the aim);
- `shove_m`: the distance (choose so a body ends with its edge outside ram_half_m + 0.3 m; walls
  stop it via `DentStage.push_out`);
- `stagger_ticks`: a short stagger after the shove (the squad mind's existing `stun_until`, the
  way Ohm's short sets it in `ghost_deploy_strike.gd`; pick 30-60 ticks) so they do not step
  straight back in. 0 = none.
Re-run the lab -> `03-dent-path-head.json/.md`. **Bars: clear_k >= 0.95 in 8 of 10 cases; the
scripted walk untouched (0 contacts, 0 damage) in 8 of 10; damage per deploy not raised.**
Then one `DECISION` line in `docs/decisions.md`
(`- [2026-11-27] DECISION ghost n32 03 Dent path: ...` before/after numbers, chosen values,
rejected alternatives). Update/extend the Dent unit tests that pin the shove
(`grep -rln "jab_knock_m\|deploy_dent\|DentLane" project/tests`) and add one for `side` + stagger.
Digests that move because Dent's shove changed: re-pin each with a line in the same decisions
line naming the test and old -> new.

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
- Lane Godot lock `build/n32/godot.lock` (create exclusively with your tag and pid, poll 20 s while
  another tag holds it, delete after each run).
- Checks: `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`. Fix lint and
  format findings in your own edit and go on. After the code commit:
  `node tools/mutate/mutate.mjs --file=project/features/souls/ghost_deploy_strike.gd --max=20
  --lines=<changed lines> --tests=<dent test basenames>`; quote the score.
- Commit staged per path (`git commit -- <paths>`), message ends with
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, `add -A/./-u`, amend,
  rebase, reset --hard. Typed GDScript, <= 200 lines/file (300 hard), functions <= 40 lines,
  <= 5 params, `Log` not `print`, no global rng.

## Owned files (allowlist; any other path: stop and report a NEED)
`project/features/souls/ghost_deploy_strike.gd`, `dent_lane.gd`, `ghost_attacks.gd` (DeployRow
fields), `project/data/tables/ghost_attacks.json` (deploy.dent only), its schema
`project/data/schemas/ghost_attacks.schema.json`, Dent tests under `project/tests/**`,
`project/dev/ghost_n32/dent_*`, `evidence/n32/ghost/03-*`, one line of `docs/decisions.md`.
Forbidden: `project/features/combat/ai|squad/**` (read only), `project/dev/gauntlet/**`,
signature_kills.json, kerf files, other lanes' files.

## Report (evidence/n32/ghost/03-report.md)
Files, commits (sha), commands with last lines, the before/after table, mutate score, what you
could not do. Then END.
