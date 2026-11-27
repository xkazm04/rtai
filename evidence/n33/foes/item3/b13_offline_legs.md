# n33 foes b13: patrol cop diagonal walk (SE col 1, NE col 3), legs built offline: MISS, both stay shipped

Offline only (PIL/numpy, `python -I`), no Godot, no image job (0 used), nothing under `project/` written.
Art folder (outside the repo): `C:\Users\kazda\kiro\gtai-art\foes-n33\walk\offline\`. b4's `scripts/measure.py`,
`boots.py`, `assemble.py` and `contact.py` were run unchanged (via `m.py`, `asm.py`, `look.py`), same targets
(17.80 cell px a drawing, 0.3173 px per cell px at 32 px/m, bar 4 px a stance).

Method (`offline/build.py`, plan in `offline/plans.json`): the upper body is the shipped drawing above y 152
plus its dark belt gear hanging below; each leg is cut from a shipped drawing at the hip centre x. Where the other
leg must lead (drawings 3-4 and 5) the two legs swap sides by the hip spacing (re-layered, near = screen-right
leg on top), then each leg swings about the hip (rows below the cut shear and stretch, nearest drawn pixels) by up
to +-16 px, searched so the support sole hits the planted track under both finders. No pixels of my own.

| column | stance | finder | slide px @32 shipped -> candidate | swing - support at drawings 3, 4 (candidate) |
|---|---|---|---|---|
| SE | 1-4 | hip-split | 23.5 -> 17.5 | 0.0, -4.9 |
| SE | 5-8 | hip-split | 24.1 -> 12.1 | 12.0, 6.0 |
| SE | 1-4 | blobs | 24.5 -> 18.1 | -3.9, -3.5 |
| SE | 5-8 | blobs | 23.8 -> 14.8 | 17.0, 5.7 |
| NE | 1-4 | hip-split | 24.2 -> 7.5 | 13.4, 7.1 |
| NE | 5-8 | hip-split | 24.1 -> 22.1 | 2.1, -17.3 |
| NE | 1-4 | blobs | 24.8 -> 7.3 | 13.1, 12.0 |
| NE | 5-8 | blobs | 24.4 -> 11.8 | 16.3, -17.0 |
Registration: head-to-sole SE 166.5 -> 169.4 (+1.7 %), NE 166.8 -> 169.8 (+1.8 %), inside +-2 %; hip x SE
119.0-127.5 vs 125.62, NE 102.0-109.0 vs 104.25: OUT of +-1.5 px (the 62 % hip row lies below the cut, on the legs).
Look (read at 2x zoom, 1x, 32 px/m and the world track, `b13_contact.png`): **SE MISS**: the hands and pistol
hang over the thighs, so every moved or swapped leg carries cut arm/pistol pixels; straight vertical seams at the
hip split, a stray boot sliver under drawings 6-8, the knee breaks. **NE MISS**: hard vertical seam down the
crotch (drawings 2, 6, 7), the holster crumbles into loose dark bits (3, 5, 8), a sliver below drawing 7, drawing 8
legs float. At 32 px/m the step reads (stance 1-4 of NE does alternate) but the breaks show at true size too.

Why it cannot pass as set up: both b4 finders split the boots by SCREEN side at the hip centre x. A real diagonal
step makes the support boot cross that line (NE: front sole x 122 -> about 85 over a stance, hip 104), so the
"right" reading jumps to the other boot in stance 5-8; a planted, alternating diagonal gait is mis-read by the
measure itself. Next lever: a leg-identity finder (track each boot blob across drawings) before any more art, and
clean per-leg layers (legs drawn separately from the arms, e.g. one image job per isolated leg pose) instead of
hip-x cuts of drawings where arms and holster overlap the thighs.
No candidate sheet (no column passed). Rejected sheet, measure only: `offline/rejected_b13_sheet.png`
(+ `rejected_b13_sheet.json`, `rejected_b13_blobs.json`); GIFs at 64 px/m (shipped | candidate, world ticks):
`offline/b13_col1.gif`, `offline/b13_col3.gif`; zooms `offline/z_se_c3.png`, `offline/z_ne_c3.png`.
