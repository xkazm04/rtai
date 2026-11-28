# Brief b33 (foes n33, item 3): patrol cop SE diagonal walk, lever 3 = one Codex edit per drawing, legs only

Builder (Opus) in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Launched ~02:45. **Hard stop 03:50: report and END. Commit the evidence md by 03:40** (pathspec
commit, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`, amend, rebase,
stash, `add -A/./-u`, reset, push; the pre-commit hook can take ~10 min, start it by 03:40). **No Godot in this call**
(the lane's two Godot slots are taken). Nothing under `project/` is written in this call.

## Why

The owner (n31): "Cops walking toward the camera: Glide (built) until the walk is redrawn". S and N are redrawn and pass
(n33 b20a3, drawn boots <= 4 px a stance). The four diagonals (sheet columns 1 = SE and 3 = NE; SW/NW are their mirrors)
still glide, and they are what a player sees while cops close in. Three levers missed (read them first, 10 minutes,
do not repeat them): `evidence/n33/foes/item3/b4_diagonals.md` (whole-strip Codex jobs: the model keeps ONE boot forward
in every drawing), `evidence/n33/foes/item3/b13_offline_legs.md` (cut/paste legs offline: arms and pistol hang over the
thighs, seams). State and scripts of those rounds: `C:\Users\kazda\kiro\gtai-art\foes-n33\walk\` (`state.json`,
`jobs.json`, `scripts/measure.py` = the bar's measure with both boot finders, `scripts/pick.py`, `assemble.py`,
`contact.py`, `refs.py`, `guide.py`). Image runner: `node C:\Users\kazda\kiro\gtai-art\gen.mjs <roundDir> [names]`
(reads `<roundDir>/jobs.json`; known fault: a job can stall on the copy to `./out` after the image exists under
`~/.codex/generated_images/`: copy it by hand at once instead of waiting for the 900 s timeout). If the tool answers
with a usage limit: write `BLOCKED images` in your report and stop the art part.

## Lever 3 (new): one image per drawing, the model sees one pose and a boot target

1. Plan the SE stance on numbers first (no image yet): from `measure.py`'s geometry (cells 240x256, foot line y=224,
   17.80 cell px of travel per drawing along (1,1)/sqrt2, one stance = 4 drawings), compute for each of the 8 SE
   drawings where the support boot must be (planted: it moves -17.8 a drawing along travel in cell coords, so in the
   world it stays put) and where the swing boot must be (behind at contact, level at passing, ahead at the next
   contact). Stance A = screen-right boot supports drawings 1-4, stance B = screen-left boot supports 5-8. Write the
   target table first.
2. Per drawing, ONE edit job: the shipped cell (upscaled nearest x4) as the reference + a guide copy with two small
   marks at the two target boot soles (and the shipped soles crossed out), prompt = "redraw only the legs and boots
   so the soles stand on the marks; keep the head, torso, arms, hands, pistol, colours and outline exactly". Start
   with the drawings where the shipped pose is farthest from its target (passing drawings with the far boot behind:
   b4 says the far boot never comes forward). Look at each result yourself before the next job; one retry per
   drawing at most.
3. Assemble: downscale each accepted result to the cell, register it to the shipped cell (cap top, hip centre x, head
   to sole height within 1 %), keep the model's whole figure (do NOT paste legs under shipped arms: that was b13's
   seam), tone navy with `tools/art/street_tone.py` if the model drifted. Build a candidate sheet with only column 1
   replaced, under `C:\Users\kazda\kiro\gtai-art\foes-n33\walk\lever3\` (keep a `state.json` there: per job name,
   file, drawing, verdict; a later call must be able to resume it).
4. Measure the candidate column with `measure.py` (both finders) and, because b13 found the hip-split finder mis-reads
   a real diagonal step, also with a per-boot tracker that follows each boot blob by continuity from drawing to
   drawing (write it under `lever3/`, small). Bars: support-boot slide <= 4 px per stance at 32 px/m (x0.3173) on
   both stances under the continuity tracker, and no worse than 8 px under measure.py's finders; the swing boot
   ahead of the support boot along travel at drawings 4 and 8; head-to-sole and hip x within 1 % of shipped.
5. Look check (mandatory, before any verdict): a contact sheet, shipped | candidate, at 1x and at 32 px/m (x0.3173,
   nearest), plus the world track (drawing i shifted i x 17.8 px along the diagonal, a ring on the first support
   sole of each stance) -> `evidence/n33/foes/item3/b33_contact.png`. Read it yourself: same cop (cap, navy, pistol,
   badge), no seams, no floating or doubled legs, boots stay in the ring.
6. If SE passes and time is left: the same for NE (column 3). If SE misses after its 8 drawings + retries, stop and
   write why (which drawings the model would not move, with the image names).

Image cap for this call: **20** (the lane is at 18/120). Count them in `state.json` and the md.

## Owned files

`C:\Users\kazda\kiro\gtai-art\foes-n33\walk\lever3\**` (new), `evidence/n33/foes/item3/b33_*` (md + contact png).
Read-only: everything else (the shipped sheet, scripts). Any other path: stop and report a NEED. Another builder
(Astra) and a sub-agent work in this tree: never stage or revert their files; stage only your two evidence paths.

## End

Report: images used (names, verdict each), the target table, the measure (both finders + tracker, per stance), the
contact sheet path and what you saw in it, PASS/MISS for SE (and NE), the candidate sheet path + SHA-256, commit hash,
what you could not do. END.
