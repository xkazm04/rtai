# n32-g14 (ground lane, item 4 Rivet play take): an armed Rivet running in the gauntlet, before | after the bob rows

Builder in `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Note the time. **Commit by 05:15 local; hard stop: report and END at 05:24 local.** Never end uncommitted; never end with a commit in the pre-commit hook (if it is 05:12 and you have not committed, commit what you have).

## Why
Owner: walks that plant. `f09b42d73` (read `evidence/n32-ground/g12_bob.md`) added the missing `rivet_bob.json` rows for 13 armed p70 run/walk sheets: delivered sprint helmet travel worst row 19 -> 3 px at 32 px/m (lab probe). This call films it the way the owner plays: the gauntlet, `--pick-view`, wheel controls, a bot, Rivet holding one of the 13 weapons (assault_rifle, chainsaw, electro_baton, electro_gun, gloria, hand_cannon, homing_shard, machine_pistol, mini_nuke, molotov, plasma_sword, ray_gun, rocket_launcher) and running.

## The job
1. Find a seed/window (cheap first): read `tools/ground/play_take.mjs` + `play_take_lib.mjs` (flags `--rev --seed --ticks --from --ppm --side --bot`, what `take.json` records) and how the gauntlet bot picks a weapon between waves (`project/features/gauntlet/bot/bot_arsenal.gd`, `bot_carry_pick.gd`). If the bot's pick is seeded, find (by reading, or one headless run that logs the held weapon per tick if an existing flag/probe gives it) a seed where Rivet holds one of the 13 within the first ~3 waves. Do NOT add a launch flag or change product code.
2. Takes, 32 px/m: left `--rev=d772bcb6b` (before the rows; `f09b42d73^`), right `--rev=f09b42d73`, same seed, `--from`/`--ticks` covering 15-40 s with the armed Rivet running; out `build/n32/g14/before`, `build/n32/g14/after`, side film `build/n32/g14/rivet_armed_side.mp4`; `ffprobe` duration (15-40 s). The sim is identical between the arms (draw-only change): if positions differ, stop and report.
3. A 64 px/m pair (`--ppm=64`, a short window, 300-600 ticks) of the same moment, or 2x crops of the 32 px/m frames called crops (`tools/ground/take_crops.py`).
4. LOOK at frames yourself: 3 stills from the side film where the armed Rivet runs; describe in one sentence per arm what his body does (bob up and down or steady). Measure if you can: helmet top y over one stride in both arms on the 64 px/m frames (px, halve for 32).
5. Copy film + stills to `C:\Users\kazda\kiro\gtai-masters\n32\ground\item4\`, append entries to `C:\Users\kazda\kiro\gtai-masters\n32\ground\frames.json` (read it right before writing, keep every entry, another builder may append too; fields `file`, `title`, `ppm`, `before`, `note`; this play film first among item4 entries).
6. Write `evidence/n32-ground/g14_rivet_take.md` (commands, seed, window, weapon, durations, look notes, one sentence "what a player now feels differently") and commit ONLY it with a pathspec: `git commit -m "n32 ground g14: armed Rivet gauntlet take before | after the bob rows" -- evidence/n32-ground/g14_rivet_take.md`.
7. Report: commit, film path + duration, weapon/seed, look notes, the sentence, what you could not do. END.

## Repo law (binding)
- Before EVERY Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ground`. Lane lock `build/n31-godot.lock`: the take tools take it; another builder (g09b) shares the lane Godot and the git index tonight; wait for the lock, **never delete a lock that is not yours, never `rm` the lock after a failed create**. Godot only through repo tools; windows `--position 0,1440`.
- The index is shared: commit ONLY with a pathspec (`git commit -m ... -- <paths>`), never plain `git commit`, never unstage others' files. No `git add -A/./-u`, stash, amend, rebase, `reset --hard`, `commit -a`. Never skip the hook.
- Allowlist (write): `build/n32/g14/**`, `evidence/n32-ground/g14_*`, masters `item4` + `frames.json`. No product code, no `docs/decisions.md`. Any other path: stop, report a NEED.
