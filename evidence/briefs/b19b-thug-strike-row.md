# Brief b19b (foes n33, item 2): the thug's strike and recovery rows draw in play (view only), then the claw take

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Hard stop 45 minutes after
launch: report and END; code + test committed by 15 minutes in, evidence by 40 (pathspec commits, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`, never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of
yours at a time. Fix lint and format findings in your own edit and go on.

## The cause (read by the director, 18:10)

`b56bb4c2b` made the thug card draw its draw-back (row 0) and lock (row 1) from `h.swing_left`
(`FoeThugCardView.attack_row`, `project/features/combat/squad/foe_thug_card_view.gd`). Its strike (row 2) and
recovery (row 3) rows read `arena.tick - mind.agent.shot_tick`, but `FoeAttacks.swing`
(`project/features/combat/squad/foe_attacks.gd:59-90`) never writes `e.shot_tick` for a melee strike (only ranged
paths do), so in play the card jumps from the lock cell straight back to the walk cell: the redrawn claw thrust
(`c03ac0335`) is never seen. Do NOT write `shot_tick` in the sim (other code reads it). View-only fix: the strike tick
is `h.swing_tick + arch.telegraph_ticks` (`h.swing_tick` is set when the wind-up starts, `foe_attacks.gd:70`).

## Do

1. In `FoeThugCardView.attack_row`: when `h.swing_left == 0`, the shot age = `arena.tick - (h.swing_tick +
   telegraph_ticks)` if `h.swing_tick` was set (check its default/unset value in `Fighter`), else today's value.
   Extend `project/tests/unit/test_foe_thug_tell_row.gd`: a thug whose swing ended this tick draws row 2; within
   `CastCardPose.RECOVERY_TICKS` row 3; later -1. Make the test reach `attack_row` itself (not only `tell_row`): the
   b19 mutate run scored 0/6 because no test reached the view.
2. Check, lint, `run_unit.mjs --changed`. Commit.
3. **Look in play**: `node tools/gauntlet/play_takes.mjs` (read its header) on a thug-majority wave: pick from
   `evidence/n33/foes/item1/sig_charge/none/runs/*.json` a seed + wave (6-10) with >= 3 thugs and <= 3 others (if none,
   the highest thug share; say so), `--follow=robot_thug --ppm=64 --seconds=12 --left=rev:e4927ff3c --right=HEAD
   --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=claw_tell64`. ffprobe it; pull frames over one swing on each
   side (`ffmpeg -ss`; Read the pngs yourself): left = no tell (walk cell), right = draw-back, lock, thrust. Save the
   best right-side triplet as one strip `evidence/n33/foes/item2/tells/claw_tell64_play.png`. One honest sentence: what
   a player sees before the claw lands, left vs right. Append a row to `gtai-masters/n33/foes/frames.json` (keep
   existing rows; `file`, `title`, `ppm`, `before`, `note`).
4. Mutate: `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_thug_card_view.gd --max=8
   --lines=<the attack_row lines> --tests=test_foe_thug_tell_row`; quote killed/(killed+survived).
5. Write `evidence/n33/foes/item2/tells/claw_tell.md` (cause, fix, test, take, sentence, mutate) with a decision
   line at its top: `- [2026-11-27] DECISION foes n33 thug claw tell: ...`. Commit.

## Owned files

`project/features/combat/squad/foe_thug_card_view.gd`, `project/tests/unit/test_foe_thug_tell_row.gd`,
`evidence/n33/foes/item2/tells/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/**` (your files + one frames.json row),
`build/**`. Forbidden: everything else (`foe_attacks.gd`, sim code, `docs/decisions.md`, JOURNAL, REPORT,
`project/dev/gauntlet/**`; Astra edits sig files and `enemies.json` in this tree: never stage them). No stash, amend,
rebase, `add -A/./-u`, reset, push.

## End

Report: the fix, commits, check/lint/unit lines, the take path + ffprobe, what each side shows per swing, the
sentence, mutate score, what you could not do. END.
