# Brief b22b (foes n33, item 1): the rocket still signature, measured where Rivet stands

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 50 minutes after launch: report and END; commit each part as it lands (pathspec commits,
message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (Astra holds the lane's other slot). Astra edits code in this tree: never stage or revert its files. No code change in
this call (measurement and film only).

## Why

Round 1 (`evidence/n33/foes/item1/sig_still/sig_still.md`, `fb7420cf8`): a trooper gives a Rivet that has stood still for
0.4 s a 0.35 s tell instead of 0.8 s. The average bot stood still for only 14 of 140 releases, so both arms read 7/14: the
sample cannot see the signature. Players do stand (aiming, guarding, reading the pick cards). Measure where Rivet stands.

## Do

1. Find out whether `tools/gauntlet/kinds.mjs` can run the `--stalk` pilot (`project/dev/foes_n31/stalk_pilot.gd`: walks to
   6 m of a target, holds 4 s, rushes, walks away) and the `novice` profile (read its header and `play_takes.mjs`). If the
   stalk pilot is not reachable from kinds.mjs, use the novice profile only and say so; do not edit tools beyond a flag
   pass-through (if that is needed, it is `tools/gauntlet/kinds.mjs` only, a few lines, with its test if one exists).
2. Re-use round 1's release observer (read how b22 recorded `pit.rivet_vel` at launch: `sig_still.md` "Measurement and
   checks" and the files under `sig_still/`). Run both arms (`--foe-sig=none`, `--foe-sig=rocket_trooper`), 10 seeds,
   waves 10, for each available Rivet: stalk (target the nearest rocket_trooper if the pilot can be pointed; else as it
   is) and novice. Bars: still releases >= 40 per arm (else say the sample is too small); still-Rivet hit rate x1.5 or
   more; moving within +-20 %; the rail on the novice arm (paired diff + sd, report only).
3. Append "round 2 (standing Rivet)" to `sig_still.md` with PASS/MISS and one honest sentence: what a player who stops in
   front of a trooper feels.
4. Take, only if the still bar passes: `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --stalk
   --follow=rocket_trooper --left=flags:--foe-sig=none --right=flags:--foe-sig=rocket_trooper
   --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_still_rocket`, the window where Rivet holds near a trooper
   that kneels; ffprobe; Read 4 frames yourself (kneel + aim line + rocket, left later than right); one `frames.json` row.
   Delete raw avis.

## Owned files

`evidence/n33/foes/item1/sig_still/**`, `tools/gauntlet/kinds.mjs` (a pass-through only, if needed),
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_still_*` + its frames.json row, `build/**`. Forbidden: everything else.
No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: which pilots ran, the round 2 table, the sentence, take + frames, commits, what you could not do. END.
