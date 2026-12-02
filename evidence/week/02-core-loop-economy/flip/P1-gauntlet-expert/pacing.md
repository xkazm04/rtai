# Pacing: gauntlet

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\P1-gauntlet-expert\batch.json` (a705040bd5bc), flags `--boss-intel=on --boss-counter=on --purse=on`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\K1-gauntlet-expert\batch.json`, flags `--boss-counter=on`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## expert (20 runs, 18 deaths, 2 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 20 | MISS |
| S(5): share of runs clearing wave 5 | 45% (9/20) |  | - |
| S(10): share of runs clearing wave 10 | 10% (2/20) |  | - |
| S(12): share of runs clearing wave 12 | 0%–10% (0/20) |  | - |
| S(15): share of runs clearing wave 15 | 0%–10% (0/20) |  | - |
| S(20): share of runs clearing wave 20 | 0%–10% (0/20) |  | - |
| boss 1 (wave 5) clear rate of entrants | 56.25% (9/16) |  | - |
| boss 1 mean HP lost (16 entrants) | 61.85 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.44 | <= 0.2 | MISS |
| boss 1 killers | stomp 4, war_cannon 3 |  | - |
| boss 2 (wave 10) clear rate of entrants | 100% (2/2) |  | - |
| boss 2 mean HP lost (2 entrants) | 70.96 | <= 60 | MISS |
| boss 2 lethal share of entrants | 0 | <= 0.2 | PASS |
| boss 2 killers | none |  | - |
| ordinary wave clear, median | 16.29 s |  | - |
| boss wave clear, median | 32.55 s |  | - |
| wave cycle (run sim s / waves started), mean | 25.66 s |  | - |
| HP lost waves 1-4, sum of per-wave means | 89.97 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 57.19 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 1 | >= 0.9 | PASS |
| run length, median sim minutes | 2.46 |  | - |
| scrap per ordinary wave, mean | 28.1 | 20–30 | PASS |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| expert | 20 (3 censored) | 0 [0, 0] | WASH | 40% → 45% (+5 pts) | 3/2, p 1 | not run |

