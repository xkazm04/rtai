# n45 cult-apart: report

Switch `--cult-apart-n45`, off by default. The walk needs `--boss-beat-n45`, the edge `--cult-walk-n45`.

## How it is now against before
- **King:** his guards stood in one another for 1110 ticks in 60 fights; now for 425. The rest is mostly a lunge that ends in a mate.
- **Kronk:** 195 ticks before, 75 now. It was already rare with him: 16 times in 60 fights.
- **A cultist before Kronk, or before his mate, has a thin pale edge** round his whole outline. In the open street he has none.

## What I expected, and whether it held
| expected | result |
|---|---|
| The brief's guess: places are given out twice | **Mostly wrong.** `GuardSides` asks. Nearly always one man is north of the other, and one of the two has his aim fixed or is getting his breath back while the other could walk and does not |
| Kronk needs the walking rule | **No.** 14 times in the first 40 fights is under the brief's bar of one in two fights. The rule is general, so he has it too |
| As good on fresh seeds as on those I worked on | **Not with King:** 898 -> 296 on seeds 1-20, only 212 -> 129 on 21-30 |

## Measured, off -> on
60 s a fight, bots `human` and `humanduel`, everything else of n45 on, King from phase 2. "In one another": two drawn bodies share more than a third.

| | King 1-20 | King 21-30, new | Kronk 1-20 | Kronk 21-30, new |
|---|---|---|---|---|
| fights an arm | 40 | 20 | 40 | 20 |
| **ticks in one another** | **898 -> 296** | **212 -> 129** | **182 -> 71** | **13 -> 4** |
| of these, one of the two winds up or strikes | 375 -> 209 | 136 -> 104 | 96 -> 29 | 13 -> 4 |
| times it happened | 58 -> 21 | 18 -> 15 | 14 -> 7 | 2 -> 1 |
| longest, ticks | 100 -> 40 | 33 -> 35 | 53 -> 37 | 9 -> 4 |
| wind-ups that came to a blow, a minute | 11.5 -> 11.6 | 11.9 -> 11.8 | 10.0 -> 9.8 | 8.6 -> 9.0 |
| blows that reached Rivet's place, a minute | 4.7 -> 4.0 | 3.4 -> 3.8 | 3.1 -> 3.2 | 1.9 -> 1.8 |
| ready and in reach before a blow, longest, ticks | 30 -> 40 | 42 -> 42 | 42 -> 42 | 41 -> 41 |
| ticks a cultist stands before Kronk | | | 1684 -> 1686 | 722 -> 810 |

- **Blows:** as many as before. Those that reached Rivet: King 73 -> 69 in all (-5 % a minute), Kronk 58 -> 58. Too few to prove "within a tenth"; I made no range.
- **"Nobody waits longer" is not kept to the letter:** King's longest is 40 ticks instead of 30 on seeds 1-20. The rule itself never holds a blow back.
- Ready, in reach and idle: 0 % of the time in every arm.
- **The edge:** the step in lightness where a cultist has something dark behind him, on four frozen ticks of one fight: 39 without, 65 with it (CIE L*).
- "Before Kronk" is a box on the screen, not pixels; I set its lower end (his near boots) by eye.
- Seeds 1-20 "on" ran before a last tidying of the function's arguments; seeds 21-30 ran on the final walk.

## What landed, what was taken back
- `GuardApart` (`project/features/bosses/guard_apart.gd`): the last word on a free helper's walk. Two numbers in `guard_room.json` under `apart`.
- `KronkCultEdge` (`project/features/bosses/kronk/kronk_cult_edge.gd`): his own parts as a flat silhouette under him.
- The counter: `project/dev/boss_beat/apart_watch.gd`, read by `tools/bosses/beat.mjs`.
- **Lost: brighter cloth.** Its step is bigger (70), but two bright men make one grey lump and the hook no longer leads.
- **Taken back:** a first edge about twice as thick. It was the sticker rim the owner had halved.

## Earlier work I found and used
`n45-seen-helper` and `n45-guard-room` (the walk, the lab, the drawn sizes), owner d8 (a fixed aim does not move), `CardKeyline` (the paper line round
the street's foes, 13 December), `n45-kronk-seen` (white passes his soot untouched).

## See it
`node tools/dev/run.mjs arena --windowed -- --rigs --boss=kronk --bot=boss --bot-human --boss-brain=on --duel-kit=on --stance=on --seed=4 --n45=on`
(against `--cult-apart-n45=off` added)

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/cult-apart/`: 10 s of Kronk off and on, a close pair at tick 520, the edge three ways.
I looked at 15 frames of each film, not at every frame and not at full speed. King was filmed later the same evening, see below.

## Checks
- **Lint:** 23 of 23 in the commit hook.
- **Unit:** 37 passed, 0 failed, on the final code: `test_guard_apart` (new, 6 tests), `test_guard_room`, `test_helper_seen`, `test_cult_walk`, `test_boss_beat`,
  `test_crowd_readback`. Tool test `beat.test.mjs` 9 of 9.
- **NOT RUN:** the other boss, Kronk and launch flag unit files. Two tries with them ended after 7 and 3 minutes at the shared gate.
- **NOT RUN: scenarios.** None plays a boss with helpers (`n45-seen-helper` says the same).
- **Switch off changes nothing:** 24 of 24 fights (both bosses, seeds 1-6, both bots) end in the same state hash as before my game code.

## Written outside my own files
- `project/features/bosses/boss_beat.gd`, `boss_adds.gd` (a few lines), `project/data/schemas/guard_room.schema.json`.
- `project/data/tables/launch_flags.json`: the row `cult_apart_n45`. It was said to be there; it was not.
- `project/dev/boss_beat/`, `tools/bosses/beat.mjs` and its test, one line each in `docs/decisions.md` and `tools/debt/accepted.jsonl`.
- **The commit hook warns of a merge conflict with `n45-king-cars` in `project/dev/boss_beat/blow_lab.gd`.** Both add a watch: keep both.
- `test_guard_apart.gd.uid` was written by hand, because the import did not get through the gate in time. The id is used nowhere else, and a later import left it as it is.

## Found, not mine
- Kronk's circling scrap passes over the cultists, as dark as they are; the edge helps there only while they stand before him.
- A cultist who stands on a crate pile, or behind Rivet, is still hard to make out (`kronk_s4_on.mp4`, seconds 3 and 9).

## For the owner
**On?** *Recommendation: yes.* I have looked at King now (below): it helps, a little. The edge is what one sees with Kronk; the walk is what one sees with King.

## Still weak
- A lunge that ends in a mate: both men are fixed then, up to 40 ticks. Only bending the lunge or choosing another striker would mend it.
- The fresh seeds give King a much smaller gain, on 20 fights.
- Judged by me alone: no blind reader, nobody with a stick.

## Added at 21:00: King on film
Seed 9, average bot, phase 2, everything else of n45 on. In the same folder: `king_pair_t675_off.png` and `_on.png` (same tick, same crop), `king_s9_off.mp4` and
`_on.mp4` (9 s from tick 430, 720p).

- **The still shows a clear gain.** Off, two guards left of King are two heads on one body. On, three guards stand in three places. King still covers half of one.
- **The film shows a small one.** Off, two guards share a place four times, for 21, 19, 24 and 5 ticks: a third of a second each. On, never. At play zoom a guard is
  small and one has to look for it. I would put the still on the card, not the film.
- The fights part soon after the first step aside, so the later seconds of the two films are not the same situation.
- **Looked at and not used:** seed 6 has the longest overlap of all (100 ticks, with an arm up), but King stands in front of both guards, off and on, and nobody would see
  it. Seed 20 (48 and 56 ticks) proves nothing: with the switch on, guards are already beaten by then.
- **What that says:** King's own body hides his guards at least as badly as they hide each other, and this switch does nothing about that.
- The stills ran again through the filming scene. Its probe finds the counted overlaps at the same places to within 2 ticks.
- I looked at 20 frames of each film and six of each close, not at full speed. No game code was changed.
