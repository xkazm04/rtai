# n39 tooling: report

Lane `n39-tooling`, worktree `C:\Users\kazda\kiro\gtai-wt\n39-tooling`. Pure tooling: no flag, no game code,
no digest can move. All five items of the brief are done; three more things came out of rehearsing
tonight's merge on a throwaway worktree, and they change what the 02:00 merge will cost.

## Design note, in three lines

1. Each cost had one cause I could show in the tree: DLLs from 2026-11-19 against a `native/` of 2026-12-02
   that `wt_init` called fresh; film snapshots kept "for the next compare" at 2 GB each; a night done by hand;
   a lint that re-judged 3330 unchanged files and an import that ran on every script edit.
2. The fix in each case is a record of what a thing was made from (a build stamp, a lease, a pass cache, an
   import stamp) so the tool can tell "this is still true" from "this is stale", and says which in one line.
3. Then I ran the result against tonight's real lanes. That found more than the tests did (see "What the
   rehearsal caught").

## The five items

| # | item | state | evidence (masters `gtai-masters/n39/tooling/`) |
|---|---|---|---|
| 1 | the three red tests, stale DLLs | **done** | `01` before: 3 failed on `Out of bounds get index '6'`. `02` after the rebuild: 4 passed. `24`: the whole unit suite, **6780 passed, 0 failed, 4 skipped**. `04`: sync dry run, 11 worktrees. `17`: `wt_init` on a lane with the old pair says STALE, exit 3 |
| 2 | Temp filled by snapshots | **done** for film and gate; mutate looked at and left as it was, on a measurement | `06`: a real snapshot is created (40.6 s), released (9.6 s), nothing left. `29`: what the first run in a fresh snapshot costs (+15 s). `05`: the sweep's dry run. 8 lease tests incl. a child killed with SIGKILL. `28`: the mutate measurement |
| 3 | the night by hand | **done**, and two commands past the brief | `07` status (3.8 s), `08` merge dry run, `23` rehearsal of all ten lanes (3 min 36 s), `25` the real merge on a scratch integration worktree (3 lanes, 40.7 s), `27` the real setup of a scratch one-lane night (32.9 s, DLLs FRESH), `26` collect, `09` clean (dry run only: nothing of mine to remove). 23 tests on real throwaway repos |
| 4 | the inner loop | **done**, three cuts | `00-timing-table.txt`; `12`, `14`, `16`, `18` |
| 5 | how to play tonight's build | **done** | `PLAY-n39-tooling-lane.md`, `19`, `20` (three lines smoke-run headless) |

### 1. Native DLLs

Cause, verified: every worktree (main, int, ten lanes) held the same two DLLs dated 2026-11-19 16:22;
`native/` last changed 2026-12-02 (`flow_stats` grew to index 6). `wt_init` compared `HEAD:native` of donor and
tree, which says nothing about what a DLL was built from. No tree had a built godot-cpp.

- Rebuilt both targets from this tree's `native/` (scons `-j4`, alone, under the governor): 4 min + 4 min.
- `tools/native/build.mjs` builds only when stale, waits for the governor, and writes a build stamp beside the
  DLLs (the git tree object of `native/` + each DLL's hash). `--check` is one line, exit 0 / 1 / 3.
- `tools/native/sync.mjs [--dry-run]` copies a fresh pair + stamp into every worktree on the same `native/`,
  skips other code, reports `IN USE`. **Not run for real tonight** (the lanes are in use).
- `wt_init` refuses a donor's stale DLLs (exit 3; `--allow-stale` copies them, loudly), prefers a fresh donor,
  exits 3 on its own stale pair. `run_unit` prints a `note:` for a stale or missing pair. `just native` and
  `morning.mjs`'s native step go through `build.mjs`, so a hand build is stamped too.

### 2. Temp

Cause, verified: `compare.mjs` printed "kept the temp checkout ... --clean removes it", the gate removed only
with `--clean`, nothing else ever removed a `gtai-film-<sha>`: about 2 GB per filmed commit.

- `tools/lib/snapshot.mjs`: every process that uses a snapshot holds a lease; the last one out removes it at
  exit (also Ctrl-C). A killed owner leaves a dead lease, reaped by the next snapshot of any commit or the sweep.
- The price, measured: 30-40 s to create, +15 s for the first Godot run in it (27.6 s against 12.4 s for the
  second), 10 s to remove: about a minute per `--rev` take. `GTAI_SNAPSHOT_KEEP_MIN=<n>` keeps an idle
  snapshot n minutes for a queue of films of one commit. Default 0, as tonight's rule says.
- `tools/merge/sweep.mjs [--older=<min>] [--apply]`: age, size, owner (run ledger, locked worktree, mutate
  lock, lease, or a running process whose command line names the folder), orphan markers, one verdict line.
- `tools/bosses/take.mjs`: unify's file; it makes no snapshot and deletes its avi. Not touched.
- Mutate: I made it remove its worktree at the end, ran it for real, and **reverted**: the fresh worktree paid
  a 277 s baseline for one small test (the import), a kept one pays seconds. It keeps one 2 GB worktree per
  checkout root as before (pid lock; the sweep and `night clean` take an idle one). What stayed:
  `--remove-worktree` now removes on every way out of the run, not only a clean end.
- Other temp makers (the hook's index export, merge-clash, release-compile, the gauntlet takes) already remove
  theirs in a `finally`; what a kill leaves is the sweep's.

### 3. `tools/night/`

`node tools/night/night.mjs <command> --night=<name>`: **setup** (add / re-point / keep, fast-forward, fresh
DLLs, wt_init, the table), **status**, **collect** (new), **rehearse** (new), **merge**, **clean**. Merge is
`morning.mjs` with night steps, so its conflict advice, resume state and step guard are reused.

### 4. The inner loop: before -> after

| what | before | after |
|---|---|---|
| full lint, nothing lint-relevant changed since it was green | 5 min 35 s | **6.8 s** |
| gdformat + gdlint over 3330 files | 82 s + 93 s | 0.5 s |
| tool tests in that lint (203 files) | 154-220 s | not re-run when nothing they read changed |
| full lint after a `tools/` edit | 5 min 35 s | 3 min 02 s to 3 min 47 s (the tool tests) |
| pre-commit hook, a tooling commit, lint green just before | 3 min 54 s | **10-11 s** |
| pre-commit hook, a tooling commit, tool tests must run | 3 min 54 s | 60 s |
| pre-commit hook, one project script staged | 17.1 s | unchanged |
| `run_unit --changed` after editing one leaf script | 33.6 s | **13.9 s** (the 20.1 s import is skipped) |

Map building was not the cost (`realIndex` 90 ms). The caches are by content, never mtime; a failing file is
never cached; the gates (`tools/evidence/run.mjs`) never use them; `--no-cache` and `--import` force. Control
run: a syntax error planted in an edited script is still caught with the import skipped.

### 5. The play page

`node tools/play/play.mjs` prints ready-to-paste lines (PowerShell, absolute paths, `--position 0,1440`) for
nine modes, one per boss for the arena, and writes `build/play/PLAY.md` with the night's switches and 127 dev
entries. Only `tools/play/modes.json` is typed by hand, and its test checks it against the tree, so a retired
flag or a moved scene fails lint.

## What the rehearsal caught (and the 02:00 merge now avoids)

`night rehearse` really merges all ten lanes on a throwaway worktree, lints after each, runs the tool tests
once and the debt check, and does not stop at the first red. Five runs tonight; the first two found:

1. Every lane's lint ran the fast tool tier (a flag row is a tool-test input): about 3 min a lane, 25-30 min
   of a 45 min window. Now the per-lane lint is `--no-tool-tests` and they run once. Measured on the real
   merge: about 13 s a lane.
2. From the fifth lane on the lint was red on the debt ratchet only: the merge would have stopped six times
   for what the debt fold settles once. A debt-only red lint no longer stops it.
3. My own `pass_cache.test.mjs` failed under the hook's cache variable. Fixed before any lane could meet it.

Also for the merge: two lanes that add a flag row into the same gap of `launch_flags.json` conflict as text
and not as a table; `tools/merge/json_merge.mjs` merges tables key by key and stops, naming the value, only
when both sides changed the same one.

## Commands for the merge

At 01:15 the merge had already begun by hand (impact, foes and vehicles are in `int-n39`). Everything below
works on that state; a lane that is already merged is a no-op. Run from this worktree (the tools exist only
on `n39-tooling` until it is merged), Git Bash:

```bash
cd /c/Users/kazda/kiro/gtai-wt/n39-tooling && source C:/Users/kazda/kiro/gtai-cap/gov/env.sh

# 0. now, before int's next gate: fresh DLLs into int (seconds). The three "known failures" end here.
node tools/native/sync.mjs --to=C:/Users/kazda/kiro/gtai-wt/n39-int

# 1. where the lanes stand, and what they left for the page
node tools/night/night.mjs status  --night=n39
node tools/night/night.mjs collect --night=n39 --out=C:/Users/kazda/kiro/gtai-masters/n39/lanes.md

# 2. everything the rest of the merge will hit, on a throwaway worktree (about 4 min, changes nothing)
node tools/night/night.mjs rehearse --night=n39

# 3. the rest of the merge: tooling first (int then lints with the caches), then the lanes not merged yet
L=tooling,bossart,gfx,ghosts,rivet,squad,unify
node tools/night/night.mjs merge --night=n39 --lanes=$L --debt-reason="n39: ten upgrade lanes behind --n39"
#   a STOP names the files; fix in gtai-wt/n39-int, commit, then the same line with --resume

# 4. after: fresh DLLs for every other worktree (main too), Temp, the owner's page
node tools/native/sync.mjs --dry-run && node tools/native/sync.mjs
node tools/night/night.mjs clean --night=n39 --older=60            # look, then add --apply
cd /c/Users/kazda/kiro/gtai-wt/n39-int && node tools/play/play.mjs --out=C:/Users/kazda/kiro/gtai-masters/n39/PLAY.md
```

The merge's own steps after the lanes: `native` (sync, skipped when fresh), the tool tests, the unit suite
(7 min here under load), the scenarios, then the debt fold. The same commands are in masters as
`MERGE-COMMANDS.txt`.

## What landed

| commit | what the director gets |
|---|---|
| `a1bcdd005` | fresh native DLLs that stay fresh (stamp, build, sync, wt_init), snapshots that remove themselves, the sweep, `night setup/status/merge/clean` |
| `1d3303f08` | lint pass cache, tool-test record, import skip; the play page |
| `bd58621d0` | data tables merge row by row; `just native` stamped |
| `2b8896f52` | `night rehearse`; per-lane lint without the tool tests; tool tests off the hook's cache |
| `8772b8358` | a debt-only red lint does not stop the merge; int starts with a warm lint cache |
| `c2314f0c2` | `night collect`; stale lint spill files removed |
| `7b7cf9487` | merge and rehearse name lanes with uncommitted work; rehearse takes every lane by default |
| `c7bc3dfde` | `--remove-worktree` on every way out of a mutate run; `run_scenarios` notes stale DLLs; `night help` |
| `33e5210c9` | whole paths in the uncommitted-work note; the rehearsal verdict `NEEDS --debt-reason` |
| `ae87cfc82` | a new lane's first lint starts from a warm pass cache |
| `71125e1fa` | `play.mjs --dry-run` |
| (last) | this report and the journal's close |

Tried and dropped: junctions or hard links to the donor's import cache for snapshots (a snapshot run would
rewrite a live lane's cache); a lint check that fails commits on a stale DLL (it would block nine lanes for an
artifact they cannot build quickly); removing mutate's worktree by default (277 s baseline in a fresh one);
my first probe file for the inner loop (`sim_clock.gd`, reached by 267 files, so "one file" ran 4678 tests).

## Shared edits

- `justfile`: the `native` recipe, one line, so a hand build is stamped.
- `docs/decisions.md`: seven DECISION lines.
- `tools/merge/morning.mjs`, `preview.mjs`, `clash.mjs` (in my row): `mergeLane` exported, table merge, the
  native step through `build.mjs`.
- No file under `project/`. Probe edits to two scripts were reverted (`git status project` is clean).

## Close

- Tree: clean at the last commit; nothing under `project/` differs from the base, so no digest can have moved.
- Lint: `node tools/lint/lint.mjs` at `71125e1fa`: all 22 checks pass (the 203 tool-test files inside it, 200 s).
- Unit: `run_unit --changed` against main: 11 passed, 0 failed. The whole suite on the rebuilt DLLs, earlier:
  6780 passed, 0 failed, 4 skipped.
- Scenarios: `run_scenarios --changed` (the director's `--n39` row reaches 36 of them): 36 passed.
- The merge as of the last rehearsal (01:11, masters `33`): **10 of 10 lanes merge**, lint green after each
  (debt ratchet aside), tool tests green on the merged tree, verdict `NEEDS --debt-reason`: the merged debt is
  over by ONE unaccepted line, `project/features/combat/squad/arena_squad.gd grew from 203 to 211 lines`.
  Either squad accepts or trims it, or the fold takes it with the reason.
- What the lanes had left at 01:15 (`35-close-collect-page.md`): 8 of 10 reports committed (gfx and squad not
  yet), all ten with a `frames.json` whose files exist, 156 takes, 887 MB.
- Not done, by the brief's own limit: `sync.mjs` and `clean --apply` were never run against other worktrees
  or other lanes' Temp folders. Every lane but this one still runs the 2026-11-19 DLLs until step 0 above.

## Takes worth two minutes, best first

1. `00-timing-table.txt`: every number above with its capture.
2. `MERGE-COMMANDS.txt`: the merge as commands.
3. `33-night-rehearse-0111.txt`: ten lanes merged for real in 3 min 30 s, and the one debt line left.
4. `24-unit-full-suite-fresh-dlls.txt`: 6780 passed, 0 failed.
5. `PLAY-n39-tooling-lane.md`: the page the owner starts from (regenerate it on int after the merge).
6. `35-close-collect-page.md`: what each lane had left at 01:15, with the missing pieces named.

## Calls for the owner

None about how the game plays or looks. One for the director, with my recommendation: snapshots are now
removed when their last user exits, which costs about a minute per `--rev` take (create, first-run import
check, remove). If the lanes film queues of one commit, put `export GTAI_SNAPSHOT_KEEP_MIN=15` in
`gtai-cap/gov/env.sh`: idle snapshots then live 15 minutes and are still reaped. I would set it.

## What I would do next

- `night setup` has made one scratch lane for real; ten lanes with `--reuse` is the next night's first test of it.
- The hook exports the index (13.6 k files, about 8 s) whenever the tree has unstaged edits: half of the
  17 s a one-script commit costs.
- The tool tests are 3 to 4 minutes sequential under the governor; the twenty slowest files are most of it.
- `night collect --json` is ready to feed the morning page; the page itself is still made by hand.
