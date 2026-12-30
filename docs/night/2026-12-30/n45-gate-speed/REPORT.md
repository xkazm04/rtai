# n45 gate-speed: report

**Now against before** (same 4.7.2 build, shared loaded machine)

| Full suite | Before, one engine | `--parts=3` | Result both times |
|---|---|---|---|
| Unit + integration | 633 s | 295 s | 8733 passed, 0 failed, 3 skipped |
| Scenarios | 796 s | 306 s | 71 passed |
| Both | 1429 s (23.8 min) | 601 s (10.0 min), 2.4x | |

**Not wired into the merge yet.** The gate still runs both without flags (see "For you to decide"), so a
finished piece reaches the integration branch no sooner until that is changed.

**Expected, and whether it held.** I expected close to 3x. It did not: unit is 2.15x, scenarios 2.6x.
The unit run that was split skipped a 49 s import the first run paid; without it on both sides unit is 1.98x,
right at the line of "twice". The longest unit part ran 178 s of the 295 s; the rest was mostly waiting for the
governor, which starts engines one at a time. On a quiet machine it should be better; not measured.

## Same tests, nothing lost
- Unit: the two JUnit reports hold the same 8736 cases (file, name, status) and the logs the same 2815 leak
  lines. All 1472 files reported. **No test showed a dependency on what ran before it.**
- Scenarios: the same 71 names with the same results. No budget line was missed beside the other parts.
- Planted faults, each run with `--parts=3`, all exit 1:

| Planted | Unit | Scenario |
|---|---|---|
| fails | red after the usual re-run | red, named |
| crashes the engine (`OS.crash`) | red; all 4 files of the dead part named | red; named as never reported |
| does not parse | red; the file named, and its SCRIPT ERROR | red, named |

## Load while measuring (30 s samples, the whole machine)

| Run | cpu % | ram % | engines running |
|---|---|---|---|
| unit, one engine | 69 | 55 | 4 |
| scenarios, one engine | 65 | 53 | 5 |
| unit, 3 parts | 72 | 55 | 6 |
| scenarios, 3 parts | 71 | 54 | 7 |

Someone tightened the governor during the scenario baseline (a new engine now needs cpu/ram at 70 % or less,
before 74 %, and n45 headless engines run at below-normal priority). One run each, so read the ratios as about 2x to 2.5x.

## What landed
- `--parts=<n>` and `--part=<i>/<n>` on `run_unit.mjs` and `run_scenarios.mjs` (`tools/tests/parts.mjs`,
  `engines.mjs`, `unit_parts.mjs`, `scenario_parts.mjs`, `parts.test.mjs`). Without them nothing changes.
- Files are split by each one's wall time last run; `tools/tests/part_times.json` is the committed start.
- Each part has a private `user://`, so the parts cannot meet in settings, saves or logs.
  `tools/tests/part_together.json` (files that must share a part) is empty, with the reason in it.
- `load_all` runs beside the parts: a short extra engine, so `--parts=3` is four engines for about a minute.
- Nothing was taken back.

**Parts under 4 minutes.** Unit yes (170-178 s). Scenarios with 3 parts no (274-287 s). With `--parts=4`
yes (207-215 s, 71 passed), but the whole run took 495 s because the fourth engine waited for room. So 3 on a
busy machine.

`--part=2/3` was run on the unit suite: 465 files, 2879 passed, 2 skipped, 172 s of engine time. The other
two parts were not run alone; that the three committed splits cover every file exactly once is checked.

## One command to see it
    node tools/tests/run_unit.mjs --parts=3 && node tools/tests/run_scenarios.mjs --parts=3

## Earlier work used
09 CH-04 (the state guard restores the baseline after each script, which is why a split is safe), CH-08 (the
import stamp, unchanged), `ci-green`'s import limit and timeout note, the run ledger's CONTENDED and re-judge
(each part counts its siblings, since the ledger cannot: they share one process), `TestTmp`. I found no
earlier attempt at splitting the suites in `docs/`.

## Lint, unit, scenarios
- Lint: all 23 checks pass, tool tests included (commit hook).
- Full unit and scenario suites: green with and without parts, as above. `project/` did not change between
  those runs. The last commit changes only how a crashed scenario part is counted (tool test).
- `--changed=8f378a8c9` (my base): unit and scenarios both say nothing to run.
- `--changed=int-n45` did not finish within my 300 s and 200 s limits and was stopped: `int-n45` had moved on,
  so it took in other lanes' files. No verdict from those two.

## Outside my own folders
`tools/README.md` (a section on the flags), `docs/decisions.md` (one line), this folder. `AGENTS.md`,
`.github/`, `tools/night/` and `tools/evidence/` are untouched. No takes and no `frames.json`: a tool has
nothing to film.

## For you to decide
1. **Use it in the merge gate:** add `'--parts=3'` to the unit and scenario rows at `tools/night/merge.mjs:40-41`
   (`night_merge.test.mjs` pins those lines; `smoke.mjs --gates` has its own call). **I recommend yes**: it is
   what makes the owner's wait shorter.
2. **GitHub:** later, three jobs with `--part=1/3` to `3/3`. Recommend after one trial: Linux was not tested.

## Still weak
- A whole unit run **without** parts is near its own limit: GUT took 476 s of the 600 s allowed here. A slower
  machine will read a healthy suite as a timeout. Parts avoid it; the plain run is unchanged.
- `part_times.json` ages. Refresh it by copying the figures from `build/test-results/part-times.json`; there is
  no command for it. New files get the median until then.
- With parts, a test that leans on what is in this machine's real `user://` would now differ. None did.
- `just evidence` does not pass `--parts`.
- Windows only so far (`XDG_DATA_HOME` is set for Linux but untried).
- A runner killed from outside leaves `gtai-parts-*` folders in Temp.
