# wk03 CB-09: kinds tables on the merged tree

- `kinds-floor/`: average + expert bots, seeds 1-10, waves 10, `--rivet-floor=1` (keep-alive). Pooled over both
  profiles. 17 of 20 runs finished. Five runs failed once (average 6 and 10, expert 5, 7 and 10) with "combat freeze" (the
  gauntlet's bot-freeze guard: no damage or entry for 60 s, wave 4); three failed again on the re-run. A Rivet held at
  1 HP may make the bot avoid the fight: suspect the keep-alive, not proven.
  - Valid columns under the floor: classes, life, first release, releases/s, deaths by cause, distances.
  - NOT valid under the floor: dmg/min (it reads Rivet's HP drop, which the floor clips at 1 HP). Use the no-floor
    table for dmg/min.
- `kinds-nofloor/`: average bot, seeds 1-10, waves 10, no keep-alive: the dmg/min column.
- 04's `--bot-style=kite` is not on int-week yet: no kite table, no kite/brawl ratio.

## dmg/min against the average bot (no floor, 10 seeds; band 5-120 proposed in PLAN CB-09)

| kind | dmg/min | in band |
|---|---:|---|
| war_machine | 157.80 | over (n35: 232) |
| sentry_turret | 62.68 | yes |
| rocket_trooper | 24.14 | yes |
| shield_robot | 22.81 | yes (first numbers with releases) |
| robot_gunner | 15.31 | yes |
| riot_cop | 13.45 | yes |
| swat | 11.65 | yes |
| contractor | 11.35 | yes |
| patrol_cop | 7.61 | yes |
| robot_thug | 4.92 | under (by 0.08) |

The no-floor run had 0 failures; the 5 combat-freeze failures appear only with `--rivet-floor=1`.
