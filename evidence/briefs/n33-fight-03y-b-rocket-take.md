# n33 fight 03y-c: the rocket take in play, before | after (films only, no code, no commits)

You are a builder in the RTAI game repo (Godot 4.7). Read `AGENTS.md`. **Unattended: never ask, decide and go on.**
Freeze: **no product code, no commits.** **Wall clock (`date`): END by 09:00** (your session dies at 09:07); write
`build/n33/03y-c/state.md` after each step. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time,
only through the repo tools. The lane's final gate runs beside you: a `mem-budget: waiting` line means the machine is full; wait.

Worktree: `C:/Users/kazda/kiro/gtai-wt/n33f-04c` ONLY (has DLLs and an import cache; branch `n33-fight-04c`, already merged).
Use detached checkouts: `git switch --detach <rev>`, then `"$GODOT_BIN" --headless --path project --import` before each arm.
At the end `git switch n33-fight-04c`.

The change: 03y-a (`d6cd5ddd7`) draws the rocket blast core small and the victim over the smoke, so you see the man the
rocket hits being thrown, where before a big paper star covered him for about 9 ticks. Before = `0529838f8`, after = `d6cd5ddd7`
(only view code differs, so the two takes are the same fight tick for tick).

1. Each arm: `node tools/fight_n33/gauntlet_take.mjs --gun=rocket_launcher --seed=1 --frames=1100 --from=300 --ppm=32 --label=<before|after> --scratch=<abs build/n33/03y-c/<arm>> --out=<abs build/n33/03y-c/<arm>.mp4>`
   (read `evidence/n33-fight/04-moves/04c.md` 04c-f for the form that worked; wave 1 clears ~tick 949, cards at ~985).
2. **Align**: pull one frame from each raw take at the same nominal time and compare the bodies/cops. If they differ, find
   the offset (the take tool may start the cut at a different movie frame per arm; 02g-f's was 221 frames) by matching a
   distinctive frame (a body falling, a blast), then trim the earlier arm. Say the offset.
3. Side by side: centre 960x1080 crop of each, before left | after right, white 4 px divider, 1920x1080 60 fps h264 crf 18,
   10-14 s. Out `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/rocket_32_before_after.mp4`. `ffprobe` it.
4. **Read the frames**: find 2 rocket hits; for each, a 2x zoom strip of ticks +0, +2, +4, +6, +9 round the victim, both arms
   -> `.../03-reaction/rocket_32_strip.png`. Look at it. Write per hit: is the victim visible at +2/+6 in each arm? One
   honest sentence: what a player now sees differently.
5. Delete raw .avi/.ogv; leave the raw .mp4 takes in `build/`.

Owned: `build/n33/03y-c/**` in that worktree and the two masters files above. Anything else: NEED in your report.
## Report: revs, offset, ffprobe line, per-hit reads, the sentence, what you could not do. END.
