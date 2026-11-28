# Brief b42 (foes n33, item 1): the owner's films of the final gauntlet default (six signatures, rocket k=0.65)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 06:40 wall clock (check `date`): report and END; the takes' md committed by 06:35 (take (b)'s section by 06:15).
Order: take (b) the shield wave first, its md section committed, then take (a), then step 4 only if time is left.
Pathspec commits (`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file: `git add -- <path>` only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (one more Godot may run in this tree: never stage its files); free only a PID you started, never kill by name.
No code change in this call (films and evidence only). Windows at `--position 0,1440` (the tool does this).
Raw `.avi` files are deleted after encoding (the disk filled once); check `build/n31/takes/` at the end and delete yours.

## Why

The gauntlet's default now carries six enemy signatures (thug charge, riot wall, SWAT pair, gunner plant, contractor
shift, shield screen `7b9285e7f`) and the rocket's damage at k=0.65 (`e8498b132`). The owner judges by real play; the
existing owner film `flip_play_wave7_side.mp4` is from before the shield and rocket changes. He needs: what a rocket wave
and a shield wave now feel like, main beside HEAD at the same seed and wave.

## Do

1. Read `tools/gauntlet/play_takes.mjs`'s header. Record the HEAD sha at launch (`git rev-parse --short HEAD`) and use it as
   `rev:<sha>` for the right side (never `HEAD` or `live`: another builder may commit meanwhile).
2. Pick seed and waves from tracks: `evidence/n33/foes/item1/flip/on6/runs/*.result.json` (six-signature runs) list per
   wave the kinds and how far each seed got. You need (a) a wave 3-5 with >= 1 rocket trooper on both sides and (b) a wave
   >= 8 with >= 1 shield robot and a ranged ally (contractor/gunner) on both sides (seed 3 wave 9 was the shield round-2
   take seed). The base side's kinds come from the same wave table (wave composition does not change); check the base
   reaches that wave on that seed from `evidence/n33/foes/item1/base/**` runs or by the scout.
3. Take (a): `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<w> --seconds=30 --ppm=32 --left=rev:e4927ff3c
   --right=rev:<sha> --name=final_rocket_wave<w> --out=C:/Users/kazda/kiro/gtai-masters/n33/foes`.
   Take (b): same with the shield wave, `--name=final_shield_wave<w>`. One retry at most per take.
   `ffprobe` each `_side.mp4`: 1920x1080, 60 fps, 15-40 s.
4. A 64 px/m still: take (b) again at `--ppm=64 --seconds=15 --name=final_shield64_wave<w>` only if time allows (after the
   md is committed); otherwise extract one frame of (b) where the shield stands in front of an ally and write it as
   `final_shield_wave<w>_still.png` (state honestly that it is 32 px/m).
5. READ the takes yourself: 8 frames across each `_side.mp4` (one per ~3.5 s) into a contact sheet
   `evidence/n33/foes/item1/final/take_frames_{rocket,shield}.jpg`. Per side say what you see: where the rocket troopers
   stand and whether a rocket lands on Rivet; whether the shield stands between Rivet and a shooter; the riot rank; a
   SWAT runner; gunners planted. Never describe what you did not see; if a kind is off screen, say so.
6. `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json`: put `final_shield_wave<w>_side.mp4` FIRST and
   `final_rocket_wave<w>_side.mp4` second (title "Gauntlet wave <w>, final default: main | HEAD", ppm 32, before "left half",
   note = seed, the wave start ticks per side, one sentence of what a player sees). Drop rows so it holds at most 15:
   drop `flip_play_wave7_side.mp4` (superseded) and the weakest other row (`round2/sig_wall_riot_side.mp4`'s row is a
   candidate only if `sig_wall_riot_side.mp4` is not referenced elsewhere; otherwise `cop_sn_walk64.mp4`). Delete only files
   no row references and that you are dropping.
7. Write `evidence/n33/foes/item1/final/takes.md`: seeds, waves, start ticks per side, ffprobe lines, mean foes alive /
   fired per second per side (from the summaries in `evidence/n31/foes/takes/`), the frames read per side, and one honest
   sentence each on what a player feels differently. Commit it with the contact sheets and the take summaries.

## Owned files

`evidence/n33/foes/item1/final/**`, `evidence/n31/foes/takes/final_*`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/final_*`
+ `frames.json` + the files of the rows you drop, `build/**`. Forbidden: everything else (code, data, `docs/decisions.md`,
JOURNAL, REPORT, other worktrees). Any other path: stop and report a NEED.

## End

Report: commits, seed/waves/ticks, files with ffprobe lines, what you saw per side, what you could not do. END.
