# n33 fight 03o: why a shot SWAT dies as three different men (CAUSE ONLY, no Godot, no product edits)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`
(branch `n33-fight`). Read `AGENTS.md`. **Unattended: never ask.** Hard stop 25 minutes from your start. Run NO Godot.
Edit no product file. Write exactly one file `evidence/n33-fight/03-matrix/03o-cause.md` (< 100 lines) and commit it
alone: `git add <it>` then `git commit -m "n33 fight 03o: cause of the SWAT death changing drawings (read only)" -- <it>`
(hook up to 12 min: wait; `index.lock`: wait 30 s, retry). Never amend/rebase/stash/reset/`add -A`. Astra commits in
this tree on other files: touch nothing else.

## What I see
`evidence/n33-fight/03-matrix/03n/pistol_swat_64.png`, bottom strip (the killing pistol hit, `pistol_snap` death
signature, frames +0 .. rest): +0/+2 the SWAT's helmet flies off and he is a bare-headed man; +6 a different
bare-headed man in a grey jacket standing; then a body lying in jeans. The living SWAT is a steel-helmet, blue
uniform, plate carrier man. Also look at `03n/swat_death_opening_64.png`, `after-03h/cells/*_swat.png` (every weapon's
SWAT death) and `before/cells/*_swat.png`, and the patrol cop's for comparison (`*_patrol_cop.png`).

## Questions (file:line for every claim)
1. Which code and which sheets draw each phase of a human bullet death (`features/combat/kills/**`, `features/combat/react/**`
   `death_pose.gd`, `death_pipe.gd`, kill signatures, `pistol_snap`, the helmet-pop prop), and how each picks its
   sheet per enemy kind. Which kinds have their own fall/death sheets (list `art/view/p70/*_fall*`, `*_death*`,
   `*_dead*` or what the code names) and which fall back to a generic/ped sheet.
2. For the SWAT: which sheet is drawn at +0, +6 and at rest, and why it is not his (fallback, a missing table row, the
   helmet pop swapping to a bareheaded head sheet...).
3. Across all human kinds (patrol_cop, riot_cop, swat, contractor, rocket_trooper) and the gauntlet weapons: a table
   kind x death path -> own sheet / fallback, from code and from the after-03h cells (look at them).
4. Levers: data rows pointing the SWAT (and any other kind) at sheets that exist; which sheets would need new art (a
   SWAT fall/dead row: count cells and facings, one row per Codex job, a reference sheet named); keep the helmet pop or
   not (my rule: the same man from hit to rest; a helmet may fly only if the head under it is drawn as his).
Then report (path, commit, answers in 10 lines) and END.
