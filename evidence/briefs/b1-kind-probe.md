# Brief b1 (foes n33): per-kind behaviour probe + the base table

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`, base `e4927ff3c`. Read `AGENTS.md` first
(repo law). Wall clock: start now, **commit each finished part as soon as its checks pass and the first
commit by 25 minutes in**; hard stop 60 minutes after launch: report and END. Never end with work
uncommitted.

## Goal

The owner says every enemy kind should fight its own way. Before anything changes we need a number for
"what each kind does now". Build a read-only observer over gauntlet play that records, per enemy kind,
what its living members do each tick, and run it on the base: 20 seeds, average bot.

## What exists (read before writing)

- `project/dev/foes_n31/waiting_probe.gd` (+ `.tscn`): the gauntlet with an observer after every headless
  tick (`extends "res://dev/gauntlet/gauntlet.gd"`, own KNOWN list, `_run_headless` loop). Copy this
  pattern; do not edit foes_n31 files.
- `tools/gauntlet/waiting.mjs`: runs that probe per profile x seed through `tools/dev/run.mjs`, one Godot
  at a time under a lane lock, `--rev=<commit>` temp worktree, `--parity` check. Copy/adapt the runner;
  you may import its helpers but do not change its behaviour.
- `project/features/combat/squad/squad_mind.gd`, `arena_squad.gd`, `squad_cover_hold.gd`, `foe_turret.gd`,
  `foe_rocket.gd`, `foe_walker.gd`, `project/features/combat/ai/**`: where each foe's plan/state lives.
  **Read the sim's own state fields** (plan, mode, reason, cover spot, panic, tell/windup, firing) to
  classify; derive from motion only where no state exists, and say which in the md.

## Build

1. `project/dev/foes_n33/kind_probe.gd` + `.tscn` (+ `.uid`): gauntlet + observer, flag
   `--kinds-out=<abs json>` and `--tracks-out=<abs json>` (optional). Same game flags as waiting_probe.
2. `project/dev/foes_n33/kind_tally.gd` (keep files <= 200 lines, functions <= 40; split if needed):
   per living foe per tick, ONE class, in this priority order:
   `flee` (panic / morale break / running from Rivet) > `tell` (a telegraphed attack is winding up:
   melee windup, aim-up before a shot, spin-up, rocket lock) > `fire` (a shot or strike is released
   this tick, or it is inside a burst) > `cover` (at / settled on a chosen cover spot) > `flank`
   (moving under a flank plan) > `close` (moving and the distance to Rivet shrinks) > `back` (moving,
   distance grows, not panic) > `hold` (standing in the open, not firing).
   Per kind (archetype id): alive ticks, share of each class, distance to Rivet p10/p50/p90 (m), first
   shot/strike after spawn p50 (s), shots+strikes per alive second, damage dealt to Rivet per alive
   minute, lifetime p50 (s), deaths by cause (Rivet weapon id / ghost / other) and distance at death p50.
   Also per seed the per-kind class shares (so the noise band can be computed).
3. Tracks (`gtai.foes-tracks/1`), written only when `--tracks-out` is given. Exact format (an Astra
   builder writes the dot-clip renderer against it in parallel, do not change it):
   ```json
   {"schema":"gtai.foes-tracks/1","seed":3,"profile":"average","tick_hz":60,"step":6,
    "props":[[cx,cy,w,h],...],            // static blocking rects of the street, metres
    "rivet":[[tick,x,y],...],              // every 6 ticks
    "foes":[{"uid":17,"kind":"riot_cop","spawn":120,"death":1840,
             "s":[[tick,x,y,cls,fx],...]}]} // every 6 ticks; cls = class string above; fx 1 if it fired/struck within this 6-tick step else 0
   ```
4. `tools/gauntlet/kinds.mjs` (runner: `--out=<dir> --profiles=average --seeds=20 --seed0=1 --waves=10
   [--rev=<commit>] [--tracks-seeds=1-3] [--game-flag=...] [--check] [--parity]`, lock file
   `build/n33/godot.lock`), and `tools/gauntlet/kinds_agg.mjs` (pure: pools `runs/*.json` into
   `kinds.json` + `kinds.md`: one row per kind with the shares, distance band, rates, deaths, and for each
   share the per-seed sd) + `tools/gauntlet/kinds_agg.test.mjs` (node:test, a small fixture).
5. Run it: `node tools/gauntlet/kinds.mjs --rev=e4927ff3c --out=evidence/n33/foes/item1/base
   --profiles=average --seeds=20 --seed0=1 --waves=10 --tracks-seeds=1-5` (waves 10 so robot_gunner,
   tier 4 from wave 9, shows where the bot reaches it; report how many seeds reached each wave).
   One `--parity` seed first: the probe run's result must equal plain `gauntlet`'s (the observer is
   read-only). Commit the md/json (tracks too if under ~5 MB total, else only seeds 1-2) with the code.

## Acceptance

- `node tools/godot/check.mjs` clean on your .gd; `node tools/lint/lint.mjs` clean (fix lint and format
  findings in your own edit and go on); `node --test tools/gauntlet/kinds_agg.test.mjs` green.
- parity seed identical; 20 of 20 seeds produce a runs file (a fail is re-run once and noted).
- `evidence/n33/foes/item1/base/kinds.md` has a row per kind seen, the method paragraph (command, rev,
  start/end time, which classes come from sim state and which from motion), and the waves-reached count.

## Repo law (short)

Typed GDScript, `Log` not print, files ~200 lines (hard 300), functions <= 40 lines, <= 5 params, no
global RNG. Stage per path (`git add <path>`), never `git add -A/./-u`, no stash, no amend, no rebase, no
reset --hard, never push. Commit `.uid` with every new `.gd`. If the debt ratchet trips on dev LOC, run
`node tools/debt/debt.mjs --update --accept-regression="foes n33 kind probe"` and commit the baseline.
New launch flags are NOT needed (dev-scene KNOWN only). Before every Godot run:
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
At most one Godot process of yours at a time; never start Godot outside the repo's tools (runGodot);
kill only your own PIDs. Budget ~12 minutes for the pre-commit hook. If you see `mem-budget: waiting`,
that is the machine being full: wait, note the minutes.

## Owned files (allowlist)

`project/dev/foes_n33/**`, `tools/gauntlet/kinds*.mjs`, `evidence/n33/foes/item1/**`,
`tools/debt/baseline.json` (through the debt tool only). Any other path: stop and report a NEED.
Forbidden: `project/features/**` (read only), `tools/gauntlet/dot_clips*` (another builder),
`JOURNAL.md`, `REPORT.md`, `docs/decisions.md`.

## End

Report: files, commits (hashes), commands run and their results, the kinds table headline, what you
could not do and why. Then END.
