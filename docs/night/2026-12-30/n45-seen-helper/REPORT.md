# n45 seen-helper: report

Switch `--seen-helper-n45`, off by default, does nothing without `--boss-beat-n45`.

## How it is now against before
- **Kronk:** his body hid the striking cultist for most of the wind-up in 31 of 244 blows; now in 4 of 215.
- **King:** 15 of 217; now 3 of 218. **At the moment of the blow itself nothing is gained with King** (10 -> 11): he walks over a guard who began in the open.
- A cultist now goes past his boss's side and raises his hook beside him, so Kronk need not turn into a see-through ghost over him.

## What I expected, and whether it held
| expected | result | |
|---|---|---|
| to step aside during the wind-up | impossible: a helper's aim is fixed from the first tick of his tell (owner d8), so he who begins behind Kronk stays there | **missed**; the place he begins at is what counts |
| to leave the floor the boss hides is enough | half of the covered blows stayed, because Kronk walks 0.5 to 1.5 m over the man beside him | **missed**; the floor he will walk onto counts too |
| covered wind-ups down to a third | to a seventh (Kronk) and a fifth (King) | held |
| blows a minute within a tenth | King +1 %, Kronk -8.5 % | held, for Kronk just so |

## Measured, off -> on
Seeds 101 to 130, looked at once, on the final code; 60 s a fight, bots `human` and `humanduel`, 60 fights an arm and boss, all other n45 lanes on.
Covered: the boss's drawing lies over more than half of the helper's for more than half of the wind-up's ticks. Brackets are 90 % ranges.

| | Kronk | King (from phase 2) |
|---|---|---|
| wind-ups that came to a blow | 244 -> 215 | 217 -> 218 |
| **covered** | **31 -> 4** (a share 0.15 of before [0.04, 0.29]) | **15 -> 3** (0.20 [0.03, 0.50]) |
| covered for most of the last 22 ticks, which tell the blow | 31 -> 7 | 9 -> 7 |
| ticks covered, of all wind-up ticks | 11.9 -> 2.4 % | 9.7 -> 3.4 % |
| helper blows a minute, over the time one stood | 6.74 -> 6.17 (-8.5 % [-14, -2]) | 5.01 -> 5.09 (+1 % [-9, +13]) |
| of these, touched Rivet | 1.46 -> 1.61 | 0.99 -> 0.89 |
| boss blows a minute | 27.9 -> 27.7 | 23.3 -> 23.1 |
| Rivet's health lost, deaths | 8022 -> 7838, 50 -> 50 | 5675 -> 5415, 26 -> 24 |
| from "could swing" to the blow, nine in ten under | 1.60 -> 1.75 s | 1.77 -> 1.85 s |
| the same, the longest | 2.3 -> 2.9 s | 2.6 -> 2.9 s |

- **"Nobody waits longer than today" is not kept to the letter:** the step may take 0.7 s. 18 of 215 and 31 of 218 took one of more than 5 ticks
  (off, 4 and 6 blows came as late for other reasons).
  The time comes off the idle end of the cooldown.
- **The count is a box on the screen, not pixels.** Kronk's fits him standing (8 stills); when he stoops he is lower. With a box a quarter lower, covered at the
  first tick is 18 -> 1 and at the blow 21 -> 6. With the first box it is 30 -> 1 and 28 -> 9.
- The brief's own count, three seeds and two bots, off: Kronk 4 of 21 wind-ups, 243 of 1283 ticks; King 1 of 25, 122 of 1652. Too few to judge by, so I took more seeds.

## What landed, what was taken back
- `HelperSeen` (`project/features/bosses/helper_seen.gd`), a part of `BossBeat`: which floor the boss hides, the way past, the step before the arm goes up, his
  cooldown counted from when he could have swung. The numbers stand in `project/data/tables/guard_room.json` under `seen`.
- Of two helpers with their arms up the hidden one yields, for 0.7 s at most.
- The counter: `project/dev/boss_beat/seen_watch.gd`, read by `tools/bosses/beat.mjs`.
- **Taken back:** the hidden one always last (one cultist needed 3.5 s for a blow); choosing the side anew each tick.
- **Not built:** the brief's second way, the boss thinning out. The first was enough, and Kronk does it already (below).

## Earlier work I found and used
- `n45-kronk-sweep` and `n45-cult-walk`: Kronk already goes half see-through over a cultist who strikes behind him, for the last 22 ticks. It stays, as the net for the few left.
- `n45-boss-beat`: a wait must come off the idle end of the cooldown, or the swings fall by a fifth. `n45-guard-room`: the walk, and King's drawn size.
- Owner d8 (no step once the aim is fixed) is kept.

## See it
`node tools/dev/run.mjs arena --windowed -- --boss=kronk --n45=on` (against `--n45=on --seen-helper-n45=off`)

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/seen-helper/`: a film pair (Kronk, average bot, seed 20, same camera, 12 s) and the card `pair_blow.jpg`. The fights part once a helper
walks another way, so the card shows the same cultist at the same point of his wind-up, 1.8 s apart in the fight. No King film.

The numbers: `node tools/bosses/beat.mjs --boss=kronk --flag=--seen-helper-n45 --game-flag=--n45=on --seeds=101-130`

## Checks
- **Lint:** all 23 checks pass.
- **Unit:** `--changed=int-n45` chose the whole suite, run in two parts: 8969 passed, 0 failed, 3 skipped. Six of them are new (`project/tests/unit/test_helper_seen.gd`), with the switch on and off.
- **Scenarios** `--changed` against the commit I started from: 44 passed of 44, switch off. None plays a boss with helpers.
- **Switch on in its row** (kind `arm`, default `on`, put back after): the boss, King, Kronk and guard tests with it and the beat on: 696 passed, 0 failed.
- **Switch off changes nothing:** 64 fights (King seeds 1 to 12, Kronk 1 to 20, both bots) end in the same state hash as before my first line of game code, 64 of 64.

## Written outside my own files
- `project/data/tables/launch_flags.json`: the row `seen_helper_n45`. It was said to be there; it was not.
- `project/features/bosses/boss_hook.gd`: one argument, the floor. `guard_rules.gd`, `guard_moves.gd` beside it, `project/data/schemas/guard_room.schema.json`.
- `project/dev/boss_beat/`, `tools/bosses/beat.mjs` and its test: counting only. One line each in `docs/decisions.md` and `tools/debt/accepted.jsonl` (the dev lab grew to 390 lines).

## Found, not mine
- With `--n45=on`, two cultists on one side of Kronk can stand in one another, the one in front hiding part of the striker (lower row of the card).

## For the owner
**On?** *Recommendation: yes for both bosses, together with `--boss-beat-n45` and `--guard-room-n45`.* With Kronk one sees it; with King it is a small gain.

## Still weak
- King at the moment of the blow (above): he moves faster than a guard can foresee.
- Kronk's cultists strike 8.5 % less often; the range reaches past the tenth the brief allows. `patience_s` and `hurry_k` are the numbers to try.
- What a player sees was judged by me on one film pair, by no blind reader and by nobody with a stick.
