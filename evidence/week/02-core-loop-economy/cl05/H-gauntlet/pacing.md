# Pacing: gauntlet

- batch: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\H-gauntlet\batch.json` (dbe2c91c5c58), flags `--war-stomp=floor --boss-counter=on`
- baseline: `C:\Users\kazda\kiro\gtai-wt\wk-02-core\evidence\week\02-core-loop-economy\cl05\F-gauntlet\batch.json`, flags `--war-stomp=floor`
- targets: gtai.gauntlet-targets/2 (proposal: plan 02 section 2.4; owner call 02-5 pending), boss every 5

## average (20 runs, 16 deaths, 4 alive at the cap)

| Row | Value | Target | Verdict |
|---|---|---|---|
| median death wave | 7 | >= 12 | MISS |
| S(5): share of runs clearing wave 5 | 70% (14/20) | >= 85% | MISS |
| S(10): share of runs clearing wave 10 | 20% (4/20) | >= 60% | MISS |
| S(12): share of runs clearing wave 12 | 0%–20% (0/20) | >= 50% | MISS |
| S(15): share of runs clearing wave 15 | 0%–20% (0/20) | >= 25% | MISS |
| S(20): share of runs clearing wave 20 | 0%–20% (0/20) | >= 10% | OPEN |
| boss 1 (wave 5) clear rate of entrants | 82.35% (14/17) | >= 85% | MISS |
| boss 1 mean HP lost (17 entrants) | 64.15 | <= 60 | MISS |
| boss 1 lethal share of entrants | 0.18 | <= 0.2 | PASS |
| boss 1 killers | stomp 2, war_cannon 1 |  | - |
| boss 2 (wave 10) clear rate of entrants | 80% (4/5) | >= 60% | PASS |
| boss 2 mean HP lost (5 entrants) | 49.84 | <= 60 | PASS |
| boss 2 lethal share of entrants | 0.2 | <= 0.2 | PASS |
| boss 2 killers | sentry_turret 1 |  | - |
| ordinary wave clear, median | 16.43 s | 12–18 s | PASS |
| boss wave clear, median | 24.14 s | 25–30 s | MISS |
| wave cycle (run sim s / waves started), mean | 21.65 s | 24–36 s | MISS |
| HP lost waves 1-4, sum of per-wave means | 81.55 | <= 80 | MISS |
| HP lost per wave, waves 6-9, mean | 49.82 | 35–50 | PASS |
| HP lost per wave, waves 11-14, mean | not measured | 35–50 | - |
| start-HP share of max, p25 (waves 2+) | 0.86 | >= 0.9 | MISS |
| run length, median sim minutes | 2.73 | 5.5–7.5 | MISS |
| scrap per ordinary wave, mean | not measured |  | - |

## Paired against the baseline

| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |
|---|---|---|---|---|---|---|
| average | 20 (4 censored) | 0 [0, 1] | WASH | 70% → 70% (0 pts) | 1/1, p 1 | not run |

