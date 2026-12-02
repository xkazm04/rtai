# Pacing: gauntlet

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\D-gauntlet\batch.json` (ab832c03b2ec)
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\A-gauntlet\batch.json`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 7

## average (20 runs, 16 deaths, 4 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 7 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 80% (16/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 20% (4/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0%–20% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0%–20% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0%–20% (0/20) | >= 10% | OPEN |
| boss 1 (wave 7) clear rate of entrants | 69.23% (9/13) | >= 85% | MISS |
| boss 1 mean HP lost (13 entrants) | 77.58 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.31 | <= 0.2 | MISS |
| boss 1 killers | stomp 2, sentry_turret 1, war_cannon 1 |  | - |
| ordinary wave clear, median | 15.27 s | 12–18 s | PASS |
| boss wave clear, median | 19.02 s | 25–30 s | MISS |
| wave cycle (run sim s / waves started), mean | 21.14 s | 24–36 s | MISS |
| HP lost waves 1-4, sum of per-wave means | 81.55 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 58.13 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 0.87 | >= 0.9 | MISS |
| run length, median sim minutes | 2.7 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | not measured |  | - |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 (4 censored) | 1.5 [0, 5] | WASH | 20% → 45% (+25 pts) | 8/3, p 0.23 | not run |

