# n45 one-by-one: the load gate lets in one engine at a time

**Seen (05:12):** `waitForBudget` only reads the status file; it records nothing. Test with 12 real waiting
node processes and a fake status file: at the first opening **12 of 12 passed** (3 runs of 3). The cause in
the brief holds. **Worst:** "there is room" is one answer that every waiter reads for itself.
**Different after:** each pass leaves a stamp; the next needs a status written after it. Same test: 1 of 12.

Searched `docs/decisions.md` and `docs/night/`: nothing on this gate. Read: `gov/governor.ps1` (opens every
other beat when there is room), `gov/win.mjs` (FIFO tickets for the capture slot: the queue idea is used),
`tools/tests/engines.mjs` (8 s between starts, "the status is a few seconds behind": the reason for a settle).

## Two ways to take one opening
- A: a mutex file (`wx`), held for check + stamp, broken when its holder is dead. Lost: two waiters that both
  see the dead holder can remove each other's fresh lock; closing that needs a second lock.
- B (kept): numbered stamps `p-<n>`, created with `wx`, never held. All who saw `n` try `n+1`; one gets it.
  Nothing to break, and a dead or nested holder cannot block longer than one status write.
