# Brief b15c (foes n33, item 1): the SWAT pair mover really runs

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Hard stop 60 minutes after
launch: report and END. Code + tests committed by 25 minutes in, evidence by 50 (pathspec commits
`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; budget 15 min a hook). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot
of yours at a time (a sub-agent may hold the lane's other slot). Fix lint and format findings in your own edit and go
on. No mutate run over `--max=15`; give it `--tests=test_foe_sig_pair` and the changed lines.

## First thing

`git status --short`: if `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json`, `enemies.schema.json` or `test_foe_sig*.gd`
show uncommitted edits from another builder, do not edit or stage them: report a NEED and END.

## Where it stands (read `evidence/n33/foes/item1/sig_pair/sig_pair.md`, rounds 1 and 2)

Round 2 (`62ff58c3c`, `cec0cc571`): the mover launches on the holder's shot (24 of 26 launches) and may cross past
Rivet, but pair moments only went 849 -> 890 (bar x2), flank 17.4 % (bar 20). Its own cause: the "run" is
`FoeGait.speed_cap` in TRAVEL = `arch.speed_mps` (`foe_gait.gd:48`), i.e. SWAT's 3.4 m/s walk: the sprint never
happened. The director looked at `gtai-masters/n33/foes/sig_pair_swat2_side.mp4` t 2.1 s: the right side shows the
SWAT in a loose arc, no pair reads.

## Build (only `foe_sig_pair*.gd`, the swat row's `signature`, and one row field)

1. A signature row value `run_k` (swat row: 1.6, the same factor `FoeGait.speed_cap` gives a panicking foe; absent =
   1.0 = today) parsed in `foe_sig_row.gd` (+ `enemies.schema.json`). While the mover's run is live its speed cap is
   `run_k * arch.speed_mps` (5.4 m/s), applied in the pair gait, not in `foe_gait.gd` (not yours). Name the file:line
   where the motor reads the cap.
2. Check how a SWAT is drawn at that speed: find which view/rig draws swat legs (`street_patrol_pose.gd`, the cop
   rig, or a card view) and whether a run cell or a faster cadence exists for > walk speed. Report it; if the legs
   only walk faster, say so (a `NEED` line for art, do not draw anything).
3. Unit tests in `project/tests/unit/test_foe_sig_pair.gd`: a running mover's cap is `run_k * speed_mps`; absent
   `run_k` keeps today's cap; the holder never runs.

## Measure

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on3 --seeds=10 --waves=10
--game-flag=--foe-sig=swat`, then `evidence/n33/foes/item1/sig_pair/measure_moments.mjs` on on3 with TWO thresholds:
partner speed > 2.5 m/s (the round-1/2 number, comparable) and > 4.0 m/s (a real run; base it on `moments2` too).
Bars: run-pair moments (> 4.0 m/s) >= 300 over the 10 seeds; flank >= 20 %; close+back <= 55 %; dmg/min within
+-25 % of none (`sig_charge/none`); rail: waves 1-4 bot damage paired diff with sd (rail <= 70.94). Append "round 3"
to `sig_pair.md` with PASS/MISS. Commit.

## Take (only if run-pair moments pass)

The highest-swat-share wave both arms reach (no wave is swat-majority; pick from on3): `node tools/gauntlet/play_takes.mjs
--seed=<s> --wave=<n> --seconds=20 --follow=swat --left=flags:--foe-sig=none --right=flags:--foe-sig=swat
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_pair_swat3`. Before filming, find in the on3 track the
tick window where a run-pair moment is live and start the take there (say the window). ffprobe; Read 4 frames
yourself in that window; one honest sentence on what a player sees right vs left. Replace the swat row in
`gtai-masters/n33/foes/frames.json` only if the new take reads better.

## Owned files

`project/features/combat/squad/foe_sig_pair*.gd`, `project/features/combat/squad/foe_sig_row.gd` (one field),
`project/data/schemas/enemies.schema.json` (one field), the `swat` row of `project/data/tables/enemies.json`
(`signature` only), `project/tests/unit/test_foe_sig_pair.gd`, `evidence/n33/foes/item1/sig_pair/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/**` (your take + frames.json row), `build/**`. Forbidden: everything else
(`foe_gait.gd`, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`, `foe_own_gun.gd`, `enemy_weapon.gd`,
other sig files, react/kills/decay, other worktrees). Any other path: stop and report a NEED. No stash, amend,
rebase, `add -A/./-u`, reset, push.

## End

Report: files, commits, the cap's file:line, how the swat legs look at run speed, round 3 table, take + what it
shows, what you could not do. END.
