# The feel gauge for boss duels

Duel numbers (ttk, taken, hit rates) cannot see the owner's complaint "he just spams 2-3 of his slow
attacks like a machine". `BossFeel` (`project/features/bosses/brain/boss_feel.gd`, owned by `BossMeter`,
telemetry only, never hashed, on with `--boss-brain` on or off) measures it:

| number | what it is |
|---|---|
| picks/min, `repeat %` | attacks begun per minute; the share of picks that repeat the one before |
| `entropy bits` | Shannon entropy of the picks by attack id (0 = one move, log2 n = even over n moves) |
| `react ticks` | ticks from Rivet's latest action (a swing start, a roll, the first shot of a burst) to the boss's next pick; sampled only when an action came since the previous pick and within 120 ticks. Read it for the duel bots; the shooting styles act continuously so theirs mostly measures the pick period |
| dead time | calm stretches (no tell, no active blow, no late hazard on Rivet, no dash) bucketed < 0.5 s / 0.5-1 s / 1-2 s / >= 2 s |

The `humanduel` bot is the duel style read like a person: `--bot-human --bot-style=duel`. Its dodge
and its parry/block answers go through `BossBotRead` (about 70 % of tells read, the rest late by 0.3-0.55 s,
aim swaying 9 degrees), so it takes hits the perfect `duel` bot never does. It is the number to hold
a change against.

```
node tools/bosses/numbers.mjs --boss=<id> --bots=duel,humanduel,orbit,hug,kite --seeds=1-3 \
  --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on \
  --feel-out=evidence/bosses/<label>-<id>.json --label=<label>
```

`--feel-out` writes the small committed summary (`gtai.boss-feel/1`: the headline numbers and the feel
block per bot, no logs; a second call with the same boss and label adds its bots to the file).
`evidence/bosses/<label>-<boss>.json` are those files.

## Baseline (before direction 2 and 3 of the 2026-12-08 bosses lot)

The shipped duel setup of the verdict tables: `--boss-brain=on --duel-kit=on --stance=on`, headless, the
caps of the verdict tables (king 300 s, servo 240 s, kronk and krump 180 s, torque 160 s). Seeds:
`duel` and `humanduel` 1-5 for King and 1-3 for the others, `orbit`, `hug` and `kite` 1-2. (Seeds 4-5
of the other four were run once and dropped: another lane's half-written code made their logs carry
script errors.) No run of the kept set has a script error. Contended machine; the numbers are
for comparing runs of the same set.


**baseline**

| boss | bot | downed | ttk s | taken | deaths | picks/min | repeat % | entropy bits | react ticks | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|---|---|---|
| king | duel | 5/5 | 57.8 | 14.3 | 0 | 30.7 | 0.7 | 3.079 | 6.3 | 61/40/56/0 |
| king | humanduel | 5/5 | 62.4 | 113.3 | 4 | 29.6 | 2.0 | 3.105 | 6.9 | 70/37/54/5 |
| king | orbit | 2/2 | 143.8 | 5 | 0 | 25 | 0.9 | 3.325 | 66.4 | 45/25/63/0 |
| king | hug | 2/2 | 134.6 | 5 | 0 | 32.5 | 0.7 | 2.944 | 55.2 | 66/31/52/0 |
| king | kite | 2/2 | 138.2 | 107 | 1 | 22.2 | 2.0 | 3.199 | 70.7 | 56/17/54/2 |
| kronk | duel | 3/3 | 78.1 | 17.6 | 0 | 26.6 | 1.9 | 2.498 | 12.6 | 19/17/69/0 |
| kronk | humanduel | 3/3 | 86.5 | 182.1 | 4 | 23.7 | 4.2 | 2.685 | 8.4 | 20/17/68/4 |
| kronk | orbit | 0/2 | - | 44 | 0 | 25 | 0.0 | 2.552 | 91.7 | 22/34/94/0 |
| kronk | hug | 2/2 | 163.7 | 91 | 0 | 25.5 | 0.0 | 2.361 | 77.5 | 15/30/96/0 |
| kronk | kite | 0/2 | - | 136 | 1 | 24.2 | 2.2 | 2.506 | 91.6 | 26/43/76/1 |
| krump | duel | 3/3 | 54.7 | 7.4 | 0 | 32.5 | 0.0 | 2.919 | 8 | 34/27/29/0 |
| krump | humanduel | 3/3 | 86.4 | 213 | 6 | 33.2 | 0.6 | 3.009 | 10.8 | 52/40/41/4 |
| krump | orbit | 0/2 | - | 12 | 7 | 23.8 | 0.0 | 2.506 | 81.7 | 17/31/97/0 |
| krump | hug | 0/2 | - | 16 | 5 | 30.8 | 1.1 | 2.689 | 70.6 | 57/53/71/0 |
| krump | kite | 0/2 | - | 28 | 8 | 23.7 | 0.0 | 2.575 | 82.1 | 21/41/86/0 |
| servo | duel | 3/3 | 55 | 70.3 | 0 | 33.1 | 0.0 | 1.707 | 7.5 | 33/16/43/0 |
| servo | humanduel | 3/3 | 82.7 | 213.1 | 5 | 33.3 | 1.4 | 1.793 | 18.3 | 45/35/55/0 |
| servo | orbit | 1/2 | 233.2 | 321 | 5 | 32.6 | 0.8 | 2.296 | 58.7 | 80/88/94/1 |
| servo | hug | 0/2 | - | 494 | 9 | 33.7 | 0.4 | 1.867 | 61.9 | 64/74/124/1 |
| servo | kite | 2/2 | 208.3 | 241.5 | 3 | 29.2 | 2.0 | 2.543 | 60.4 | 72/96/44/5 |
| torque | duel | 3/3 | 75.9 | 55.3 | 0 | 47.9 | 1.4 | 2.122 | 11.2 | 148/3/29/3 |
| torque | humanduel | 3/3 | 96 | 292.1 | 6 | 44.7 | 1.5 | 2.168 | 15.2 | 154/10/43/2 |
| torque | orbit | 0/2 | - | 30 | 0 | 39.6 | 0.0 | 2.343 | 53.4 | 130/56/24/4 |
| torque | hug | 0/2 | - | 40 | 0 | 45.4 | 1.3 | 2.122 | 49.4 | 201/2/38/2 |
| torque | kite | 0/2 | - | 45 | 0 | 37.1 | 0.5 | 2.426 | 54.9 | 121/44/31/4 |

Reading it: nobody here "spams 2-3 moves" by the numbers. Repeats are 0-4 % of picks; entropy is
1.7 bits for Servo (a small kit), 2.1 for Torque, 2.5 for Kronk and about 3 for King and Krump. What
is machine-like is the shape of the gaps: four in five of Torque's calm stretches are under half a
second, and for King and Krump almost none are over 2 s, so there is never a beat to breathe in or a long
wait either. A perfect-read duellist is answered in 6-8 ticks (0.1-0.13 s) of his action, the human bot
in 9-18. The human bot dies 4-9 times over the 3-5 fights (taken 113-292 hp) where the perfect bot dies
0-1 times (taken 7-70): the gap between a perfect and a human read is the room for tuning, and it is the
number to hold a change against. Orbit, hug and kite mostly cannot down a boss inside the cap (that is the
point of them); what they show is whether he reaches them.
