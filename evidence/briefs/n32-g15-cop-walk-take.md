# n32-g15 (ground lane, item 4 cops): wave 1 cops walking toward the camera, main | HEAD, in play

Builder in `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Read `AGENTS.md`. `date +%H:%M` at start. **Hard stop: report and END at 06:14 local** (the lane gate starts at 06:15 and needs the Godot). No product commits; evidence md commit only (inert path, fast).

## Why
`g09d` shipped the p70 patrol walk's S and N columns with a forward step (glide share 0.25, contact on the stance point). The owner wants to see cops walking toward the camera no longer gliding. The take is real play: gauntlet `--pick-view`, wheel controls, bot, 32 px/m, tilt 70, before beside after at the same seed and ticks.

## Facts
- Tool: `node tools/ground/play_take.mjs --rev=<commit> --seed=<n> --ticks=<n> --from=<n> --out=<dir> [--ppm=32|64]`, then `--side=<dirA>,<dirB> --out=<file.mp4>`. It renders from a snapshot of the commit, holds `build/n31-godot.lock` (if a lock exists, it waits: do not delete a lock that is not yours). `tools/ground/take_crops.py --a --b --from --count --out --box=x,y,size --scale` cuts same-tick crops from two takes.
- n31 (`evidence/n31-ground/item2_take.md`): seed 7 wave 1 = patrol cops only; they walk in from the right from about tick 280 (that is the SIDE column, E/W, unchanged). Cops walk toward or away from the camera (S/N columns) once they close on Rivet and when they turn to cover: find a window where at least one cop moves mostly vertically on screen for >= 1 s.
- before = `71ef7a745` (main), after = `HEAD` (resolve it with `git rev-parse HEAD` at start and use the hash on both commands and in the md).

## The job (one Godot at a time; `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ground` before every run)
1. HEAD take seed 7, `--from=0 --ticks=1500` (25 s) at 32 px/m into `build/n32/g15/head32`. Look at its stills / sample frames (`ffmpeg -ss`) every 2 s and find a cop walking S or N. If seed 7 shows none by tick 1500, try seed 3 once (same length). Note the tick window.
2. main take, same seed/from/ticks, into `build/n32/g15/main32`. `--side` into `build/n32/g15/cops_w1_side.mp4` (check 15-40 s with `ffprobe`).
3. Crops: `take_crops.py` on the window, box around the vertically walking cop, scale 4, into `build/n32/g15/crops/`. LOOK at 4 pairs yourself (Read the png): is the HEAD boot on the floor beside its contact shadow, does it step instead of skate? Measure one stance on HEAD and main in the delivered frames (boot bottom-row x/y per tick in the crop, the tool's measure.json if it applies): boot slide px at 32 px/m.
4. If time remains before 06:05: a 64 px/m HEAD and main take of the same window only (`--ppm=64 --from=<window start - 60> --ticks=<window + 120>`), one pair still. Otherwise skip and say so.
5. Copy `cops_w1_side.mp4` + 2 best crop pairs (+ the 64 still if made) to `C:\Users\kazda\kiro\gtai-masters\n32\ground\item4\` (create it). Do NOT edit frames.json (the director does).
6. Write `evidence/n32-ground/g15_cop_take.md` (commits, seed, window, what you saw per pair in one line, the slide numbers, file list) and commit it alone: `git commit -m "n32 ground g15: wave 1 cop walk take main | HEAD" -- evidence/n32-ground/g15_cop_take.md`.
7. Report: the window, the slide main | HEAD, your honest one-line read of the look (does a cop walking toward the camera step or glide; any boot off the floor), files. END by 06:14 even if step 4 is skipped; never leave a Godot running.

## Repo law
Commit ONLY with a pathspec. No `git add -A/./-u`, stash, amend, rebase, `reset --hard`, `commit -a`. No product file edits. Windows (if any) `--position 0,1440`. Delete any `project/override.cfg` a run leaves (the tool restores it itself). Allowlist: `build/n32/g15/**`, `evidence/n32-ground/g15_*`, `gtai-masters\n32\ground\item4\`.
