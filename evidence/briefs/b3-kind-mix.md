# Brief b3 (foes n33): every kind in the gauntlet street, measured + the first blind test pack

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law).
Wall clock: hard stop 55 minutes after launch: report and END. Commit each finished part as soon as its
checks pass, the first by 25 minutes in. Never end with work uncommitted.

## Context

`project/dev/foes_n33/kind_probe.gd` + `kind_tally.gd` and `tools/gauntlet/kinds.mjs` / `kinds_agg.mjs`
(built by b1, read them and `evidence/n33/foes/item1/base/kinds.md`) record per kind what living foes do
in gauntlet play. The gauntlet's own waves only ever field patrol_cop, contractor, riot_cop, swat,
robot_thug, robot_gunner (wave 9+) and the wave-5 war_machine. shield_robot, rocket_trooper,
sentry_turret, appliance_warden and sergeant_mulroney never appear, and the gunner rarely. We need all
of them measured in the SAME street against the SAME average bot so the per-kind table and the blind
test compare like with like. `tools/gauntlet/dot_clips.mjs` (Astra a1) renders anonymised 4 s dot clips
from `gtai.foes-tracks/1` files.

## Build

1. A probe-only flag on `kind_probe.gd` (NOT a game flag, not in `launch_args.gd`): `--probe-mix=<id>:<n>[,<id>:<n>...]`
   replaces each wave's spawn list with that fixed mix, in the gauntlet street, the rest of the run
   unchanged (bot, waves count, props). Implement it inside `project/dev/foes_n33/**` only, by overriding
   what the gauntlet parent calls to build a wave (read `project/dev/gauntlet/gauntlet.gd` and the wave
   code it uses; do not edit them). Explicit-spawn kinds (turret: `placement` far) must spawn where the
   roster/pit code would place them; if a kind cannot spawn in the street at all, say why and skip it.
   Default mixes (one kind per run so its behaviour is its own, plus 2 patrol cops so squad roles exist):
   `<kind>:3,patrol_cop:2` (war_machine:1,patrol_cop:2; sentry_turret:2,patrol_cop:2).
2. `kinds.mjs --probe-mix=<mix>` passes through, and a `--per-kind` mode that runs every kind in
   `enemies.json` with its default mix (seeds as given, waves 3), writing `runs/<kind>-<seed>.json`
   and tracks; `kinds_agg` pools per kind across those runs (a kind's row comes only from its own runs;
   the patrol cops in them are reported separately as `patrol_cop (escort)` and not merged with the
   base table's patrol_cop).
3. Run: `node tools/gauntlet/kinds.mjs --rev=HEAD --per-kind --out=evidence/n33/foes/item1/mix-base
   --profiles=average --seeds=10 --seed0=1 --waves=3 --tracks-seeds=1-3`. (10 seeds here; say so.)
4. Blind pack: `node tools/gauntlet/dot_clips.mjs --tracks=evidence/n33/foes/item1/mix-base/tracks
   --out=evidence/n33/foes/item1/blind-base --per-kind=1 --seed=1` (adapt the path to where the tracks
   land; kinds = the 12 subject kinds, escorts not chosen as subjects: if the renderer cannot exclude
   them, pass `--kinds=` with the 12 ids). Do NOT open the clips yourself and do not judge them (a
   separate blind judge does). Check only that 12 clip PNGs + `key.json` exist and one PNG decodes.

## Acceptance

`node tools/godot/check.mjs` clean on your .gd; lint clean (fix lint and format findings in your own edit
and go on); `node --test tools/gauntlet/kinds_agg.test.mjs` green (add a case for the per-kind pooling);
the md has one row per kind with its own runs count; a parity seed of the probe WITHOUT `--probe-mix`
still equals plain gauntlet.

## Repo law (short)

Typed GDScript, `Log` not print, files ~200 lines (hard 300), functions <= 40, <= 5 params, no global RNG.
Stage per path, never `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, never push.
Commit `.uid` with new `.gd`. Debt ratchet on dev LOC: `node tools/debt/debt.mjs --update
--accept-regression="foes n33 kind mix probe"` and commit the baseline. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
One Godot of yours at a time via the repo tools; kill only your own PIDs. Budget ~12 min for the hook.

## Owned files (allowlist)

`project/dev/foes_n33/kind_*`, `tools/gauntlet/kinds*.mjs`, `evidence/n33/foes/item1/**`,
`tools/debt/baseline.json` (debt tool only). Read-only: `tools/gauntlet/dot_clips.mjs` (if it lacks a
needed option, report a NEED, do not edit). Forbidden: `project/features/**`, `project/dev/gauntlet/**`,
art, `JOURNAL.md`, `REPORT.md`, `docs/decisions.md`. Any other path: stop and report a NEED.

## End

Report: files, commits, commands and results, the per-kind headline (one line per kind), clip count,
what you could not do and why. Then END.
