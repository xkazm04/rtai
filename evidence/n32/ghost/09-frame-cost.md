# n32 ghost 09: frame cost of the signature kill feed (item 1), wave 6 take

Probe: `project/dev/ghost_n32/ghost_cost_take.tscn` (the n31 take plus `FightFrames`, `--frames=<json>`).
Flags: `--seed=3 --form=tonnage --fit=relaxed --bot=average --pick=greedy --controls=wheel --pick-view --waves=6 --from=3000`,
engine `--position 0,1440 --rendering-driver d3d12 --disable-vsync --fixed-fps 60 --resolution 1920x1080`, tilt 70 at 32 px/m,
HEAD, windowed. Arm `on` = default (signature rows live), arm `off` = `--kill-feed=off` (every kill the generic fall; bounds
the cost of the two new rows from above). Alternating on/off, 3 rounds each. Raw: `build/n32/s09/{on,off}-N.json`
(untracked; summary rows in `09-frame-cost.json`).

Window: sim ticks 3248 (first Tonnage deploy of wave 5; deploys at 265 746 1227 1708 3248 3729, headless `--deploys`) to
4099 (end of wave 6, run ends tick 4100): 851 ticks, 863 rendered frames in every run (same coverage).
In the window Tonnage deploys: 2 (ticks 3248 and 3729), kills 2 + 1 = 3 (arm `on`, headless deploy log). The brief's
"about 13 a deploy" did not occur in this seed; wave 6 had no Tonnage deploy. Arm `off` (headless, `--kill-feed=off`) deploys and kills: identical to `on` (ticks and kill counts per deploy match).

CONTENDED: no bench lock taken (`gtai-n32/bench.lock` not used); another builder was filming in the worktree and the
machine was 79-97 % busy (all-core CPU % over each run, column "busy"). Frame times are wall ms at 1080p d3d12,
p50 17.9-25.9 ms, so every run is bound by the machine, not by the sim.

| arm | round | frames | ticks | p50 ms | p99 ms | worst ms | >25 ms | script p99 ms | busy % |
|---|---|---|---|---|---|---|---|---|---|
| on | 1 | 863 | 851 | 17.99 | 35.61 | 73.07 | 140 | 16.61 | 83 |
| on | 2 | 863 | 851 | 21.45 | 39.07 | 181.42 | 231 | 9.60 | 94.9 |
| on | 3 | 863 | 851 | 25.90 | 52.46 | 196.38 | 469 | 21.10 | 93.4 |
| off | 1 | 863 | 851 | 21.06 | 36.58 | 74.65 | 225 | 6.06 | 92.8 |
| off | 2 | 863 | 851 | 17.91 | 39.53 | 951.36 | 148 | 7.00 | 79.3 |
| off | 3 | 863 | 851 | 23.49 | 52.58 | 61.74 | 408 | 9.31 | 97.1 |

| arm | rounds | p50 med | p99 med | worst med | >25 ms med | script p99 med |
|---|---|---|---|---|---|---|
| on | 3 | 21.45 | 39.07 | 181.42 | 231 | 16.61 |
| off | 3 | 21.06 | 39.53 | 74.65 | 225 | 7.00 |

p99 on - off = -0.46 ms (bar 1 ms); script-side p99 on - off = 9.62 ms

"script p99" = `process_ms`, the frame's script work (first node to the probe), which is the CPU side the kill feed
would touch. Per arm: on 16.6 / 9.6 / 21.1 ms (rounds 1-3), off 6.1 / 7.0 / 9.3 ms. The wall p99 is dominated by
machine contention (rounds 3 of both arms are the slow ones in both), so it cannot resolve 1 ms; the script-side series
hints that the feed may cost a few ms of script work on the worst frames, but with 3 rounds under contention and
overlapping ranges (on 9.6 is above off 9.3 only barely) this is a lead, not a measurement.

## Verdict

p99 on - off = -0.46 ms (bar 1 ms), CONTENDED. Wall p99 medians 39.07 (on) vs 39.53 (off); the A/A noise between
rounds of one arm is 35.6-52.5 ms, so the delta is far inside the noise. Not proven under 1 ms, not seen above it.
Checked: worst script frame in the 65 ticks after each dump (3265-3330, 3745-3810): on 51.8 / 25.6 / 33.1 ms, off 54.9 / 65.3 / 38.5 ms (rounds 1-3), so no spike belongs to the new blowback rows; both arms hit the same contention spikes.
Open: a quiet-machine re-run (3+ rounds, `--quiet`-style wait) and a per-frame look at the frames right after tick 3248 / 3729
(the deploy dump) to see whether the first blowback deaths spike script time.
