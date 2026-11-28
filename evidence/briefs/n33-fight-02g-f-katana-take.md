# n33 fight 02g-f: the katana take in play, before | after (films only, no code)

You are a builder in the RTAI game repo (Godot 4.7). Read `AGENTS.md`. **Unattended: never ask, decide and go on.**
This is the freeze: **no product code, no commits to product files.** You make films and one evidence note.
**Wall clock (`date`): END by 09:00** (report and END; your session dies at 09:07: write `build/n33/02g-f/state.md` after each step so the next call can continue). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
ONE Godot at a time, only through the repo tools (runGodot). The lane's final gate runs beside you (its own Godot): that is
expected, a `mem-budget: waiting` line is the machine being full, not a hang (wait, note the minutes).

Worktree: `C:/Users/kazda/kiro/gtai-wt/n33f-04e-before` ONLY (it has native DLLs and an import cache). It is on branch
`n33-fight-02g` (clean). Use **detached** checkouts there: `git switch --detach <rev>`, then
`"$GODOT_BIN" --headless --path project --import` before each arm. Never touch another worktree.

## What the take shows
Two changes to the katana in one take, labelled honestly:
- 02g / 02g-e: the drawn blade and crescent now reach as far as the hit in every facing (drawn reach 8/8 facings within
  2.43..2.97 m, was 2/8).
- 04h-b: after the last cut, the blade goes back to guard by +7 ticks instead of being held out (19 -> 6 ticks held).
Before = `bf0d3acd9` (neither). After = `n33-fight` head (`git -C C:/Users/kazda/kiro/gtai-wt/n23-street rev-parse n33-fight`
at the time you start; read it, do not touch that tree).

## Do
1. Arm "before": detach at `bf0d3acd9`, import, then
   `node tools/fight_n33/gauntlet_take.mjs --seed=15 --blade-primary --frames=2400 --from=1440 --ppm=32 --label=before --scratch=<abs build/n33/02g-f/before> --out=<abs build/n33/02g-f/before.mp4>`
   (seed 15 blade primary is the katana take used in `evidence/n33-fight/04-moves/04d.md`: swings at film t 4-7 s; if the
   tool rejects a flag at that rev, read its parseArgs and adapt; same seed, frames and from in both arms).
2. Arm "after": detach at the head, import, same command with `--label=after`, out `after.mp4`.
3. Side by side 1920x1080 60 fps: centre 960x1080 crop of each 1920x1080 frame (the camera follows Rivet; native pixels),
   before left | after right, a thin label strip. 15-30 s. `ffprobe` it. Out:
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/02-reach/katana_reach_guard_32_before_after.mp4`. Delete raw .avi/.ogv.
4. 64 px/m: the same two arms with `--ppm=64 --frames=1800 --from=1440` (or a still pair at one matching swing frame if time is
   short): `.../02-reach/katana_reach_64_before_after.png` (or `.mp4`).
5. **Read the frames**: a contact sheet of 3 swings (wind-up, cut, +7, +15 ticks) per arm, `.../02-reach/katana_sheet.jpg`;
   look at it. Write what you see per swing (blade tip on or past the cop? held out or back to guard?) and one honest sentence:
   what a player now feels differently.
6. Write `C:/Users/kazda/kiro/gtai-masters/n33/fight/02-reach/frames.json` (best first: `file`, `title`, `ppm`, `before`, `note`).
7. Finally `git switch n33-fight-02g` in that worktree (leave it as you found it).

Owned: `build/n33/02g-f/**` in that worktree, `C:/Users/kazda/kiro/gtai-masters/n33/fight/02-reach/**`. Anything else: NEED in
your report. No mutate, no commits.

## Report: both revs, the ffprobe lines, per-swing reads, the sentence, what you could not do. END.
