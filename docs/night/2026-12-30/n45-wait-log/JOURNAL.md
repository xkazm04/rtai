# n45 wait-log: journal

Seen: `mem_budget.mjs` prints `mem-budget: waiting for ...` and keeps nothing, so nobody can say how long builders wait.
Worst: the printed line has no duration at all, and not even the end of the wait.
Different: with `GTAI_WAIT_LOG` set, each wait is one line and `wait_report.mjs` sums it. Tell: run anything at a shut gate and read the file.
Searched `docs/decisions.md` and `docs/night/`: only n45-one-by-one touches the gate (its FIFO and test harness are used here).
