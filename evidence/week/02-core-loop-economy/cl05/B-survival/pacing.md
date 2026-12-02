# Pacing: survival

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\B-survival\batch.json` (1d58a22258b6)
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\A-survival\batch.json`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 20 deaths, 0 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 35% (7/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 0% (0/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0% (0/20) | >= 10% | MISS |
| boss 1 (wave 5) clear rate of entrants | 46.67% (7/15) | >= 85% | MISS |
| boss 1 mean HP lost (15 entrants) | 90.39 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.53 | <= 0.2 | MISS |
| boss 1 killers | stomp 6, war_cannon 2 |  | - |
| ordinary wave clear, median | 24.82 s | 20–30 s | PASS |
| boss wave clear, median | 25.88 s | 30–40 s | MISS |
| wave cycle (run sim s / waves started), mean | 29.59 s | 24–36 s | PASS |
| HP lost waves 1-4, sum of per-wave means | 106.09 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 56.24 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 1 | >= 0.9 | PASS |
| run length, median sim minutes | 2.39 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | not measured |  | - |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 | 0 [0, 0] | WASH | 35% → 35% (0 pts) | 0/0 | not run |

