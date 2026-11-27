# Brief b19 (foes n33, item 2): the robot thug draws its claw tell (it draws nothing today)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. HARD STOP 18:24 local time
(`date`): commit by 18:15, then report and END (your session dies at 18:28: an uncommitted change is lost). Pathspec
commits (`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`),
never `--no-verify`. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of
yours at a time (Astra holds the lane's other slot); windowed runs `--position 0,1440`. Fix lint and format findings
in your own edit and go on.

## The cause (read by the director)

`FoeThugCardView.update_fighter` (`project/features/combat/squad/foe_thug_card_view.gd:50`) takes its attack row from
`FoeCastView.attack_row` (`project/features/combat/squad/foe_cast_view.gd:90-104`), which reads only `h.tell_left`
(the ranged tell) via `CastCardPose.attack_frame`. The thug's claw is a melee swing: its wind-up counts down in
`h.swing_left` (0.8 s), so during the whole tell the card draws the walk cell. The shield robot already does it right
for its lunge: `FoeShieldCardView.attack_row` (`foe_shield_card_view.gd:100-107`) passes `h.swing_left`. Evidence:
`evidence/n33/foes/item2/tells/sig_off/tells_64.png` row 2 (idle, mid-tell, strike: the same cell).

## Do

1. Find which attack-sheet rows the thug has (`cast_cards.json` / its attack sheet; the claw art `c03ac0335` redrew
   the strike row) and what rows 0/1/2/3 draw (draw-back, lock, strike, recovery?). One line in your report.
2. The fix, smallest: the thug's attack row uses `h.swing_left` like the shield (a thug-specific static in
   `foe_thug_card_view.gd`, or a melee branch in `FoeCastView.attack_row` keyed on the archetype: your call, say
   which). Do not change the riot cop (it is drawn by the cop rig, not this path) or any other kind.
3. Unit test (new `project/tests/unit/test_foe_thug_tell_row.gd`, or extend an existing thug card test if one
   exists: `grep -rl FoeThugCardView project/tests`): a thug with `swing_left > 0` gets a tell row (not -1); with
   `swing_left == 0` and no recent strike, -1.
4. Look: re-run the existing probe `project/dev/foes_n33/tell_stills.gd` (read its header; it forces the counters)
   for the thug at 64 px/m and Read the png yourself: the mid-tell cell must differ visibly from idle. Save the before
   (from the committed `sig_off/tells_64.png`, crop the thug row) and after crops as
   `evidence/n33/foes/item2/tells/thug_tell64_before.png` / `_after.png`.
5. `node tools/godot/check.mjs` on your files, `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`.
   Commit code + test + evidence. If time is left: `node tools/mutate/mutate.mjs --file=<the file you changed>
   --max=6 --lines=<your lines> --tests=<your test>` and quote the score.

## Owned files

`project/features/combat/squad/foe_thug_card_view.gd`, `project/features/combat/squad/foe_cast_view.gd` (the
attack_row branch only), the new thug tell test (+ `.uid`), `evidence/n33/foes/item2/tells/**`, `build/**`.
Forbidden: everything else (Astra edits `foe_sig_peek*`, `enemies.json` in the same tree: never stage them; react,
kills, decay, `docs/decisions.md`, JOURNAL, REPORT). No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: the rows, the fix, commits, check/lint/unit lines, what the after still shows, mutate score, what you could
not do. END.
