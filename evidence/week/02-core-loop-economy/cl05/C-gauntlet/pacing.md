# Pacing: gauntlet

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\C-gauntlet\batch.json` (1d58a22258b6), flags `--start-loadout=chainsaw`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\A-gauntlet\batch.json`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 18 deaths, 2 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 40% (8/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 10% (2/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0%–10% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0%–10% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0%–10% (0/20) | >= 10% | OPEN |
| boss 1 (wave 5) clear rate of entrants | 44.44% (8/18) | >= 85% | MISS |
| boss 1 mean HP lost (18 entrants) | 78.81 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.56 | <= 0.2 | MISS |
| boss 1 killers | stomp 10 |  | - |
| boss 2 (wave 10) clear rate of entrants | 50% (2/4) | >= 60% | MISS |
| boss 2 mean HP lost (4 entrants) | 68.93 | <= 60 | MISS |
| boss 2 lethal share of entrants | 0.5 | <= 0.2 | MISS |
| boss 2 killers | shield_robot 1, stomp 1 |  | - |
| ordinary wave clear, median | 15.23 s | 12–18 s | PASS |
| boss wave clear, median | 24.56 s | 25–30 s | MISS |
| wave cycle (run sim s / waves started), mean | 19.72 s | 24–36 s | MISS |
| HP lost waves 1-4, sum of per-wave means | 78.41 | <= 80 | PASS |
| HP lost per wave, waves 6-9, mean | 45.87 | 35–50 | PASS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 0.89 | >= 0.9 | MISS |
| run length, median sim minutes | 1.76 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | not measured |  | - |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 (2 censored) | 0 [0, 1] | WASH | 40% → 40% (0 pts) | 5/5, p 1 | not run |

