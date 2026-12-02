# Pacing: survival

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\F-survival\batch.json` (dbe2c91c5c58), flags `--war-stomp=floor`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\A-survival\batch.json`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 18 deaths, 2 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 6 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 50% (10/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 10% (2/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0%–10% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0%–10% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0%–10% (0/20) | >= 10% | OPEN |
| boss 1 (wave 5) clear rate of entrants | 66.67% (10/15) | >= 85% | MISS |
| boss 1 mean HP lost (15 entrants) | 74.74 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.33 | <= 0.2 | MISS |
| boss 1 killers | stomp 3, rocket 2 |  | - |
| boss 2 (wave 10) clear rate of entrants | 50% (2/4) | >= 60% | MISS |
| boss 2 mean HP lost (4 entrants) | 49.94 | <= 60 | PASS |
| boss 2 lethal share of entrants | 0.5 | <= 0.2 | MISS |
| boss 2 killers | patrol_cop 1, swat 1 |  | - |
| ordinary wave clear, median | 25.12 s | 20–30 s | PASS |
| boss wave clear, median | 23.21 s | 30–40 s | MISS |
| wave cycle (run sim s / waves started), mean | 31.1 s | 24–36 s | PASS |
| HP lost waves 1-4, sum of per-wave means | 106.09 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 59.73 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 1 | >= 0.9 | PASS |
| run length, median sim minutes | 3.27 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | not measured |  | - |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 (2 censored) | 0 [0, 1] | WASH | 35% → 50% (+15 pts) | 3/0, p 0.25 | not run |

