# n39 tooling: journal

## Design note (22:05)

What I saw on the base, each cause checked in the tree before building:

1. Stale DLLs. Every worktree (main, int, ten lanes) holds the same two DLLs dated 2026-11-19 16:22; `native/`
   last changed 2026-12-02 (6283f3a23, e93e59b1b: `FS_BODY_STOPS`, flow_stats index 6). The three red tests die on
   `Out of bounds get index '6' (on base: 'PackedInt32Array')`: the old DLL returns a shorter array. `wt_init`'s
   stale check compares `HEAD:native` of the donor and the tree, which says nothing about what the DLL was BUILT
   from, so it called these fresh. No tree has a built godot-cpp either, so the rebuild is a full one.
   Chosen: a build stamp beside the DLLs (`native tree object + DLL hashes`), written only by a build command;
   wt_init / sync / the night tools judge freshness from the stamp, and an unstamped DLL older than the last
   `native/` commit is stale. Rejected: mtime alone (a copy keeps or loses it), hashing the DLL against nothing.
2. Temp. A film snapshot is a 1 GB checkout + the 1.1 GB import cache, keyed by commit, kept "for the next
   compare" by default (`compare.mjs` prints "kept ... --clean removes it"; the gate the same). Ten lanes times
   a few filmed commits is the 77 GB. The existing `tools/merge/sweep.mjs` only fires after 6 h.
   Chosen: leases (one pid file per user of a snapshot) in `tools/lib/snapshot.mjs`; the process that ensured a
   snapshot releases it at exit and the last one out removes it; a killed owner leaves a dead lease that the next
   ensure or the sweep reaps. `--keep` stays possible. Rejected: junctions to the donor's cache (a snapshot run
   would rewrite a live lane's import cache; a forced worktree remove through a junction could eat the donor).
3. The night. `tools/merge/morning.mjs` already merges in order with resume; nothing sets lanes up, shows their
   state, or lints per merge. Chosen: `tools/night/` as thin tested commands over wt_init, morning and the sweep.
4. Inner loop: measure first (below). 5. Play page: generate from `tools/dev/entries.mjs` + the flag registry.

Order: 1 (the build runs in the background, -j4, alone), 2, 3, 4, 5.

## Cycle 1 (21:59 - )

- 22:01 before: `run_unit --select=test_city_cop_fire,test_city_police_run` on the lane's DLLs: 1 passed, 3 failed
  (masters `01-before-stale-dll-unit.txt`).
- 22:02 `scons target=template_debug -j4`: full godot-cpp + sim, 4 min 06 s (governor cpu 46 % before).
- 22:07 after: the same `run_unit --select`: 4 passed, 0 failed (masters `02-after-rebuilt-dll-unit.txt`). Cause confirmed.
- 22:12 `node tools/native/build.mjs --jobs=4` (the new tool): release target built, both stamped, 241 s
  (masters `03-native-build.txt`); `--check` says FRESH; `sync.mjs --dry-run` would copy into 11 worktrees
  (masters `04-native-sync-dry-run.txt`). Not run for real: the lanes are in use tonight.
- Landed: `tools/native/{stamp,build,sync}.mjs` + tests (9), `wt_init` refuses a stale donor DLL, prefers a
  fresh donor, exits 3 on its own stale DLLs (`--allow-stale`), `run_unit` notes a stale/missing pair,
  `morning.mjs`'s native step goes through `build.mjs`.

## Cycle 2 (22:13 - 22:20): Temp

- Cause checked: `compare.mjs` printed "kept the temp checkout ... (about 1.7 GB; --clean removes it)" and the
  gate only removed with `--clean`; nothing else ever removed a `gtai-film-<sha>`. Tonight Temp holds 10
  orphan `gtai-film-*.gtai-snapshot` markers from last night (their folders were deleted by hand).
- Landed: leases in `tools/lib/snapshot.mjs` (the last user out removes the snapshot at process exit or
  Ctrl-C; `GTAI_SNAPSHOT_KEEP_MIN` keeps an idle one; dead leases reaped by the next ensure), 8 tests incl.
  a child killed with SIGKILL and two processes on one snapshot. compare / film / gate messages say what
  happens to the checkout. `tools/merge/sweep.mjs`: `--older=<minutes>`, lease + command-line ownership,
  orphan markers, a verdict line; 5 tests.
- Measured on this tree: snapshot create 40.6 s, release 9.6 s (masters `06-...timing.txt`). That is the
  price of "remove at exit" per `--rev` take; a lane that films a queue of one commit sets
  `GTAI_SNAPSHOT_KEEP_MIN=15`. Default stays 0: tonight's rule is delete in the same step.
- Not touched: `tools/bosses/take.mjs` (unify's; it uses no snapshot and already deletes its avi).
- Mixed versions tonight: the other nine lanes run the old snapshot code (no leases). A snapshot made by old
  code has a one-line marker; the new code neither reaps nor removes those (the sweep's age rule does). I ran
  no film/gate snapshot on a shared commit; the timing probe used its own kind (`gtai-n39probe-*`).

## Cycle 3 (22:20 - 22:40): the night commands

- `tools/night/night.mjs setup|status|merge|clean` + `lib.mjs`, 12 tests on real throwaway repos.
  merge is `morning.mjs` with night steps (lint per merged lane, DLL sync before build, unit + scenarios
  once, debt fold), so its conflict advice, resume state and step guard are reused, not copied.
- Real dry runs against tonight's ten lanes: status 3.8 s (masters `07`), merge `--dry-run` (masters `08`),
  clean dry run (`09`; it kept a `gtai-lintscope-*` folder because another lane's hook was running in it:
  "keep: a running process names it"), setup `--dry-run` (`10`).
- Baseline for item 4: full `node tools/lint/lint.mjs --timing` here: 5 min 35 s; tool-tests 154 s,
  gdlint 93 s, gdformat 82 s, everything else under 6 s together.
