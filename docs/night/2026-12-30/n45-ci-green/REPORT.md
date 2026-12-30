# n45 ci-green: report

**Now against before**
- The stop test: under load on Linux red in 23 of 50 runs before, 0 of 50 now.
- The import: cut off at 10 min before, although a healthy cold one takes 343 to 652 s on GitHub; now 20 min.
- `tests` and `evidence` start from an import saved by the last green main and import only what differs.

**Expected, and whether it held.** Slow and not hung: held. I expected the art to have grown; it had not since
the last green run (2582 imported files in both). The kill was suspected to be faulty: it is not.

**Causes** (numbers in JOURNAL.md)
- Import: the runner's speed. In 12 finished imports its time rises with that of the script load beside it; 6 of
  the 12 were within 10 s of 600 s or over it. The same commit's `import` job finished in about 6 min.
- Grandchild: SIGKILL returns before the target has died. 23 of 100 first looks found it running, each with the
  SIGKILL pending; all dead within 17 ms. `killTree` is unchanged.

**Earlier work used.** n15's zombie note above the test (kept, moved to `tools/lib/proc_gone.mjs`); n39's import
stamp and class cache; the scons cache in `ci.yml` as the pattern.

**Landed**
- `tools/lib/godot.mjs`: `IMPORT_TIMEOUT_MS` 20 min for every `--import` that names no limit of its own.
- `tools/lib/proc_gone.mjs`, used by both test files of the launcher: waits up to 10 s for a grandchild that lives
  60 s, so its own exit cannot pass for a kill.
- `tools/tests/run_unit.mjs`: a timeout says after how long and at which file.
- `.github/workflows/ci.yml`: the saved import, a 40 min limit on the `import` job, the logs of a red `tests` run kept.
  The `import` job still imports cold on every push.

**Taken back.** Nothing.

**Measured here**
- Fresh copy of `project/` with new file dates and only `.godot/imported` restored (Windows): 0 files reimported,
  66 s. With one picture replaced and one imported file truncated: exactly those 2. With one imported file deleted:
  exactly that 1. Afterwards 2581 of 2582 imported files equal the donor's; the other is the replaced picture.
- `godot.test.mjs` tree kill under the same load: 50 of 50. With `killTree` broken on purpose (parent only) the
  three kill tests go red.

**State.** Lint: all 23 checks pass, tool tests included. Unit and scenarios with `--changed=int-n45`: nothing reached,
nothing run. One real `run_unit --import --select=test_dev_flag_rows`: 3 passed. No full suite.

**One command.** `node --test tools/lib/godot_stop.break.test.mjs`

**Only a push can prove**
- that the workflow runs as written (I checked that it parses), and that the cache is saved and found;
- how much time it saves there. The first push has no cache and imports cold; `tests` and `evidence` gain from the second.
- that Linux skips the restored files as Windows does. If not, they import cold: slower, not red.

**Outside my folders.** `docs/decisions.md` (2 lines), `tools/README.md` (half a sentence). No takes: nothing to film.

**For the owner.** Nothing to decide.

**Still weak**
- The red import's own log was not kept, so "slow" for that one job is inferred: its fuzz test took 24.5 s against 17.8
  to 22.5 s in the three green runs before.
- A saved import is about 1 GB (1160 MB before compression) of the 10 GB GitHub gives; each change of art on main adds one
  and the oldest fall out, the scons caches among them.
- An import that really hangs now takes 20 min to go red.
- `evidence` was red on 19 December (twice) and 22 December for the same kind of reason: scenarios cut at 1500 s, none
  failed. main already gives them 40 min; I changed nothing there.
- `tools/merge/step_guard.break.test.mjs:163` also looks at a killed process once. Not mine, not seen red.
