# Brief b36 (foes n33, item 3): the owner's first clip of "cops that walk": gauntlet play, base | HEAD

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 45 minutes after launch: report and END; the take and its section committed by 40 minutes in.
Pathspec commits (`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file: `git add -- <path>` only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (Astra runs one more in this tree: measurement only); free only a PID you started, never kill by name. No code change in
this call (film and evidence only). Windows (if any) at `--position 0,1440`.

## Why

Item 3 redrew the patrol cop's four diagonal walk columns (`3d00d8a09`, `d19e795cc`: delivered-frame boot slide SE 14.7 -> 3.0
px, NE 17.8 -> 3.9 px per stance at 32 px/m; lab films `gtai-masters/n33/foes/cop_diag_walk*`). The owner judges by real
play: the first clip of the item must be the gauntlet (`--pick-view`, average bot, wheel controls, tilt 70), base beside HEAD
at the same seed and ticks, following a patrol cop while it closes on Rivet on a diagonal.

## Do

1. First check that the gauntlet's patrol cop is drawn from the sheet b34b changed (the p70 patrol sheet; b34b says the p55
   street patrol keeps its old sheet): read `project/features/combat/squad/street_patrol_pose.gd` and the card/view code that
   picks the sheet for archetype `patrol_cop` in the gauntlet. One line in your report: which sheet the gauntlet draws. If it
   is NOT the changed one, stop after this step and report (that is a finding, not a failure).
2. Pick the window from tracks, not guesses: the observer / runs under `evidence/n33/foes/item1/**/runs/*.json` (or a short
   probe run) for seeds with patrol cops in waves 1-2; choose seed + wave where a patrol cop walks (not stands) toward Rivet
   on a diagonal heading for >= 2 s and lives >= 6 s.
3. `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<w> --seconds=20 --ppm=64 --follow=patrol_cop --left=rev:e4927ff3c
   --right=rev:9b0ded0b3 --name=cop_diag_play64 --out=C:/Users/kazda/kiro/gtai-masters/n33/foes` (read the tool's header for
   how `--follow` picks the cop and the take tick). Then the same with `--ppm=32 --seconds=20 --name=cop_diag_play32`.
   `ffprobe` each `_side.mp4`: 1920x1080, 60 fps, 15-40 s. One retry at most per take.
4. READ the take yourself: 8 consecutive frames at 15 fps from the 64 px/m `_side.mp4` in a window where the followed cop
   walks diagonally; a crop contact sheet `evidence/n33/foes/item3/play_take_frames.jpg` (left = base, right = HEAD). Say what
   you see on each side: legs alternating with a planted boot vs a still pose sliding; head steady; any pop or size jump
   between drawings. Never describe what you did not see; if the followed cop is off screen, hidden or standing, say so.
5. Put `cop_diag_play32_side.mp4` FIRST in `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json` (title "Gauntlet wave
   <w>: patrol cops closing, base glide | HEAD steps", ppm 32, before "left half", note = one sentence of what a player sees)
   and `cop_diag_play64_side.mp4` second-to-the-lab-film row. frames.json holds 17 rows now: drop the weakest so it holds at
   most 15 (candidates: `sig_pair_swat2_side.mp4` (swat4 supersedes it), `round2/sig_wall_riot_side.mp4`); delete only files
   no row references and that you are dropping; never delete another row's files.
6. Write `evidence/n33/foes/item3/play_take.md`: seed, wave, ticks, the follow, ffprobe lines, the frames read per side, one
   honest sentence on what a player sees differently. Commit it with the contact sheet.

## Owned files

`evidence/n33/foes/item3/play_take*`, `evidence/n31/foes/takes/` (the tool's summaries), `C:/Users/kazda/kiro/gtai-masters/n33/foes/cop_diag_play*`
+ `frames.json`, `build/**`. Forbidden: everything else (code, data, docs/decisions.md, JOURNAL, REPORT, other worktrees,
`evidence/n33/foes/item1/sig_screen/**` which Astra writes now). Any other path: stop and report a NEED.

## End

Report: commits, seed/wave/ticks, which sheet the gauntlet draws, the files with ffprobe lines, what you saw per side, what
you could not do. END.
