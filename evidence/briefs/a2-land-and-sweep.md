# Brief a2 (foes n33, Astra): land two builders' finished work, then finish the base sweep

Wall clock: hard stop 70 minutes after you start. Report and END before it. Never leave a commit in the
pre-commit hook at your end (if under 15 minutes are left, do not start a commit).

Two Claude builders finished work in this worktree but their commits died in the slow pre-commit hook
(the machine is loaded; the hook can take 15-20 min). Your job: commit their work in two commits with an
explicit pathspec, fixing only lint/format findings in those files, then run the remaining seeds of a sweep.

## 1. Commit b1's probe (first)

Staged already: `project/dev/foes_n33/kind_probe.gd`, `kind_probe.tscn`, `kind_tally.gd`, `kind_class.gd`,
`kind_row.gd`, `kind_damage.gd`, `kind_tracks.gd` (each + `.uid`), `tools/gauntlet/kinds.mjs`,
`tools/gauntlet/kinds_agg.mjs`, `tools/gauntlet/kinds_agg.test.mjs`, `tools/debt/baseline.json`. Add
`evidence/n33/foes/item1/` (parity + base, ~1 MB). First run `node tools/gate/quick.mjs` or
`node tools/lint/lint.mjs` on these files if it finishes in reasonable time; fix lint and format findings in
those files and go on (the debt ratchet: `lane_named_dev_dirs` passes only when `kinds.mjs` is in the same
commit as `project/dev/foes_n33`). Then:
`git commit -m "n33 foes item 1: per-kind behaviour probe (kind_probe), kinds runner + aggregator, base 3 seeds" -- <those paths>`.
Do NOT include `project/dev/foes_n32/claw_stills*` if present (not to be committed; leave it on disk).

## 2. Commit b2's claw art

`project/features/characters/art/view/p70/robot_thug_attack.png`, `.../p55/robot_thug_attack.png`,
`tools/art/claw_splice.py`, `tools/art/claw_width.py`, `evidence/n33/foes/item2/`:
`git commit -m "n33 foes item 2: robot thug claw strike drawn as a forward thrust (art r1)" -- <those paths>`.
If the `.import` files beside the sheets changed, include them. Python tools: if lint has a Python check,
fix its findings.

## 3. Finish the base sweep (seeds 4-20)

`project/` at HEAD equals the base `e4927ff3c` except `project/dev/foes_n33` (the probe) and the thug
attack sheet (art only, no sim effect), so run in the live tree (no `--rev`, which costs 10 minutes):
`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/base --profiles=average --seeds=17 --seed0=4 --waves=10 --tracks-seeds=4-5`
(read `kinds.mjs --help`/its header for the exact flags; it must add runs beside seeds 1-3, not wipe them;
if it would wipe, use a second out dir and pool both with the aggregator's `--from`). ~140 s a seed. At the
end (or when 20 minutes remain) re-aggregate all runs present, correct the seed count line in `kinds.md`,
and commit `evidence/n33/foes/item1/` (evidence only: the hook skips lint for inert paths):
`git commit -m "n33 foes item 1: base kinds table, <n> seeds" -- evidence/n33/foes/item1`.

## Repo law (short)

ALWAYS `git commit -m ... -- <paths>` (other files in the tree are not yours: `JOURNAL.md`,
`evidence/briefs/*`, `project/dev/foes_n32/claw_stills*`). Never `git add -A/./-u`, no stash, no amend,
no rebase, no reset/restore of others' files, never push. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
One Godot of yours at a time, via the repo tools; kill only your own PIDs. If a stale
`.git/worktrees/n23-prologue/index.lock` blocks you, delete it ONLY if no git.exe process is running in
this worktree (check by command line), and say so. Product code edits: none, except lint/format fixes in
b1's staged files.

## End

Report: the commit hashes, lint results, seeds that ran (and failed), the kinds headline from the
re-aggregated table. Then END.
