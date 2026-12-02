# Launch flags: the registry and its protocol (09 CH-01, CH-02)

Every flag a game scene or shipped script reads is one row of
`project/data/tables/launch_flags.json` (schema `project/data/schemas/launch_flags.schema.json`).
`LaunchArgs` (`project/boot/launch_args.gd`) accepts exactly the live rows, plus family prefixes.
`FlagRegistry` (`project/core/flags/flag_registry.gd`) loads them. A dev entry declares only its
own flags in its `KNOWN_FLAGS` and accepts every live row.

## Adding a flag

1. Add a row (FP-2 below). Keep the keys sorted (lint `json-canonical`, `data-tables`).
2. Read it through `LaunchArgs.has/value` (or `LaunchArgs.invalid(flag, value)` in an entry).
3. Write its DECISION line (FP-3).

Never add a flag to `boot/launch_args.gd`, an entry's `KNOWN_FLAGS`, `ON_OFF` or `SIM_FLAGS`. Those
lists are gone (`KNOWN_FLAGS` in an entry holds only that entry's own flags).

## After a merge with an old flag list

A branch that added a line to an old list (`KNOWN_FLAGS` in `launch_args.gd`, the gauntlet's
`KNOWN_FLAGS`/`ON_OFF`, `ReplayLog.SIM_FLAGS`) conflicts with the registry. Resolve:

1. Keep the registry side of `launch_args.gd`, `replay_log.gd` and the entry lists
   (`git checkout --theirs` or `--ours`, whichever is the registry side).
2. `node tools/flags/migrate.mjs --adopt`: reads those lists at `HEAD` and `MERGE_HEAD` (and any
   `--adopt=<ref>,...`), turns every flag that has no row into a row (`sim` from `SIM_FLAGS`,
   `values` from `ON_OFF`), and removes any list that came back.
3. `gdformat` the files it names, then fill the new rows' `kind`, `area`, `default`, `before` and
   `retire`.

`node tools/flags/migrate.mjs --check` exits 1 when the tree still holds an old list.
`node tools/flags/migrate.mjs --to-const` prints a `KNOWN_FLAGS` const of the live rows (rollback).

## Protocol FP-0..FP-11 (cite as "09 FP-n")

- **FP-0 Transition (Day 1 only).** Until CH-01a merges (target 12:00), add no line to `KNOWN_FLAGS`
  in `boot/launch_args.gd`, to an entry's `KNOWN_FLAGS`/`ON_OFF`, or to `SIM_FLAGS`. Write the
  reading code now and add the row after merging main. Lines added anyway are moved by
  `node tools/flags/migrate.mjs --adopt` at merge.
- **FP-1 One home.** Every flag a game scene or shipped script reads is a row in
  `project/data/tables/launch_flags.json`. A dev entry declares only its own flags (`--out`,
  `--seeds`, `--pick`, ...) and accepts every live row. A game flag is never copied into an entry
  list, `ON_OFF` or `SIM_FLAGS`.
- **FP-2 A row.** Keys are sorted (canonical JSON) and the schema is linted:
  - `flag`;
  - `kind`: `arm` | `experiment` | `setting` | `capture` | `dev`;
  - `family` (a prefix row);
  - `area`: `01`..`10` | `tools`;
  - `values`, `default`, `before` (arm and experiment);
  - `sim`: true when it changes anything a replay hashes;
  - `lane`, `added`, `decision`, `retire`;
  - `status`: `live` | `retired` (`retired`, `before_commit` when retired);
  - `note`.

  ```json
  "riot_tell": {
    "added": "2026-12-01", "area": "03", "before": "off", "decision": "2026-12-01 DECISION coverage n35 V1",
    "default": "on", "flag": "--riot-tell", "kind": "arm", "lane": "n35-coverage",
    "note": "the riot cop's drawn baton swing; off = the swing on the cut parts",
    "retire": "7 days after default ON", "sim": false, "status": "live", "values": ["off", "on"]
  }
  ```
- **FP-3 Every new flag's DECISION line names its kind, before, sim bit and retire trigger**, in
  the row's words: `... Flag --x (arm, before off, sim false; retire: 7 days after default ON).`
  - Triggers:
    - `7 days after default ON` (the default for arms; N per OC-1);
    - `owner verdict`;
    - `when <observable condition>`;
    - `keep: <reason>`, for settings, capture and dev tools, and the perf A/B arms area 08 keeps:
      `--strip-prefetch`, `--frame-cap`, `--menu-idle`, `--hud-fx`, `--kill-feed`,
      `--warm-kills`, `--fight-cuts`, `--strip-cap`.
- **FP-4 Reading.** Shipped code reads flags through `LaunchArgs` (`has`, `value`, `on(flag)`).
  - `on()` returns the row's default unless the arg names the before. A default flip is then a
    one-field row edit plus its DECISION line.
  - No new `OS.get_cmdline_user_args()` read in `boot/ core/ features/` (the debt ratchet counts
    them; area 10 is already moving its audio reads).
- **FP-5 Sim flags.** `sim: true` rows are written into replay tapes with their effective value
  (CH-03). A default flip of a sim arm needs the replay scenarios green, and its DECISION line says
  how older tapes replay.
- **FP-6 Families.** One `family` row covers `--<prefix><id>`: area 05's `--art-<id>=on|off` and
  `CastFlags`'s `--ghost-`. `values` applies to every member.
  - A variant's retirement is 05's rule: after the flip, a later commit renames the variant over
    the shipped file and drops the row.
- **FP-7 Retire-ready (arms).** All of:
  - default ON on main for N days, or an owner verdict accepted the after;
  - no open `Re-check:` naming it;
  - no tool, reel chapter, brief, scenario or dev entry passes the before;
  - its reading files are on no active branch;
  - not `sim` (sim arms wait for a replay review).
- **FP-8 Retirement steps.**
  1. `node tools/flags/retire.mjs --flag=--x` for the dossier.
  2. Delete the before branch and the before-only tests.
  3. `--apply`.
  4. One DECISION line: `- [date] DECISION flags/retire: --x (<area>): before = <sha>, film it with
     node tools/film/compare.mjs <shot> --a=<sha>; removed <n> lines, <k> tests.`
  5. Gates: `run_unit --changed`, scenarios 68/68 with unchanged digests, `release_compile`.
- **FP-9 Retired flags.** A retired flag's literal fails lint in `project/` and in tool shot
  lists. `LaunchArgs` warns when one is passed: "retired <date>; before = <sha>".
- **FP-10 Experiments** (default OFF) are flipped (becoming arms) or deleted within N days of
  their verdict. Owner-picked old defaults (d7-calls) are arms like any other.
- **FP-11 Ownership.** The owning area retires a row when its lane next touches the reading file.
  09 sweeps cold retire-ready rows weekly from `docs/flags.md` onto the owner page.

