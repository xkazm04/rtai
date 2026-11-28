# Brief b23 (foes n33, item 1): the accepted kind signatures ship on by default (one flip, one re-pin)

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 60 minutes after launch: report and END. The flip + re-pins committed
by 40 minutes in (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; a hook can take 12 min). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time. No other builder edits code during this call. Fix lint and format findings in your own edit and go on.

## The flip

`FoeSig.on` (`project/features/combat/squad/foe_sig.gd`) uses `--foe-sig` or else the roster's top-level `signature`
(`enemy_roster.gd:155`, absent = `"none"`). Set the top-level `"signature"` in `project/data/tables/enemies.json` to the
director's list: **`robot_thug+riot_cop+swat+robot_gunner+contractor`** (filled at launch; `+`-joined kind ids). Schema: allow the field if it is not already.
`--foe-sig=none` must still give today's behaviour (the off arm for the owner).

## Where the flip reaches

1. `node tools/tests/run_unit.mjs` (full) and `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd`
   (through the repo runner): list every failure. Expected: tests that pin squad behaviour in the gauntlet street, replay
   digests, tapes. For each: is it a digest/tape pin (re-pin it), or a behaviour test whose claim no longer holds by design
   (make it run with `--foe-sig=none` or the explicit off arm, say which test and why), or a real bug (stop, report)?
2. Quest 1 (`res://boot/quest1.tscn`), the prologue and the native city sim parity MUST NOT move: if their arenas use the
   squad and a kind in the list, check whether the flip reaches them (`roster.signature` is per roster: which roster do
   quest 1's arenas and the prologue load?). If quest 1's script, the owner's lines, a prologue tape or the parity digest
   moves: STOP, revert the flip, report the reach (a per-roster scope is then the director's call).
3. Re-pin what the flip moved, ONE commit, and append one line to `docs/decisions.md`:
   `- [2026-11-28] DECISION foes n33 default flip: --foe-sig default none -> robot_thug+riot_cop+swat+robot_gunner+contractor (thug charge, riot wall at plate 1.0, ...
   with their bars); re-pinned <the digests/tapes and why>; patrol peek parked; off arm --foe-sig=none.`
4. The rail at the flipped default: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/on --seeds=20
   --waves=10` (no flag = the new default) against `evidence/n33/foes/item1/base` (20 seeds): waves 1-4 bot damage paired
   diff and sd; bar <= base + 15 % (rail 71.2). Write `evidence/n33/foes/item1/flip/flip.md` with the per-kind table (same
   columns as `base/kinds.md`) before | after. Commit.

## Owned files

`project/data/tables/enemies.json` (top-level `signature` only), `project/data/schemas/enemies.schema.json` (that field),
the tests/digests/tapes the flip moves (list each in the report), `docs/decisions.md` (one line),
`evidence/n33/foes/item1/flip/**`, `build/**`. Forbidden: game code, quest 1 / prologue files, `project/dev/gauntlet/**`,
JOURNAL, REPORT, other worktrees. Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset,
push.

## End

Report: commits, every moved pin and why, the reach check for quest 1 / prologue / parity, the rail and per-kind table,
what you could not do. END.

## Addendum (23:53, director): the flip's scope, decided

Read before step 1. The prologue loads the same roster and fights a `riot_cop` formation
(`project/boot/prologue/prologue_formation.gd:95`, squad brain set in `prologue_game.gd:84`): a top-level `signature`
alone would change the prologue, which is not ours tonight. Decision: **a stage that writes its own `max_shooters`
keeps the legacy squad rules, the signature included**, the same rule n32 used for share and sticky cover
(`EnemyRoster.max_shooters` setter, `project/features/combat/ai/enemy_roster.gd:69-74`, resets `max_shooters_share` and
`cover_sticky`). So: in that setter also set `signature = "none"`; this file is yours for that one line plus its comment
(and a GUT test in `project/tests/unit/` that a roster with `signature` set reads `"none"` after `max_shooters` is
written, and keeps it otherwise). `--foe-sig=<x>` still wins over the roster (an explicit flag reaches every stage, as
today). Then in step 2 report, with file:line, which stages write `max_shooters` (prologue `prologue_squad.gd:38`, arena
pit `features/arena/arena_stage.gd:74`, quest 1?) and confirm the gauntlet does not (its share 0.9 and sticky cover must
survive: check `--foe-sig` unset gives the list on in a gauntlet smoke, e.g. one `kinds.mjs` seed). Quest 1 arenas:
whatever the rule gives them, say it in the report; they are measured in a later call (item 5), not here.
Decisions line gets one more clause: "stages that write their own max_shooters (prologue, arena pit<, quest 1>) keep
the legacy rules incl. signature none".

## Addendum (00:38, launch on Astra)

- The list is `robot_thug+riot_cop+swat+robot_gunner+contractor` (decisions lines for each are in `docs/decisions.md`;
  the decisions line names their bars: thug charge 10 seeds hold 9 -> 2 %; riot wall in slot 75.6 %, plate 1.0; swat pair
  run_k 1.6, 4/5 bars; gunner plant round 2, burst k 1.45, 5 bars incl. dmg/min -46 % as an owner call; contractor shift
  5/6). Patrol (peek), rocket (still) and shield (screen) stay off arms.
- Time: hard stop 75 minutes after launch. The flip + scope setter + its test + re-pins committed by 45 minutes in, then
  the rail and the blind pack from `evidence/briefs/b23r-flip-rail-blind.md` replace step 4 here (one `kinds.mjs` run with
  `--tracks-seeds=1-3` serves both; cut to 10 seeds if 20 would end after 70 minutes in; say so).
- A Claude sub-agent (b27a2) runs mutate on `squad_fire_flags.gd`, `squad_cover_hold.gd`, `enemy_weapon.gd` until about
  00:58 and may edit `project/tests/unit/test_foe_melee_arc.gd` or other test files and `evidence/n33/foes/item5/**`:
  never stage, revert or edit its files; it holds the lane's second Godot until then (one Godot of yours at a time).
- Every code commit: `node tools/godot/check.mjs` on the changed .gd first. Never `--no-verify` or `core.hooksPath`.
  Never `taskkill /IM` or `Stop-Process -Name`: free only a PID you started.
