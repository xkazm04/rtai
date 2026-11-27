# n32 ghost call 10d: re-film the close Kerf relocks after 10c (evidence only)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`, HEAD >= 882c2708a, holds 10c's
MIN_STREAK_M 0.8 at 2923b7ad9). Launch 05:05. Part 1 committed by 05:40, hard stop 05:55 (report and END).
Never end uncommitted. NO product edits (no project/, no docs/, no tools/ changes).

Why: call 10b (`evidence/n32/ghost/10b-report.md`, table `evidence/n32/ghost/10-jump-readable.md`)
read 6/8 relocks; s42 was "partly" (both cops within 1 m of Rivet, the redirect streak a stub under the
brackets) and s08 was "partly" only because the crop cut the new target off. Call 10c made every streak
at least 0.8 m long. This call shows whether s42 now reads, and re-crops s08.

## Part 1 (s42 + s29a re-film at HEAD, this worktree, no temp worktree)
- 10b's recipe is in `build/n32/s10/film.sh`, `filmall.sh`, `wins.txt`, `proc.mjs`, `proc1080.mjs`
  (read them). Windows: s42 = seed 42, death 1596, cut 1609; s29a = seed 29, death 964, cut 973.
  Scene `res://dev/ghost_n32/kerf_take.tscn` with entry args
  `--seed=<s> --bot=average --pick=greedy --controls=wheel --waves=3 --pick-view --form=kerf --fit=relaxed --from=<death-90> --deploys=<out>.json`,
  1920x1080, `--fixed-fps 60`, `--write-movie <abs>.avi`, `--quit-after <cut+60-from>`, d3d12, windowed `--position 0,1440`.
- 10b launched Godot raw (`"$G" ...`). That breaks the run rule: launch through `runGodot`, i.e.
  `node tools/dev/run.mjs` (see its usage in `AGENTS.md`; engine args after `--` verbatim if the
  runner needs that) or a small node script under `build/n32/s10d/` that imports `runGodot` from
  `tools/lib/godot.mjs`. Check with `--dry-run` first. Output to `build/n32/s10d/film/`.
- Same tick check: the json's row at the cut tick must say relocked (as 10b's proc.mjs checks). If the
  run diverged from 10b (no row at the cut tick), say so and use the nearest relock row of the same seed.
- Crop sheets the way 10b made `evidence/n32/ghost/10-sheets/<tag>-crop-sheet.png` (crop around Rivet,
  scaled up; same frame offsets): write `evidence/n32/ghost/10d-sheets/s42-crop-sheet.png`,
  `s29a-crop-sheet.png`. READ both sheets with the image reader and judge: can a viewer point at the
  jump (old body -> arrow -> brackets on the new body) from the frames alone? yes / partly / no.
- Add a "10d (after 10c)" column for s42 and s29a to `evidence/n32/ghost/10-jump-readable.md` (append a
  short section; do not rewrite 10b's table).
- Commit per path: `git commit -m "n32 ghost 10d: ..." -- <paths>`.

## Part 2 (s08 re-crop, ffmpeg only, no Godot)
- `build/n32/s10/film/s08.avi` is still valid (10c only changes pairs under ~1 m; s08 is a wall break
  with a far target). Re-crop it so the new target is inside the frame (wider crop, or centred between
  Rivet and the new target): `evidence/n32/ghost/10d-sheets/s08-crop-sheet.png`; read it; add to the table.

## Part 3 (master, if Part 1 is in by 05:40)
- One 1920x1080 clip, 15-25 s, s42 then s29a at HEAD (half-speed around the jump like proc1080.mjs), to
  `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k2-kerf-relock-close-10d-32ppm.mp4`; check with ffprobe;
  add ONE entry at the front of that folder's `frames.json` (`file,title,ppm:32,before,note`), keep it valid JSON.

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock`: exclusive create "10d <pid>" around each Godot run, poll 20 s
while another tag holds it, delete yours after, never delete a lock not yours. One Godot at a time.
A `mem-budget: waiting` line means the machine is full: wait, note the minutes.
Allowlist: `evidence/n32/ghost/10d-*`, `evidence/n32/ghost/10d-sheets/**`,
`evidence/n32/ghost/10-jump-readable.md` (append), `build/n32/s10d/**` (scratch, not committed),
the masters file + frames.json above. Any other path: stop, NEED in the report. Other lanes' worktrees
(n23-controls, n23-prologue, n23-street) are forbidden. Message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify (the hook can take ~12 min on this machine; evidence-only commits are quick).
Report `evidence/n32/ghost/10d-report.md` (commits, commands, the readable verdicts, what you could not
do), commit, END.
