# Brief b7e (foes n33, item 1): make the patrol peek engage in the gauntlet street (fix from the measured cause)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 60 minutes after launch: report and END. Code + tests committed by 25 minutes in,
evidence by 50 (pathspec commits, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; budget 15 min a hook). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Fix lint and
format findings in your own edit and go on.

## The cause (measured, read it first)

`evidence/n33/foes/item1/sig_peek/cause.md` (b7d, seeds 1-4 waves 4): only 10.4 % of patrol ticks are driven by the
peek (9.4 walking, 0.8 hiding, 0.2 peeking). Exits: hide spot outside `pit.bounds` 32 % (street-edge walls: the
cover spot projects through the wall off the road), peek spot beyond `attack_m` 21 %, no sight line from the peek
spot 16 %, shared cover budget (`cover_searches >= cover_ceiling`) 11 %, urgent 9 %.

## Build (all in `project/features/combat/squad/foe_sig_peek*.gd`)

1. `foe_sig_peek.gd:32`: search radius `e.arch.attack_m` (not `SquadMind.COVER_RADIUS_M`); in `pick`, drop every box
   whose `EnemySenses.cover_spot(box, rivet, r)` is outside `pit.bounds` BEFORE `best_cover` (no search pass spent on
   edge walls).
2. `foe_sig_peek.gd:30`: a denied search (budget) sets `_next_plan = pit.tick + SquadMind.PLAN_TICKS / 2 + e.id % 5`
   instead of retrying every tick (or give the peek its own slot: your call, say which).
3. The hide wait: re-measure after 1-2; if hiding+peeking stays < 10 % with driven > 30 %, shorten the row's
   `hide_s` 1.2 -> 0.6 (patrol_cop row in `enemies.json`) and allow the peek to start when the cop is within
   0.6 m of the hide spot (not 0.3).
Unit tests in `project/tests/unit/test_foe_sig_peek.gd`: a wall box whose cover spot falls off the road is skipped; a
box 12 m away is picked when attack_m is 14; a denied search does not retry next tick.

## Measure

Cause re-count first (cheap): the parked probe `build/n33/b7d/probe/peek_cause.gd` (+ `.tscn`, `.uid`) can run from
`build/` ONLY if you copy it into `project/dev/foes_n33/` for the run and remove it after (do NOT commit it: it trips
the debt ratchet), seeds 1-4 waves 4: driven share before 10.4 % -> after. Then
`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop`.
Bars, patrol_cop: cover >= 25 % (none 1.3; restated from 35 after the cause: the street has ~3 boxes per cop within
8 m), close+back <= 55 % (none 75), rel/s >= 0.25, waves 1-4 bot damage mean <= 70.94 HP (paired diff + sd). Append
"round 2" to `sig_peek.md` with PASS/MISS and your decision line at the top of the section. Commit.
Then mutate `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_peek.gd --max=15
--tests=test_foe_sig_peek,test_foe_sig`, score; pin one survivor if time allows.

## Take (only if cover >= 20 %)

`node tools/gauntlet/play_takes.mjs --seed=<seed with the most patrol peeks in wave 1-2> --wave=1 --seconds=20
--follow=patrol_cop --left=flags:--foe-sig=none --right=flags:--foe-sig=patrol_cop
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_peek_patrol`; ffprobe; look at 3 frames; say what the cops do.

## Owned files

`project/features/combat/squad/foe_sig_peek*.gd`, the `patrol_cop` row of `enemies.json` (`signature` only),
`project/tests/unit/test_foe_sig_peek.gd`, `evidence/n33/foes/item1/sig_peek/**`, `build/**`, `project/dev/foes_n33/peek_cause*`
(temporary, never staged). Forbidden: everything else (`docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`,
`gauntlet_street.gd`, other sig files, react/kills/decay). No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: the cause re-count, commits, the round 2 table PASS/MISS, mutate score, the take, what you could not do. END.

## Launch notes (director, 17:00; Astra call queued behind b15)

- First: `git status --short`. If `foe_sig_peek*.gd`, `enemies.json` or `test_foe_sig_peek.gd` show edits you did not
  make, stop and report a NEED. The lane gate may be running (one lane Godot): queueing on the lane lock is normal.
- `docs/decisions.md` is not yours this call: the decision line goes at the top of the round 2 section.
