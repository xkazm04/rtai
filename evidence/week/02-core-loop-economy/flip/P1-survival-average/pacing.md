# Pacing: survival

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\P1-survival-average\batch.json` (0d628afe8066), flags `--boss-intel=on --boss-counter=on --purse=on`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\K1-survival-average\batch.json`, flags `--boss-counter=on`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 18 deaths, 2 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 25% (5/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 10% (2/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0%–10% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0%–10% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0%–10% (0/20) | >= 10% | OPEN |
| boss 1 (wave 5) clear rate of entrants | 31.25% (5/16) | >= 85% | MISS |
| boss 1 mean HP lost (16 entrants) | 98.72 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.69 | <= 0.2 | MISS |
| boss 1 killers | stomp 7, war_cannon 2, rocket 1, swat 1 |  | - |
| boss 2 (wave 10) clear rate of entrants | 100% (2/2) | >= 60% | PASS |
| boss 2 mean HP lost (2 entrants) | 36.08 | <= 60 | PASS |
| boss 2 lethal share of entrants | 0 | <= 0.2 | PASS |
| boss 2 killers | none |  | - |
| ordinary wave clear, median | 25.08 s | 20–30 s | PASS |
| boss wave clear, median | 28.82 s | 30–40 s | MISS |
| wave cycle (run sim s / waves started), mean | 30.23 s | 24–36 s | PASS |
| HP lost waves 1-4, sum of per-wave means | 106.49 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 51.52 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 1 | >= 0.9 | PASS |
| run length, median sim minutes | 2.39 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | 27.57 | 20–30 | PASS |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 (3 censored) | 0 [0, 0] | WASH | 25% → 25% (0 pts) | 0/0 | not run |

