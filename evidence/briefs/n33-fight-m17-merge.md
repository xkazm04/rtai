# n33 fight m17: merge 04c into the lane head, one decisions line, checks (15 min)

You are a builder in the RTAI game repo (Godot 4.7). Read `AGENTS.md`. **Unattended: never ask, decide and go on.**
**Wall clock (`date`): commit by 08:45, END by 08:50** (the director starts the final gate on your commit). Never
amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time
(another builder of this lane runs one Godot in another worktree: that is the lane's second slot, expected).
Fix lint and format findings in your own edit and go on.

Worktree: the lane tree `C:/Users/kazda/kiro/gtai-wt/n23-street`, branch `n33-fight`. Tracked edits to `JOURNAL.md`,
`REPORT.md` and `evidence/briefs/**` are the director's: never stage them, ignore them in any clean-tree check.

1. `git merge --no-ff n33-fight-04c -m "n33 fight: merge 04c (gun kick weights, ease-out, granted-gun take)"`.
   A conflict in `tools/debt/baseline.json`: `node tools/debt/merge_baseline.mjs`, then finish the merge. Any other
   conflict: keep both sides' intent, explain it in your report.
2. Append ONE line at the end of `docs/decisions.md` (append only, one line):
   `- [2026-11-28] DECISION fight n33 04c-d/e: Rivet's gun kick weights per class (pistol-class 0.30 m held 3 ticks, shotgun 0.42 m / 4, hand cannon, rocket and mini-nuke 0.55 m / 2) eased to rest by tick 9 (RivetLean.REST_MAX, the recoil clock's last live tick) so it never pops back; probe peaks at 32 px/m pistol 8.2 px, hand cannon 13.3 px, largest one-frame drop 2.7 px (was 9.1). In play (04c-f take) it reads only as a slightly heavier hand-cannon shot; next is drawn arm and weapon recoil, not a larger push. View only, no digest. Rejected tonight: raising the push again (the 04c-c -> 04c-d raise of 1.5-1.7x already did not make it read).`
   Commit it by path: `git commit -m "Record the n33 fight 04c-d/e gun kick decision" -- docs/decisions.md`.
3. Checks on the merged head: `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`,
   `node tools/godot/check.mjs res://features/characters/rivet_lean.gd`. If a check fails because of the merge, fix it in
   the smallest way in a separate commit and say so. If `--changed` fails on something the merge did not touch, report it
   and do not fix it.
4. `git status --ignored project/ | grep -i override` must print nothing (no `project/override.cfg`); if one exists and is
   untracked/ignored, delete it and say so.

Owned: the merge, `docs/decisions.md` (one line), a fix commit only for a merge breakage. Anything else: NEED in your report.
## Report: the merge commit, the decisions commit, each check's result line, anything left. END.
