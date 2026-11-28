# Brief b15e (foes n33, item 1): one SWAT pair take that shows the pair

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 35 minutes after launch: report and END; commit by 30 minutes in (pathspec commit, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (Astra holds the lane's other slot). Astra edits code in this tree: never stage or revert its files.

## Why

SWAT round 3 (`evidence/n33/foes/item1/sig_pair/sig_pair.md`, "Round 3" and "Round 3 take") made the mover really run on
its partner's shot (1898 run-pair moments over 10 seeds). Three takes have not shown it: take 3 (seed 9 wave 5) was covered
by Tonnage's teal stomp. What the owner must see: one SWAT stands and fires while its partner sprints round Rivet's side.

## Do

1. From `evidence/n33/foes/item1/sig_pair/moments3/runs/average-*.json` (the >4.0 m/s windows with partner releases) and
   the `on3/runs/average-*.tracks.json`, pick the 3 longest run-pair windows in waves where Tonnage is NOT active in that
   window (no Tonnage stomp: find the ghost/form field in the tracks or result; if you cannot tell, prefer waves 3-4,
   before the wave-5 stomp). Say seed, wave, tick window, mover and holder ids.
2. For the best window: `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --ppm=64 --follow=swat
   --left=flags:--foe-sig=none --right=flags:--foe-sig=swat --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
   --name=sig_pair_swat4` with the take starting a second before the window (see how take 3 did it in `take3.json`:
   `--take-tick`). ffprobe. Read 4 frames inside the window on the right side yourself: is the holder standing and
   firing (muzzle or round) while the mover runs (run cell, displacement between frames)? If no, try the second window
   (one retry only).
3. Write a "Round 3 take 4" section in `sig_pair.md`: the window, the frames you read, and one honest sentence on what a
   player sees right vs left. If it shows the pair, put its `frames.json` row first among the SWAT rows; if not, delete
   its files and say so. Delete raw avis. Commit `sig_pair.md` (+ any frames jpg you made).

## Owned files

`evidence/n33/foes/item1/sig_pair/**` (your section and files), `C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_pair_swat4*`
+ its frames.json row, `build/**`. Forbidden: everything else (code, data, `docs/decisions.md`, JOURNAL, REPORT, other
worktrees). No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: the windows, the take + ffprobe, per-frame reading, the sentence, the frames.json change, commit, what you could
not do. END.

## Addendum (22:30, launch)

Launched 22:30: **hard stop 23:02** (report and END), commit by 22:58. The lane's gate starts at 23:03 and needs your
Godot slot: be out of Godot by 23:00. **Never `taskkill /IM`, never `Stop-Process -Name`: free only the PID you started.**
Fix lint and format findings in your own edit and go on. Mutate: none in this call.
