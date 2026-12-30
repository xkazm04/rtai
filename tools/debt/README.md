# Debt ratchet

Lint's hard caps (300-line files, 40-line functions) are enforced, but debt piles up right below
them. The ratchet makes each debt metric monotonic: `tools/debt/baseline.json` is the committed
ceiling, `node tools/lint/lint.mjs` runs it as the `debt-ratchet` check, and debt can only go down.

```
node tools/debt/debt.mjs                       report: totals + biggest offenders per metric
node tools/debt/debt.mjs --check               lint mode; exit 1 on any regression the ledger does not accept
node tools/debt/debt.mjs --accept-regression="why"   a lane records a deliberate increase: appends
                                               tools/debt/accepted.jsonl, never writes baseline.json
node tools/debt/debt.mjs --update              the MERGE STEP folds the tree into the baseline (tightens;
                                               refuses to raise anything the ledger does not accept)
node --test "tools/debt/*.test.mjs"
```

## Metrics

Own code means `project/` minus `addons/` (plus `tools/canary.gd`), as `ownGdFiles` in
`tools/lib/repo.mjs`. Line counts match `tools/style/check_gd.mjs` (`split('\n')`, trailing
newline not counted). Every metric stores per-file values; the total shown is a file count for the
`files_*`, `lane_*` and `unused_*` metrics, and a sum for `direct_cmdline_reads` and `dev_loc`.

| Metric | Offender (per-file value) |
|---|---|
| `files_near_cap` | `.gd` file with >= 270 lines (its line count) |
| `files_past_soft_cap` | `.gd` file with > 200 lines (its line count). This is exactly the one soft warning `check_gd.mjs` emits, so there is no separate soft-warnings metric: it would count the same files twice |
| `direct_cmdline_reads` | `.gd` file calling `OS.get_cmdline_args` / `OS.get_cmdline_user_args` in code (comments ignored), except `boot/launch_args.gd` and `boot/arena_args.gd` (count of calls). The report splits shipped (`boot/ core/ features/ quests/`) from dev and tests |
| `dev_loc` | `.gd` lines under `project/dev/`, per top-level entry (a dir, or a loose file) |
| `lane_named_dev_dirs` | `project/dev/<dir>` that has a lane/day-style name (`n7_...`, `w2...`, `night...`, `lane...`, `day3`, a date, or a lane suffix `foes_n31` since CH-06) OR that nothing outside itself references, by the path `res://dev/<dir>/` (any project file, `tools/*.mjs`, `justfile`, `AGENTS.md`) or by a `class_name` declared inside it |
| `unused_class_names` | `.gd` file whose `class_name` appears (as a whole identifier, comments ignored) in no other `.gd/.tscn/.tres/.json/.godot` file. GDS-06: a class_name is only for scripts others use as a type; scripts loaded by path do not need one, so delete the `class_name` |

## What fails

A metric regresses when a per-file value goes up (`x.gd grew from 271 to 284 lines`), or a file
newly appears in a list (`NEW x.gd (271 lines)`). The check names metric, file, old -> new.
Improvements never fail; the check prints `tighten: run node tools/debt/debt.mjs --update` when the
tree is better than the baseline. Separately it warns (never fails) about the split-to-the-cap
pattern: a file that was >= 290 lines in the baseline, now < 300 but freed fewer than 20 lines.
Split for real.

Stored totals in the baseline are informational; the check recomputes them from the per-file
lines, so two branches that tightened different files merge cleanly (one entry per line, sorted).

## The ledger (v2, 09 CH-06)

`baseline.json` (`gtai.debt-baseline/2`) holds numbers only. Every accepted increase is one line of
`tools/debt/accepted.jsonl` `{branch, date, file, from, metric, reason, to}`, which `.gitattributes`
merges as a union: two lanes that each accept something never conflict. A line accepts that metric and
file while the measured value is at or under its `to` (on `int-*` also as a sum, below); once `--update` folds the tree into the baseline
the line is spent (kept as the record). Lines with `legacy: true` are the v1 baseline's `accepted`
strings, moved there on 2026-12-02; they accept nothing.

## Agent workflow

- Ratchet failure: you made something worse. Fix the cause named (shrink the file, route the read
  through `LaunchArgs`, delete the unused `class_name`, wire or delete the dev folder).
- You improved something (the check says `tighten`): nothing to do on a lane. The merge step
  (`tools/merge/morning.mjs`) runs `--update`. Lanes do not commit `baseline.json`.
- A deliberate increase (rare): `node tools/debt/debt.mjs --accept-regression="reason"` and commit
  `tools/debt/accepted.jsonl`. The debt stays visible in review, one line per metric and file.
- **Inherited rises (n39).** On a lane branch of a night (`<night>-<lane>`, with an `int-<night>` branch) the
  check fails only on rises in files (for `dev_loc`: folders) the lane has changed since it left the
  integration branch, uncommitted work included. A rise that came with the base it stands on is printed as
  `inherited, not this lane's ...` and on lint's `ok   debt-ratchet (1 inherited rise(s) left for the merge: ...)`
  line; `--accept-regression` does not sign for it (`--all` does). On `int-<night>`, `main` or any other
  branch every rise counts, so the merge's debt step still has to answer for what nobody accepted. Why: the
  one open line of n39's first merge (`arena_squad.gd 203 -> 211`) made the commit hook refuse the first
  round-2 commit of every lane standing on that merge, and nine lanes each signed for a file that was not
  theirs. In the commit hook the check asks git through `GTAI_DEBT_WORKTREE` (the hook sets it: lint may be
  running in an export of the index, where there is no git).
- **Two pieces, one place (n45).** On an integration branch (`int-*`, nowhere else) the rises that different
  branches signed for one metric and file also count as a sum of what each added to what it started from:
  baseline 1000, A signs 1200, B signs 1300, merged 1500 is accepted with no new line, 1501 is not. The ledger
  alone cannot tell this (`from` is the baseline, not where the branch started), so `sum.mjs` walks the
  integration branch's first-parent history since the last commit that changed `baseline.json`: each rise must
  have arrived with new lines that cover it. Per branch that is its highest `to` minus the value where it stood
  when it wrote the line. A rise nobody signed stays red until it is shrunk or signed, and lines taken out again
  leave no room behind. Only `dev_loc`, `files_near_cap` and `files_past_soft_cap` are summed. The one-line rule
  (a `to` at or above the measured value accepts it) is unchanged and holds everywhere.
  A tree green by a sum alone is red on `main` or any other branch until `--update` folds it: run the merge's
  debt step before `int-*` goes to `main`. No git history (a shallow clone) means no sum. A lane fast-forwarded
  into `int-*`, or a signature written in another commit than the rise it covers, may get no sum: sign it as before.
- Merge conflict in `baseline.json` (only a branch that still rewrites it): `node tools/debt/merge_baseline.mjs`
  (inside the conflicted merge) writes the looser of both sides per metric and file as v2, moves a v1
  side's accepted reasons to the ledger, and stages both
  (the morning merge does the same by itself when nothing else conflicts). Each side's numbers were
  accepted on its branch, so this raises nothing past one branch. If the commit's ratchet still fails,
  the merged tree measures worse than both sides for the files it names (two lanes grew one file): fix
  those, or record it with `--accept-regression="<why>"`. Then `--update` tightens. Never hand-edit
  numbers upward. (Taking one side, the old advice, fails the merge commit whenever the other side grew.)
- A baseline TIGHTER than your tree (another branch tightened, you re-added debt) fails on your
  branch: that is a correct regression, not noise.
