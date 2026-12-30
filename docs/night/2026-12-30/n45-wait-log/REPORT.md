# n45 wait-log: who waited for an engine, and how long

## Now against before
- Before: a launch that waited printed one line without a duration; nothing was kept.
- Now: with `GTAI_WAIT_LOG` set, each wait is one line (when, tree, what for, seconds, why), and `node tools/lib/wait_report.mjs <file>` sums it.
- **It is not on yet.** It needs the line below in `gov/env.sh`, and it counts only trees that have this commit.

## To turn it on (Athena; `gov/` is not mine)
In `C:/Users/kazda/kiro/gtai-n45/gov/env.sh`:

    export GTAI_WAIT_LOG=C:/Users/kazda/kiro/gtai-n45/gov/waits.jsonl

That does not count the wait for the one window, which `gov/win.mjs` does itself. For that, add `appendFileSync` to its
`node:fs` import and `basename` to its `node:path` import, and this line after the `unticket();` that follows the loop (not tried):

    if (said && process.env.GTAI_WAIT_LOG) try { appendFileSync(process.env.GTAI_WAIT_LOG, JSON.stringify({ schema: 'gtai.wait/1', at: new Date().toISOString(), tree: basename(process.cwd()), for: 'take', s: Math.round((Date.now() - t0) / 100) / 10, why: 'window' }) + '\n'); } catch {}

## A first measurement (one run, my tree, 19:59 to 20:05 on 30 December)
`run_unit.mjs --select=test_crowd_readback`: three waits, **289 s** in all (108.9, 77.2, 103.0; median 103.0), for a test log of 80 s.
processor 200 s (69 %), turn 89 s (31 %), memory 0. That is 10.7 % of a 45-minute builder for one unit run. One run on a busy
machine, not an average.

## Expected, and did it hold
Expected: no cost without a wait. Held. Ten fresh processes each, in turn, old and new module, fake open status, no engine
(medians, min..max, ms):

| | load module | pass the open gate | whole process |
|---|---|---|---|
| before | 6.4 (5.5..7.2) | 2.9 (2.7..3.7) | 52.6 (48.7..62.1) |
| after | 6.6 (6.1..7.1) | 3.1 (2.7..3.2) | 54.5 (48.5..59.8) |

The differences are inside the spread. No file was written. This times the gate, not an engine start: ten real engines each
would have measured the machine's load, or needed a fake status that goes around the live gate.

## Earlier work
Only n45-one-by-one touches the gate. Its queue is unchanged; its waiter process and fake governor carry the new test.

## Landed
- `tools/lib/mem_budget.mjs`: the line, written once when the wait ends; errors ignored. `why` is the reason that took the
  most seconds, `split` has all of them. No `godot.mjs` change.
- `tools/lib/wait_report.mjs`: by tree (sum, seconds of the clock, share of `--builder-min`, 45), by reason, median, longest ten.
- Tests: `mem_budget.test.mjs` (+5), `wait_report.test.mjs` (4, new), `mem_ticket.test.mjs` (+1: ten launches that must wait, at
  once, ten whole lines). The test waiters clear `GTAI_WAIT_LOG`, so test runs do not write into the real file.
- README paragraph, decision line. Nothing taken back.

See it: `node --test tools/lib/mem_ticket.test.mjs` (about 30 s, no engine).

## State
- `mem_budget`, `wait_report`: 17 of 17. `mem_ticket`: 10 of 10.
- Lint: all 23 checks pass, tool tests included (one inherited debt rise, `dev_loc` of `project/dev/chase_clean`, not mine).
- Unit: `test_crowd_readback` 4 passed, 0 failed. Scenarios: none, no game code changed.

Outside `tools/lib/`: `tools/README.md`, `docs/decisions.md`, this folder. No takes, no images, nothing a player sees.

## Found, not mine
Nothing a player would see.

## For the owner
Nothing.

## Still weak
- A run killed while it waits (a caller's timeout, Ctrl-C) leaves no line, so the longest waits can be the missing ones.
- "processor" and "memory" are read from the status with the n45 governor's marks (cpu 62, ram 72; `GTAI_WAIT_CPU_PCT`,
  `GTAI_WAIT_RAM_PCT`). Its engine-count limit and its shut beats both count as "turn". If its marks change, these must follow.
- Waits for a perf reservation (`reservation.mjs`) are not logged.
- The share of a builder's time is against a number you give, not a measured builder's day.
