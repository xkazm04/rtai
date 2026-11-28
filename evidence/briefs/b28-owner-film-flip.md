# Brief b28 (foes n33, item 1): the owner's first clip: gauntlet play at the flipped default, base | HEAD

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 45 minutes after launch: report and END; the take and its section committed by 40 minutes in.
Pathspec commits (`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file: `git add -- <path>` only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset. Before
every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time; free only a PID you started. No code change in this call (film and evidence only).

## Why

The owner judges by films, and the first clip of an item must be real gauntlet play with the default wheel controls,
before beside after at the same seed. Item 1 ("each kind has its own fight") flipped five signatures on in the gauntlet
(robot thug charge, riot cop shield wall, SWAT pair, robot gunner plant, contractor shift). There is no single clip yet
that shows a mixed wave at the base beside the same wave now.

## Do

1. Pick the window from the existing tracks, not by guessing: read `evidence/n33/foes/item1/flip/on2/runs/*.json` (and the
   base runs under `evidence/n33/foes/item1/base/runs/`) and choose a seed and a wave (3..7) whose spawn holds at least
   three of the five flipped kinds and where both arms live through the wave (say which kinds, how many of each).
2. `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<w> --seconds=30 --ppm=32 --left=rev:e4927ff3c --right=HEAD
   --name=flip_play_wave<w> --out=C:/Users/kazda/kiro/gtai-masters/n33/foes` (average bot, `--pick-view`, wheel, tilt 70:
   the tool's defaults; read its header). `ffprobe` each mp4: 1080p, 60 fps, 30 s.
3. Look at the take yourself: extract 6 frames from `_side.mp4` at even times (ffmpeg, one contact sheet
   `evidence/n33/foes/item1/flip/play_take_frames.jpg`) and READ it: in the right half, name what you can see of each
   signature (a thug running straight in, riot cops in a line, a SWAT runner out to the side, a gunner standing with its
   aim line, a contractor crossing to a new spot) with the time; in the left half, the same window at base. Write what you
   could NOT see too. Never describe what you did not see.
4. A 64 px/m still: the clearest moment of the right side, same tool with `--ppm=64` and a 15 s take if the tool cannot
   write a still, or one frame from it, to `gtai-masters/n33/foes/flip_play_64.png`; its `frames.json` row.
5. Make the take's row FIRST in `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json` (title "Gauntlet wave <w>: base
   | five signatures on", ppm 32, before "left half", note one sentence of what a player sees differently), keep 8-15
   rows (drop the weakest scratch rows only if over 15; never delete a file another row references).
6. Append "Owner take" to `evidence/n33/foes/item1/flip/flip.md` (seed, wave, kinds, ticks, the per-signature sightings
   with times, what is not visible), commit.

## Owned files

`evidence/n33/foes/item1/flip/play_take*`, `evidence/n33/foes/item1/flip/flip.md` (append), `evidence/n31/foes/takes/`
(the tool's summaries), `C:/Users/kazda/kiro/gtai-masters/n33/foes/flip_play*` + `frames.json`, `build/**`. Forbidden:
everything else (code, data, docs/decisions.md, JOURNAL, REPORT, other worktrees). Any other path: stop and report a NEED.

## End

Report: commits, seed/wave/kinds, the files with ffprobe lines, what you saw per signature (with times) and what you did
not, what you could not do. END.

## Launch note

Astra may be editing `project/dev/foes_n31/play_take.gd` and `project/dev/foes_n33/**` in this tree while you film (b10d2).
So run the right side from a snapshot: `--right=rev:<the sha of the last b23c commit>` (I give it at launch), never `HEAD`
from the live tree.
