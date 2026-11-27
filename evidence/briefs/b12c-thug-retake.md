# Brief b12c (foes n33, item 1): the thug charge take, re-made so the circling is visible

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Hard stop 40 minutes after
launch: report and END; commit by 30 minutes in (pathspec commit `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`, never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of
yours at a time (Astra holds the lane's other slot). Fix lint and format findings in your own edit and go on.

## Why

The thug signature (`--foe-sig=robot_thug`, `project/features/combat/squad/foe_sig_charge.gd`) is accepted on
numbers (`evidence/n33/foes/item1/sig_charge/sig_charge.md`, round 2: hold 9 -> 2 %, close+side 86 %, dist p50
6.3 -> 4.3 m): a thug without the attack token no longer stands at claw range; it circles Rivet at the claw ring and
re-closes. The first take (`gtai-masters/n33/foes/sig_charge_thug_side.mp4`, seed 5 wave 8) does NOT show it: wave 8
is a cop crowd, the thugs are lost in it. Director's rule (decision 16:53): a kind's take is a gauntlet wave where
that kind is the majority, or at least 3 of it with at most 3 others, followed with `--follow=robot_thug`.

## Do

1. **Pick the wave (no Godot):** from `evidence/n33/foes/item1/sig_charge/on2b/runs/*.json` (or `on2`, whichever
   holds round 2; and the none arm `evidence/n33/foes/item1/sig_charge/none/runs/`), find a seed + wave where both
   arms reach the wave and it has >= 3 thugs and <= 3 others (read how the run JSON lists spawns per wave; if no
   such wave exists in waves 6-10, take the wave with the highest thug share and say so). Director's amended rule
   (19:03): no gauntlet wave is majority thug (max 4 of 12), so take the highest-thug-share wave both arms reach.
   Prefer an early window (the first 20 s of the wave) and Rivet not in a crowd. Write the pick and why.
   Since `dfe90e885` the thug card draws its claw tell (draw-back -> lock -> thrust -> recovery) in play on both arms:
   note in the per-frame notes when a wind-up is visible.
2. **The take:** `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --follow=robot_thug
   --left=flags:--foe-sig=none --right=flags:--foe-sig=robot_thug --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
   --name=sig_charge_thug2` (read the tool's header first; 32 px/m, tilt 70, 1080p60 are its defaults: check).
   `ffprobe` the side mp4 (15-40 s, 1920x1080 or 3840x1080 side by side: say which, 60 fps).
3. **Look:** pull 4 frames (`ffmpeg -ss <t> -i ... -frames:v 1 build/n33/b12c/t<t>.png`) where a thug is within
   ~4 m of Rivet and Read each png yourself. Per frame: what each side's nearest thug does (stands / circles /
   strikes / closes). One honest sentence: what a player sees differently right vs left. If the right side does not
   show circling either, say so and give the tick window where it should be.
4. **The 64 px/m still:** one frame per arm at 64 px/m of a token-less thug at the ring (`--ppm=64`, same seed and
   wave, `--seconds=8`, `--name=sig_charge_thug64`), or say why not.
5. Append to `gtai-masters/n33/foes/frames.json` (keep existing rows; fields `file`, `title`, `ppm`, `before`,
   `note`), replacing the `sig_charge_thug_side.mp4` row with the new one, and DELETE the old
   `sig_charge_thug_{left,right,side}.mp4` only if the new take is better (say so). Write
   `evidence/n33/foes/item1/sig_charge/take2.md` (pick, ffprobe line, per-frame notes, the sentence). Commit it.

## Owned files (allowlist)

`evidence/n33/foes/item1/sig_charge/take2.md`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/**` (your files +
frames.json rows + the old thug take files), `build/**`. Forbidden: every other path (code, data, art,
`docs/decisions.md`, JOURNAL.md, REPORT.md, `project/dev/gauntlet/**`, other worktrees). Untracked
`evidence/n31/foes/takes/sig_charge_thug.json` is an earlier take's side file: leave it. Any other path: stop and
report a NEED. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: the pick, the take paths + ffprobe, per-frame notes, the sentence, the commit, what you could not do. END.
