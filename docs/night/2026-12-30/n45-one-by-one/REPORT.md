# n45 one-by-one: the load gate lets one run through at a time

## Now against before
- Before: 12 waiting node processes, a fake status file: **12 of 12** started at the first opening.
- Now: **1 of 12**; each further start needs a status written after the last one, first come, first served.
- The price is waiting: with the real write rhythm the 12th of 12 starts after 51.5 s (before: all at 8 s).

**Limit:** this holds only for engines started through `runGodot` from a tree that has this commit. A shell
script that calls `"$GODOT_BIN"` itself passes no gate at all (see "Found, not mine").

## Expected, and did it hold
The brief's reading (all waiters read the same open gate) held: 12 of 12, in 3 runs of 3.

## Earlier work
Nothing on this gate in `docs/decisions.md` or `docs/night/`. Used: the FIFO ticket idea of the capture
slot (`gov/win.mjs`) and the reason for the gap in `tools/tests/engines.mjs` (the status lags the machine).

## Landed (`ba0ee3adb`)
- `tools/lib/mem_ticket.mjs` (new): waiting tickets and numbered pass stamps in `<status file>.gate/`.
  A stamp is taken by exclusive create and never held, so no dead or nested run can lock the gate.
- `tools/lib/mem_budget.mjs`: the next run passes on a status written more than 3 s after the last start;
  waiters look about once a second, each at its own moment. A dead run blocks nobody; a ticket untouched
  for 30 s is stepped over. If the governor goes while runs wait, or a run has waited its longest, starts
  are 8 s apart instead of all at once. No status file: nothing waits, nothing is written.
- `tools/lib/godot.mjs`: one line, the perf reservation is also asked before the gate, so runs held by it
  have not already passed.
- Test `tools/lib/mem_ticket.test.mjs` (slow tier) with `tools/lib/mem_ticket_waiter.mjs`; README, decision.
- Nothing taken back. A held mutex file was weighed and not built (journal).

See it: `node --test tools/lib/mem_ticket.test.mjs` (about 20 s, no engine, fake status).

## Measured
| | before | after |
|---|---|---|
| started at the first opening, of 12 | 12 (3 of 3 runs) | 1 (4 of 4 runs, and each test run) |
| 12 starts, fake governor writing every 2.2 s, open every other write (s) | all at 8.0 to 8.1 | 3.1, 7.0, 12.3 ... 46.6, 51.5 |

- The test with the gate's older test file, 17 tests: **20 of 20 runs green** in a row.
- Killed holder and killed next-in-line: the third passes on the same status. Status gone stale mid-wait and
  longest wait reached: the four starts spread over at least 900 ms (400 ms gap set; the test checks the span, not each pair). A second launch of one run
  (the nested `--import` case) and a run beside a living holder both get in at the next status write.
- On the live gate, through normal use by my own unit run: `mem-budget: waiting for its turn before godot
  --import`, and it got in.

## Lint, unit, scenarios
- Lint: all 23 checks pass, the tool tests among them (the commit hook's full lint on `ba0ee3adb`).
- Unit: `--changed=int-n45` ran the **full suite**, because `int-n45` has moved past my fork point: 8755
  passed, 0 failed, 3 skipped. It took 504 s, over the 4-minute rule; my mistake. From the fork point
  (`79e6ba092`) no unit test is needed.
- Scenarios: from the fork point none is reached. The run against `int-n45` I stopped; it has no result.

## Written outside my own files
`tools/README.md`, `tools/tests/tool_tiers.json` (one slow row), `docs/decisions.md` (one line), and
`gtai-n45/gov/status.json.gate/`, which the new gate made when my unit run used it.

No takes and no `frames.json`: nothing a player sees.

## Found, not mine
- Lane scripts start the engine directly and so pass no gate: `build/fc/{film,shots,spans,tapes}.sh` in the
  `n45-frame-cost` worktree (not committed). `tools/handheld/sim.mjs:86` does too. I do not know which way
  the 16 boss runs of 04:11 were started.
- `gov/governor.ps1`: the comment says the gate stays shut for three beats; the code shuts it for one.

## For Athena / the owner
Nothing for the owner. Recommendation: merge early and have running lanes take it, and tell builders that
an engine started by hand from a script is not counted in: use `node tools/dev/run.mjs` or `runGodot`.

## Still weak
- The 3 s settle makes sure the engine count is in the next status, not the CPU mean, which lags about 10 s.
- Headless (`status.json`) and capture slot (`status_win.json`) have a queue each: one of each can start at
  the same instant.
- A run that arrives when the status is already stale starts at once, as before: a dead governor limits
  nobody new.
- Past the longest wait, the last in a long queue waits 8 s for each run ahead.
- A perf reservation made while runs already queue at the gate still releases them together.
- Tried on Windows only, and not with 12 real engines.
