# Pacing: gauntlet

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\P1-gauntlet-average\batch.json` (a705040bd5bc), flags `--boss-intel=on --boss-counter=on --purse=on`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\K1-gauntlet-average\batch.json`, flags `--boss-counter=on`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 20 deaths, 0 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 40% (8/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 0% (0/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0% (0/20) | >= 10% | MISS |
| boss 1 (wave 5) clear rate of entrants | 47.06% (8/17) | >= 85% | MISS |
| boss 1 mean HP lost (17 entrants) | 93.57 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.53 | <= 0.2 | MISS |
| boss 1 killers | stomp 8, riot_cop 1 |  | - |
| ordinary wave clear, median | 15.02 s | 12–18 s | PASS |
| boss wave clear, median | 25.58 s | 25–30 s | PASS |
| wave cycle (run sim s / waves started), mean | 20.71 s | 24–36 s | MISS |
| HP lost waves 1-4, sum of per-wave means | 79.67 | <= 80 | PASS |
| HP lost per wave, waves 6-9, mean | 69.82 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 0.86 | >= 0.9 | MISS |
| run length, median sim minutes | 1.5 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | 27.03 | 15–22.5 | MISS |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 | 0 [0, 0] | WASH | 40% → 40% (0 pts) | 2/2, p 1 | not run |

