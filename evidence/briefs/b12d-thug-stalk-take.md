# Brief b12d (foes n33, item 1): the thug circling on film, with a Rivet that does not kill

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 30 minutes after launch: report and END; commit by 25 minutes in (pathspec commit, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time.

## Why

b12c (`evidence/n33/foes/item1/sig_charge/take2.md`, seed 3 wave 7) found the thug circling unreadable in normal play: the
bot kills a thug within ~1.5 s of contact, so a token-less thug barely lives at the ring. The behaviour exists in the numbers
(hold 9 -> 2 %, close+side 86 %). To show it, use the scripted stalk pilot that never presses a button
(`project/dev/foes_n31/stalk_pilot.gd`: walks to 6 m, holds 4 s, rushes to 2 m, walks away to 12 m, repeats).

## Do

1. `node tools/gauntlet/play_takes.mjs --seed=3 --wave=7 --seconds=20 --stalk --follow=robot_thug
   --left=flags:--foe-sig=none --right=flags:--foe-sig=robot_thug --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
   --name=sig_charge_thug_stalk` (read the header: `--stalk` must reach both sides). ffprobe it. If Rivet dies before
   ~12 s on either side, try seed 5 wave 9, or an earlier wave with >= 2 thugs (pick from `evidence/n33/foes/item1/sig_charge/on2b/runs/*.result.json`).
2. Read 5 frames yourself across seconds 2-14 where the followed thug is within 4 m of Rivet. Per frame and side: does the
   thug stand, circle (moved sideways round Rivet since the previous frame), strike, or close. Count over the 5 frames.
   One honest sentence: what a player standing near thugs sees differently right vs left.
3. The same at `--ppm=64 --seconds=15 --name=sig_charge_thug_stalk64`; one still per side at a frame where a thug is at
   the ring.
4. Append a "take 3 (stalk)" section to `evidence/n33/foes/item1/sig_charge/take2.md`. In
   `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json`: if the stalk take shows the circling, put its row first among
   the thug rows and DELETE the rows and files of `sig_charge_thug2_*` and `sig_charge_thug64_*` (b12c's, not better than
   take 1); otherwise delete only the stalk files. Commit the md.

## Owned files

`evidence/n33/foes/item1/sig_charge/take2.md`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_charge_thug*` + their
frames.json rows, `build/**`. Forbidden: everything else (code, data, `docs/decisions.md`, JOURNAL, REPORT, other
worktrees; Astra and another builder edit files in this tree: never stage or revert theirs). No stash, amend, rebase,
`add -A/./-u`, reset, push.

## End

Report: take paths + ffprobe, per-frame counts, the sentence, frames.json changes, commit, what you could not do. END.
