# n32 ghost call 09: item 1's frame cost in a wave 6 ghost take (bar: <= 1 ms p99)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch and hard stop in the
director's prompt (about 40 min). Commit each part when its check passes; never end uncommitted.

Item 1 (f408609ed) added the signature rows `tonnage_wave` (Tonnage's dump-ring kills, about 13 a
deploy) and `dent_shove` to `project/features/combat/kills/` tables, so those kills now play a
blowback death through `BrutalityHook` instead of the generic fall. The bar: no frame cost above
1 ms p99 in a wave 6 take. Unmeasured so far.

## Measure
1. A dev scene `project/dev/ghost_n32/ghost_cost_take.{gd,tscn}` that extends
   `res://dev/ghost_n31/ghost_n31_take.gd` and attaches the frame log the way
   `project/dev/arena/arena_game.gd:71` does (`FightFrames.attach(...)`, `--frames=<abs json>`,
   read `project/dev/bench/fight_frames.gd`; `quit_tick` so every arm covers the same ticks). Its
   own `KNOWN` = the take's plus `--frames` (and `--kill-feed`, which the gauntlet session reads:
   `project/features/gauntlet/gauntlet_session.gd:36`). Lint clean, typed, `.uid` committed; the
   debt ratchet will refuse new dev lines: `node tools/debt/debt.mjs --update
   --accept-regression="ghost_cost_take probe for n32 ghost"`, commit the baseline with it.
2. Arms on HEAD, same seed, `--form=tonnage --fit=relaxed --bot=average --pick=greedy
   --controls=wheel --pick-view --waves=6`, 1920x1080, tilt 70 at 32 px/m (the take's default),
   d3d12 windowed at `--position 0,1440`, `--fixed-fps 60`, vsync off (`--disable-vsync` or the
   project setting the fight gate uses: read `tools/perf/fight_gate.mjs`): arm `on` (default) vs
   arm `off` (`--kill-feed=off`: every kill the generic fall, i.e. the cost of the whole feed,
   which bounds the two new rows). Alternate arms, 3 rounds each, through `node tools/dev/run.mjs`.
   Window: from the first Tonnage deploy of wave 5 to the end of wave 6 (read the deploy ticks from a
   headless `--deploys` run first). Under the bench lock `C:\Users\kazda\kiro\gtai-n32\bench.lock`
   if you can take it (create exclusively, delete after; younger than 20 min held by someone else:
   go on without it and label every number CONTENDED); record the busy cores per run if the tool
   gives them.
3. Table into `evidence/n32/ghost/09-frame-cost.md` + json: per run p50 / p99 / worst / frames over
   25 ms, per arm medians, the on - off delta of the p99 medians, and the deploy/kill count of the
   window per arm (must be identical: same sim). Verdict line: "p99 on - off = X ms (bar 1 ms)".

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` (exclusive create "09 <pid>", poll 20 s, delete after each
Godot run). Free only your own PIDs, never kill by name. Allowlist: `project/dev/ghost_n32/ghost_cost_take*`,
`tools/debt/baseline.json` (debt tool only), `evidence/n32/ghost/09-*`, `build/n32/s09/**`. Any
other path: stop and report a NEED. Commit per path `git commit -m "..." -- <paths>`, prefix
`n32 ghost 09:`, end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash,
add -A/./-u, amend, rebase, reset --hard, --no-verify. Fix lint and format findings in your own
edit and go on. Report `evidence/n32/ghost/09-report.md`, commit, then END.
