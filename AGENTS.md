# AGENTS.md - RTAI: Uprising (internal id `gtai`)

Every human and agent working here is bound by [`STANDARDS.md`](STANDARDS.md). This file is the
short operational view; when the two disagree, STANDARDS wins. Deviations are written to
[`docs/decisions.md`](docs/decisions.md) as `DEVIATION <RULE-ID>` lines with a re-check trigger.

Public-facing strings say **RTAI** ("Robot Theft A.I."). Code, paths and PoF ids keep `gtai`.

## Commands

Godot is found by `tools/lib/godot.mjs`: `GODOT_BIN`, then `POF_GODOT_BIN`, then a git-ignored
`tools/local.json` (`{"godot": "<path>"}`), then known install paths (incl. `../gtai-spike/tools/godot`),
then `godot` on PATH; it checks the version against `versions.toml` and fails with one line if not
found. Every runner goes through it: timeouts kill the whole process tree (the `_console.exe` spawns
the real engine as a child) and keep the partial log. The shell commands below still need `GODOT_BIN`.

| Command | `just` recipe | What it does |
|---|---|---|
| `node tools/lint/lint.mjs [--timing] [--no-cache]` | `just lint` | every lint check, plus plug-ins in `tools/lint/checks/` (`checks/README.md`) and the tool tests (fast tier in the commit hook, all otherwise); gdformat/gdlint skip files that already passed with the same bytes, and the tool tests are not re-run when nothing they read changed since they passed (`--no-cache` judges all; the gates always do) |
| `node tools/tests/run_unit.mjs` | `just test` | headless import, then GUT over `tests/unit` + `tests/integration` |
| `node tools/tests/run_unit.mjs --changed` / `--select=<basenames>` / `--test=<name>` / `--fast` / `--failed` | | the inner loop: `--changed` maps your diff to the tests that reach it (`tools/tests/test_map.mjs`); a red run writes `build/test-results/unit-triage.json`; a leaking test script fails unless `tools/tests/leak_allow.json` lists it |
| `node tools/tests/run_scenarios.mjs [--changed[=<ref>]] [--only=<names>]` | `just scenarios` | the scenario suite; `--changed` runs only what the diff reaches (`tools/tests/scenario_map.mjs`) |
| `"$GODOT_BIN" --headless --path project -- --replay=<file>` | | re-runs a `gtai.replay/1` log; exit 0 identical, 1 diverged, 2 unreadable (SIM-05) |
| `node tools/evidence/run.mjs` | `just evidence` | lint, unit, scenarios, parity, bench; writes `build/evidence/<kind>.json` (`pof.godot-evidence/1`) |
| `node tools/tests/run_tools.mjs [--fast\|--slow\|--all] [--changed] [--list] [--times]` | | the Node tooling's own tests: EVERY `tools/**/*.test.mjs` (a new dir is gated with no edit here), tiered by `tools/tests/tool_tiers.json` (slow and quarantine need a reason). The commit hook runs the fast tier, a full lint all of them. The fast tier runs in one node process (a red run there is confirmed a process per file before it counts); `--times` prints the twenty slowest files |
| `node tools/dev/run.mjs <entry> [--windowed] [--timeout=<s>] [--dry-run] [entry flags]` | `just dev` | one front door for a dev scene or -s script; flags are checked against the entry's own list plus the flag registry; ends with one verdict line to paste into a REPORT |
| `node tools/night/night.mjs close --night=<n> --since=<hh:mm> [--wait=<min>] [--dirty-ok] [--dry-run]` | | the director's after-round: wait for every lane's REPORT, merge (lint per lane, gates once, debt fold), the quick smoke, the page; stops at the first red, `--resume` goes on; `--dry-run` ends with the time against the hour. Run it from a tree with tonight's tooling |
| `node tools/night/play_pass.mjs [--night=<n>\|--rev=<ref>] [--only=<ids>] [--cases=<json>] --report=<md>` | | the bots play each fight windowed with the night on; one row a run, one line a lane: a foe idle in reach, a foe still out of reach or at a wall, 10 s of nothing, error lines, frame spikes (`--play-watch`, `project/dev/play_watch/`) |
| `node tools/evidence/cites.mjs <REPORT.md>...` | `just cites` | resolves every backtick path a REPORT cites (MISSING / UNTRACKED / ...); run it at REPORT time |
| `node tools/native/build.mjs [--check]`, then `node tools/native/sync.mjs [--dry-run]` | | the native DLLs: built from this tree's `native/` only when stale, stamped; `sync` copies them into every worktree on the same `native/`. `wt_init` refuses a stale donor DLL; `run_unit` notes stale ones |
| `node tools/night/night.mjs setup\|status\|collect\|rehearse\|merge\|clean\|close --night=<name>` | | a night run's lanes: worktrees from a base, the status table, what each lane left for the page (REPORT, flags, `frames.json` takes; missing ones named), a rehearsal of the merge on a throwaway worktree (every conflict, red lint and the debt check in one run), the ordered merge (lint per lane, unit + scenario gate, debt fold; `--dry-run`, `--resume`), the cleanup; `close --since=<hh:mm>` runs a round's end as one line (wait for the lanes, merge, gates, debt, smoke, page; stops at the first red with a `--resume`) |
| `node tools/film/take.mjs <scene> --out=<file.mp4> [--unit=tick --from=<tick>] [--seconds=<s>] [-- game flags]` | | the cheap standard take: a 720p clip of any scene without Movie Maker (render loop off until the window, frames saved on worker threads, ffmpeg): a 25 s take of gauntlet wave 6 in 3 min instead of 18; `tools/README.md` has the cost table |
| `node tools/night/judge.mjs <lane> [--base=int-n45] [--owns=a,b] [--pairs=<names>]`, then `... --merge --message="<text>" [--busy=<file>]` | | one lane that has come back, judged from one command in about 10 s: commits, files outside its own, whether it merges, its switches, off/on film sheets, smells with file and line, the reached tests as ready commands (`build/judge/<lane>/`); `--merge` puts it into the base's worktree and runs lint, the near unit files and the scenarios there |
| `node tools/night/smoke.mjs [--both\|--soak] [--tree=<worktree>\|--rev=<ref>\|--night=<name> [--gates]] [--only=<ids>] [--report=<file.md>]` | | the umbrella smoke: every mode of the play page (the arena per boss), the main dev entries and each lane's showcase scene, a bot where there is one, with the night off, on, on with stance and on with the rain sky: script errors, crashes, timeouts, refused flags, error lines only the night prints or the night did not gate, frames over 25 ms against the base, and the lane that owns the failing line. `--both` = headless then windowed on one tree; `--soak` = 90 s a fight with the night on; `--night` = the lanes' heads merged in a throwaway worktree, `--gates` adds the merge's unit and scenario gates there |
| `node tools/night/page.mjs --night=<name> --out=<dir>` then `--from=<dir>/lanes.json` | | the owner's morning page from the lanes' REPORTs and `frames.json` takes: `lanes.json` to edit by hand, `index.html` + `v/` (720p H.264 clips, posters, jpg stills) under 40 MB, relative paths, no outside request |
| `node tools/night/night.mjs verdict --night=<name> [--partial] [--dry-run]` | | the owner's answers to the page's calls, given in PoF's Night room (`<page>/verdicts.json`, `gtai.night-verdicts/1`, beside `lanes.json` in `../gtai-<night>/page/` or `page-draft/`), written as `docs/night/<date>/VERDICT.md` for the day's work; an unanswered call stops it (`--partial` lists it as open); an existing VERDICT.md needs `--force`; nothing is committed |
| `node tools/where/where.mjs [--stdout\|--json] [--no-ci]` | | where the game stands, generated: main and origin, CI on main, the last night's page and its open calls, the last VERDICT.md, worktrees in flight, launch flags; writes a git-ignored `WHERE.md` (the hand-kept STATE.md in PoF is retired). The owner's view of the same files is PoF's Cockpit |
| `node tools/play/play.mjs [--check]` | | "how to play this build": ready-to-paste launch lines for every mode and dev entry with the night's switches, from the entry list and the flag registry; writes `build/play/PLAY.md` |
| `node tools/merge/sweep.mjs [--older=<min>] [--apply]` | | `gtai-*` Temp leftovers no live process owns; film and gate snapshots remove themselves when their last user exits (`GTAI_SNAPSHOT_KEEP_MIN` keeps one) |

Lint's `layers` check: boot/core/features never name a `dev/` or `tests/` class or an unguarded
`res://dev` path (a release export drops them), core never names a features class, features never
name a `boot/` class past its ratchet (rule 5), and names are snake_case (LAY-02). Its allowlists in `tools/lint/layers.mjs` only shrink. Test scratch files go
through `TestTmp.dir("<sub>")` (`user://test_tmp/<worktree>/<pid>/`); lint bans raw
`user://test_tmp` and `user://test_save` under `tests/`, because every worktree shares one `user://`.

Install the pre-commit hook once per clone: `git config core.hooksPath .githooks`.


More commands (native build, parity, bake, bench, mutate, perf, test_map, release compile) and the
Godot launcher's resource governor, run ledger and contention rules: [`tools/README.md`](tools/README.md#command-reference).

Debt ratchet: `node tools/debt/debt.mjs --check` (lint check `debt-ratchet`) fails when a debt metric is worse than `tools/debt/baseline.json` and no line of `tools/debt/accepted.jsonl` accepts it; it names metric, file and old -> new, so shrink or remove what it names. A deliberate rise: `node tools/debt/debt.mjs --accept-regression="reason"` appends ledger lines (union-merged) and never touches the baseline. A lane of a night answers for its own rises only: one in a file it has not changed since `int-<night>` is inherited (it came with the base), named on the check's line, not failed and not signed by `--accept-regression` (`--all` signs it); on the integration branch the check is whole. Lanes do not run `--update` or commit `baseline.json`: the merge step folds and tightens (09 CH-06). Details: `tools/debt/README.md`.

Launch flags: a flag is one row of `project/data/tables/launch_flags.json` (protocol FP-0..FP-11 in `tools/flags/README.md`); never a line in `boot/launch_args.gd`, an entry's `KNOWN_FLAGS` (own flags only), `ON_OFF` or `SIM_FLAGS`. After a merge conflict on those files keep the registry side and run `node tools/flags/migrate.mjs --adopt`. A new lint check is a file `tools/lint/checks/<name>.mjs` (`tools/lint/checks/README.md`), not an edit to `lint.mjs`.

## Folder map (STANDARDS section 2)

- `project/` is `res://`. `boot/` composition root, `core/` engine-agnostic infrastructure,
  `features/<name>/` one folder per feature (scene + script + local art), `data/` JSON tables +
  schemas + `generated/`, `tests/` (unit, integration, scenarios, parity, golden, saves, support),
  `dev/` debug-only code (excluded from release exports), `addons/` third-party only (see `VENDORS.md`).
- `tools/` Node + Python tooling (never inside `project/`). `steam/` all Steam metadata.
  `docs/` decisions, determinism, data contracts. `native/` C++ sim (lands with the native port).
- `build/` is git-ignored output: `build/evidence/` is what PoF reads.

## Top rules (the ones agents break first)

1. Stage per path. No `git add -A`/`.`/`-u`, no `git stash`, no `reset --hard`. Commit each task as it lands.
2. Type everything (GDS-01). Warnings are errors; a file that does not parse fails every test.
3. GDScript files about 200 LOC (hard stop 300), functions 40 lines or fewer, 5 parameters max.
4. No `print()`: use `Log`. No raw keycodes: use InputMap actions. No hardcoded UI text: `Loc.t()`/`tr()`.
5. Only `core/platform/backends/steam_backend.gd` may contain `Steam.`. Gameplay emits `Events` only.
6. Data is JSON with a schema and stable string ids; never hand- or AI-written `.tres` balance data.
7. Never `load()` player-editable `.tres/.res/.scn`; never `str_to_var`/`ConfigFile` on external data.
8. Commit `.uid` and `.import` files with their source; never commit `.godot/` or `build/`.
9. No global `randf`/`randi`/`seed()`/`shuffle()`/`pick_random()`: take `ctx.rng.stream(&"system")`.
   No frame delta either: sim code steps on `SimClock.TICK_DT`; only `World._process` reads `delta`.
10. Every new addon needs a `project/addons/VENDORS.md` line and the owner's OK.

## Copy this

**A RefCounted logic class** (`project/core/<area>/<thing>.gd`):

```gdscript
class_name Thing
extends RefCounted

signal changed(new_value: int)

const MAX_VALUE: int = 10

var _value: int = 0


func set_value(value: int) -> void:
	_value = clampi(value, 0, MAX_VALUE)
	changed.emit(_value)


func value() -> int:
	return _value
```

**A unit test** (`project/tests/unit/test_<thing>.gd`, GUT 9.7.1):

```gdscript
extends GutTest


func test_value_is_clamped() -> void:
	var thing: Thing = Thing.new()
	thing.set_value(99)
	assert_eq(thing.value(), Thing.MAX_VALUE)
```

**A data table**: `project/data/tables/<table>.json` with `"schema": "gtai.<table>/1"`, sorted keys,
rows keyed by snake_case `id`, plus `project/data/schemas/<table>.schema.json`.

**A decision line** in `docs/decisions.md`:
`- [YYYY-MM-DD] DECISION <area>: what was chosen, why, what was rejected.`
