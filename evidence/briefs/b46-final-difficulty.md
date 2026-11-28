# Brief b46 (foes n33, items 1 + 5): the final default's difficulty and waiting, against the base

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Wall-clock hard stop 55 minutes after launch: report and END.** Measurement only: no product code,
data or test change. Commit each finished part as soon as it exists (part A by 30 minutes in). Pathspec commits only
(`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; new file `git add -- <path>` only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push. Before
every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours at a
time (a Claude builder may run one more in this tree for films: it writes `evidence/n33/foes/item1/final/**`,
`evidence/n31/foes/takes/final_*` and masters files; never stage those). Free only a PID you started, never kill by name.
Every measurement of a commit runs with `--rev=<sha>`.

## Why

The owner's standing note is "AI is waiting to shoot too much", and the brief asks for a call on any enemy kind whose
difficulty moved more than 15 %. The gauntlet default now carries six signatures and rocket damage k=0.65 (HEAD
`fcc29e720`, project tree unchanged since `7b9285e7f` for gameplay). The novice table (`evidence/n33/foes/item5/novice_bearing.md`)
was measured BEFORE tonight's signatures. The REPORT needs the final numbers, base `e4927ff3c` beside the final default.

## A. Waiting and damage, both profiles (commit `evidence/n33/foes/item5/final/waiting.md` + the json)

`node tools/gauntlet/waiting.mjs --out=evidence/n33/foes/item5/final/base --profiles=novice,average --seeds=20 --rev=e4927ff3c`
and the same with `--rev=fcc29e720` into `final/head`, then `--compare=final/base,final/head --labels=base,final`. Reuse
existing runs where flags, seeds and project tree match byte for byte (say which; e.g. `item5/novice/` for the base novice
if its rev and seeds match); never reuse a run whose rev you cannot prove. If 20 seeds x 2 profiles x 2 revs does not fit
in 35 minutes, do novice 20 + average 10 and say so. Table: per profile, waves 1-4 HP (mean, sd, paired difference and
its sd), shooters' idle share, fire per second, first shot after spawn (p50), deaths before wave 5. One sentence per
profile on what a player feels.

## B. Per-kind difficulty with a noise band (commit into the same md)

From the per-seed results of A (or the existing `evidence/n33/foes/item1/base/` and `flip/on6/` kinds runs if they are
the same revs and seeds: say which), per kind: damage dealt per living minute and per spawned foe, base vs final, with a
seed-bootstrap 95 % interval of the ratio (resample seeds, 2000 draws, fixed RNG seed in the script). Flag every kind
whose ratio's interval lies entirely outside 0.85-1.15 (a real move over 15 %) and every kind whose point moves > 15 %
but whose interval spans it (noise). Write the script as `tools/gauntlet/kind_ratio.mjs` with a `node --test` file
`tools/gauntlet/kind_ratio.test.mjs` (bootstrap on a tiny fixture: known ratio, determinism). Commit.

## Owned files

`evidence/n33/foes/item5/final/**`, `tools/gauntlet/kind_ratio.mjs`, `tools/gauntlet/kind_ratio.test.mjs`, `build/**`.
Forbidden: everything else (project code, data, tests, `docs/decisions.md`, JOURNAL, REPORT, other worktrees, masters).
Any other path: stop and report a NEED.

## End

Report: commits; the two tables with numbers; which runs were reused and how proven; the flagged kinds; what you could
not do. END.
