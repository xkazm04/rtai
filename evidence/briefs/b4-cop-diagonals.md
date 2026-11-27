# Brief b4 (foes n33, item 3 part 1): the patrol cop's two diagonal walk columns drawn with a planted step

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law).
Wall clock: hard stop 60 minutes after launch: write your report and END. Save the state file after
every image job, so a later call can continue where you stopped.

## Why

The owner: "Cops walking toward the camera: Glide (built) until the walk is redrawn". n32 (call g07,
lane ground) redrew the S and N columns of the p70 patrol walk with a planted step; the two diagonals
(SE = column 1, NE = column 3; the other three diagonals are mirrors) still glide, and those are what a
player sees while cops close in on the gauntlet street. Your job is ONLY the drawing: a candidate
sheet with columns 1 and 3 redrawn, measured offline. No product file changes in this call (a long
measurement runs on the live tree right now: do not write anything under `project/`).

## What exists (read first, all of it)

- `C:\Users\kazda\kiro\gtai-art\ground-n32\walk\` : `state.json` (the target definition: 17.80 cell px
  support travel per drawing, 71.2 per stance, 0.3173 world px per cell px at 32 px/m), `jobs.json`
  (the exact prompts used), `scripts/` (`refs.py`, `cut.py`, `measure.py`, `boots.py`, `assemble.py`,
  `contact.py`, `after_md.py`), `refs/` (shipped strips and guide overlays), `out/`, `cut/`.
- `evidence/n32-ground/g07_walk_before.md` and `g07_walk_after.md` (method, both boot finders, bars).
- The shipped sheet (it already has n32's S and N): find the p70 patrol walk that the game reads
  (`project/features/characters/art/view/p70/` and `StreetPatrolAnchors` / `street_patrol_pose.gd`
  name it; n32's candidate was `cop_patrol_planted8_armed_walk_p70`). Use the SHIPPED file in the tree
  as the base, not n32's candidate PNG (check they agree on columns 0 and 4; say if not).
- Image tool: `node C:\Users\kazda\kiro\gtai-art\gen.mjs` (read its usage; n32's jobs.json shows the
  call form, reference images and edit jobs). Known fault: a job can stall on the copy to `./out` after
  the image exists under `~/.codex/generated_images/`: copy it by hand at once, do not wait 900 s.
  If the tool answers with a usage limit: write `BLOCKED images` in your report and stop the art.

## Why SE failed twice in n32 (do not repeat it)

Both SE takes drew the next landing at the 4th drawing of the stance (drawings 1, 4, 5, 8 the same
landing pose), slide 17.2 / 16.3 px against the bar 4. Asking again in words will fail again. Use one
or more of these levers, cheapest first:

1. **Assemble, do not demand**: ask for a longer strip of diagonal walk poses (e.g. 12-16 drawings of
   one continuous walk, same cop, same angle) and then PICK the 8 drawings (4 a stance) whose support
   sole positions best fit the targets (support moves against the travel 17.8 cell px a drawing along
   the diagonal's screen direction). Write a small picker script for that (in your art folder).
2. A guide overlay over the shipped column with the support sole's target positions per drawing
   marked (n32's `guide_*.png` did this for S/N), and an edit job on the shipped column, one column per job.
3. Fix single drawings by an edit job naming only that drawing (n32's N e2 fixed drawing 7 this way).

## Bars (both diagonals, p70 only; p55 is out of scope)

- Boot slide per stance at 32 px/m <= 4 px with BOTH boot finders where they track (if one misreads a
  boot swap, check by eye on the cells and say which drawing).
- The swing boot ahead of the support at mid-stance (drawings 3, 4 of each stance).
- Registration: head-to-sole within 3 % of the shipped column; hip centre x within 2 cell px of the
  shipped column's; the diagonal's screen direction as shipped (measure the travel axis).
- Same cop: cap, navy uniform toned to the shipped column's navy (`tools/art/street_tone.py`), tan arms,
  pistol held as shipped. Colour law: cops are blue; no red, no vermilion, no teal.
- A 32 px/m contact sheet: shipped | candidate per column plus a world track (drawing i shifted i x 17.8
  cell px along the travel axis) so a planted boot stays put. Look at it yourself before calling a column done.

## Output

- `C:\Users\kazda\kiro\gtai-art\foes-n33\walk\`: `state.json` (cap, images used, every job and its
  verdict, accepted columns), `jobs.json`, `scripts/`, `out/`, `cut/`, the candidate
  `cop_patrol_..._p70_candidate.png` (whole sheet, columns 0, 2, 4 = shipped bit-identical, 1 and/or 3
  redrawn) + its sha256, the contact sheet.
- `evidence/n33/foes/item3/b4_diagonals.md` (the tables of n32's after md for the diagonals: per stance and
  per drawing, both finders, before = shipped) and a copy of the contact sheet as
  `evidence/n33/foes/item3/b4_contact.png`. Commit ONLY these two evidence files (staged by path; budget
  ~12 min for the pre-commit hook; commit by 50 minutes in even if only one column passed).
- One line per image to `steam/ai-provenance/2026-11.jsonl`? NO: that file is shared; list the
  provenance rows in your report and the director appends them.

Image cap for this call: **14**. A column that misses after 6 images stays shipped: say so and move on.

## Repo law (short)

Stage per path, never `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, never push.
Commit with a pathspec: `git commit -m "..." -- <paths>` (another builder may have files staged).
Fix lint and format findings in your own edit and go on. No Godot needed (offline PIL/numpy); if you
need one, `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and use the repo tools only.

## Owned files (allowlist)

`C:\Users\kazda\kiro\gtai-art\foes-n33\walk\**`, `evidence/n33/foes/item3/**`. Read-only: everything
else. Forbidden: everything under `project/`, `JOURNAL.md`, `REPORT.md`, `docs/decisions.md`, other
lanes' worktrees. Any other path: stop and report a NEED.

## End

Report: images used and each one's verdict, per column slide (both finders) shipped -> candidate,
registration numbers, candidate path + sha256, commits, the provenance rows, what failed and why. END.
