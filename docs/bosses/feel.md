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
| `idle in reach` (n38) | of the ticks the boss is free to act (IDLE: no tell, blow, recovery, break or phase change) with Rivet inside the band of one of the phase's attacks (`BossAttack.fits`, cooldowns aside), the share in which he neither moves (>= 0.5 m/s) nor turns (>= 30 deg/s): he stands while he could strike (gap 2) |
| `lost target` (n38) | of the free ticks with Rivet outside every band, the share in which the boss does not close on him at 0.5 m/s or more: Rivet gets away and nothing follows (gap 2) |
| `longest lock s`, `locks > 2 s` (n38) | the longest run of hits on the boss, each within 0.5 s of the last and with Rivet inside one of his attack bands (rounds from out of reach are a chase), in which he begins no tell (a break or phase change ends it): a stream he cannot answer (gap 4); and how many such runs passed 2 s |

`idle why` (n38) splits the idle-in-reach ticks by cause: `gap` (the picker's gap after a blow is not over),
`cooldown` (every row that fits Rivet's distance is cooling down), `held` (a row was free but the boss script's
`holds_pick`, the mover's turn or a dash held the pick), `free` (a row was free and nothing started). It says which lever a boss lane should pull:
footwork during the gap, more rows for that band, or the script's own hold.

`BossGaps` (`project/features/bosses/brain/boss_gaps.gd`) counts them, `tools/bosses/feel.mjs`
aggregates them over runs (the shares weighted by each run's own denominator, the lock as the max and mean).
Since n38 the react ticks count a shot by the stage's own count (`ArenaStage.shots_fired`): the arena's Gloria
fires without a `GunHand`, so before n38 no bot's shot was ever an action here, and the brain's `seen.shooting`
never fired for a bot either (`BossBrain._shot`).

The `humanduel` bot is the duel style read like a person: `--bot-human --bot-style=duel`. Its dodge
and its parry/block answers go through `BossBotRead` (about 70 % of tells read, the rest late by 0.3-0.55 s,
aim swaying 9 degrees), so it takes hits the perfect `duel` bot never does. It is the number to hold
a change against.

```
node tools/bosses/numbers.mjs --boss=<id> --bots=duel,humanduel,orbit,hug,kite --seeds=1-3 \
  --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on \
  --feel-out=evidence/bosses/<label>-<id>.json --label=<label>
```

**Which gun.** The dev arena's Rivet fires the legacy `combat.json` Gloria (no `GunHand`: no FightShove flinch,
no HitLink knock). Quest 1 and the gauntlet hand him the table Gloria. Add `--game-flag=--weapon=gloria` to measure
the duel against the gun the game uses (n38: before `boss_body.json shrug_s` it dazed King, Servo, Krump and Torque
on every round and they landed almost nothing; `--quit-on-down=120` ends a won run early).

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

## After direction 2 (engine gaps closed), same set

A blow met by roll i-frames is no longer spent (`BossFight.step(..., open)`: it keeps its active window and
lands the first tick Rivet is open again, decided once in the fight); hug is measured to the body edge
(`hug_max_m` 3.4 from the centre became 2.0 from the skin, `BossHabits.body_r`); the meter ends an idle
stretch at DOWN and TRANSITION. No script error in any run.

**afterd2**

| boss | bot | downed | ttk s | taken | deaths | picks/min | repeat % | entropy bits | react ticks | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|---|---|---|
| king | duel | 5/5 | 56.5 | 26 | 0 | 32.2 | 0.7 | 3.032 | 6.5 | 78/40/50/0 |
| king | humanduel | 5/5 | 62.2 | 116.5 | 4 | 29.7 | 1.4 | 3.078 | 7.2 | 81/34/51/6 |
| king | orbit | 2/2 | 143.8 | 56 | 0 | 25 | 0.9 | 3.284 | 66.4 | 47/26/63/0 |
| king | hug | 2/2 | 146.8 | 179 | 2 | 31.9 | 0.6 | 3.086 | 53.3 | 77/33/53/2 |
| king | kite | 2/2 | 138.7 | 163 | 1 | 21.7 | 2.0 | 3.145 | 71.9 | 61/18/54/2 |
| kronk | duel | 3/3 | 80.1 | 65.9 | 0 | 26 | 2.0 | 2.429 | 11.7 | 22/15/74/0 |
| kronk | humanduel | 3/3 | 91.4 | 209.9 | 5 | 24.5 | 1.9 | 2.755 | 9.8 | 33/22/67/4 |
| kronk | orbit | 0/2 | - | 283 | 4 | 23.6 | 0.7 | 2.601 | 91.5 | 26/38/85/2 |
| kronk | hug | 0/2 | - | 346 | 6 | 25.2 | 0.7 | 2.694 | 73.7 | 29/35/93/2 |
| kronk | kite | 0/2 | - | 317 | 5 | 23.6 | 3.6 | 2.476 | 87.8 | 25/43/73/3 |
| krump | duel | 3/3 | 54.7 | 46.1 | 0 | 32.5 | 0.0 | 2.919 | 8 | 43/23/29/0 |
| krump | humanduel | 3/3 | 87 | 234 | 7 | 33.3 | 0.5 | 3.064 | 11.5 | 57/44/41/0 |
| krump | orbit | 0/2 | - | 216.5 | 11 | 24.6 | 0.0 | 2.55 | 80.7 | 27/32/90/0 |
| krump | hug | 0/2 | - | 490 | 14 | 30.8 | 0.5 | 2.612 | 70 | 59/39/73/1 |
| krump | kite | 0/2 | - | 311.5 | 12 | 25 | 0.0 | 2.546 | 78.1 | 26/41/82/0 |
| servo | duel | 3/3 | 55 | 70.3 | 0 | 33.1 | 0.0 | 1.707 | 7.5 | 33/16/43/0 |
| servo | humanduel | 3/3 | 82.7 | 219.8 | 5 | 33.3 | 1.4 | 1.793 | 18.3 | 49/37/55/0 |
| servo | orbit | 0/2 | - | 375 | 6 | 31.5 | 1.7 | 2.394 | 57.3 | 81/99/75/5 |
| servo | hug | 0/2 | - | 435 | 8 | 34.3 | 0.0 | 1.694 | 60.9 | 71/74/130/0 |
| servo | kite | 1/2 | 212.2 | 294.5 | 4 | 28.5 | 0.4 | 2.605 | 59.2 | 83/115/40/1 |
| torque | duel | 3/3 | 75.9 | 55.3 | 0 | 47.9 | 1.4 | 2.122 | 11.2 | 154/2/30/2 |
| torque | humanduel | 3/3 | 90 | 294.2 | 6 | 44.7 | 2.0 | 2.232 | 14.2 | 155/5/40/1 |
| torque | orbit | 0/2 | - | 69 | 0 | 39.4 | 0.0 | 2.36 | 53.3 | 140/49/27/3 |
| torque | hug | 0/2 | - | 97 | 0 | 45 | 1.7 | 2.185 | 49.9 | 203/0/41/3 |
| torque | kite | 0/2 | - | 70 | 0 | 37.9 | 0.5 | 2.444 | 54.3 | 129/49/26/4 |

Against the baseline: the perfect `duel` bot is nearly where it was (ttk within 1 s everywhere; taken
King 14 -> 26, Kronk 18 -> 66, Krump 7 -> 46, Servo 70 -> 70, Torque 55 -> 55) because it blocks and parries
rather than rolls; Kronk and Krump had been giving it free blows through rolls. The shooters that lived
on rolling now pay: orbit, hug and kite take 2-30 times the damage and die in fights the baseline survived
(Krump hug 16 -> 490 taken, 5 -> 14 deaths over 2 seeds; Kronk orbit 44 -> 283; King hug 5 -> 179). The
human bot's deaths and ttk hold (deaths King 4 -> 4, Kronk 4 -> 5, Krump 6 -> 7, Servo 5 -> 5, Torque 6 -> 6).
Feel numbers do not move: repeat share, entropy and the pick rate are unchanged to within seed noise, as
the engine change does not touch the picker. The hug habit now reads Torque (0.5 m body) more tightly
and Kronk (2 m) more loosely than before.

### What each per-boss patch did, and why it is gone (or kept)

| patch | what it did | now |
|---|---|---|
| King `duel.hail` (`king_moves.gd`) | a hail row (`coin_volley`, `coin_toss`, `turn_sweep`) returned "not struck" while Rivet's `seen.rolling`, so the blow was not spent on a roll and landed when the roll ended | deleted: the fight holds every blow met by i-frames. Not exactly the same: the old hold lasted the whole roll animation, the new one only the i-frames (roll ticks 2-14), so a hail now catches a roll's tail. `king.json` `hail` is unread (see DECISION NEEDED in the report: drop the key and its schema row) |
| Servo `sustained` (`servo_duel.gd`) | the rotor spin did not land on a `rolling` Rivet; it waited for the roll to end | deleted, same reasoning; `servo.json` `duel.sustained` unread |
| Kronk `lasting` + `rivet_open` (`kronk_moves.gd`, `kronk_hook.gd`) | the pull and the hurl waited out a roll; the hook copied `rivet.exposed` into the moves each tick | deleted; the slam, which was meant to be spent on a roll, now waits too (the accepted direction: a roll is not a free parry). `kronk.json` `lasting` unread |
| Torque `rolling` clause (`torque_moves.gd`) | any struck blow on a rolling Rivet returned false | the clause is deleted; the line-of-sight clause for the rivet burst stays (cover stops it: not a roll rule) |
| Krump `KrumpEcho` (`krump_echo.gd`) | the second beat of a blow lands on one tick and counts a roll as `rolled` | kept: it is a single-tick beat with no window to keep alive, so there is nothing to hold; it already uses `rivet.exposed` |

## After direction 3 (bosses turn), flank styles only

Under `--boss-brain` a boss now turns toward Rivet at `turn_dps` (king 240, kronk 150, krump 200, servo 130, torque 330) instead of snapping; no blow starts until Rivet is inside `face_deg` of his facing, and a Rivet who stays behind him is answered by the boss's one `snap` row (`answers.behind` 20). The duel and humanduel columns were not re-measured (a turn rate only changes what a circling, hugging or kiting Rivet meets). Same set as the afterd2 flank rows: orbit, hug and kite, seeds 1-2, same caps and flags; contended machine. No script error in any run.

**afterd3**

| boss | bot | downed | ttk s | taken | deaths | picks/min | repeat % | entropy bits | react ticks | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|---|---|---|
| king | orbit | 2/2 | 143.3 | 43 | 0 | 24.7 | 0.9 | 3.432 | 71.5 | 62/29/59/0 |
| king | hug | 2/2 | 175.1 | 257 | 4 | 28.9 | 1.3 | 3.245 | 65.1 | 95/32/61/6 |
| king | kite | 2/2 | 146.6 | 125 | 1 | 22 | 0.0 | 3.181 | 74.3 | 71/18/58/1 |
| kronk | orbit | 0/2 | - | 252.5 | 4 | 22.7 | 0.0 | 2.636 | 93.7 | 33/29/87/4 |
| kronk | hug | 0/2 | - | 284 | 5 | 27 | 0.6 | 2.236 | 78.1 | 15/59/89/2 |
| kronk | kite | 0/2 | - | 275 | 5 | 23.1 | 3.2 | 2.492 | 93.4 | 33/43/74/1 |
| krump | orbit | 0/2 | - | 220 | 9 | 24.4 | 0.0 | 2.48 | 80.9 | 62/29/85/1 |
| krump | hug | 0/2 | - | 294 | 10 | 28.6 | 0.0 | 2.445 | 76.3 | 100/46/68/1 |
| krump | kite | 0/2 | - | 249 | 11 | 24.9 | 0.0 | 2.476 | 77.3 | 63/38/78/0 |
| servo | orbit | 1/2 | 208 | 311 | 5 | 28.9 | 0.9 | 2.506 | 64.4 | 92/106/54/3 |
| servo | hug | 1/2 | 209.6 | 378 | 6 | 32.5 | 0.4 | 1.861 | 66.4 | 105/98/82/0 |
| servo | kite | 0/2 | - | 306.5 | 4 | 31.4 | 0.0 | 2.289 | 63.1 | 149/108/53/1 |
| torque | orbit | 0/2 | - | 142 | 2 | 39.8 | 1.0 | 2.344 | 54 | 160/44/21/3 |
| torque | hug | 2/2 | 156.9 | 60 | 0 | 40.7 | 3.4 | 2.046 | 50.9 | 185/16/25/0 |
| torque | kite | 0/2 | - | 89 | 0 | 37.1 | 0.5 | 2.381 | 57.8 | 128/59/21/4 |

Reading it, against afterd2: the boss now answers a flank, so King's hug run costs Rivet more (taken 179 to 257, 2 deaths to 4; the `behind` pick shows 22 times in it) and his orbit/kite stay about as they were. Krump is easier to hug and kite than before (hug taken 490 to 294, deaths 14 to 10). Kronk and Servo are within noise of afterd2 (Kronk is still not downed by any flank bot; Servo is downed 1/2 by orbit and hug, kite 0/2). Torque is the one to watch: hug downs him 2/2 in 157 s taking only 60, where afterd2 had 0/2. With 330 deg/s he still keeps up with an orbit (0/2); why the hug bot now gets through is not yet known (2 seeds); nothing here is broken enough to retune on 2 seeds, so `turn_dps` is unchanged. Reaction latency, idle share and move variety (entropy 1.9-3.4 bits, repeat 0-3 %) are unchanged within the spread.

## After instant reactions (direction 2 of the 2026-12-09 bosses lot)

`BossReactions` (`brain/boss_reactions.gd`, rows in bosses.json `brain.reactions`, docs/bosses/brain.md
"Instant reactions"): a trigger of Rivet's hands (wind-up in reach, reload, shot, sprint in, or a held
habit) answered by a move of the boss the tick it is seen, once per cooldown, never replacing the habits.
The before is the same tree with `--boss-reactions=off` (so the turning bosses of direction 3 are in both
columns). Set: `--boss-brain=on --duel-kit=on --stance=on`, `duel` and `humanduel` seeds 1-3 for each
boss, Torque `hug` seeds 1-2, the caps of the verdict tables; contended machine, no script error in any
run. The `instant ticks` column is the new latency number: ticks from the trigger seen to the tell begun
(`n` answers, `missed` triggers that expired before the boss was free: busy, turning, or the move on its
own cooldown). Evidence: `evidence/bosses/{reactoff,afterd4,afterd5,afterd6}-<boss>.json`.

**reactoff (the before: `--boss-reactions=off`)**

| boss | bot | downed | ttk s | taken | deaths | picks/min | repeat % | entropy bits | react ticks | instant ticks | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| king | duel | 3/3 | 57.9 | 28.9 | 0 | 31.8 | 1.1 | 3.073 | 6.1 | - | 64/16/33/0 |
| king | humanduel | 3/3 | 62.2 | 143.9 | 3 | 28.4 | 1.1 | 3.051 | 8.2 | - | 57/15/32/3 |
| kronk | duel | 3/3 | 81.2 | 42.7 | 0 | 26.6 | 0.0 | 2.495 | 18.6 | - | 36/23/69/0 |
| kronk | humanduel | 3/3 | 90.3 | 259.3 | 6 | 24.7 | 1.0 | 2.707 | 12.6 | - | 45/28/61/4 |
| krump | duel | 3/3 | 61.1 | 11.2 | 0 | 35.6 | 0.0 | 2.899 | 8.8 | - | 50/34/28/1 |
| krump | humanduel | 3/3 | 76.8 | 221.6 | 6 | 31.5 | 0.0 | 3.044 | 14.9 | - | 63/31/37/0 |
| servo | duel | 3/3 | 54.6 | 39.9 | 0 | 33 | 2.3 | 1.705 | 6.6 | - | 34/28/37/0 |
| servo | humanduel | 3/3 | 87.2 | 200.1 | 5 | 34.1 | 1.3 | 1.801 | 20.7 | - | 59/42/54/0 |
| torque | duel | 3/3 | 64.7 | 41.9 | 0 | 46.3 | 1.4 | 2.071 | 7.8 | - | 130/6/25/2 |
| torque | humanduel | 3/3 | 86.7 | 269.9 | 7 | 48 | 1.3 | 2.159 | 13.2 | - | 172/5/29/3 |
| torque | hug | 2/2 | 156.9 | 60 | 0 | 40.7 | 3.4 | 2.046 | 50.9 | - | 185/16/25/0 |

**after (reactions on, final rows: king and servo afterd5, kronk and krump afterd4, torque afterd6)**

| boss | bot | downed | ttk s | taken | deaths | picks/min | repeat % | entropy bits | react ticks | instant ticks | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| king | duel | 3/3 | 54.1 | 17.2 | 0 | 36.6 | 2.0 | 2.582 | 6.5 | 15.8 (n 32, missed 14) | 68/24/24/0 |
| king | humanduel | 3/3 | 67.1 | 152.1 | 3 | 32.1 | 1.8 | 2.593 | 7.7 | 11.3 (n 29, missed 21) | 71/22/29/4 |
| kronk | duel | 3/3 | 74.3 | 41.8 | 0 | 31.2 | 1.8 | 2.407 | 8.6 | 13.6 (n 32, missed 50) | 53/28/52/0 |
| kronk | humanduel | 3/3 | 83.6 | 219.7 | 5 | 27.6 | 0.0 | 2.645 | 11.1 | 14 (n 24, missed 44) | 53/27/52/4 |
| krump | duel | 3/3 | 50.7 | 10.3 | 0 | 38.3 | 0.0 | 2.717 | 6.6 | 5 (n 11, missed 34) | 57/29/18/0 |
| krump | humanduel | 3/3 | 84 | 280.3 | 8 | 34.2 | 0.6 | 3.014 | 13.2 | 9.2 (n 13, missed 45) | 71/42/39/0 |
| servo | duel | 3/3 | 53.8 | 32.9 | 0 | 35.3 | 2.1 | 1.672 | 6 | 7.9 (n 22, missed 30) | 38/39/25/0 |
| servo | humanduel | 3/3 | 81.4 | 192 | 4 | 35 | 2.3 | 1.69 | 18 | 17.4 (n 8, missed 47) | 54/45/48/0 |
| torque | hug | 2/2 | 154.6 | 65 | 0 | 38 | 6.7 | 1.968 | 48.7 | 15.4 (n 27, missed 81) | 162/16/23/1 |
| torque | duel | 3/3 | 77.2 | 56.5 | 0 | 48.5 | 3.6 | 2.022 | 9.9 | 15 (n 47, missed 155) | 163/19/16/1 |
| torque | humanduel | 3/3 | 104.5 | 288.1 | 8 | 47.1 | 2.2 | 2.083 | 16 | 16 (n 55, missed 135) | 193/19/33/1 |


Reading it. The layer does what it is built for: it answers within 5-17 ticks (0.1-0.3 s) of the trigger,
8-55 times over the 3 fights of a bot, and most triggers still expire unanswered (a boss that is mid-blow or
turning cannot answer; that is the doctrine, a tell's target is fixed once it locks). What it does to Rivet
is mixed and, at 3 seeds, mostly inside the noise: the perfect `duel` bot takes less from King (29 -> 17) and
Servo (40 -> 33), the same from Kronk and Krump, and more from Torque (42 -> 57 hp, ttk 65 -> 77 s); the human bot takes more from Krump (222 -> 280 hp, 6 -> 8 deaths) and Torque (270 ->
288, 7 -> 8 deaths, ttk 87 -> 105 s), less from Kronk (259 -> 220, 6 -> 5 deaths) and Servo (200 -> 192, 5 -> 4), and
the same from King. Move variety is unchanged or slightly lower (entropy King 3.07 -> 2.58 because
`press_jab` and `coin_fan` now answer often; repeat share 1-4 %, still no machine-like spam). Dead time
moves little. The two weaker results are King and Servo's duel bots getting easier: their answers
(`press_jab`, `rotor_swipe`) are quick, light rows that replace heavier picks.

Torque's hug bot, still trivially huggable: before the layer 2/2 downs in 157 s taking 60; with the layer and
a `hug` row (`spin_kick` while the hug habit holds) 2/2 in 155 s taking 65. The hug trigger answered 27 times,
and none of it changed the result: a Rivet at his skin is not struck by a `spin_kick` (range 2.7 from the
centre) or `jab`/`cross` (the windup and reload rows registered no answer against the hug bot). The lever to try next is not another reaction row but a close row that reaches a
hugger: a short-range grab or shove (a new attack row, quick, a wide cone from the skin), or a hug
answer that turns the facing bias (`face_deg` for Torque's close rows) so the existing rows connect;
it needs a play to tune, so it is left as a proposal.

`krump_moves.gd` and `torque_moves.gd` keep their own swing answers (a dodge step, a hop out): they are
movements in the idle step, not picks, and outside this lot's write set; see brain.md.
