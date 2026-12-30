# n45 debt-sum: two pieces that add to the same place no longer turn the merge red

**Before:** on `int-n45` a clean merge was red when two pieces had each added to one folder and each had signed its own total.
**Now:** on `int-*` the signed rises of the merged branches count as a sum of what each added to what it started from. No new ledger line, no new field.
**Catch:** a tree that is green only by a sum is red on `main` until `node tools/debt/debt.mjs --update` folds it.

**Expected / held:** I expected the ledger's lines to be enough. They are not: `from` is the baseline, not where the branch started, so a branch cut
after A would count A twice, and no line says its lines have since been removed. Both are in git, so `tools/debt/sum.mjs` reads the integration
branch's first-parent history since the last commit of `baseline.json`. A rise is accepted only if every step that raised the metric brought new lines
that cover it (per branch: highest `to` minus the value where it stood when it wrote the line). Old lines are read as they are.

**Used:** the n39 decision in `docs/decisions.md` (a lane answers for its own debt, the integration branch is judged whole) and ledger v2 (CH-06).
I found no earlier attempt at a sum.

**Landed:** `tools/debt/sum.mjs`, `tools/debt/sum.test.mjs` (8 tests), the wiring in `tools/debt/debt.mjs` (check, accept, update), `tools/debt/README.md`.
Nothing taken back. No game file, `baseline.json` untouched, no images.

**See it:** `node --test tools/debt/sum.test.mjs`

## Measured
- Real case, `int-n45` without its two `project/dev/scene_doctor` lines. At the tip the old check is already green, because a later line (1440) covers both,
  so I replayed the two merges that needed them: ead30df40 (1416) and 8963080f4 (1421). Old check red at both, new check green at both.
- All 56 first-parent commits of 30 December up to the newest `int-n45`: 6 times the measured value was above every single line
  (`scene_doctor` 4 commits, `rivet_motion` 2), all 6 accepted as sums. These are the places `int-n45` signed by hand.
- The `dev/sim` and `walk_in` reds of your brief do not show on that history: their lines were written in lane commits. I did not reproduce them.
- One history walk: 550 ms. It runs only for a rise that no single line accepts, on `int-*`.
- Tests cover: the 1500 / 1501 example, a branch cut after A, two versions of one branch, unsigned rises (also lines added while resolving a merge),
  a metric shrunk before and after the merge, a merge in progress, `--update`, a file metric. No seeds: nothing runs the sim.

**State:** `lint` all 23 checks pass. `run_tools --all` through the governor: 254 files, exit 0, the 3 quarantined ones not run. Debt tests 28/28.
`run_unit --changed` and `run_scenarios --changed` (against 2f225eca6, my base): nothing to run. `int-n45` has moved on by one merge; a trial merge is clean.

**Outside my folders:** one row in `tools/tests/tool_tiers.json` (the new test is slow, 14 s) and one line in `docs/decisions.md`.
Takes (text) in `C:/Users/kazda/kiro/gtai-masters/n45/debt-sum/`.

## For Athena to decide
- **Fold before `main`.** The sum holds on `int-*` only, as briefed. Recommendation: run `--update` on `int-n45` before it goes to `main`.
  `baseline.json` was last committed on 19 December (81869362f). As `int-n45` stands now nothing depends on a sum.
- **The old one-line rule still hands out room after a shrink:** a line with `to` 1440 accepts 1440 even if the folder fell to 1100 in between.
  The new sum does not do that. I left the old rule alone; folding each night spends those lines.

## Still weak
- `night rehearse` works on a `rehearse-*` branch, so it can still ask for `--debt-reason` where the real merge would be green.
- No sum without history (a shallow CI clone), and possibly none for a lane fast-forwarded into `int-*` or a signature committed apart from its rise. These stay red as before.
- A lane that touches a folder which `int-*` holds only by a sum must sign the total, as it would have before `int-*` signed.
- A later shrink pays off an unsigned rise (the net number is what counts); a shrink with nothing unsigned leaves no credit.
