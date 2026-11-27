# n32 melee 02c: the --plasma-wide flag on a melee sim class, plumbed through the lane's probes (code only)

Hard stop: report and END **25 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 18 (the pre-commit hook can take ~10 min; never end with a commit in the hook).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md` first; `STANDARDS.md` binds.

## Context
Commit c30f55b94 (read it: `git show c30f55b94`) added `--plasma-wide` (off): the plasma sword draws
`RivetSwipeView`'s amber crescent over its strike cell and its hit clamps to `sweep_arc_wide_deg` [-101, 101].
Two faults the director found in its diff:
(a) sim code `MeleeHit.adopt_sweep` (`project/features/player/melee_hit.gd:57`) reads a VIEW class's static
    `RivetSwipe.plasma_wide` (`project/features/characters/rivet_swipe.gd`). The sim must not depend on a view class.
(b) the lab probes cannot pass the flag: `project/dev/melee_n32/plasma_group.gd` and
    `project/dev/melee_n31/play_baseline.gd` declare `KNOWN_FLAGS` without it (`tools/dev/run.mjs` exits 2 on it).

## Deliver
1. Move the flag onto `MeleeHit` the way `MeleeHit.sweep` is done (`melee_hit.gd:37-39`, a leaf class read at load):
   `static var plasma_wide: bool` from the user args, still **off by default**; `RivetSwipe.needs_arc` reads
   `MeleeHit.plasma_wide`; remove `RivetSwipe.plasma_wide`. Keep it switchable in a test (static var). Also accept
   `--plasma-wide=off` as an explicit off (so a later default flip has its before switch ready); declare it in
   `project/boot/launch_args.gd` `KNOWN_FLAGS` if that list needs the `=off` form (check how `--melee-sweep=off` is listed;
   one appended line, accept the debt rise with `node tools/debt/debt.mjs --update --accept-regression="--plasma-wide=off for n32 melee"`).
2. Update `project/tests/unit/test_plasma_wide.gd` to the new home (flag off / on / =off).
3. Add `--plasma-wide` to the `KNOWN_FLAGS` of `project/dev/melee_n32/plasma_group.gd`, `project/dev/melee_n31/play_baseline.gd`
   (and `play_baseline_take.gd` if it has its own list), and a pass-through in `tools/melee/play_baseline.mjs`
   (e.g. `--plasma-wide` -> every run gets it; follow how `--sweep` is passed). Check whether
   `tools/melee/play_take.mjs --game-flags=--plasma-wide` already reaches the scene (read the code; say so).
   Check whether `tools/melee/blade_volume.mjs` can pass an extra game flag; if not, add the narrowest pass-through
   (e.g. `--game-flags=`) and say how.
4. Read how a replay records sim flags (grep `melee-sweep` / `melee_sweep` in `project/core/**replay*`,
   `project/boot/**`): say in your report whether `--plasma-wide` would be carried in a replay header or not.
   Do not change replay code (report it as a NEED if it should).
5. `node tools/tests/run_unit.mjs --select=test_plasma_wide,<tests that name MeleeHit or RivetSwipe; find them with grep>`,
   `node tools/lint/lint.mjs`, `node --test "tools/melee/*.test.mjs"` if you touched a tool; commit (stage per path,
   `git commit -- <paths>`).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Builder 01e films in this lane
  meanwhile; its tools hold the lane lock `build/n31/godot.lock` for long stretches. Your unit run goes under that
  lock: create it exclusively as `02c <pid> <HH:MM>` when it is free, remove it in a trap right after; while another
  tag holds it, WAIT (poll every 30 s); never remove a live lock. A lock whose pid is dead
  (`tasklist /FI "PID eq <pid>"`) and older than 10 min may be removed.
- **Allowlist**: `project/features/player/melee_hit.gd`, `project/features/characters/rivet_swipe.gd`,
  `project/features/player/rivet_swipe_view.gd`, `project/features/player/melee_sweep.gd`, `project/boot/launch_args.gd`
  (one KNOWN_FLAGS line), `tools/debt/baseline.json` (debt tool only), `project/tests/unit/test_plasma_wide.gd`,
  `project/dev/melee_n32/plasma_group.gd`, `project/dev/melee_n31/play_baseline*.gd`, `tools/melee/play_baseline.mjs`,
  `tools/melee/blade_volume*.mjs`, `tools/melee/play_take.mjs`. Anything else: stop and report a NEED. Forbidden:
  `project/dev/gauntlet/**`, `tools/gauntlet/**`, `features/combat/ai/**`, `features/combat/squad/**`,
  `features/souls/**`, `tools/melee/round_clips*`, `tools/melee/play_takes_audio*` (01e), `shot_draw.gd`,
  `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Typed GDScript, files <= 300 lines, functions <= 40, <= 5 params, `Log` not print. Fix lint and format findings in
  your own edit and go on.

## End with a report
Commit sha, where the flag lives now, the off switch, which probes/tools pass it (exact command lines), the replay
answer, tests run + results, what is not done. Then END.
