# Pacing: survival

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\P1-survival-expert\batch.json` (0d628afe8066), flags `--boss-intel=on --boss-counter=on --purse=on`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\flip\K1-survival-expert\batch.json`, flags `--boss-counter=on`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## expert (20 runs, 18 deaths, 2 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 5 | >= 20 | MISS |
| S(5): share of runs clearing wave 5 | 35% (7/20) |  | - |
| S(10): share of runs clearing wave 10 | 10% (2/20) |  | - |
| S(12): share of runs clearing wave 12 | 0%–10% (0/20) |  | - |
| S(15): share of runs clearing wave 15 | 0%–10% (0/20) |  | - |
| S(20): share of runs clearing wave 20 | 0%–10% (0/20) |  | - |
| boss 1 (wave 5) clear rate of entrants | 53.85% (7/13) |  | - |
| boss 1 mean HP lost (13 entrants) | 69.37 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.46 | <= 0.2 | MISS |
| boss 1 killers | stomp 4, rocket 1, war_cannon 1 |  | - |
| boss 2 (wave 10) clear rate of entrants | 40% (2/5) |  | - |
| boss 2 mean HP lost (5 entrants) | 22.02 | <= 60 | PASS |
| boss 2 lethal share of entrants | 0.6 | <= 0.2 | MISS |
| boss 2 killers | sentry_turret 1, stomp 1, war_cannon 1 |  | - |
| ordinary wave clear, median | 32.12 s |  | - |
| boss wave clear, median | 36.37 s |  | - |
| wave cycle (run sim s / waves started), mean | 38.99 s |  | - |
| HP lost waves 1-4, sum of per-wave means | 128.56 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 57.04 | 35–50 | MISS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 1 | >= 0.9 | PASS |
| run length, median sim minutes | 3.44 |  | - |
| scrap per ordinary wave, mean | 27.23 | 20–30 | PASS |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| expert | 20 (4 censored) | 0 [0, 0] | WASH | 45% → 35% (-10 pts) | 0/2, p 0.5 | not run |

