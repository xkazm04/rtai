# Brief b25b (foes n33, item 1): shield screen round 2 = difficulty and a take you can read

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 45 minutes after launch: report and END; commit each part as it is done (pathspec commits,
message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify` or `core.hooksPath`). Before
every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours
at a time. **Never `taskkill /IM`, never `Stop-Process -Name`: free only a PID you started.** Measurement and film only:
no code or data change.

## Why

Round 1 (`evidence/n33/foes/item1/sig_screen/sig_screen.md`): with `--foe-sig=shield_robot` the shield stands in front
of a ranged ally 67 % of its life (base 39 %), but its own damage per minute halves (77 -> 38) and the take
(`sig_screen_shield_side.mp4`, seed 9 wave 9) is a crowd under Tonnage's teal ghost: nobody can see the screen. Two
questions: (a) does the screen make the late waves harder or easier for a player, and (b) can a player see it.

## Do

1. Difficulty: from round 1's runs (`measurements.json`, the per-seed results it was built from) or new paired runs
   (same `measure.mjs` with the default flip on in both arms if `enemies.json` top-level `signature` is now set; add
   `shield_robot` to the on arm's list), the average bot's damage taken per wave in waves 9-14, paired by seed, mean,
   sd, paired diff, and the waves reached (median, both arms). Bar: paired diff within +15 % of the off arm's mean.
2. Take at 64 px/m: pick a window (from the on-arm tracks / observer) where one shield stands between a gunner or rifle
   kind and Rivet for >= 3 s, <= 6 foes within 12 m, and no Tonnage (teal ghost) in that window (check the bot's form or
   look at a frame first). `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --ppm=64
   --follow=shield_robot --left=flags:--foe-sig=<flip list> --right=flags:--foe-sig=<flip list>+shield_robot
   --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_screen_shield2` (read how round 1 set the take tick).
   ffprobe. Read 4 right-side frames in the window yourself; make `take2_frames.jpg`. One retry at most.
3. Append "Round 2" to `sig_screen.md`: the table, the verdict, the window, the frames read and one honest sentence on
   what a player sees. If the take does not show a shield in front of a shooter, delete its files and its frames.json row.

## Owned files

`evidence/n33/foes/item1/sig_screen/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_screen_shield2*` + its
frames.json row, `build/**`. Forbidden: everything else. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the difficulty table + verdict, the take + ffprobe + frames read, what you could not do. END.
