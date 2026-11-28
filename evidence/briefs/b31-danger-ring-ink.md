# Brief b31 (foes n33, item 2 polish): the war machine's stomp ring reads vermilion, not blood red

Builder (sonnet) in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. **Hard stop 40 minutes after launch: report and END. Commit the code change as soon as its
checks pass** (pathspec commit `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`, amend, rebase, stash, `add -A/./-u`, reset,
push; the pre-commit hook can take ~10 min). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours
at a time, only through repo tools (runGodot); free only PIDs you started, never kill by name. Windowed runs:
`--position 0,1440`. Other builders work in this tree: never stage or revert their files.

## Why

Fight lane found (their `evidence/n33-fight/07-colour/07a-cause.md`, in their worktree
`C:\Users\kazda\kiro\gtai-wt\n23-street`, read-only for you): the war machine's stomp ring
`FoeWalkerView.danger_ring` (`project/features/combat/squad/foe_walker_view.gd:66-70`) is a 3.5 px vermilion stroke over a
7 px `Ink.INK` stroke. At 32 px/m after h264 the dark under-stroke pulls it toward blood red. Colour law: red is blood only,
vermilion is danger. Director's DECISION: the ring must read vermilion at 32 px/m.

## Do

1. Before: an in-game still of the ring while the war machine winds a stomp, at 64 px/m and at 32 px/m, tilt 70 (find how
   the lane made stills before: `project/dev/foes_n33/tell_stills.gd`, or `tools/film/` same-tick tools; the gauntlet wave
   5 has the war machine). Crop the ring. Measure the mean RGB of the ring's pixels (the stroke band only) and the
   distance to `Ink.VERMILION` and to a blood red (read the blood colour the game uses, e.g. grep `BLOOD` in
   `project/features/combat/**` or `Ink`).
2. Change: the ink under-stroke only. Start with 7.0 -> 5.0 px (a 0.75 px dark rim each side, keeps it readable on pale
   ground); if the 32 px/m crop still reads dark, try `Ink.INK` at alpha 0.6. Pick one, keep it a named const in the file.
3. After: the same stills at the same tick. Bar: the ring's mean colour is nearer vermilion than blood red at 32 px/m, and
   the ring still separates from pale pavement (look at it). Save `evidence/n33/foes/item2/ring/ring_{before,after}_{32,64}.png`
   and a `ring.md` with the numbers and one sentence.
4. Checks before the commit: `node tools/godot/check.mjs res://features/combat/squad/foe_walker_view.gd`,
   `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`; if a look golden pins the ring and moves, say which
   and stop (do not re-pin without telling the director in the report).
5. Mutate: `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_walker_view.gd --lines=66-72 --max=10`
   (after the commit); quote the score.
6. One line appended to `docs/decisions.md` (one line, at the end):
   `- [2026-11-28] DECISION foes n33 stomp ring: ink under-stroke <old> -> <new> so the war machine's stomp ring reads vermilion (danger) at 32 px/m, not blood red; numbers in evidence/n33/foes/item2/ring/ring.md.`

## Owned files

`project/features/combat/squad/foe_walker_view.gd` (the ring only), `evidence/n33/foes/item2/ring/**`, `docs/decisions.md`
(one appended line), `build/**`. Any other path: stop and report a NEED.

## End

Report: before/after numbers, the still paths, the const chosen, checks run, commit hashes, mutate score. END.
