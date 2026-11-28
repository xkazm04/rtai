# n33 fight 03q: why a struck figure still wears a thick dark ring at 64 px/m (CAUSE ONLY, no Godot, no product edits)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`
(branch `n33-fight`). Read `AGENTS.md`. **Unattended: never ask.** Hard stop **00:05 wall clock** (check `date`). Run NO
Godot. Edit no product file. Write exactly one file `evidence/n33-fight/03-matrix/03q-cause.md` (< 80 lines) and
commit it alone: `git add <it>` then `git commit -m "n33 fight 03q: cause of the 64 px/m hit ring (read only)" -- <it>`
(hook up to 12 min: wait; `index.lock`: wait 30 s, retry). Never amend/rebase/stash/reset/`add -A`. Astra commits in
this tree on other files: touch nothing else. If the hook would run past 00:08, leave the file uncommitted and say so.

## What I see
`evidence/n33-fight/03-matrix/03n/pistol_swat_64.png` top strip, frames +0 and +2: a thick black halo around the
struck SWAT at 64 px/m. 03i (`03-matrix/03i-cause.md`, `InkHit`, `ink_hit.gd`) removed the ring below 48 px/m only.
Questions (file:line for every claim): what draws the ring (shader/outline pass, its width in screen px vs world m, its
colour), why it exists at >= 48 px/m (design intent in comments/decisions), how wide it is at 64 px/m in px and as a
share of the figure's width, which kinds and weapons show it (look at `after-03h/cells/*` and `03n/*`), and levers
(width in world metres instead of screen px; a cream/white rim instead of black, the colour law allowing; drop it; time
it to 1 tick) with what each changes and which tests pin it. Recommend one. Report (path, commit, 6 lines) and END.
