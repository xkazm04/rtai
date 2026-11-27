# n32 ghost 09 report: kill feed frame cost

Verdict: p99 on - off = -0.46 ms (bar 1 ms), CONTENDED (machine 79-97 % busy, bench lock not taken, another
builder filming). Not proven under 1 ms, not seen above it; the round-to-round noise of one arm is 35-52 ms p99.

- Probe: `project/dev/ghost_n32/ghost_cost_take.{gd,tscn,gd.uid}` (n31 take + `FightFrames`, `--frames`, `--frames-ticks`;
  `--kill-feed=off` is the gauntlet's own). Debt baseline accepted (dev_loc 46745 -> 46774).
- Ran 3 rounds per arm, alternating, windowed d3d12 1080p vsync off `--fixed-fps 60`, seed 3, window ticks 3248-4099
  (863 frames every run). Table, json: `evidence/n32/ghost/09-frame-cost.md`, `evidence/n32/ghost/09-frame-cost.json`.
- Window holds 2 Tonnage deploys and 3 kills (wave 6 had no deploy in this seed); `on` and `off` sims identical (headless deploy logs).
- Script-side p99 medians: on 16.6 ms vs off 7.0 ms (lead only, overlapping ranges, contended); worst script frame
  after each dump shows no on-arm spike. Recommend a quiet-machine re-run before treating the feed as free.
- Not done: bench lock, quiet-wait, per-frame look beyond the post-dump check; raw run jsons stay in `build/n32/s09/` (untracked).
