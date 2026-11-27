# Brief b1 (n32 foes item 1): tonight's baseline on main, 20 seeds, novice + average

You are a builder sub-agent in the worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`, base main `71ef7a745`). Launched ~00:20. **Hard stop 01:20: report and END.** Commit each finished part as soon as its checks pass (first commit by 00:50). Never amend, rebase, stash, `git add -A/./-u`, `commit -a`, `reset --hard`; stage per path; `git commit -- <paths>` (another builder commits in this tree at the same time).

## Goal
The before numbers for tonight on `main` (cop fire setting B is the default there): `waiting.mjs` over seeds 1-20, profiles novice and average, `--waves=7`, plus the TRAVEL split by cause pooled over the 20 seeds, waves 1-4.

## Steps
1. `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes` and `GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` in every shell that starts Godot.
2. Read `tools/gauntlet/waiting.mjs` (header), `tools/gauntlet/waiting_agg.mjs`, `evidence/n31/foes/noise.md` (the form of the noise table), `evidence/n31/foes/travel-cause/cause.md` (the cause table; every run json already has `travel_cause`, written by `project/dev/foes_n31/waiting_cause.gd`).
3. Run (long, ~15-25 min; run it in the background with output to a log and poll): `node tools/gauntlet/waiting.mjs --rev=71ef7a745 --profiles=novice,average --seeds=20 --seed0=1 --waves=7 --tag=b1 --out=evidence/n32/foes/base-main > build/n32/b1-base.log 2>&1`. (mkdir build/n32 first.) It takes the lane lock `build/n31/godot.lock` per run; another builder (tag b2) also takes it, so waits are normal. A `mem-budget: waiting` line means the machine is full: wait, and note the minutes in your report.
4. Add to `tools/gauntlet/` (your files: `waiting_agg.mjs`, `waiting.mjs`, `waiting_compare.mjs`, `waiting.test.mjs`, or a new `waiting_cause_pool.mjs` + test) a pooled cause table: for a dir of runs, per profile, waves 1-4, the TRAVEL ticks by cause (urgent_panic, urgent_near, far_unseen, escort, cover, cover_short, flank, route, hold), each as share of TRAVEL, TRAVEL as share of clear-line in-range ticks, and the headline **cover-walk share of TRAVEL = (cover + cover_short) / TRAVEL** and the long-walk share cover / (cover + cover_short). Plus the per-seed damage w1-4 mean, sd and 95 % t interval, deaths, waves 6/7 reached, idle share, react p50/p90, firing/s, never fired (as noise.md has them) for each profile, and the same per-wave rows for waves 6 and 7 where the aggregator has them. Node test for the pooling on a tiny fixture. Keep files <= 200 lines, functions <= 40 lines.
5. Write `evidence/n32/foes/base-main/baseline.md`: the table (novice and average columns), the cause table, the exact command, the rev, start/end time, minutes waited. Commit `evidence/n32/foes/base-main/**` (runs jsons + waiting.json/md + baseline.md; not the .result logs if they are huge — check sizes, keep under ~5 MB total) and the tool change in separate commits.

## Checks
- `node --test "tools/gauntlet/waiting*.test.mjs"` (and your new test) green.
- `node tools/lint/lint.mjs` has no finding in your files (fix lint and format findings in your own edit and go on).
- All 40 runs exit 0 with `SCRIPT ERROR 0`; if a run fails, re-run that seed once and say so.

## Allowlist (any other path: stop and report a NEED)
`tools/gauntlet/waiting*.mjs`, a new `tools/gauntlet/waiting_cause_pool*.mjs`, `evidence/n32/foes/**`, `build/n32/**` (scratch). Read-only: everything else. Forbidden: `project/**` (another builder edits `project/features/combat/squad/**` now; do NOT run anything against the live tree's project, only `--rev=71ef7a745`), other lanes' worktrees, `main`, `docs/decisions.md`.

## Report (your last message)
Files, commits (sha + subject), the commands you ran, the headline numbers (both profiles: idle, react p50/p90, firing/s, damage w1-4 mean +- sd and interval, deaths, cover-walk share of TRAVEL, long-walk share), minutes waited, what you could not do. Then END.
