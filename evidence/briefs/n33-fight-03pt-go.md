# n33 fight 03pt-go (Astra, in-tree): SWAT death import, then the matrix AFTER capture

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`, branch `n33-fight` (the director's lane head; other builders work in
other worktrees; the director may commit JOURNAL/REPORT/briefs here by path: never stage those). Start with
`git log --oneline -5` and `git status --short`: if a commit of your previous call (04g-b) is missing its report, ignore
it (the director logs it). ONE Godot at a time.

Part A (hard stop +35): carry out `evidence/briefs/n33-fight-03p-b-swat-snap-import.md` exactly.
Part B (start right after A's commit; hard stop +60 from your start): ONLY step 1 of
`evidence/briefs/n33-fight-03t-matrix-after.md` (the capture, `--rev=<your part A commit, or HEAD if A failed>`), then
commit `evidence/n33-fight/03-matrix/after-03n/**` (pngs + manifest the tool writes) with the message
`n33 fight 03t: capture the reaction matrix after 03i..03p (140 cells, 64 px/m)`. Do NOT score the cells (a later
Claude call scores them by eye). If the tool writes the label dir under `build/`, copy it to the evidence path first.
Run `tests/load_all.gd` before any commit that touches `dev/` or a constant. Fix lint/format in your own edit.
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook (it takes up to 12 min: wait).
Report: both commits, the look sentences of A, the capture's exit line and cell count. END.
