# n32 ghost call 09b: does a Tonnage dump's death feed hitch the frame? (item 1 cost bar)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch and hard stop in the
director's prompt (about 25 min). Never end uncommitted.

## What the director found in call 09's raw logs (`build/n32/s09/{on,off}-{1,2,3}.json`)
Per frame `process_ms` (script work) at the same tick, median of 3 rounds: the frame right after
the wave-5 Tonnage dump (tick 3281, 2 kills) costs on 22 / 4 / 33 ms vs off 5 / 5 / 6 ms. Other
spikes (ticks 3140, 3222 = the press, 4031) appear in BOTH arms (shared, not the feed). So the
signature death feed may cost ~15 ms of script on a dump's kill frame: a hitch a player feels. Is
it a first-use load (paid once per session) or a per-kill cost (worse on a 9-kill dump)?

## Measure (reuse `build/n32/s09/arm.mjs` + `lockrun.sh`: copy them to `build/n32/s09b/`, change the
lock tag to 09b and the flags below; the probe is `res://dev/ghost_n32/ghost_cost_take.tscn`)
1. Seed 3, `--from=1000 --waves=4` (Tonnage deploys at ticks 1227 = 8 kills and 1708 = 9 kills;
   headless deploy log `build/n32/s09/dep.json`). Arms on / off (`--kill-feed=off`), alternating,
   3 rounds each (more if the time allows), same engine flags as arm.mjs. Take the bench lock
   `C:\Users\kazda\kiro\gtai-n32\bench.lock` for each run if free (exclusive create; held by someone
   else and younger than 20 min: go on, label CONTENDED; older: stale, delete it); delete yours after.
2. Table in `evidence/n32/ghost/09b-dump-cost.md` (+ json): for each dump (1227, 1708) the
   `process_ms` and `wall_ms` of the 10 frames from the first kill tick, per arm, median of rounds;
   the max per dump on - off; frames over 25 ms per arm in the whole window. Does dump 2 (the
   second use) cost as much as dump 1? Verdict lines: "dump kill frame script on - off = X ms
   (first use) / Y ms (second use)" and "bar 1 ms p99: met / not met".
3. Cause, read only (no code change): which code runs on a signature kill frame for style
   `blowback` (`project/features/combat/kills/brutality_hook.gd` and what it spawns; the rows
   `tonnage_wave` / `dent_shove` in the kill tables). One paragraph: what is created per kill
   (nodes, particles, textures loaded) and which single data value in the ghost rows would make it
   cheaper if the cost is real (e.g. a cheaper style), as a NEED for the director.

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` SHARED with another builder: exclusive create "09b <pid>",
poll 20 s, delete after each run, never delete a lock not yours. Free only your own PIDs.
Allowlist: `evidence/n32/ghost/09b-*`, `build/n32/s09b/**`. Anything else: stop, NEED in the report.
Commit per path (`git add -- <new>` then `git commit -m "n32 ghost 09b: ..." -- <paths>`), end with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify. Report `evidence/n32/ghost/09b-report.md`, commit, END.
