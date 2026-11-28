# n33 fight 06b: a flagged take replays with its flags (SIM-05 hygiene, item 6)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`, `STANDARDS.md` (SIM-05).
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only: `git add <paths>` then `git commit -m "n33 fight 06b: ..." -- <paths>`;
log `build/n33/06b/commit.log`; hook up to 12 min, wait; `index.lock`: wait 30 s, retry; never END with a commit in the
hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook. Never stage `JOURNAL.md`, `REPORT.md`,
`evidence/briefs/**`. Other builders may commit in the same tree on other files: leave their paths alone.

## Cause and design (follow it): `evidence/n33-fight/06-hygiene/06a-cause.md`
Section 4 is the design: a sorted `record_options.flags` (sim-affecting flags only, `flag=value`, written only when
non-empty), kept by `ReplayLog.load_file`, re-applied in `ControlsReplay.load_for_playback` (or a new
`features/player/replay_flags.gd`) after the controls re-parse, recorded wins over the command line, and the style-b
statics (`MeleeHit.sweep`, `MeleeHit.plasma_wide`, HitFeel if sim) set explicitly. Optional key under `gtai.replay/1`,
no bump. First settle the owed point: grep `RivetKnock.enabled` / `RivetReload.enabled` for a sim reader (include
them if one exists). A `DECISION` line for `docs/decisions.md` goes into `evidence/n33-fight/06-hygiene/06b.md` (the
director appends it).

## Bars
- Tests (new `project/tests/unit/test_replay_flags.gd` + `.uid`): round trip; old log without the key loads and applies
  nothing; recorded `--melee-sweep=off` beats a command line without it; non-array / non-string rejected; sorted, sim-only.
- One end-to-end proof: record a 600-tick gauntlet run with `--plasma-wide` (or `--melee-sweep=off`) via `--record`,
  replay it with `--replay=<file>` and NO flag on the command line: exit 0 identical. Before the fix the same pair must
  diverge (exit 1) or play unflagged: show both exit codes in `06b.md`. (Use `tools/dev/run.mjs` or the scenario
  runner; read how `--record`/`--replay` are used in `tests/run_scenarios.gd`.)
- `node tools/tests/run_unit.mjs --changed` green; `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd`
  green (no digest moves: an unflagged run writes no key; if a digest moves, stop and report).
- Lint clean (fix lint and format findings in your own edit and go on).
- Mutate: `node tools/mutate/mutate.mjs --file=<your main new/changed file> --max=15 --tests=test_replay_flags,test_replay_log`
  after the commit; quote killed/(killed+survived); pin survivors you can in the time.

## Owned files (allowlist)
`project/core/replay/replay_log.gd`, `project/features/player/controls_replay.gd`, new `project/features/player/replay_flags.gd`
(+ `.uid`), `project/tests/unit/test_replay_flags.gd`, `test_replay_log.gd`, `test_controls_guard.gd` (+ `.uid`),
`evidence/n33-fight/06-hygiene/06b*`, `build/n33/06b/**`. Read-only: `melee_hit.gd`, `launch_args.gd` (a new
KNOWN_FLAGS line only if you add a flag read: avoid it). Forbidden: everything else, `docs/decisions.md`. Other path:
stop, NEED in your report.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, repo tools only; close what you start by PID.

## Report: commits, the flag list recorded, the before|after replay exit codes, tests, scenarios, mutate. END.
