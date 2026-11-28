# Brief b7f (foes n33, item 1): patrol peek, last lever (corner peek on Rivet's side), else hold-and-fire variant

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 60 minutes after launch: report and END. Code + tests committed by 25 minutes in,
evidence by 50 (pathspec commits `git commit -m ... -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 15 min a hook). Before every
Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of
yours at a time. Fix lint and format findings in your own edit and go on.

## First thing

`git status --short`: if `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json`, `enemies.schema.json` or `test_foe_sig.gd`
show uncommitted edits (another builder mid-change), do not edit or stage them: report a NEED and END.

## Where it stands (read these)

`project/features/combat/squad/foe_sig_peek.gd` (+ `_site`, `_gait`), evidence
`evidence/n33/foes/item1/sig_peek/sig_peek.md` (round 1 + round 2 + four-seed cause recount) and `cause.md`.
Two rounds missed at the same place: patrol cover 1.3 -> 3.2 % (bar 25), hide+peek 0.6 % of patrol ticks. Remaining
exits: no sight line from the peek spot 29 %, peek spot beyond `attack_m` 22 %. Cops live p50 7.3 s and die at
1.4 m, mostly to the claw: the bot reaches them before they settle.

## Build

1. **Corner peek on Rivet's side.** `FoeSigPeekSite.sides` offsets sideways from the hide spot along the box's
   orthogonal: in the 8 m street that often lands behind the next box, a wall or off the road. Replace it with the
   two box corners nearest Rivet, pushed out by `radius + peek_out_m` along the corner diagonal; keep the one with a
   sight line (`map.sight_line(point, rivet)`) and on the road (`pit.bounds`), parity of `e.id` picks which to try
   first. Name in the test why the corner has a line by construction (it is the box edge facing Rivet).
2. **Range.** Accept a peek spot up to the cop's pistol reach (find what the fire check uses: `EnemyPit` /
   `EnemyWeapon` / the accuracy fields of the row; name file:line), not `attack_m`, if that is longer. Same in `_keeps`.
3. **Settle faster.** `ARRIVED_M` 0.3 -> 0.6 for the hide wait; patrol row `signature.hide_s` 1.2 -> 0.6.
4. Apply the parked survivor test `evidence/n33/foes/item1/sig_peek/on2/survivor-71.patch` to
   `project/tests/unit/test_foe_sig_peek.gd` (it was verified on the round-2 code; re-check it still fails on the
   mutant if cheap). Unit tests for 1 and 2. Check, lint, `node tools/tests/run_unit.mjs --changed`. Commit.

## Measure

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on3 --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop`
(10 seeds, average bot; the base is `evidence/n33/foes/item1/sig_charge/none/runs/`). Bars, patrol_cop:
**cover >= 15 %** (restated: ~7 s alive), close+back <= 60 % (none 75), rel/s >= 0.25, waves 1-4 bot damage paired
diff + sd, mean <= 70.94 HP. Append "## Round 3" to `sig_peek.md` with a PASS/MISS table and a decision line at the
top of the section. Commit.

**If cover < 15 %**, build the variant in the same call, as a row value (`signature.peek_out_m: 0` = no step-out):
the cop holds at the hide spot of a box whose hide spot already has a sight line to Rivet past the box edge (pick
it with the same `pick`, peek spot = hide spot), fires from there, re-picks when the line breaks. Measure it into
`on3b` with the same bars; append "## Round 3b". The better arm stays as the patrol row's signature value; say which.
Commit.

## Take (only if cover >= 12 % in the arm you keep)

`node tools/gauntlet/play_takes.mjs` (read its header): a wave where patrol cops are the majority (look in the none
runs for waves 1-3 with >= 3 patrol and <= 2 others), `--follow=patrol_cop --seconds=20
--left=flags:--foe-sig=none --right=flags:--foe-sig=patrol_cop --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
--name=sig_peek_patrol`; ffprobe; Read 3 frames of the right side yourself; one sentence on what the cops do.
Append a row to `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json` (keep existing rows).

Then mutate `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_peek.gd --max=15
--tests=test_foe_sig_peek,test_foe_sig`; quote the score in `sig_peek.md`. Commit.

## Owned files

`project/features/combat/squad/foe_sig_peek*.gd`, the `patrol_cop` row of `enemies.json` (`signature` only),
`project/tests/unit/test_foe_sig_peek.gd`, `evidence/n33/foes/item1/sig_peek/**`, `build/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/**` (your files + one frames.json row). Forbidden: everything else
(`docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`, `gauntlet_street.gd`, other sig files,
react/kills/decay, other rows). A sub-agent may be committing takes in this tree: stage only your own paths; if git
says index.lock exists, wait and retry, never delete it. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the round 3 (and 3b) tables PASS/MISS, which arm the row keeps, take path + what you saw,
mutate score, what you could not do. END.
