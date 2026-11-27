# Brief b13 (foes n33, item 3): the patrol cop's SE + NE walk columns, legs built offline (no Godot)

You are an art builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Hard stop **15:45 local**
(check `date`): report and END by then. Work ONLY in `C:\Users\kazda\kiro\gtai-art\foes-n33\walk\` (outside the
repo; new subfolder `offline/` for your scripts and outputs) and write one evidence md in the repo (below). Python
with Pillow/numpy, run as `python -I <script>`. No Godot run, no file under `project/`, no commit except the one below.

## Why

Owner (n31 verdict): cops walking toward the camera glide until the walk is redrawn. The patrol cop's p70 walk sheet
`C:\Users\kazda\kiro\gtai-wt\n23-prologue\project\features\characters\art\view\p70\cop_patrol_planted8_armed_walk.png`
(240 px columns, 8 drawings a column, two stances of 4) has its diagonal columns (SE col 1, NE col 3) drawn with one
boot always in front, so the boots slide ~24 px per stance at 32 px/m (bar <= 4). Ten image jobs this run (b4,
`evidence/n33/foes/item3/b4_diagonals.md`: read it fully, and `state.json` here) all missed the same way: the image
model never draws the other boot ahead. Its next lever, yours now: **build the legs offline from drawn parts**.

## Do

1. Read b4's scripts (`scripts/measure.py`, `boots.py`, `pick.py`, `cut.py`, `assemble.py`, `contact.py`): they hold
   the cell layout, the two boot finders (hip-split and blobs), the travel axes, the targets (17.80 cell px of travel
   a drawing, 71.2 a stance, 0.3173 px per cell px at 32 px/m) and the measure. Reuse them, do not re-derive.
2. Build each diagonal column from drawn pixels only (cut, mirror, translate, re-layer: no drawn shapes of your own):
   split each shipped drawing at the hip into upper body and legs; for the stance where the other boot must lead,
   take the legs from the drawing of the opposite contact phase (or mirror the leg pair across the travel axis and
   re-layer near/far so the near leg stays in front), place the planted sole so it stays on one world point across the
   stance (drawing i shifted i x 17.8 cell px along the axis), and keep the upper body of the shipped drawing with a
   small hip bob only if the shipped column has one. Hide the seam with the shipped trouser pixels (the cut sits
   under the jacket hem if possible). Source pool: the shipped column, the other shipped columns (S/N were redrawn
   in n32 with an alternating step), b4's takes in `out/` and `cut/`.
3. Measure each candidate column with b4's measure (both finders): bar slide <= 4 px per stance at 32 px/m, the
   swing boot ahead of the support at mid-stance, head-to-sole and hip x within +-2 % / +-1.5 px of the shipped column.
4. Look at it: a contact sheet (shipped | candidate, 1x cells and a 32 px/m downscale, plus the world-track rings as
   in `cut/rejected_e2_sheet_contact.png`) and a 4-fps GIF of each column at 64 px/m size. Read every image you make
   (Read tool) and judge it as a player would: does he step, is there a visible seam, a broken knee, a third leg,
   a boot that pops between drawings? A column that measures well but looks broken is a MISS.
5. If a column passes both measure and look, assemble a candidate sheet with `assemble.py` (columns replaced, the
   rest shipped) into `offline/candidate_sheet.png`; do NOT copy it into the repo (the in-game check comes next call).
6. Write `C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item3\b13_offline_legs.md` (<= 40 lines: the
   method, the table shipped -> candidate per stance and finder, the look verdict per column, the image paths) and
   copy the contact sheet beside it as `b13_contact.png`. Commit those two files only:
   `cd C:\Users\kazda\kiro\gtai-wt\n23-prologue && git add -- evidence/n33/foes/item3/b13_offline_legs.md evidence/n33/foes/item3/b13_contact.png && git commit -m "n33 foes b13: cop diagonal walk legs built offline (<verdict>)" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" -- evidence/n33/foes/item3/b13_offline_legs.md evidence/n33/foes/item3/b13_contact.png`
   (the hook takes several minutes; never `--no-verify`; if `.git/index.lock` exists and a git process holds it, wait).
   Start the commit by 15:35 at the latest, whatever the verdict.

## Images

No image generation by default. If, and only if, one drawing needs a seam repaired that you cannot fix from drawn
pixels, ONE Codex edit job is allowed (`node C:\Users\kazda\kiro\gtai-art\gen.mjs`, read its header; a job can stall
on the copy to ./out after the image exists under `~/.codex/generated_images/`: copy it by hand). Count it in
`state.json` (`images_used`).

## Forbidden

Everything in the repo except the two evidence files; other worktrees; `git stash`, amend, rebase, `add -A/./-u`,
reset; push. Colour law: the cop is navy/blue; do not recolour anything.

## End

Report: per column the measure (both finders) and the look verdict, the candidate sheet path if any, the commit, what
you could not do. END by 15:45.
