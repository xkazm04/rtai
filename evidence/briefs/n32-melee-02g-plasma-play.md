# n32 melee 02g: the plasma sword's wide sweep in real play (take off|on + DPS over 20 seeds)

Hard stop: report and END **35 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 28 (pre-commit hook ~10 min; never end with a commit in the hook). Evidence only: no product file.
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.
You are the lane's only Godot user while you run (the director may queue one `round_clips` behind the lane lock:
the tools wait for it by themselves).

## Where it stands
Under `--plasma-wide` (off by default, `MeleeHit.default_plasma_wide`) the plasma blade itself sweeps +-101 deg about
the aim and hits [-101, 101] (05f56748e, 02f's glow/grip on top: read `git log --oneline -8`). Group of 4 in front:
4.0 hits/swing on vs 2.0 off. Not yet seen: real play, and what it does to single-target DPS.
Before (02a, `evidence/n32-melee/02-plasma/before.md`): play_baseline 20 seeds waves 4, plasma_sword, kills/swing
1.207 sd 0.146.

## Deliver, in this order
1. The play take (first, it is what the owner judges): `node tools/melee/play_take.mjs --label=before
   --weapons=plasma_sword --seed=7 --frames=1500 --ppm=32 --game-flags=--melee-sweep --tag=02g
   --out=C:/Users/kazda/kiro/gtai-masters/n32/melee/02-plasma` then the same with `--label=after
   --game-flags=--melee-sweep,--plasma-wide`. Read `tools/melee/play_take.mjs` first for the exact output names.
   Then one side-by-side `play_plasma_side.mp4` (ffmpeg hstack, before left, after right, each scaled to 960 wide,
   with a 1-line drawtext label "main" / "n32 wide sweep" if ffmpeg's drawtext works, else none). `ffprobe` every
   file: 15-40 s, 1080p (side: 1920x540 or as hstack gives). Pull 3 frames where the bot swings into a group
   (side by side) to `evidence/n32-melee/02-plasma/g/` and READ them yourself: does the after visibly sweep wider
   in play? Say what you see in one sentence per frame. Check the wave is wave 1 (the bot starts there).
2. DPS: `node tools/melee/play_baseline.mjs --label=wide --seeds=20 --waves=4 --weapons=plasma_sword --sweep
   --plasma-wide --out=evidence/n32-melee/02-plasma/baseline-wide` (background it with an out file; read the tool for
   how long one seed takes; if 20 seeds will not finish by minute 26, run as many as fit and say n). Report kills/swing
   mean and sd against 1.207 sd 0.146, the delta in %, and whether it is inside +-15 %. Also time-to-clear or damage
   per second if the tool reports it.
3. `C:/Users/kazda/kiro/gtai-masters/n32/melee/frames.json`: ADD entries (keep the existing ones; same schema
   `{file,title,ppm,before,note}`), the side-by-side first among the plasma entries.
4. `evidence/n32-melee/02-plasma/play.md`: the commands, the files, durations, the numbers, your frame reads.
   Commit it and the PNGs and the baseline output (stage per path, `git commit -m "n32 melee 02g: ..." -- <paths>`).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Tools take the lane lock
  `build/n31/godot.lock` themselves: do not hold it around them. Never remove a live lock; a dead pid > 10 min old
  may be removed. Windowed `--position 0,1440`. Never kill a process you did not start. `mem-budget: waiting` = wait.
- **Allowlist**: `evidence/n32-melee/02-plasma/**`, `build/n32/02-plasma/**`, `build/n31/02g/**`,
  `C:/Users/kazda/kiro/gtai-masters/n32/melee/**` (films, stills, frames.json only). No product file, no tool edit
  (if a tool fails, report the error and the line; do not fix it). Forbidden: `docs/decisions.md`, `JOURNAL.md`,
  `REPORT.md`, other lanes' files.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.

## End with a report
Commit sha, film paths + durations, your frame reads, kills/swing (n, mean, sd, delta %), what is not done. Then END.
