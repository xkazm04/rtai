# Pacing: survival

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\H-survival\batch.json` (dbe2c91c5c58), flags `--war-stomp=floor --boss-counter=on`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\F-survival\batch.json`, flags `--war-stomp=floor`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 18 deaths, 2 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 45% (9/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 10% (2/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0%–10% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0%–10% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0%–10% (0/20) | >= 10% | OPEN |
| boss 1 (wave 5) clear rate of entrants | 60% (9/15) | >= 85% | MISS |
| boss 1 mean HP lost (15 entrants) | 75.15 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.4 | <= 0.2 | MISS |
| boss 1 killers | stomp 4, rocket 1, war_cannon 1 |  | - |
| boss 2 (wave 10) clear rate of entrants | 40% (2/5) | >= 60% | MISS |
| boss 2 mean HP lost (5 entrants) | 42.32 | <= 60 | PASS |
| boss 2 lethal share of entrants | 0.6 | <= 0.2 | MISS |
| boss 2 killers | patrol_cop 1, swat 1, war_cannon 1 |  | - |
| ordinary wave clear, median | 25.12 s | 20–30 s | PASS |
| boss wave clear, median | 23.83 s | 30–40 s | MISS |
| wave cycle (run sim s / waves started), mean | 30.75 s | 24–36 s | PASS |
| HP lost waves 1-4, sum of per-wave means | 106.09 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 63.79 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 1 | >= 0.9 | PASS |
| run length, median sim minutes | 2.68 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | not measured |  | - |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 (2 censored) | 0 [0, 0] | WASH | 50% → 45% (-5 pts) | 1/2, p 1 | not run |

