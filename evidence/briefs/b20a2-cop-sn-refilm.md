# Brief b20a2 (foes n33, item 3): re-film the cop's S/N walk with the cop in frame, read the slide on its boots

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 40 minutes after launch: report and END; commit each part as soon as
its check passes, the code by 15 minutes in (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 12 min a hook). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time (Astra holds the lane's other slot). Films run through `runGodot` (`tools/lib/godot.mjs`), never a raw `$GODOT_BIN`;
window size on the command line, never `project/override.cfg`. Fix lint and format findings in your own edit and go on.

## Why

b20a (`1622f9bee` scene, `42e9765dc` md + films) filmed the patrol cop walking `down` and `up`, but the director pulled the
64 px/m film at t 0.3, 1.5 and 9.5 s: **the cop is not in frame** (static camera; the walk leaves the screen; only a figure
clipped at the top edge). Its slide table (S/N <= 2 px) was read from dot boxes on the last frame, not from boots anyone can
see, and disagrees with n32's probe (5.5 / 5.3 px at 32 px/m, `evidence/n32-ground/g09_walk.md`) without a reconciliation.
Read `evidence/n33/foes/item3/cop_sn_film.md` and `project/dev/cast/cast_foot_film.gd` first; the uncommitted driver
b20a used is `build/n33/film.mjs` (+ `build/n33/soles.py`, `build/n33/meas.py`).

## Do

1. **Camera follows the cop** in `project/dev/cast/cast_foot_film.gd` (a Camera2D or the canvas offset tracks the subject's
   position each frame, so the ground and the sole dots move under it and the cop stays centred), or start/end positions
   that keep the whole walk on screen at the given ppm: your choice, say which. Keep the file under 200 lines.
2. **Commit the driver** b20a left in `build/` as `tools/art/cast_sn_film.mjs` (header comment with its usage; it may call
   the soles script from `tools/art/` if one exists, else commit `soles.py` as `tools/art/cast_sn_soles.py`). Commit 1+2.
3. **Film** S then N, before (a detached temp worktree at `28e13cd43`, as b20a did; delete the worktree after) | after
   (HEAD), at 32 and 64 px/m. Deliver each as ONE 1920x1080 60 fps file (the two takes scaled side by side into
   1920x1080, labelled `before 28e13cd43` / `after HEAD`), 15-40 s: `cop_sn_walk32.mp4`, `cop_sn_walk64.mp4` in
   `C:/Users/kazda/kiro/gtai-masters/n33/foes/` (replace b20a's). `ffprobe` each (size, fps, duration).
4. **Check the frames before any number**: pull frame 0, mid and last of each film and Read each png yourself; the cop's
   whole body must be visible in each half. If not, fix and re-film before step 5.
5. **Slide on the boots** (after arm, 64 px/m, then 32): for 6 stances S and 6 N, crop the planted boot at stance start
   and stance end (the frames where the support boot is on the ground), and measure how far the boot's drawn sole moved on
   screen relative to the ground (the camera moves now: subtract the camera offset, i.e. measure in ground px). Report the
   per-stance px at 64 and divided by 2 for 32, plus the film's own dot spread for the same stances. Then one paragraph
   reconciling with n32's 5.5 px probe (what each one reads: registered sole vs drawn boot). Bar: <= 4 px per stance at
   32 px/m on the drawn boot.
6. Rewrite `evidence/n33/foes/item3/cop_sn_film.md` (keep a short "b20a" section saying why it was replaced), replace the
   two `cop_sn_walk*` rows in `gtai-masters/n33/foes/frames.json` (fields `file`, `title`, `ppm`, `before`, `note`; keep
   all other rows), one sentence on what a player sees differently. Commit.

## Owned files

`project/dev/cast/cast_foot_film.gd` (+ `.tscn` if needed), `tools/art/cast_sn_film.mjs`, `tools/art/cast_sn_soles.py`,
`tools/debt/baseline.json` (only via `node tools/debt/debt.mjs --update --accept-regression="cast_sn_film for n33 foes"`
if the dev_loc ratchet trips), `evidence/n33/foes/item3/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/cop_sn_walk*` +
their frames.json rows, `build/**`. Forbidden: everything else (art sheets, `street_patrol_pose.gd`, `enemies.json`,
`foe_sig*`, `docs/decisions.md`, JOURNAL, REPORT, other worktrees). Astra edits `enemies.json` and `foe_sig_*` in the same
tree: never stage or revert them. Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset,
push.

## End

Report: commits, the camera choice, ffprobe lines, which frames you looked at and what they show, the slide table (drawn
boot vs dots, S/N, 64 and 32), the reconciliation, the sentence, what you could not do. END.
