# Brief b8 (foes n33): the per-kind base table, seeds 4-20, at the base commit

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` (repo law) first.
Hard stop: 75 minutes after launch, report and END. This is a measurement call: you change NO code.

## Context

`tools/gauntlet/kinds.mjs` (read its header and `main`) runs `res://dev/foes_n33/kind_probe` once per seed and
pools the per-kind files. `evidence/n33/foes/item1/base/` holds seeds 1-3 only (the sweep was cut). We need
seeds 4-20 so the per-kind table and the waves 1-4 damage guard rail have a 20-seed noise band.

Another builder (Astra, call a4) is editing product code in this worktree right now and committing
`evidence/n33/foes/item1/**`. So:
- Run at the BASE commit through `--rev=e4927ff3c` (a temp detached worktree with the probe copied in from
  this tree; it takes ~10 minutes to create on this loaded machine; that is expected). Never run the live tree.
- Write your runs OUTSIDE `evidence/` while the sweep runs: `--out=build/n33/base-4-20` (git-ignored).

## Do

```
export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes
export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe
node tools/gauntlet/kinds.mjs --rev=e4927ff3c --out=build/n33/base-4-20 --profiles=average --seeds=17 --seed0=4 --waves=10 --tracks-seeds=4-10
```

Run it in the background (it takes 40-60 minutes: ~140 s a seed, plus the worktree) with stdout to
`build/n33/base-4-20.log`, and check the log every few minutes. One Godot at a time (the tool already holds the
lane lock `build/n33/godot.lock`; a4 shares it, so a wait on it is normal). A `mem-budget: waiting` line means
the machine is full: wait, do not kill. If 55 minutes after launch the sweep is still going, kill ONLY the node
process you started (by PID, and its Godot child by PID) and keep the seeds that finished.

When it ends (or at the cut):
1. Copy every finished `build/n33/base-4-20/runs/average-<n>.*` file into `evidence/n33/foes/item1/base/runs/`
   (do not touch seeds 1-3 there).
2. Re-aggregate: `node tools/gauntlet/kinds.mjs --from=evidence/n33/foes/item1/base`. Then edit the first
   "Method" paragraph of `evidence/n33/foes/item1/base/kinds.md` by hand so it says truthfully: seeds 1-3 live
   tree at a0942f1c3 (project code = e4927ff3c), seeds 4-<last> via `--rev=e4927ff3c`, the dates, how many seeds.
3. Write `evidence/n33/foes/item1/base/rail.md`: Rivet's damage taken per seed in waves 1, 2, 3, 4 and their
   sum (read it from the run files: find where `kinds.json`/the run json keeps damage by wave; if the run files
   do not hold per-wave damage, read `average-<n>.result.json` and say exactly which field you used), then mean,
   sd, and the rail = mean x 1.15 over all seeds.
4. Commit ONLY these paths, with a pathspec: `git add <files>` for the new run files, `rail.md`, and then
   `git commit -m "n33 foes b8: per-kind base table seeds 4-N at e4927ff3c, waves 1-4 damage rail" -- evidence/n33/foes/item1/base`
   If `.git/index.lock` exists, check `Get-Process git` for a live holder: wait for it (a4 may be in its
   pre-commit hook for up to 20 minutes); a lock with no live git process may be removed. The hook may take
   ~12 minutes. Never `--no-verify`, never amend, stash, `add -A/./-u`, reset or rebase, never push.

## Allowlist

`build/n33/**`, `evidence/n33/foes/item1/base/**`. Everything else is read-only; any other path: stop and
report a NEED. Forbidden: `project/**`, `tools/**` edits, `JOURNAL.md`, `REPORT.md`, `docs/**`.

## End

Report: seeds finished (and failed, with the log line), seconds per seed, the commit hash, the new headline
per kind (one line each: flee/tell/fire/cover/flank/close share, dist p50, dmg/min), the rail numbers
(mean, sd, rail), anything odd. Then END.
