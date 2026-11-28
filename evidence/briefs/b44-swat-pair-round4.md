# Brief b44 (foes n33, item 1): SWAT pair round 4: a flank a player can see

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Wall-clock hard stop 60 minutes after launch: report and END.** Commit each finished part as soon as
its checks pass; the cause section committed by 15 minutes in, the lever by 35. Pathspec commits only
(`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; a new file `git add -- <path>` only, with its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`,
reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; ONE Godot of yours at a
time (a Claude builder runs one more in this tree: it edits `foe_walker_view.gd`, `street_patrol_pose.gd` and their tests,
and writes `evidence/n33/foes/item1/final/**` and `item2/ring/**`: never stage those). Free only a PID you started, never
kill by name. Fix lint and format findings in your own edit and go on. The pre-commit hook can take ~12 minutes: start
commits early. Mutate always with `--tests=` and `--max=15`. Every measurement of a commit runs with `--rev=<sha>`.

## Why

The owner asked for SWAT that "advance in pairs, one suppressing while the other moves, and flank". The pair is in the
gauntlet default (`7b9285e7f`: `enemies.json` `squad.signature`). Round 3 (`evidence/n33/foes/item1/sig_pair/sig_pair.md`)
made the mover run (5.4 m/s, run sheet) but flank fell to 11.2 % of living SWAT ticks (bar 20 %), and only one take of four
shows a runner; no take shows two partners. The run windows the counter found are about 44 ticks (0.7 s, the counter's
cap): a 0.7 s dash inside a clump of four SWAT does not read as a flank.

## A. Cause first (no code change; commit `evidence/n33/foes/item1/sig_pair/round4_cause.md`)

From the round-3 tracks and results (`sig_pair/on3/runs/*.tracks.json`, `sig_pair/moments3/runs/`) or one fresh
10-seed run at HEAD with the current default: per mover leg, its duration (s), ground distance (m), the bearing it gains
around Rivet (deg, from Rivet's position at leg start), how it ends (arrived within `ARRIVAL_M`, `swap_s` timeout, death,
partner death), and how far apart the two pairs of a wave stand (median distance between pair centroids). Read
`project/features/combat/squad/foe_sig_pair.gd` `_flank()` (goal = Rivet + (along * preferred_m, lane * danger_m)),
`_finished_leg()`, `foe_sig_pair_gait.gd`. State the cause in two sentences with numbers: why a leg is short or gains
little bearing, and why the flank share fell when the mover got faster.

## B. One lever, data-switchable (the alternative must stay one value)

Pick the lever the cause points at, for example: the flank goal placed on a ring at the row's `preferred_m` around Rivet,
at least `flank_deg` (new optional signature field, e.g. 70) from the holder's bearing, path-checked with the map as now;
and/or the mover holds at the flank goal and fires from there for the next leg (it becomes the holder; the old holder
runs next), so flank time is time spent at a flank, not only running. New fields go in the `swat` row's `signature`
object and its schema (`project/data/schemas/enemies.schema.json`), with a default that reproduces round 3 exactly
(prove: one seed's ten-wave result byte-identical at the old value). Unit tests for the new rule in
`project/tests/unit/test_foe_sig_pair.gd` (fail on the old code). Commit.

## C. Measure (paired against the current default, same seeds)

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on4 --seeds=10 --waves=10 --tracks-seeds=1-10`
(default flags = the six-signature default) at your commit, and the same at `9706a7b11` (the current default) into
`sig_pair/on4_base` (or reuse `evidence/n33/foes/item1/flip/on6/` if its seeds and flags match: say which). Bars (state
each PASS/MISS): flank >= 20 % of living SWAT ticks; median leg >= 1.2 s and bearing gained >= 45 deg; SWAT damage per
living minute within +-25 % of the current default; the bot's waves 1-4 damage (average profile) mean <= 71.18 HP over
the same seeds (state the paired difference and sd; 10 seeds is noisy: if the mean is within 5 HP of the bar, run seeds
11-20 too). Write `## Round 4` in `sig_pair.md` (table + one sentence of what a player sees).

## D. If C passes: switch it on and re-pin

Keep the new value in the default `swat` row. Any test that pins the default (`run_unit.mjs --changed`) and any replay or
scenario digest that moves: re-pin it in this call, and append ONE line to `docs/decisions.md`:
`- [2026-11-28] DECISION foes n33 SWAT pair round 4: <lever, numbers, bars>; moved <digests/tests> (item 1, b44).`
Quest 1's script and replay, the native city sim and its parity digest must NOT move (if one does: revert and report).
If C misses: leave the default at the old value (the new field set to reproduce round 3), write the miss in `sig_pair.md`
and the decisions line as a MISS; no re-pin.

## E. Mutate

`node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_pair.gd --lines=<your changed lines> --max=15
--tests=test_foe_sig_pair,test_foe_sig`; quote killed/(killed+survived) in `sig_pair.md`.

## Owned files

`project/features/combat/squad/foe_sig_pair.gd`, `foe_sig_pair_gait.gd`, `foe_sig_row.gd` (only to parse the new field),
`project/data/tables/enemies.json` (the `swat` row only), `project/data/schemas/enemies.schema.json`,
`project/tests/unit/test_foe_sig_pair.gd`, `test_foe_sig.gd`, any test or scenario file that pins the default digest (only
to re-pin, named in your report), `docs/decisions.md` (one appended line), `tools/debt/baseline.json` (through the debt tool
only), `evidence/n33/foes/item1/sig_pair/**`, `build/**`. Forbidden: everything else, in particular
`project/features/combat/squad/foe_walker_view.gd`, `project/features/characters/**`, `project/dev/gauntlet/**`,
`project/boot/**`, `native/**`, JOURNAL, REPORT, other worktrees. Any other path: stop and report a NEED.

## End

Report: commits; the cause in two sentences; the lever and its field(s); the round-4 table with PASS/MISS; whether the
default changed and what was re-pinned; mutate score; what you could not do. END.
